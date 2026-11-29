import '../../data/models/sensor_model.dart';

abstract class SensorState {}

class SensorInitial extends SensorState {}

class SensorLoading extends SensorState {}

class SensorLoaded extends SensorState {
  final dynamic latestSensorData;
  final List<double> moistureHistory;
  final List<double> tempHistory;
  final List<double> phHistory;

  SensorLoaded({
    required this.latestSensorData,
    required this.moistureHistory,
    required this.tempHistory,
    required this.phHistory,
  });

  @override
  List<Object?> get props => [
    latestSensorData,
    moistureHistory,
    tempHistory,
    phHistory,
  ];
}

class SensorFailure extends SensorState {
  final String message;
  SensorFailure(this.message);
}
