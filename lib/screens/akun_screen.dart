import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api_client.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login_screen.dart';

class AkunScreen extends StatefulWidget {
  const AkunScreen({super.key});

  @override
  State<AkunScreen> createState() => _AkunScreenState();
}

class _AkunScreenState extends State<AkunScreen> {
  bool _loading = true;
  String? _error;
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
      final hasil = await ApiClient.instance.get('/saya');
      if (!mounted) return;
      setState(() {
        _user = hasil as Map<String, dynamic>;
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

  Future<void> _keluar() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Warna.kertasMuda,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Keluar dari aplikasi?', style: gayaJudul(20)),
        content: const Text('Anda harus login lagi untuk membuka data arsip di perangkat ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal', style: TextStyle(color: Warna.teksSamar)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFC0392B)),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    await ApiClient.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Text('Akun', style: gayaJudul(30)),
              ),
              Expanded(
                child: StatusView(
                  loading: _loading,
                  error: _error,
                  onRetry: _muat,
                  child: _user == null ? const SizedBox.shrink() : _isi(_user!),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _isi(Map<String, dynamic> u) {
    final nama = (u['nama'] as String?) ?? '';
    final inisial = nama.isEmpty ? '?' : nama.substring(0, 1).toUpperCase();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      children: [
        // Kartu identitas
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            color: Warna.hijauTua,
            child: GarisRegister(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0x1FFFFFFF),
                        border: Border.all(color: Warna.emasTerang, width: 2),
                      ),
                      child: Text(inisial, style: gayaJudul(28, warna: Warna.emasTerang)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(nama, style: gayaJudul(20, warna: Colors.white, tinggi: 1.2)),
                          const SizedBox(height: 4),
                          Text(
                            (u['email'] as String?) ?? '',
                            style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 13),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Warna.emasTerang,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              (u['peran_label'] as String?) ?? '',
                              style: const TextStyle(color: Warna.hijauTua, fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const JudulBagian('Rincian akun'),
        const SizedBox(height: 10),
        KartuKertas(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              BarisInfo(label: 'KUA', nilai: u['kua'] as String?),
              const PemisahTipis(),
              BarisInfo(label: 'Peran', nilai: u['peran_label'] as String?),
              const PemisahTipis(),
              BarisInfo(label: 'Server', nilai: ApiClient.instance.baseUrl),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: _keluar,
          icon: const Icon(Icons.logout),
          label: const Text('Keluar', style: TextStyle(fontWeight: FontWeight.w700)),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFC0392B),
            side: const BorderSide(color: Color(0x66C0392B)),
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Untuk mengganti kata sandi, gunakan website (menu Profil).',
          textAlign: TextAlign.center,
          style: TextStyle(color: Warna.teksSamar, fontSize: 12.5),
        ),
        const SizedBox(height: 6),
        const Text(
          'Arsip KUA \u2022 Versi 1.0',
          textAlign: TextAlign.center,
          style: TextStyle(color: Warna.teksSamar, fontSize: 12),
        ),
      ],
    );
  }
}
