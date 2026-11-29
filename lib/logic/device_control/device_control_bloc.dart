import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anggur/data/models/device_setting_model.dart';
import '../../data/repositories/sensor_repository.dart';
import 'device_control_event.dart';
import 'device_control_state.dart';

class DeviceControlBloc extends Bloc<DeviceControlEvent, DeviceControlState> {
  final SensorRepository sensorRepository;
  StreamSubscription? _settingStreamSubscription;

  DeviceControlBloc({required this.sensorRepository})
    : super(DeviceControlInitial()) {
    on<InitializeDeviceControl>(_onInitializeDeviceControl);
    on<DeviceSettingStreamUpdated>(_onSettingStreamUpdated);
    on<ChangeWateringModeRequested>(_onChangeWateringMode);
    on<ChangeValveStatusRequested>(_onChangeValveStatus);
  }

  /// 1. Inisialisasi awal status alat saat dashboard dimuat
  void _onInitializeDeviceControl(
    InitializeDeviceControl event,
    Emitter<DeviceControlState> emit,
  ) async {
    // 1. Batalkan langganan lama jika ada
    await _settingStreamSubscription?.cancel();

    // 2. Mulai mendengarkan stream socket dengan FILTER deviceId
    _settingStreamSubscription = sensorRepository
        .getRealtimeSettingUpdates()
        .listen((updatedSetting) {
          // FILTER: Pastikan setting yang datang dari socket sesuai dengan device yang dibuka
          if (updatedSetting.deviceId == event.deviceId) {
            add(DeviceSettingStreamUpdated(updatedSetting));
          }
        }, onError: (err) => print('[DEVICE CONTROL BLOC] Stream Error: $err'));

    // 3. Emit state active awal
    emit(
      DeviceControlActive(
        setting: DeviceSettingModel(
          deviceId: event.deviceId,
          wateringMode: event.initialMode,
          valveStatus: event.initialValveStatus,
        ),
      ),
    );
  }

  /// 2. Menangkap sinkronisasi data dari Socket.io backend secara asinkron
  void _onSettingStreamUpdated(
    DeviceSettingStreamUpdated event,
    Emitter<DeviceControlState> emit,
  ) {
    if (state is DeviceControlActive) {
      final currentState = state as DeviceControlActive;
      // Update data pengaturan alat dan matikan indikator loading tombol
      emit(currentState.copyWith(setting: event.setting, isOperating: false));
    }
  }

  /// 3. Mengirim Perintah Ganti Mode (Auto/Manual)
  Future<void> _onChangeWateringMode(
    ChangeWateringModeRequested event,
    Emitter<DeviceControlState> emit,
  ) async {
    if (state is DeviceControlActive) {
      final currentState = state as DeviceControlActive;
      emit(currentState.copyWith(isOperating: true)); // Aktifkan loading

      try {
        // Panggil repositori (pastikan mengembalikan bool atau void jika sukses)
        await sensorRepository.updateWateringMode(
          deviceId: event.deviceId,
          mode: event.targetMode,
        );

        // FIX: Jangan tunggu Socket jika HTTP sudah sukses. Langsung update UI lokal!
        final updatedSetting = currentState.setting.copyWith(
          wateringMode: event.targetMode,
        );

        emit(
          currentState.copyWith(
            setting: updatedSetting,
            isOperating: false, // Matikan loading
          ),
        );
      } catch (e) {
        emit(
          currentState.copyWith(
            isOperating: false, // Matikan loading jika gagal
            errorNotification: 'Gagal merubah mode penyiraman: $e',
          ),
        );
      }
    }
  }

  /// 4. Mengirim Perintah Saklar Valve (On/Off)
  Future<void> _onChangeValveStatus(
    ChangeValveStatusRequested event,
    Emitter<DeviceControlState> emit,
  ) async {
    if (state is DeviceControlActive) {
      final currentState = state as DeviceControlActive;
      emit(currentState.copyWith(isOperating: true)); // Aktifkan loading

      try {
        await sensorRepository.updateValveStatus(
          deviceId: event.deviceId,
          valveStatus: event.targetStatus,
        );

        // FIX: Langsung update UI lokal begitu HTTP request sukses
        final updatedSetting = currentState.setting.copyWith(
          valveStatus: event.targetStatus,
        );

        emit(
          currentState.copyWith(
            setting: updatedSetting,
            isOperating: false, // Matikan loading
          ),
        );
      } catch (e) {
        emit(
          currentState.copyWith(
            isOperating: false, // Matikan loading jika gagal
            errorNotification: 'Gagal merubah status klep: $e',
          ),
        );
      }
    }
  }

  @override
  Future<void> close() {
    _settingStreamSubscription?.cancel();
    return super.close();
  }
}
