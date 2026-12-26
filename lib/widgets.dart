import 'package:flutter/material.dart';

import 'theme.dart';

/// Permintaan membuka tab Arsip dengan filter kategori tertentu (null = semua).
/// Sengaja tanpa operator ==, sehingga setiap permintaan baru selalu terdeteksi.
class PermintaanFilter {
  PermintaanFilter(this.slug);

  final String? slug;
}

/// Menampilkan indikator muat, pesan galat dengan tombol "Coba lagi", atau isi halaman.
class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.child,
  });

  final bool loading;
  final String? error;
  final VoidCallback onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: Warna.hijau));
    }
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(color: Warna.kertasGelap, shape: BoxShape.circle),
                child: const Icon(Icons.cloud_off, size: 34, color: Warna.hijauTua),
              ),
              const SizedBox(height: 16),
              Text('Gagal memuat data', style: gayaJudul(20)),
              const SizedBox(height: 8),
              Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: Warna.teksSamar)),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: Warna.hijauTua,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }
    return child;
  }
}

/// Kartu berlatar kertas dengan garis tipis dan bayangan lembut.
/// [aksen] menambahkan garis warna di sisi kiri kartu.
class KartuKertas extends StatelessWidget {
  const KartuKertas({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.aksen,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final Color? aksen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isi = Padding(padding: padding, child: child);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Warna.kertasMuda,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Warna.garis),
        boxShadow: const [
          BoxShadow(color: Color(0x140F3D2E), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: aksen == null
                ? isi
                : IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(width: 5, color: aksen),
                        Expanded(child: isi),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Judul bagian bergaya buku: garis emas kecil di kiri dan huruf serif.
class JudulBagian extends StatelessWidget {
  const JudulBagian(this.teks, {super.key, this.aksi});

  final String teks;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(color: Warna.emas, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(teks, style: gayaJudul(19))),
        if (aksi != null) aksi!,
      ],
    );
  }
}

/// Kotak ikon kategori berwarna.
class IkonKategori extends StatelessWidget {
  const IkonKategori({super.key, required this.slug, this.ukuran = 40});

  final String slug;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    final info = infoDari(slug);
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(color: info.latar, borderRadius: BorderRadius.circular(ukuran / 3)),
      child: Icon(info.ikon, color: info.warna, size: ukuran * 0.55),
    );
  }
}

class LabelKategori extends StatelessWidget {
  const LabelKategori({super.key, required this.slug, this.nama});

  final String slug;
  final String? nama;

  @override
  Widget build(BuildContext context) {
    final info = infoDari(slug);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: info.latar, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(info.ikon, size: 14, color: info.warna),
          const SizedBox(width: 5),
          Text(
            nama ?? info.nama,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: info.warna),
          ),
        ],
      ),
    );
  }
}

/// Baris "label : nilai" pada kartu informasi.
class BarisInfo extends StatelessWidget {
  const BarisInfo({super.key, required this.label, required this.nilai});

  final String label;
  final String? nilai;

  @override
  Widget build(BuildContext context) {
    final kosong = nilai == null || nilai!.isEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Warna.teksSamar, fontSize: 13)),
          ),
          Expanded(
            child: Text(
              kosong ? '-' : nilai!,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: kosong ? Warna.teksSamar : Warna.tinta,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Garis pemisah tipis di dalam kartu.
class PemisahTipis extends StatelessWidget {
  const PemisahTipis({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, thickness: 1, color: Warna.garis);
  }
}

/// Warna penanda kelengkapan data: hijau (lengkap), emas (sebagian), merah (banyak kosong).
Color warnaKelengkapan(int persen) {
  if (persen >= 90) return Warna.hijau;
  if (persen >= 60) return Warna.emas;
  return const Color(0xFFC0392B);
}

/// Cincin persen kecil untuk daftar arsip.
class LencanaKelengkapan extends StatelessWidget {
  const LencanaKelengkapan({super.key, required this.persen});

  final int persen;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: persen / 100,
            strokeWidth: 4,
            color: warnaKelengkapan(persen),
            backgroundColor: Warna.kertasGelap,
          ),
          Text('$persen', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Warna.tinta)),
        ],
      ),
    );
  }
}

/// Cincin persen besar dengan angka di tengah.
class CincinPersen extends StatelessWidget {
  const CincinPersen({super.key, required this.persen, this.ukuran = 76});

  final int persen;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ukuran,
      height: ukuran,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: ukuran,
            height: ukuran,
            child: CircularProgressIndicator(
              value: persen / 100,
              strokeWidth: 8,
              color: warnaKelengkapan(persen),
              backgroundColor: Warna.kertasGelap,
            ),
          ),
          Text('$persen%', style: gayaJudul(ukuran * 0.26)),
        ],
      ),
    );
  }
}
