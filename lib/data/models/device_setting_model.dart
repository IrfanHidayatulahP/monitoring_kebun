class DeviceSettingModel {
  final String deviceId;
  final String wateringMode; // 'Auto' atau 'Manual'
  final String valveStatus; // 'On' atau 'Off'

  DeviceSettingModel({
    required this.deviceId,
    required this.wateringMode,
    required this.valveStatus,
  });

  // Salin objek dengan modifikasi nilai tertentu (berguna pada State BLoC)
  DeviceSettingModel copyWith({
    String? deviceId,
    String? wateringMode,
    String? valveStatus,
  }) {
    return DeviceSettingModel(
      deviceId: deviceId ?? this.deviceId,
      wateringMode: wateringMode ?? this.wateringMode,
      valveStatus: valveStatus ?? this.valveStatus,
    );
  }

  // Mengubah Map JSON dari Backend / MQTT ke Objek Dart
  factory DeviceSettingModel.fromJson(Map<String, dynamic> json) {
    return DeviceSettingModel(
      deviceId: json['device_id'] ?? json['deviceId'] ?? '',
      wateringMode: json['watering_mode'] ?? json['wateringMode'] ?? 'Manual',
      valveStatus: json['valve_status'] ?? json['valveStatus'] ?? 'Off',
    );
  }

  // Mengubah Objek Dart ke Map JSON untuk dikirim ke Backend / MQTT
  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'watering_mode': wateringMode,
      'valve_status': valveStatus,
    };
  }
}
