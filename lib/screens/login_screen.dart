import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api_client.dart';
import '../theme.dart';
import 'home_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.pesanAwal});

  final String? pesanAwal;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _sandi = TextEditingController();
  late final TextEditingController _server;
  bool _lihatSandi = false;
  bool _proses = false;
  String? _pesan;

  @override
  void initState() {
    super.initState();
    _server = TextEditingController(text: ApiClient.instance.baseUrl);
    _pesan = widget.pesanAwal;
  }

  @override
  void dispose() {
    _email.dispose();
    _sandi.dispose();
    _server.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (_email.text.trim().isEmpty || _sandi.text.isEmpty) {
      setState(() => _pesan = 'Email dan kata sandi wajib diisi.');
      return;
    }

    setState(() {
      _proses = true;
      _pesan = null;
    });

    try {
      await ApiClient.instance.setBaseUrl(_server.text);
      await ApiClient.instance.login(_email.text.trim(), _sandi.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeShell()),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pesan = e.message;
        _proses = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final atas = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: Warna.hijauTua,
        body: LayoutBuilder(
          builder: (context, batas) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: batas.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Bagian atas: identitas
                    GarisRegister(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(28, atas + 44, 28, 44),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Warna.emasTerang, width: 2),
                              ),
                              child: const Icon(Icons.account_balance_outlined, color: Warna.emasTerang, size: 28),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'SISTEM KEARSIPAN',
                              style: TextStyle(
                                color: Warna.emasTerang,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('Arsip KUA', style: gayaJudul(42, warna: Colors.white, tinggi: 1.05)),
                            const SizedBox(height: 10),
                            const Text(
                              'Setiap arsip punya tempatnya. Pantau kearsipan KUA dari genggaman.',
                              style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 15, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bagian bawah: formulir
                    Expanded(
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Warna.kertas,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                        ),
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('Masuk', style: gayaJudul(28)),
                            const SizedBox(height: 4),
                            const Text(
                              'Khusus Kepala KUA dan admin kabupaten.',
                              style: TextStyle(color: Warna.teksSamar),
                            ),
                            const SizedBox(height: 24),
                            TextField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.username],
                              decoration: dekorasiInput('Email', ikon: Icons.mail_outline),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _sandi,
                              obscureText: !_lihatSandi,
                              onSubmitted: (_) => _proses ? null : _masuk(),
                              decoration: dekorasiInput(
                                'Kata sandi',
                                ikon: Icons.lock_outline,
                                akhir: IconButton(
                                  icon: Icon(_lihatSandi ? Icons.visibility_off : Icons.visibility),
                                  onPressed: () => setState(() => _lihatSandi = !_lihatSandi),
                                ),
                              ),
                            ),
                            if (_pesan != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFDECEA),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0x4DC0392B)),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.error_outline, color: Color(0xFFC0392B), size: 20),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(_pesan!, style: const TextStyle(color: Color(0xFF8E2A1F), height: 1.35)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 22),
                            FilledButton(
                              onPressed: _proses ? null : _masuk,
                              style: FilledButton.styleFrom(
                                backgroundColor: Warna.hijauTua,
                                minimumSize: const Size.fromHeight(52),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: _proses
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                                    )
                                  : const Text('Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(height: 12),
                            Theme(
                              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                              child: ExpansionTile(
                                tilePadding: EdgeInsets.zero,
                                shape: const Border(),
                                collapsedShape: const Border(),
                                title: const Text(
                                  'Pengaturan server',
                                  style: TextStyle(fontSize: 14, color: Warna.teksSamar, fontWeight: FontWeight.w600),
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: TextField(
                                      controller: _server,
                                      keyboardType: TextInputType.url,
                                      decoration: dekorasiInput(
                                        'Alamat API',
                                        ikon: Icons.dns_outlined,
                                        bantuan: 'Contoh: http://192.168.1.10:8000/api',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            const Padding(
                              padding: EdgeInsets.only(top: 16),
                              child: Text(
                                'Lupa kata sandi? Hubungi admin untuk mengaturnya ulang.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Warna.teksSamar, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
