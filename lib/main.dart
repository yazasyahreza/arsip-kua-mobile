import 'package:flutter/material.dart';

import 'api_client.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'theme.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiClient.instance.init();

  // Jika server menolak token, kembali ke layar login
  ApiClient.instance.onUnauthorized = () {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(pesanAwal: 'Sesi Anda berakhir. Silakan login kembali.'),
      ),
      (route) => false,
    );
  };

  runApp(const ArsipKuaApp());
}

class ArsipKuaApp extends StatelessWidget {
  const ArsipKuaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arsip KUA',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: bangunTema(),
      home: ApiClient.instance.loggedIn ? const HomeShell() : const LoginScreen(),
    );
  }
}
