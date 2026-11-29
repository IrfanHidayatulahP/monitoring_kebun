import 'dart:convert';

class SensorModel {
  final int? id;
  final String deviceId;
  final String mqttTopic;
  final String rawPayload;
  final double moisture;
  final double ph;
  final double soilTemp;
  final String mode; // 'Auto' atau 'Manual'
  final String valveStatus; // 'On' atau 'Off'

  SensorModel({
    this.id,
    required this.deviceId,
    required this.mqttTopic,
    required this.rawPayload,
    required this.moisture,
    required this.ph,
    required this.soilTemp,
    required this.mode,
    required this.valveStatus,
  });

  factory SensorModel.fromJson(Map<String, dynamic> json) {
    // Solusi: Jika rawPayload adalah Map, ubah jadi String JSON. Jika sudah String, gunakan langsung.
    String parsedRawPayload = '';
    if (json['rawPayload'] != null) {
      if (json['rawPayload'] is Map) {
        parsedRawPayload = jsonEncode(json['rawPayload']);
      } else {
        parsedRawPayload = json['rawPayload'].toString();
      }
    } else if (json['raw_payload'] != null) {
      if (json['raw_payload'] is Map) {
        parsedRawPayload = jsonEncode(json['raw_payload']);
      } else {
        parsedRawPayload = json['raw_payload'].toString();
      }
    }

    return SensorModel(
      id: json['id'] as int?,
      deviceId: json['deviceId'] ?? json['device_id'] ?? '',
      mqttTopic: json['mqttTopic'] ?? json['mqtt_topic'] ?? '',
      rawPayload:
          parsedRawPayload, // Gunakan hasil parsing yang sudah aman jadi String

      moisture:
          (json['moisture'] as num?)?.toDouble() ??
          (json['soil_moisture'] as num?)?.toDouble() ??
          0.0,
      ph:
          (json['ph'] as num?)?.toDouble() ??
          (json['soil_ph'] as num?)?.toDouble() ??
          0.0,
      soilTemp:
          (json['soilTemp'] as num?)?.toDouble() ??
          (json['soil_temperature'] as num?)?.toDouble() ??
          0.0,

      mode: json['mode'] ?? 'Manual',
      valveStatus: json['valveStatus'] ?? json['valve_status'] ?? 'Off',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'deviceId': deviceId,
      'mqttTopic': mqttTopic,
      'rawPayload': rawPayload,
      'moisture': moisture,
      'ph': ph,
      'soilTemp': soilTemp,
      'mode': mode,
      'valveStatus': valveStatus,
    };
  }
}
