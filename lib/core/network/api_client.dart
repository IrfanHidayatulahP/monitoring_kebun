import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  final String baseUrl;
  final String
  deviceSecretKey; // Diambil dari process.env.DEVICE_SECRET_KEY backend

  ApiClient({required this.baseUrl, required this.deviceSecretKey});

  /// Helper untuk menyusun Header standar + Token jika ada
  Map<String, String> _getHeaders(String? token, {bool useApiKey = false}) {
    final Map<String, String> headers = {'Content-Type': 'application/json'};

    // Jika rute tersebut membutuhkan otentikasi JWT Bearer (seperti jwtAuth di backend)
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    // Jika rute tersebut membutuhkan X-API-Key (seperti rute /suhu di iotController)
    if (useApiKey) {
      headers['x-api-key'] = deviceSecretKey;
    }

    return headers;
  }

  // HTTP GET Request
  Future<http.Response> get(String endpoint, {String? token}) async {
    final Uri url = Uri.parse('$baseUrl$endpoint');
    try {
      return await http.get(url, headers: _getHeaders(token));
    } catch (e) {
      throw Exception('Gagal terhubung ke server (GET $endpoint): $e');
    }
  }

  // HTTP POST Request
  Future<http.Response> post(
    String endpoint, {
    Object? body,
    String? token,
    bool useApiKey = false,
    // HAPUS baris: required Map<String, String> headers,
  }) async {
    final Uri url = Uri.parse('$baseUrl$endpoint');
    try {
      return await http.post(
        url,
        headers: _getHeaders(token, useApiKey: useApiKey),
        body: body,
      );
    } catch (e) {
      throw Exception('Gagal terhubung ke server (POST $endpoint): $e');
    }
  }

  // HTTP PUT Request
  Future<http.Response> put(
    String endpoint, {
    Object? body,
    String? token,
  }) async {
    final Uri url = Uri.parse('$baseUrl$endpoint');
    try {
      return await http.put(url, headers: _getHeaders(token), body: body);
    } catch (e) {
      throw Exception('Gagal terhubung ke server (PUT $endpoint): $e');
    }
  }
}
