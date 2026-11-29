// admin_home_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anggur/logic/device_control/device_control_bloc.dart';
import 'package:mobile_anggur/logic/device_control/device_control_event.dart';
import 'package:mobile_anggur/logic/sensor_bloc/sensor_bloc.dart';
import 'package:mobile_anggur/logic/sensor_bloc/sensor_event.dart';
import 'package:mobile_anggur/logic/sensor_bloc/sensor_state.dart';
import 'package:mobile_anggur/presentation/widgets/dashboard/sensor_summary_card.dart';
import 'package:mobile_anggur/presentation/widgets/kontrol/device_status_card.dart';

class AdminHomeTab extends StatelessWidget {
  final String selectedDeviceId;
  final List<String> availableDevices;
  final ValueChanged<String?> onDeviceChanged;

  const AdminHomeTab({
    super.key,
    required this.selectedDeviceId,
    required this.availableDevices,
    required this.onDeviceChanged,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Colors.indigo;

    return RefreshIndicator(
      color: primaryColor,
      backgroundColor: Colors.white,
      onRefresh: () async {
        context.read<SensorBloc>().add(
          FetchLatestSensorDataRequested(deviceId: selectedDeviceId),
        );
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcoming Header (Gaya Desain Premium Superadmin)
            const Text(
              'Selamat Datang, Admin! 🍇',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Dropdown Pemilihan Perangkat (Persis seperti Superadmin)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedDeviceId,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: primaryColor,
                  ),
                  items: availableDevices.map((String id) {
                    return DropdownMenuItem<String>(
                      value: id,
                      child: Text(
                        '📍 Kebun / Perangkat: $id',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: onDeviceChanged,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // SINKRONISASI MONITORING & KONTROL
            // Menggunakan struktur MultiBlocListener dan BlocBuilder yang sama persis dengan Superadmin
            MultiBlocListener(
              listeners: [
                BlocListener<SensorBloc, SensorState>(
                  listenWhen: (previous, current) =>
                      previous is SensorLoading && current is SensorLoaded,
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
                ),
              ],
              child: BlocBuilder<SensorBloc, SensorState>(
                builder: (context, state) {
                  if (state is SensorLoading) {
                    return Container(
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(color: primaryColor),
                      ),
                    );
                  }

                  if (state is SensorFailure) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.red.shade100),
                      ),
                      child: Text(
                        state.message,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  if (state is SensorLoaded) {
                    final sensor = state.latestSensorData;

                    return Column(
                      children: [
                        SensorSummaryCard(
                          moisture: sensor.moisture,
                          ph: sensor.ph,
                          soilTemp: sensor.soilTemp,
                        ),
                        const SizedBox(height: 16),
                        DeviceStatusCard(
                          deviceId: sensor.deviceId,
                          mode: sensor.mode,
                          valveStatus: sensor.valveStatus,
                          onModeChanged: (value) {
                            context.read<DeviceControlBloc>().add(
                              ChangeWateringModeRequested(
                                deviceId: sensor.deviceId,
                                targetMode: value ? 'Auto' : 'Manual',
                              ),
                            );
                          },
                          onValveChanged: (value) {
                            context.read<DeviceControlBloc>().add(
                              ChangeValveStatusRequested(
                                deviceId: sensor.deviceId,
                                targetStatus: value ? 'On' : 'Off',
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
