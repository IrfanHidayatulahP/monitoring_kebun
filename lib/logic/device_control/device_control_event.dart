import '../../data/models/device_setting_model.dart';

abstract class DeviceControlEvent {}

/// Dipicu saat halaman kontrol dibuka untuk memuat status mode & valve terakhir dari server
class InitializeDeviceControl extends DeviceControlEvent {
  final String deviceId;
  final String initialMode;
  final String initialValveStatus;

  InitializeDeviceControl({
    required this.deviceId,
    required this.initialMode,
    required this.initialValveStatus,
  });
}

/// Dipicu secara otomatis saat Socket.io memancarkan event 'setting_update' (sinkronisasi real-time)
class DeviceSettingStreamUpdated extends DeviceControlEvent {
  final DeviceSettingModel setting;
  DeviceSettingStreamUpdated(this.setting);
}

/// Dipicu saat pengguna mengubah saklar Mode (Auto / Manual) di UI
class ChangeWateringModeRequested extends DeviceControlEvent {
  final String deviceId;
  final String targetMode; // 'Auto' atau 'Manual'

  ChangeWateringModeRequested({
    required this.deviceId,
    required this.targetMode,
  });
}

/// Dipicu saat pengguna mengubah saklar Valve (On / Off) di UI
class ChangeValveStatusRequested extends DeviceControlEvent {
  final String deviceId;
  final String targetStatus; // 'On' atau 'Off'

  ChangeValveStatusRequested({
    required this.deviceId,
    required this.targetStatus,
  });
}
