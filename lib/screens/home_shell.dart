import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';
import 'akun_screen.dart';
import 'arsip_list_screen.dart';
import 'dashboard_screen.dart';
import 'rekap_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  final ValueNotifier<PermintaanFilter> _filter = ValueNotifier<PermintaanFilter>(PermintaanFilter(null));
  late final List<Widget> _halaman;

  @override
  void initState() {
    super.initState();
    _halaman = [
      DashboardScreen(onBukaKategori: _bukaKategori),
      ArsipListScreen(permintaan: _filter),
      const RekapScreen(),
      const AkunScreen(),
    ];
  }

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  /// Dipanggil dari ringkasan: buka tab Arsip dengan filter kategori.
  void _bukaKategori(String? slug) {
    _filter.value = PermintaanFilter(slug);
    setState(() => _tab = 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _tab, children: _halaman),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Warna.garis)),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          backgroundColor: Warna.kertasMuda,
          surfaceTintColor: Colors.transparent,
          indicatorColor: const Color(0x261B6B4A),
          elevation: 0,
          height: 68,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: Warna.hijauTua),
              label: 'Ringkasan',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2, color: Warna.hijauTua),
              label: 'Arsip',
            ),
            NavigationDestination(
              icon: Icon(Icons.location_city_outlined),
              selectedIcon: Icon(Icons.location_city, color: Warna.hijauTua),
              label: 'Per desa',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: Warna.hijauTua),
              label: 'Akun',
            ),
          ],
        ),
      ),
    );
  }
}
