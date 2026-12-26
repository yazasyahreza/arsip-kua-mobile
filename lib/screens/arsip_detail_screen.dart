import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api_client.dart';
import '../theme.dart';
import '../widgets.dart';

class ArsipDetailScreen extends StatefulWidget {
  const ArsipDetailScreen({super.key, required this.id, required this.judul});

  final int id;
  final String judul;

  @override
  State<ArsipDetailScreen> createState() => _ArsipDetailScreenState();
}

class _ArsipDetailScreenState extends State<ArsipDetailScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _data;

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
      final hasil = await ApiClient.instance.get('/arsip/${widget.id}');
      if (!mounted) return;
      setState(() {
        _data = hasil as Map<String, dynamic>;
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
                padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Warna.hijauTua),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Text(
                        widget.judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: gayaJudul(20),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StatusView(
                  loading: _loading,
                  error: _error,
                  onRetry: _muat,
                  child: _data == null ? const SizedBox.shrink() : _isi(context, _data!),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _isi(BuildContext context, Map<String, dynamic> d) {
    final rincian = (d['rincian'] as List<dynamic>).cast<Map<String, dynamic>>();
    final kelengkapan = d['kelengkapan'] as Map<String, dynamic>;
    final kosong = (kelengkapan['kosong'] as List<dynamic>).cast<String>();
    final persen = (kelengkapan['persen'] as num).toInt();
    final slug = d['kategori'] as String;

    return RefreshIndicator(
      color: Warna.hijau,
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: LabelKategori(slug: slug, nama: d['kategori_nama'] as String?),
          ),
          const SizedBox(height: 12),
          _kartuLokasi(d),
          const SizedBox(height: 22),
          const JudulBagian('Informasi arsip'),
          const SizedBox(height: 10),
          KartuKertas(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                BarisInfo(label: 'Nomor arsip', nilai: d['nomor_arsip'] as String?),
                const PemisahTipis(),
                BarisInfo(label: 'KUA', nilai: d['kua'] as String?),
                const PemisahTipis(),
                BarisInfo(label: 'Diinput', nilai: d['dibuat'] as String?),
                const PemisahTipis(),
                BarisInfo(label: 'Diinput oleh', nilai: d['diinput_oleh'] as String?),
                const PemisahTipis(),
                BarisInfo(label: 'Terakhir diubah', nilai: d['diubah'] as String?),
                const PemisahTipis(),
                BarisInfo(
                  label: 'Tampil publik',
                  nilai: (d['tampil_publik'] as bool? ?? false) ? 'Ya' : 'Tidak',
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const JudulBagian('Rincian'),
          const SizedBox(height: 10),
          KartuKertas(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                for (var i = 0; i < rincian.length; i++) ...[
                  if (i > 0) const PemisahTipis(),
                  BarisInfo(label: rincian[i]['label'] as String, nilai: rincian[i]['nilai'] as String?),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          const JudulBagian('Kelengkapan data'),
          const SizedBox(height: 10),
          KartuKertas(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CincinPersen(persen: persen, ukuran: 68),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            kosong.isEmpty ? 'Data lengkap' : 'Data belum lengkap',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${kelengkapan['terisi']} dari ${kelengkapan['total']} kolom terisi',
                            style: const TextStyle(color: Warna.teksSamar, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (kosong.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Belum diisi', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Warna.teksSamar)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final k in kosong)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(k, style: const TextStyle(fontSize: 12, color: Color(0xFF92400E), fontWeight: FontWeight.w600)),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Label rak berlatar hijau: lokasi dipecah menjadi kotak rak, baris, kolom bila memungkinkan.
  Widget _kartuLokasi(Map<String, dynamic> d) {
    final lokasi = d['lokasi_penyimpanan'] as String;
    final catatan = d['catatan_lokasi'] as String?;
    final bagian = lokasi
        .split(RegExp(r'\s*[-\u2013\u2014/,]\s*'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final bisaDipecah = bagian.length >= 2 && bagian.length <= 4;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        color: Warna.hijauTua,
        child: GarisRegister(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.location_on_outlined, color: Warna.emasTerang, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'LOKASI PENYIMPANAN',
                      style: TextStyle(color: Warna.emasTerang, fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 2),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (bisaDipecah)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < bagian.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(child: _kotakLokasi(bagian[i])),
                      ],
                    ],
                  )
                else
                  Text(lokasi, style: gayaJudul(24, warna: Colors.white, tinggi: 1.2)),
                if (catatan != null && catatan.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(catatan, style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 13, fontStyle: FontStyle.italic)),
                ],
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: lokasi));
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Lokasi disalin'), behavior: SnackBarBehavior.floating),
                    );
                  },
                  icon: const Icon(Icons.content_copy_outlined, size: 16),
                  label: const Text('Salin lokasi'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Color(0x66FFFFFF)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Satu kotak, misalnya "Rak 1" menjadi label RAK dan angka 1.
  Widget _kotakLokasi(String teks) {
    final spasi = teks.indexOf(' ');
    final label = spasi > 0 ? teks.substring(0, spasi) : '';
    final nilai = spasi > 0 ? teks.substring(spasi + 1) : teks;
    final panjang = nilai.length > 6;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x1FFFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x4DE9C46A)),
      ),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(color: Warna.emasTerang, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1.6),
          ),
          const SizedBox(height: 4),
          Text(
            nilai,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: gayaJudul(panjang ? 15 : 28, warna: Colors.white, tinggi: 1.1),
          ),
        ],
      ),
    );
  }
}
