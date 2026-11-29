// superadmin_dashboard.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anggur/data/models/sensor_model.dart';
import 'package:mobile_anggur/logic/device_control/device_control_bloc.dart';
import 'package:mobile_anggur/logic/device_control/device_control_event.dart';
import 'package:mobile_anggur/logic/device_control/device_control_state.dart';
import 'package:mobile_anggur/presentation/screens/menu/User/profile_page.dart';
import 'package:mobile_anggur/presentation/screens/menu/kontrol_katup_page.dart';
import 'package:mobile_anggur/presentation/screens/menu/User/manage_user_page.dart';
import 'package:mobile_anggur/presentation/screens/menu/monitoring_kebun_page.dart';

import '../../../logic/auth_bloc/auth_bloc.dart';
import '../../../logic/auth_bloc/auth_event.dart';

import '../../../logic/sensor_bloc/sensor_bloc.dart';
import '../../../logic/sensor_bloc/sensor_event.dart';
import '../../../logic/sensor_bloc/sensor_state.dart';

import '../../widgets/kontrol/device_status_card.dart';
import '../../widgets/dashboard/sensor_summary_card.dart';

class SuperadminDashboard extends StatefulWidget {
  const SuperadminDashboard({super.key});

  @override
  State<SuperadminDashboard> createState() => _SuperadminDashboardState();
}

class _SuperadminDashboardState extends State<SuperadminDashboard> {
  int _selectedIndex = 0;
  final List<String> _availableDevices = ['device01', 'device02'];
  late String _selectedDeviceId;

  @override
  void initState() {
    super.initState();
    _selectedDeviceId = _availableDevices.first;
    _loadDeviceData(_selectedDeviceId);
  }

  void _loadDeviceData(String deviceId) {
    Future.microtask(() {
      context.read<SensorBloc>().add(
        FetchLatestSensorDataRequested(deviceId: deviceId),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final sensorState = context.watch<SensorBloc>().state;
    String activeDeviceId = _selectedDeviceId;

    if (sensorState is SensorLoaded) {
      activeDeviceId = sensorState.latestSensorData.deviceId;
    }

    final pages = [
      _buildDashboardContent(),
      MonitoringKebunPage(initialDeviceId: activeDeviceId),
      const ControlKatupPage(),
      const ManageUsersPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Superadmin'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(AuthLogoutRequested());
            },
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Monitoring',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_remote),
            label: 'Kontrol',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'User'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selamat Datang, Superadmin! 🍇',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Dropdown Perangkat
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedDeviceId,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Colors.indigo,
                ),
                items: _availableDevices.map((String id) {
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
                onChanged: (newValue) {
                  if (newValue != null && newValue != _selectedDeviceId) {
                    setState(() {
                      _selectedDeviceId = newValue;
                    });
                    _loadDeviceData(newValue);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ================= MONITORING & KONTROL FIX =================
          // Menggunakan MultiBlocListener untuk sinkronisasi state yang aman tanpa memicu loop balik
          MultiBlocListener(
            listeners: [
              // Listener 1: Hanya dipicu SEKALI saat data sensor pertama kali sukses di-load (HTTP GET)
              BlocListener<SensorBloc, SensorState>(
                listenWhen: (previous, current) =>
                    previous is SensorLoading && current is SensorLoaded,
                listener: (context, sensorState) {
                  if (sensorState is SensorLoaded) {
                    final sensor = sensorState.latestSensorData;
                    // Sinkronisasi status tombol dengan data awal dari database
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
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }

                if (state is SensorFailure) {
                  return Card(
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        state.message,
                        style: const TextStyle(color: Colors.red),
                      ),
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
    );
  }
}
