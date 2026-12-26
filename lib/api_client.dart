import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'config.dart';

class ApiException implements Exception {
  ApiException(this.message, [this.status]);

  final String message;
  final int? status;

  @override
  String toString() => message;
}

/// Penghubung ke API Laravel. Token login disimpan terenkripsi di penyimpanan aman perangkat.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  String? _token;
  String _baseUrl = AppConfig.defaultBaseUrl;

  /// Dipanggil saat server menolak token (kedaluwarsa, dicabut, atau akun dinonaktifkan).
  void Function()? onUnauthorized;

  bool get loggedIn => _token != null;
  String get baseUrl => _baseUrl;

  Future<void> init() async {
    _token = await _storage.read(key: 'token');
    _baseUrl = await _storage.read(key: 'base_url') ?? AppConfig.defaultBaseUrl;
  }

  Future<void> setBaseUrl(String url) async {
    var bersih = url.trim();
    while (bersih.endsWith('/')) {
      bersih = bersih.substring(0, bersih.length - 1);
    }
    if (bersih.isEmpty) return;
    _baseUrl = bersih;
    await _storage.write(key: 'base_url', value: bersih);
  }

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<Map<String, dynamic>> login(String email, String password) async {
    final data = await _kirim(() => http.post(
          Uri.parse('$_baseUrl/login'),
          headers: _headers,
          body: jsonEncode({
            'email': email,
            'password': password,
            'device_name': 'android',
          }),
        ));

    final map = data as Map<String, dynamic>;
    _token = map['token'] as String;
    await _storage.write(key: 'token', value: _token);
    return map;
  }

  Future<void> logout() async {
    try {
      await _kirim(() => http.post(Uri.parse('$_baseUrl/logout'), headers: _headers));
    } catch (_) {
      // Tetap keluar di perangkat meskipun server tidak terjangkau
    }
    await _hapusToken();
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    return _kirim(() => http.get(uri, headers: _headers));
  }

  Future<void> _hapusToken() async {
    _token = null;
    await _storage.delete(key: 'token');
  }

  Future<dynamic> _kirim(Future<http.Response> Function() permintaan) async {
    http.Response res;
    try {
      res = await permintaan().timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Coba lagi sebentar lagi.');
    } catch (_) {
      throw ApiException(
          'Tidak dapat terhubung ke server. Periksa alamat server dan koneksi jaringan.');
    }

    dynamic body;
    if (res.body.isNotEmpty) {
      try {
        body = jsonDecode(res.body);
      } catch (_) {
        body = null;
      }
    }

    if (res.statusCode == 401 && _token != null) {
      await _hapusToken();
      onUnauthorized?.call();
      throw ApiException('Sesi Anda berakhir. Silakan login kembali.', 401);
    }

    if (res.statusCode >= 400) {
      throw ApiException(_pesanError(body, res.statusCode), res.statusCode);
    }

    return body;
  }

  String _pesanError(dynamic body, int status) {
    if (body is Map<String, dynamic>) {
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final pertama = errors.values.first;
        if (pertama is List && pertama.isNotEmpty) {
          return pertama.first.toString();
        }
      }
      final pesan = body['message'];
      if (pesan is String && pesan.isNotEmpty) {
        return pesan;
      }
    }
    return 'Terjadi kesalahan (kode $status).';
  }
}
