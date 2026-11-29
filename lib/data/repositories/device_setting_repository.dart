// device_setting_repository.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/device_setting_model.dart';

class DeviceSettingRepository {
  final String baseUrl;

  DeviceSettingRepository({required this.baseUrl});

  /// Mengambil konfigurasi setting spesifik berdasarkan deviceId
  Future<DeviceSettingModel?> getDeviceSettings(String deviceId) async {
    try {
      // Mengarah ke iotController yang menangani multi-device jika Anda memiliki endpoint GET untuk settings,
      // atau sesuaikan endpoint get settings per device Anda di sini.
      final response = await http.get(
        Uri.parse('$baseUrl/iot/control/setting?deviceId=$deviceId'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        return DeviceSettingModel.fromJson(jsonResponse['data']);
      } else {
        throw Exception('Gagal memuat konfigurasi alat dari server.');
      }
    } catch (e) {
      throw Exception('Error GET Settings: $e');
    }
  }

  /// Memperbarui MODE penyiraman (Auto / Manual) per Device ke rute IoT Backend
  Future<bool> updateWateringMode({
    required String deviceId,
    required String mode,
  }) async {
    try {
      final response = await http.put(
        Uri.parse(
          '$baseUrl/iot/control/mode',
        ), // Mengarah ke iotRoutes.js -> updateMode
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'deviceId': deviceId,
          'mode':
              mode, // Dikirim 'AUTO' atau 'MANUAL' (Akan di-toUpperCase oleh backend)
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error PUT Mode: $e');
      return false;
    }
  }

  /// Memperbarui STATUS VALVE (On / Off) per Device ke rute IoT Backend
  Future<bool> updateValveStatus({
    required String deviceId,
    required String valveStatus,
  }) async {
    try {
      final response = await http.put(
        Uri.parse(
          '$baseUrl/iot/control/valve',
        ), // Mengarah ke iotRoutes.js -> updateValveStatus
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'deviceId': deviceId,
          'valveStatus': valveStatus, // Dikirim 'ON' atau 'OFF'
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error PUT Valve: $e');
      return false;
    }
  }
}
