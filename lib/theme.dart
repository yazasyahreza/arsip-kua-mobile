import 'package:flutter/material.dart';

/// Palet warna: kertas buku register, tinta hijau tua, dan aksen emas.
/// Sama dengan tema website agar web dan Android terasa satu produk.
class Warna {
  Warna._();

  static const Color hijauTua = Color(0xFF0F3D2E);
  static const Color hijau = Color(0xFF1B6B4A);
  static const Color kertas = Color(0xFFF6F1E7);
  static const Color kertasMuda = Color(0xFFFFFDF7);
  static const Color kertasGelap = Color(0xFFEFE8D8);
  static const Color emas = Color(0xFFB8860B);
  static const Color emasTerang = Color(0xFFE9C46A);
  static const Color tinta = Color(0xFF1F2A24);
  static const Color teksSamar = Color(0xFF5B6B63);
  static const Color garis = Color(0x260F3D2E);
  static const Color garisKuat = Color(0x590F3D2E);
}

/// Gaya judul serif seperti judul buku register.
TextStyle gayaJudul(
  double ukuran, {
  Color warna = Warna.hijauTua,
  FontWeight berat = FontWeight.w700,
  double? tinggi,
}) {
  return TextStyle(
    fontFamily: 'serif',
    fontSize: ukuran,
    fontWeight: berat,
    color: warna,
    height: tinggi,
  );
}

ThemeData bangunTema() {
  final skema = ColorScheme.fromSeed(
    seedColor: Warna.hijau,
    brightness: Brightness.light,
  ).copyWith(
    primary: Warna.hijauTua,
    onPrimary: Colors.white,
    secondary: Warna.emas,
    surface: Warna.kertasMuda,
    onSurface: Warna.tinta,
    outlineVariant: Warna.garis,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: Warna.kertas,
    splashFactory: InkRipple.splashFactory,
  );
}

/// Tampilan kolom isian seragam.
InputDecoration dekorasiInput(
  String label, {
  IconData? ikon,
  Widget? akhir,
  String? bantuan,
  String? petunjuk,
}) {
  OutlineInputBorder garis(Color warna, double lebar) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: warna, width: lebar),
      );

  return InputDecoration(
    labelText: label,
    hintText: petunjuk,
    helperText: bantuan,
    prefixIcon: ikon == null ? null : Icon(ikon, color: Warna.hijau),
    suffixIcon: akhir,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: garis(Warna.garisKuat, 1),
    enabledBorder: garis(Warna.garisKuat, 1),
    focusedBorder: garis(Warna.hijau, 2),
  );
}

/// Warna dan ikon tiap kategori arsip (sama dengan di website).
class InfoKategori {
  const InfoKategori(this.nama, this.ikon, this.latar, this.warna);

  final String nama;
  final IconData ikon;
  final Color latar;
  final Color warna;
}

const Map<String, InfoKategori> kategoriInfo = {
  'nikah': InfoKategori('Nikah', Icons.favorite_outline, Color(0xFFFFE4E6), Color(0xFFE11D48)),
  'wakaf': InfoKategori('Wakaf', Icons.map_outlined, Color(0xFFFEF3C7), Color(0xFFD97706)),
  'masjid': InfoKategori('Masjid', Icons.account_balance_outlined, Color(0xFFD1FAE5), Color(0xFF047857)),
  'majelis': InfoKategori('Majelis', Icons.groups_outlined, Color(0xFFE0F2FE), Color(0xFF0284C7)),
};

InfoKategori infoDari(String slug) {
  return kategoriInfo[slug] ??
      const InfoKategori('Arsip', Icons.folder_outlined, Color(0xFFE5E7EB), Color(0xFF4B5563));
}

/// Garis-garis halaman buku register sebagai latar gelap.
class GarisRegister extends StatelessWidget {
  const GarisRegister({
    super.key,
    required this.child,
    this.warna = const Color(0x14FFFFFF),
    this.jarak = 34,
  });

  final Widget child;
  final Color warna;
  final double jarak;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _PelukisGaris(warna, jarak), child: child);
  }
}

class _PelukisGaris extends CustomPainter {
  _PelukisGaris(this.warna, this.jarak);

  final Color warna;
  final double jarak;

  @override
  void paint(Canvas canvas, Size size) {
    final cat = Paint()
      ..color = warna
      ..strokeWidth = 1;
    for (double y = jarak; y < size.height; y += jarak) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), cat);
    }
  }

  @override
  bool shouldRepaint(covariant _PelukisGaris lama) => lama.warna != warna || lama.jarak != jarak;
}
