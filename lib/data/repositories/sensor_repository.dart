import 'dart:convert';
import '../../../core/network/api_client.dart';
import '../../../core/network/socket_service.dart';
import '../models/sensor_model.dart';
import '../models/device_setting_model.dart';

class SensorRepository {
  final ApiClient apiClient;
  final SocketService socketService;

  SensorRepository({required this.apiClient, required this.socketService});

  // =========================================================================
  // 1. KONSUMSI REAL-TIME DATA (Socket.io -> Terhubung ke mqttService.js backend)
  // =========================================================================

  /// Mendengarkan pancaran data sensor baru secara real-time
  Stream<SensorModel> getRealtimeSensorData() {
    return socketService.sensorDataStream.map((json) {
      print('[REPOSITORY SOCKET] Data masuk: $json'); // Untuk debug di terminal

      // Jika backend membungkus datanya di dalam object 'data'
      if (json.containsKey('data') && json['data'] != null) {
        return SensorModel.fromJson(json['data']);
      }

      // Jika data dikirim langsung berupa object sensor
      return SensorModel.fromJson(json);
    });
  }

  /// Mendengarkan perubahan konfigurasi alat (Mode / Valve) secara real-time
  Stream<DeviceSettingModel> getRealtimeSettingUpdates() {
    return socketService.settingUpdateStream.map((json) {
      return DeviceSettingModel.fromJson(json);
    });
  }

  // =========================================================================
  // 2. KONSUMSI HTTP REST API (Mengarah ke iotRoutes.js & iotController.js)
  // =========================================================================

  /// Mengonsumsi: router.get('/sensor/latest')
  Future<SensorModel?> getLatestSensorData({required String deviceId}) async {
    final response = await apiClient.get(
      '/iot/sensor/latest?deviceId=$deviceId',
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
        return SensorModel.fromJson(jsonResponse['data']);
      }
      return null;
    } else {
      throw Exception('Gagal memuat data sensor terbaru dari server.');
    }
  }

  /// Mengonsumsi: router.get('/sensor/history')
  Future<List<SensorModel>> getSensorHistory({
    required String deviceId,
    int limit = 20,
  }) async {
    final response = await apiClient.get(
      '/iot/sensor/history?deviceId=$deviceId&limit=$limit',
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      if (jsonResponse['success'] == true) {
        final List<dynamic> dataList = jsonResponse['data'];
        return dataList.map((json) => SensorModel.fromJson(json)).toList();
      }
      return [];
    } else {
      throw Exception('Gagal mengambil histori data sensor.');
    }
  }

  /// Mengonsumsi: router.put('/control/mode')
  /// Mengirim payload body: { "deviceId": "...", "mode": "AUTO"/"MANUAL" }
  Future<bool> updateWateringMode({
    required String deviceId,
    required String mode,
  }) async {
    final response = await apiClient.put(
      '/iot/control/mode',
      body: jsonEncode({
        'deviceId': deviceId,
        'mode': mode
            .toUpperCase(), // Menyesuaikan validasi backend [.includes(upperMode)]
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      return jsonResponse['success'] ?? false;
    } else {
      throw Exception('Gagal memperbarui mode penyiraman alat.');
    }
  }

  /// Mengonsumsi: router.put('/control/valve')
  /// Mengirim payload body: { "deviceId": "...", "valveStatus": "ON"/"OFF" }
  Future<bool> updateValveStatus({
    required String deviceId,
    required String valveStatus,
  }) async {
    final response = await apiClient.put(
      '/iot/control/valve',
      body: jsonEncode({
        'deviceId': deviceId,
        'valveStatus': valveStatus
            .toUpperCase(), // Menyesuaikan validasi backend [.includes(upperStatus)]
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      return jsonResponse['success'] ?? false;
    } else {
      throw Exception('Gagal memperbarui status katup (valve).');
    }
  }

  /// Mengonsumsi: router.get('/devices/latest')
  Future<List<Map<String, dynamic>>> getAllDevicesLatestData() async {
    final response = await apiClient.get('/iot/devices/latest');

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
        final List<dynamic> dataList = jsonResponse['data'];

        // Mengembalikan List berisi Map yang memisahkan SensorModel dan DeviceSettingModel per device
        return dataList.map((item) {
          return {
            'deviceId': item['deviceId'] as String,
            'deviceType': item['deviceType'] as String, // 'SENSOR' atau 'PUMP'
            'latestData': item['latestData'] != null
                ? SensorModel.fromJson(item['latestData'])
                : null,
            'settings': item['settings'] != null
                ? DeviceSettingModel.fromJson(item['settings'])
                : null,
          };
        }).toList();
      }
      return [];
    } else {
      throw Exception('Gagal memuat semua data perangkat dari server.');
    }
  }
}
