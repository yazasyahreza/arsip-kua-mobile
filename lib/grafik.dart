import 'package:flutter/material.dart';

/// Grafik garis sederhana (tanpa paket tambahan): garis bantu, angka sumbu, titik, dan nilai di tiap titik.
class GrafikGaris extends StatelessWidget {
  const GrafikGaris({
    super.key,
    required this.label,
    required this.nilai,
    this.tinggi = 210,
  });

  final List<String> label;
  final List<int> nilai;
  final double tinggi;

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;

    return SizedBox(
      height: tinggi,
      width: double.infinity,
      child: CustomPaint(
        painter: _PelukisGrafik(
          label: label,
          nilai: nilai,
          warna: skema.primary,
          warnaTeks: skema.onSurface,
          warnaGaris: skema.outlineVariant,
          warnaLatar: skema.surface,
        ),
      ),
    );
  }
}

class _PelukisGrafik extends CustomPainter {
  _PelukisGrafik({
    required this.label,
    required this.nilai,
    required this.warna,
    required this.warnaTeks,
    required this.warnaGaris,
    required this.warnaLatar,
  });

  final List<String> label;
  final List<int> nilai;
  final Color warna;
  final Color warnaTeks;
  final Color warnaGaris;
  final Color warnaLatar;

  @override
  void paint(Canvas canvas, Size size) {
    if (nilai.isEmpty) return;

    const kiri = 30.0;
    const kanan = 10.0;
    const atas = 26.0;
    const bawah = 30.0;
    const sisi = 18.0; // jarak titik pertama dan terakhir dari tepi, agar label tidak terpotong

    final lebar = size.width - kiri - kanan;
    final tinggi = size.height - atas - bawah;
    final dasar = atas + tinggi;

    var maks = 0;
    for (final n in nilai) {
      if (n > maks) maks = n;
    }
    // Sumbu Y selalu punya 4 selang dengan angka bulat
    final langkah = maks <= 4 ? 1 : (maks / 4).ceil();
    final puncak = langkah * 4;

    // Garis bantu dan angka sumbu Y
    final catGaris = Paint()
      ..color = warnaGaris
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = dasar - (tinggi * i / 4);
      canvas.drawLine(Offset(kiri, y), Offset(kiri + lebar, y), catGaris);
      _teks(canvas, '${langkah * i}', Offset(kiri - 6, y), rataKanan: true);
    }

    // Posisi tiap titik
    final jumlah = nilai.length;
    final titik = <Offset>[];
    for (var i = 0; i < jumlah; i++) {
      final x = jumlah == 1
          ? kiri + lebar / 2
          : kiri + sisi + (lebar - 2 * sisi) * i / (jumlah - 1);
      final y = dasar - tinggi * (nilai[i] / puncak);
      titik.add(Offset(x, y));
    }

    // Garis dan area di bawahnya
    final garis = Path()..moveTo(titik.first.dx, titik.first.dy);
    for (var i = 1; i < titik.length; i++) {
      garis.lineTo(titik[i].dx, titik[i].dy);
    }
    final area = Path.from(garis)
      ..lineTo(titik.last.dx, dasar)
      ..lineTo(titik.first.dx, dasar)
      ..close();

    canvas.drawPath(area, Paint()..color = warna.withAlpha(36));
    canvas.drawPath(
      garis,
      Paint()
        ..color = warna
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // Titik, nilai di atas titik, dan nama bulan di bawah
    for (var i = 0; i < jumlah; i++) {
      final terakhir = i == jumlah - 1;
      final jari = terakhir ? 6.5 : 4.5;

      canvas.drawCircle(titik[i], jari, Paint()..color = warnaLatar);
      canvas.drawCircle(
        titik[i],
        jari,
        Paint()
          ..color = warna
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      if (terakhir) {
        canvas.drawCircle(titik[i], 3, Paint()..color = warna);
      }

      _teks(canvas, '${nilai[i]}', Offset(titik[i].dx, titik[i].dy - 16), tebal: true);
      _teks(canvas, i < label.length ? label[i] : '', Offset(titik[i].dx, dasar + 16), tebal: terakhir);
    }
  }

  void _teks(
    Canvas canvas,
    String teks,
    Offset posisi, {
    bool tebal = false,
    bool rataKanan = false,
  }) {
    final pelukis = TextPainter(
      text: TextSpan(
        text: teks,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
          color: warnaTeks,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final dx = rataKanan ? posisi.dx - pelukis.width : posisi.dx - pelukis.width / 2;
    pelukis.paint(canvas, Offset(dx, posisi.dy - pelukis.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
