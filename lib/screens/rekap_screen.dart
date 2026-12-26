import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api_client.dart';
import '../theme.dart';
import '../widgets.dart';

class RekapScreen extends StatefulWidget {
  const RekapScreen({super.key});

  @override
  State<RekapScreen> createState() => _RekapScreenState();
}

class _RekapScreenState extends State<RekapScreen> {
  static const List<String> _urutan = ['nikah', 'wakaf', 'masjid', 'majelis'];

  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _data = [];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final hasil = await ApiClient.instance.get('/rekap-desa') as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _data = (hasil['data'] as List<dynamic>).cast<Map<String, dynamic>>();
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Per desa', style: gayaJudul(30)),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        _error == null && !_loading ? '${_data.length} desa' : '',
                        style: const TextStyle(color: Warna.teksSamar, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  'Sebaran arsip berdasarkan desa. Nikah dihitung dari desa suami.',
                  style: TextStyle(color: Warna.teksSamar, fontSize: 13),
                ),
              ),
              Expanded(
                child: StatusView(
                  loading: _loading,
                  error: _error,
                  onRetry: _muat,
                  child: RefreshIndicator(
                    color: Warna.hijau,
                    onRefresh: _muat,
                    child: _data.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 90),
                              Center(child: Text('Belum ada data desa.', style: TextStyle(color: Warna.teksSamar))),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: _data.length,
                            itemBuilder: (context, i) => _kartu(_data[i]),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kartu(Map<String, dynamic> d) {
    final total = (d['total'] as num).toInt();

    return KartuKertas(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(d['desa'] as String, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
              Text('$total', style: gayaJudul(26, tinggi: 1.0)),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Text('arsip', style: TextStyle(color: Warna.teksSamar, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Batang bertumpuk: panjang tiap warna sebanding dengan jumlah arsip kategori itu
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  for (final slug in _urutan)
                    if ((d[slug] as num) > 0)
                      Expanded(
                        flex: (d[slug] as num).toInt(),
                        child: Container(color: infoDari(slug).warna),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final slug in _urutan)
                if ((d[slug] as num) > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(color: infoDari(slug).warna, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 5),
                      Text('${infoDari(slug).nama} ${d[slug]}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
            ],
          ),
        ],
      ),
    );
  }
}
