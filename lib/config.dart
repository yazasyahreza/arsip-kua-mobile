class AppConfig {
  /// Alamat API bawaan.
  /// - Emulator Android: 10.0.2.2 mengarah ke komputer yang menjalankan emulator.
  /// - Ponsel asli: ganti dengan alamat IP komputer, mis. http://192.168.1.10:8000/api
  /// Alamat ini juga bisa diubah langsung di layar login (Pengaturan server).
  static const String defaultBaseUrl = 'http://10.0.2.2:8000/api';
}
