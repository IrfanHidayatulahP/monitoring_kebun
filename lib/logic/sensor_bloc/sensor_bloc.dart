import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/sensor_repository.dart';
import 'sensor_event.dart';
import 'sensor_state.dart';

class SensorBloc extends Bloc<SensorEvent, SensorState> {
  final SensorRepository sensorRepository;
  StreamSubscription? _sensorStreamSubscription;

  final int _maxGraphPoints = 10;

  SensorBloc({required this.sensorRepository}) : super(SensorInitial()) {
    on<FetchLatestSensorDataRequested>(_onFetchLatestSensorData);
    on<RealtimeSensorDataReceived>(_onRealtimeSensorReceived);
  }

  /// 1. Ambil data awal via HTTP GET berdasarkan deviceId, lalu aktifkan langganan Socket
  Future<void> _onFetchLatestSensorData(
    FetchLatestSensorDataRequested event,
    Emitter<SensorState> emit,
  ) async {
    emit(SensorLoading());
    try {
      // Ambil data terbaru & riwayat dari DB khusus untuk deviceId ini
      final latestData = await sensorRepository.getLatestSensorData(
        deviceId: event.deviceId,
      );
      final historyData = await sensorRepository.getSensorHistory(
        deviceId: event.deviceId,
        limit: _maxGraphPoints,
      );

      if (latestData != null) {
        // Batalkan langganan socket lama (jika ada) untuk mencegah kebocoran data/memori
        await _sensorStreamSubscription?.cancel();

        // Mulai dengarkan pancaran data real-time dari Socket.io
        _sensorStreamSubscription = sensorRepository
            .getRealtimeSensorData()
            .listen((sensorData) {
              // FILTER: Hanya kirim data ke BLoC jika data sensor dari socket memiliki deviceId yang sama
              if (sensorData.deviceId == event.deviceId) {
                add(RealtimeSensorDataReceived(sensorData, event.deviceId));
              }
            }, onError: (error) => print('[SENSOR BLOC] Stream Error: $error'));

        // Ekstrak data history untuk grafik (Urutan dibalik agar data lama di kiri, data baru di kanan)
        final moistureHist = historyData
            .map((s) => s.moisture.toDouble())
            .toList()
            .reversed
            .toList();
        final tempHist = historyData
            .map((s) => s.soilTemp.toDouble())
            .toList()
            .reversed
            .toList();
        final phHist = historyData
            .map((s) => s.ph.toDouble())
            .toList()
            .reversed
            .toList();

        emit(
          SensorLoaded(
            latestSensorData: latestData,
            moistureHistory: moistureHist.isNotEmpty
                ? moistureHist
                : [latestData.moisture.toDouble()],
            tempHistory: tempHist.isNotEmpty
                ? tempHist
                : [latestData.soilTemp.toDouble()],
            phHistory: phHist.isNotEmpty ? phHist : [latestData.ph.toDouble()],
          ),
        );
      } else {
        emit(SensorFailure('Data sensor kosong di server untuk device ini.'));
      }
    } catch (e) {
      emit(SensorFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }

  /// 2. Update ketiga list history saat data Socket masuk (sudah lolos filter deviceId)
  void _onRealtimeSensorReceived(
    RealtimeSensorDataReceived event,
    Emitter<SensorState> emit,
  ) {
    if (state is! SensorLoaded) return;

    final oldState = state as SensorLoaded;

    // Salin list lama agar tidak merusak state imutable
    List<double> currentMoisture = List.from(oldState.moistureHistory);
    List<double> currentTemp = List.from(oldState.tempHistory);
    List<double> currentPh = List.from(oldState.phHistory);

    // Append data baru hasil kiriman socket
    currentMoisture.add(event.sensorData.moisture.toDouble());
    currentTemp.add(event.sensorData.soilTemp.toDouble());
    currentPh.add(event.sensorData.ph.toDouble());

    // Berlakukan batasan maksimum titik grafik
    if (currentMoisture.length > _maxGraphPoints) currentMoisture.removeAt(0);
    if (currentTemp.length > _maxGraphPoints) currentTemp.removeAt(0);
    if (currentPh.length > _maxGraphPoints) currentPh.removeAt(0);

    emit(
      SensorLoaded(
        latestSensorData: event.sensorData,
        moistureHistory: currentMoisture,
        tempHistory: currentTemp,
        phHistory: currentPh,
      ),
    );
  }

  @override
  Future<void> close() {
    _sensorStreamSubscription
        ?.cancel(); // Pastikan stream ditutup saat BLoC dihancurkan
    return super.close();
  }
}
