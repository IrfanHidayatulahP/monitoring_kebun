// admin_dashboard.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anggur/logic/sensor_bloc/sensor_state.dart';
import 'package:mobile_anggur/presentation/screens/menu/User/profile_page.dart';
import 'package:mobile_anggur/presentation/screens/menu/kontrol_katup_page.dart';
import 'package:mobile_anggur/presentation/screens/menu/monitoring_kebun_page.dart';
import 'package:mobile_anggur/presentation/widgets/dashboard/admin_home_tab.dart';
import '../../../logic/auth_bloc/auth_bloc.dart';
import '../../../logic/auth_bloc/auth_event.dart';
import '../../../logic/sensor_bloc/sensor_bloc.dart';
import '../../../logic/sensor_bloc/sensor_event.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;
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
    // Ambil state terkini dari SensorBloc secara reaktif
    final sensorState = context.watch<SensorBloc>().state;
    String activeDeviceId = _selectedDeviceId;

    if (sensorState is SensorLoaded) {
      activeDeviceId = sensorState.latestSensorData.deviceId;
    }

    // Daftar halaman khusus Role Admin (Tetap menggunakan 4 menu bawaan Admin)
    final List<Widget> pages = [
      AdminHomeTab(
        selectedDeviceId: _selectedDeviceId,
        availableDevices: _availableDevices,
        onDeviceChanged: (newValue) {
          if (newValue != null && newValue != _selectedDeviceId) {
            setState(() {
              _selectedDeviceId = newValue;
            });
            _loadDeviceData(newValue);
          }
        },
      ),
      MonitoringKebunPage(initialDeviceId: activeDeviceId),
      const ControlKatupPage(),
      const ProfilePage(),
    ];

    final List<String> titles = [
      'Dashboard Admin',
      'Monitoring Kebun',
      'Kontrol Katup Air',
      'Profil Admin',
    ];

    const primaryColor = Colors.indigo;
    const backgroundColor = Color(0xFFF6F9FC);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          titles[_currentIndex],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
            color: Colors.white,
            letterSpacing: 0.3,
          ),
        ),
        elevation: 0,
        centerTitle: false,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.logout_rounded, size: 20),
              tooltip: 'Logout',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: const Row(
                      children: [
                        Icon(Icons.logout_rounded, color: Colors.redAccent),
                        SizedBox(width: 8),
                        Text(
                          'Keluar Aplikasi',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    content: const Text(
                      'Apakah Anda yakin ingin keluar dari akun Admin Anda?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Batal',
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          context.read<AuthBloc>().add(AuthLogoutRequested());
                        },
                        child: const Text(
                          'Keluar',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
            if (index == 0 || index == 1) {
              context.read<SensorBloc>().add(
                FetchLatestSensorDataRequested(deviceId: activeDeviceId),
              );
            }
          },
          selectedItemColor: primaryColor,
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11.5,
            letterSpacing: 0.2,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.grid_view_rounded),
              ),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.analytics_rounded),
              ),
              label: 'Monitoring',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.toggle_on_rounded, size: 28),
              ),
              label: 'Kontrol Alat',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.person_rounded),
              ),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
