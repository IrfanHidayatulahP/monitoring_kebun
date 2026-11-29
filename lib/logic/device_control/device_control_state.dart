import '../../data/models/device_setting_model.dart';

abstract class DeviceControlState {}

/// State awal sebelum ada interaksi atau inisialisasi alat
class DeviceControlInitial extends DeviceControlState {}

/// State aktif utama yang memegang data pengaturan alat saat ini beserta status pemrosesan tombol
class DeviceControlActive extends DeviceControlState {
  final DeviceSettingModel setting;
  final bool
  isOperating; // True jika tombol sedang berputar menunggu respon backend
  final String?
  errorNotification; // Menyimpan pesan galat sementara tanpa merusak UI utama

  DeviceControlActive({
    required this.setting,
    this.isOperating = false,
    this.errorNotification,
  });

  DeviceControlActive copyWith({
    DeviceSettingModel? setting,
    bool? isOperating,
    String? errorNotification,
  }) {
    return DeviceControlActive(
      setting: setting ?? this.setting,
      isOperating: isOperating ?? this.isOperating,
      errorNotification:
          errorNotification, // Di-reset jika tidak dilewatkan kembali
    );
  }
}
