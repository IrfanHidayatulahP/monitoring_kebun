import '../../data/models/sensor_model.dart';

abstract class SensorEvent {}

/// Dipicu saat dashboard pertama kali dibuka untuk menarik data terakhir via HTTP GET
class FetchLatestSensorDataRequested extends SensorEvent {
  final String deviceId;
  FetchLatestSensorDataRequested({required this.deviceId});
}

/// Dipicu otomatis setiap kali Socket.io memancarkan data sensor baru
class RealtimeSensorDataReceived extends SensorEvent {
  final SensorModel sensorData;
  final String deviceId;
  RealtimeSensorDataReceived(this.sensorData, this.deviceId);
}
