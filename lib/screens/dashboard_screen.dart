import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api_client.dart';
import '../grafik.dart';
import '../theme.dart';
import '../widgets.dart';
import 'arsip_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.onBukaKategori});

  /// Membuka tab Arsip dengan filter kategori (null = semua).
  final void Function(String? slug) onBukaKategori;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _data;
  Map<String, dynamic>? _user;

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
      final hasil = await Future.wait([
        ApiClient.instance.get('/ringkasan'),
        ApiClient.instance.get('/saya'),
      ]);
      if (!mounted) return;
      setState(() {
        _data = hasil[0] as Map<String, dynamic>;
        _user = hasil[1] as Map<String, dynamic>;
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
    final gayaStatus = (_data == null ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light)
        .copyWith(statusBarColor: Colors.transparent);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: gayaStatus,
      child: Scaffold(
        body: StatusView(
          loading: _loading,
          error: _error,
          onRetry: _muat,
          child: _data == null ? const SizedBox.shrink() : _isi(context, _data!),
        ),
      ),
    );
  }

  Widget _isi(BuildContext context, Map<String, dynamic> d) {
    final perKategori = (d['per_kategori'] as List<dynamic>).cast<Map<String, dynamic>>();
    final perBulan = (d['per_bulan'] as List<dynamic>).cast<Map<String, dynamic>>();
    final terbaru = (d['terbaru'] as List<dynamic>).cast<Map<String, dynamic>>();
    final rata = (d['rata_kelengkapan'] as num).toInt();
    final belumLengkap = (d['belum_lengkap'] as num).toInt();
    final bulanIni = (d['bulan_ini'] as num).toInt();
    final bulanLalu = (d['bulan_lalu'] as num).toInt();

    return RefreshIndicator(
      color: Warna.hijau,
      onRefresh: _muat,
      child: ListView(
        padding: EdgeInsets.zero,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _banner(context, d, bulanIni, bulanLalu),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const JudulBagian('Per kategori'),
                const SizedBox(height: 12),
                for (var i = 0; i < perKategori.length; i += 2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _kartuKategori(perKategori[i])),
                          const SizedBox(width: 10),
                          Expanded(
                            child: i + 1 < perKategori.length
                                ? _kartuKategori(perKategori[i + 1])
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                const JudulBagian('Arsip diinput per bulan'),
                const SizedBox(height: 12),
                KartuKertas(
                  padding: const EdgeInsets.fromLTRB(12, 16, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text('6 bulan terakhir', style: TextStyle(color: Warna.teksSamar.withAlpha(220), fontSize: 12)),
                      ),
                      const SizedBox(height: 10),
                      GrafikGaris(
                        label: [for (final b in perBulan) b['label'] as String],
                        nilai: [for (final b in perBulan) (b['total'] as num).toInt()],
                      ),
                      const SizedBox(height: 6),
                      Padding(padding: const EdgeInsets.only(left: 4), child: _tren(bulanIni, bulanLalu)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const JudulBagian('Kelengkapan data'),
                const SizedBox(height: 12),
                KartuKertas(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CincinPersen(persen: rata),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              belumLengkap == 0 ? 'Semua arsip lengkap' : '$belumLengkap arsip belum lengkap',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Rata-rata $rata% kolom terisi. Lengkapi data lewat website agar arsip mudah ditelusuri.',
                              style: const TextStyle(color: Warna.teksSamar, fontSize: 13, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                JudulBagian(
                  'Arsip terbaru',
                  aksi: TextButton(
                    onPressed: () => widget.onBukaKategori(null),
                    child: const Text('Lihat semua', style: TextStyle(color: Warna.hijau, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 8),
                if (terbaru.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('Belum ada arsip.', style: TextStyle(color: Warna.teksSamar))),
                  ),
                for (final a in terbaru)
                  KartuKertas(
                    margin: const EdgeInsets.only(bottom: 10),
                    aksen: infoDari(a['kategori'] as String).warna,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ArsipDetailScreen(id: a['id'] as int, judul: a['judul'] as String),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a['judul'] as String,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_outlined, size: 15, color: Warna.hijau),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    child: Text(
                                      '${a['kategori_nama']} \u2022 ${a['lokasi_penyimpanan']}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Warna.teksSamar, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(a['dibuat'] as String, style: const TextStyle(color: Warna.teksSamar, fontSize: 11)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Bagian atas hijau tua dengan sapaan dan tiga angka utama.
  Widget _banner(BuildContext context, Map<String, dynamic> d, int bulanIni, int bulanLalu) {
    final atas = MediaQuery.paddingOf(context).top;
    final nama = (_user?['nama'] as String?) ?? '';
    final kua = (d['kua'] as String?) ?? '';

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Container(
        color: Warna.hijauTua,
        child: GarisRegister(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, atas + 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SELAMAT DATANG',
                  style: TextStyle(color: Warna.emasTerang, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2.2),
                ),
                const SizedBox(height: 6),
                Text(nama.isEmpty ? 'Kepala KUA' : nama, style: gayaJudul(26, warna: Colors.white, tinggi: 1.15)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0x1FFFFFFF),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0x33FFFFFF)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.account_balance_outlined, size: 14, color: Warna.emasTerang),
                      const SizedBox(width: 6),
                      Text(kua, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0x1FFFFFFF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0x26FFFFFF)),
                  ),
                  child: Row(
                    children: [
                      _metrik('Total arsip', '${d['total']}'),
                      Container(width: 1, height: 36, color: const Color(0x33FFFFFF)),
                      _metrik('Bulan ini', '$bulanIni'),
                      Container(width: 1, height: 36, color: const Color(0x33FFFFFF)),
                      _metrik('Bulan lalu', '$bulanLalu'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _metrik(String label, String nilai) {
    return Expanded(
      child: Column(
        children: [
          Text(nilai, style: gayaJudul(26, warna: Colors.white)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _kartuKategori(Map<String, dynamic> k) {
    final slug = k['slug'] as String;
    final tambahan = (k['bulan_ini'] as num).toInt();

    return KartuKertas(
      onTap: () => widget.onBukaKategori(slug),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IkonKategori(slug: slug),
              const Spacer(),
              const Icon(Icons.chevron_right, color: Warna.garisKuat),
            ],
          ),
          const SizedBox(height: 12),
          Text('${k['total']}', style: gayaJudul(30, tinggi: 1.0)),
          const SizedBox(height: 2),
          Text(k['nama'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(
            tambahan > 0 ? '+$tambahan bulan ini' : 'Belum ada bulan ini',
            style: TextStyle(color: tambahan > 0 ? Warna.hijau : Warna.teksSamar, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  /// Keterangan naik atau turunnya jumlah arsip dibanding bulan lalu.
  Widget _tren(int bulanIni, int bulanLalu) {
    final selisih = bulanIni - bulanLalu;

    late final IconData ikon;
    late final Color warna;
    late final String teks;

    if (selisih > 0) {
      ikon = Icons.trending_up;
      warna = Warna.hijau;
      teks = 'Naik $selisih dibanding bulan lalu';
    } else if (selisih < 0) {
      ikon = Icons.trending_down;
      warna = const Color(0xFFC0392B);
      teks = 'Turun ${-selisih} dibanding bulan lalu';
    } else {
      ikon = Icons.trending_flat;
      warna = Warna.teksSamar;
      teks = 'Sama dengan bulan lalu';
    }

    return Row(
      children: [
        Icon(ikon, color: warna, size: 20),
        const SizedBox(width: 6),
        Text(teks, style: TextStyle(color: warna, fontWeight: FontWeight.w700, fontSize: 13)),
      ],
    );
  }
}
