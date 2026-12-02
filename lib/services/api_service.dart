import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Layanan komunikasi dengan REST API backend (SRS 7.3)
class ApiService {
  // Emulator Android: 10.0.2.2 = localhost komputer.
  // HP fisik: ganti dengan IP komputer, contoh http://192.168.1.10/elite_sigmatech/backend/api
  static const String baseUrl = 'http://10.0.2.2/elite_sigmatech/backend/api';

  Future<Map<String, dynamic>> get(String path, [Map<String, String>? query]) async {
    var uri = Uri.parse('$baseUrl/$path');
    if (query != null) uri = uri.replace(queryParameters: query);
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    return _handle(res);
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$baseUrl/$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 15));
    return _handle(res);
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse('$baseUrl/$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 15));
    return _handle(res);
  }

  Future<Map<String, dynamic>> delete(String path) async {
    final res = await http.delete(Uri.parse('$baseUrl/$path'))
        .timeout(const Duration(seconds: 15));
    return _handle(res);
  }

  Future<Map<String, dynamic>> upload(String path, String filePath, Map<String, String> fields) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/$path'));
    req.fields.addAll(fields);
    req.files.add(await http.MultipartFile.fromPath('bukti', filePath));
    final streamed = await req.send().timeout(const Duration(seconds: 30));
    final res = await http.Response.fromStream(streamed);
    return _handle(res);
  }

  Map<String, dynamic> _handle(http.Response res) {
    try {
      final data = jsonDecode(res.body);
      if (data is Map<String, dynamic>) return data;
      return {'sukses': false, 'pesan': 'Respons tidak valid'};
    } catch (_) {
      return {'sukses': false, 'pesan': 'Gagal terhubung ke server (${res.statusCode})'};
    }
  }

  // Sesi login sederhana dengan shared_preferences
  Future<void> simpanSesi(Map<String, dynamic> pelanggan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pelanggan', jsonEncode(pelanggan));
  }

  Future<Map<String, dynamic>?> ambilSesi() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString('pelanggan');
    if (s == null) return null;
    return jsonDecode(s) as Map<String, dynamic>;
  }

  Future<void> hapusSesi() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('pelanggan');
  }
}
