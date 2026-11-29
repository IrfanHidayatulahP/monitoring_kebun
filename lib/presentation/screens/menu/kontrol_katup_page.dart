import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anggur/presentation/widgets/kontrol/device_header_card.dart';
import 'package:mobile_anggur/presentation/widgets/kontrol/mode_selector_card.dart';
import 'package:mobile_anggur/presentation/widgets/kontrol/operating_overlay.dart';
import 'package:mobile_anggur/presentation/widgets/kontrol/valve_control_card.dart';
import '../../../logic/sensor_bloc/sensor_bloc.dart';
import '../../../logic/sensor_bloc/sensor_state.dart';
import '../../../logic/device_control/device_control_bloc.dart';
import '../../../logic/device_control/device_control_event.dart';
import '../../../logic/device_control/device_control_state.dart';

class ControlKatupPage extends StatelessWidget {
  const ControlKatupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FC),
      appBar: AppBar(
        title: const Text(
          'Kontrol Katup Air',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        centerTitle: true,
      ),
      body: MultiBlocListener(
        listeners: [
          // Listener untuk mendeteksi data Sensor masuk / berubah
          BlocListener<SensorBloc, SensorState>(
            listener: (context, sensorState) {
              if (sensorState is SensorLoaded) {
                final sensor = sensorState.latestSensorData;
                context.read<DeviceControlBloc>().add(
                  InitializeDeviceControl(
                    deviceId: sensor.deviceId,
                    initialMode: sensor.mode,
                    initialValveStatus: sensor.valveStatus,
                  ),
                );
              }
            },
            listenWhen: (previous, current) => current is SensorLoaded,
          ),
          // Listener untuk mendeteksi notifikasi error dari DeviceControl
          BlocListener<DeviceControlBloc, DeviceControlState>(
            listener: (context, state) {
              if (state is DeviceControlActive &&
                  state.errorNotification != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.white),
                        const SizedBox(width: 12),
                        Expanded(child: Text(state.errorNotification!)),
                      ],
                    ),
                    backgroundColor: Colors.redAccent,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }
            },
          ),
        ],
        child: BlocBuilder<DeviceControlBloc, DeviceControlState>(
          builder: (context, state) {
            if (state is DeviceControlInitial) {
              // Fallback jika state awal, langsung inisialisasi jika sensor sudah siap
              final sensorState = context.read<SensorBloc>().state;
              if (sensorState is SensorLoaded) {
                final sensor = sensorState.latestSensorData;
                context.read<DeviceControlBloc>().add(
                  InitializeDeviceControl(
                    deviceId: sensor.deviceId,
                    initialMode: sensor.mode,
                    initialValveStatus: sensor.valveStatus,
                  ),
                );
              }
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              );
            }

            if (state is DeviceControlActive) {
              final setting = state.setting;
              bool isAutoMode = setting.wateringMode == 'Auto';
              bool isValveOn = setting.valveStatus == 'On';

              return Stack(
                children: [
                  SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 16.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Widget Header Perangkat
                        DeviceHeaderCard(deviceId: setting.deviceId),
                        const SizedBox(height: 28),

                        const Text(
                          'Mode Operasional',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 2. Widget Pengatur Mode (Auto/Manual)
                        ModeSelectorCard(
                          isAutoMode: isAutoMode,
                          deviceId: setting.deviceId,
                        ),
                        const SizedBox(height: 28),

                        const Text(
                          'Aksi Cepat Katup',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // 3. Widget Pengontrol Sakelar Katup
                        ValveControlCard(
                          isValveOn: isValveOn,
                          isAutoMode: isAutoMode,
                          deviceId: setting.deviceId,
                        ),
                      ],
                    ),
                  ),
                  // Overlay Loading saat sedang memproses HTTP Request
                  if (state.isOperating) const OperatingOverlay(),
                ],
              );
            }

            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.gpp_bad_outlined,
                    size: 60,
                    color: Colors.red.shade300,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Gagal memuat kontroler perangkat",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
