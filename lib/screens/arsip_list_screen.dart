import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api_client.dart';
import '../theme.dart';
import '../widgets.dart';
import 'arsip_detail_screen.dart';

class ArsipListScreen extends StatefulWidget {
  const ArsipListScreen({super.key, required this.permintaan});

  /// Diubah dari tab Ringkasan untuk membuka daftar dengan filter kategori tertentu.
  final ValueNotifier<PermintaanFilter> permintaan;

  @override
  State<ArsipListScreen> createState() => _ArsipListScreenState();
}

class _ArsipListScreenState extends State<ArsipListScreen> {
  static const List<List<String?>> _kategori = [
    [null, 'Semua'],
    ['nikah', 'Nikah'],
    ['wakaf', 'Wakaf'],
    ['masjid', 'Masjid'],
    ['majelis', 'Majelis'],
  ];

  final TextEditingController _cari = TextEditingController();
  final ScrollController _gulir = ScrollController();
  final List<Map<String, dynamic>> _item = [];

  String? _pilihan;
  int _halaman = 0;
  int _total = 0;
  bool _habis = false;
  bool _memuat = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _gulir.addListener(() {
      if (_gulir.position.pixels >= _gulir.position.maxScrollExtent - 240) {
        _muatLagi();
      }
    });
    widget.permintaan.addListener(_terimaPermintaan);
    _muatAwal();
  }

  @override
  void dispose() {
    widget.permintaan.removeListener(_terimaPermintaan);
    _cari.dispose();
    _gulir.dispose();
    super.dispose();
  }

  void _terimaPermintaan() {
    setState(() => _pilihan = widget.permintaan.value.slug);
    _muatAwal();
  }

  Future<void> _muatAwal() async {
    setState(() {
      _item.clear();
      _halaman = 0;
      _total = 0;
      _habis = false;
      _error = null;
      _memuat = false;
    });
    await _muatLagi();
  }

  Future<void> _muatLagi() async {
    if (_memuat || _habis) return;
    setState(() => _memuat = true);

    final kata = _cari.text.trim();
    final kategoriDipakai = _pilihan;
    try {
      final hasil = await ApiClient.instance.get('/arsip', query: {
        'page': '${_halaman + 1}',
        if (kata.isNotEmpty) 'q': kata,
        if (kategoriDipakai != null) 'kategori': kategoriDipakai,
      }) as Map<String, dynamic>;

      final data = (hasil['data'] as List<dynamic>).cast<Map<String, dynamic>>();
      if (!mounted) return;
      // Abaikan jawaban lama bila pengguna sudah mengganti filter selagi menunggu
      if (kategoriDipakai != _pilihan || kata != _cari.text.trim()) {
        setState(() => _memuat = false);
        return;
      }
      setState(() {
        _item.addAll(data);
        _halaman = (hasil['halaman'] as num).toInt();
        _total = (hasil['total'] as num).toInt();
        _habis = _halaman >= (hasil['terakhir'] as num).toInt();
        _memuat = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _memuat = false;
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
                    Text('Arsip', style: gayaJudul(30)),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        _error == null ? '$_total arsip' : '',
                        style: const TextStyle(color: Warna.teksSamar, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextField(
                  controller: _cari,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _muatAwal(),
                  decoration: dekorasiInput(
                    'Cari nama, nomor, atau lokasi rak',
                    ikon: Icons.search,
                    akhir: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _cari.clear();
                        _muatAwal();
                      },
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  itemCount: _kategori.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final k = _kategori[i];
                    return _ChipPilihan(
                      label: k[1]!,
                      aktif: _pilihan == k[0],
                      onTap: () {
                        setState(() => _pilihan = k[0]);
                        _muatAwal();
                      },
                    );
                  },
                ),
              ),
              Expanded(child: _daftar()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _daftar() {
    if (_item.isEmpty && _error != null) {
      return StatusView(loading: false, error: _error, onRetry: _muatAwal, child: const SizedBox.shrink());
    }
    if (_item.isEmpty && _memuat) {
      return const Center(child: CircularProgressIndicator(color: Warna.hijau));
    }
    if (_item.isEmpty) {
      return RefreshIndicator(
        color: Warna.hijau,
        onRefresh: _muatAwal,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 90),
            Column(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(color: Warna.kertasGelap, shape: BoxShape.circle),
                  child: const Icon(Icons.search_off, size: 36, color: Warna.hijauTua),
                ),
                const SizedBox(height: 16),
                Text('Tidak ada arsip yang cocok', style: gayaJudul(19)),
                const SizedBox(height: 6),
                const Text('Coba kata kunci lain atau pilih kategori Semua.', style: TextStyle(color: Warna.teksSamar)),
              ],
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: Warna.hijau,
      onRefresh: _muatAwal,
      child: ListView.builder(
        controller: _gulir,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: _item.length + (_memuat ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= _item.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator(color: Warna.hijau)),
            );
          }
          return _kartu(_item[i]);
        },
      ),
    );
  }

  Widget _kartu(Map<String, dynamic> a) {
    final slug = a['kategori'] as String;
    final info = infoDari(slug);

    return KartuKertas(
      margin: const EdgeInsets.only(bottom: 10),
      aksen: info.warna,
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
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5, height: 1.25),
                ),
                const SizedBox(height: 4),
                Text(
                  '${info.nama} \u2022 ${a['nomor_arsip']}',
                  style: const TextStyle(color: Warna.teksSamar, fontSize: 12.5),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Warna.kertasGelap, borderRadius: BorderRadius.circular(6)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: Warna.hijau),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          a['lokasi_penyimpanan'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Warna.hijauTua),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          LencanaKelengkapan(persen: (a['kelengkapan_persen'] as num).toInt()),
        ],
      ),
    );
  }
}

class _ChipPilihan extends StatelessWidget {
  const _ChipPilihan({required this.label, required this.aktif, required this.onTap});

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: aktif ? Warna.hijauTua : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: aktif ? Warna.hijauTua : Warna.garisKuat),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: aktif ? Colors.white : Warna.hijauTua,
            ),
          ),
        ),
      ),
    );
  }
}
