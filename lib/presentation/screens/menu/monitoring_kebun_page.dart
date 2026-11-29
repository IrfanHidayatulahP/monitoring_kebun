// monitoring_kebun_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:mobile_anggur/presentation/widgets/monitoring/sensor_card.dart';
import 'package:mobile_anggur/presentation/widgets/monitoring/sensor_chart.dart';
import '../../../logic/sensor_bloc/sensor_bloc.dart';
import '../../../logic/sensor_bloc/sensor_event.dart';
import '../../../logic/sensor_bloc/sensor_state.dart';

class MonitoringKebunPage extends StatefulWidget {
  // Kita ganti namanya menjadi initialDeviceId sebagai nilai default saat pertama dibuka
  final String initialDeviceId;

  const MonitoringKebunPage({super.key, required this.initialDeviceId});

  @override
  State<MonitoringKebunPage> createState() => _MonitoringKebunPageState();
}

class _MonitoringKebunPageState extends State<MonitoringKebunPage> {
  // 1. Definisikan state lokal untuk melacak device yang dipilih di halaman ini
  late String _selectedDeviceId;
  final List<String> _availableDevices = ['device01', 'device02'];

  @override
  void initState() {
    super.initState();
    // Inisialisasi device sesuai data awal yang dikirim dari dashboard
    _selectedDeviceId = widget.initialDeviceId;
    _fetchData(_selectedDeviceId);
  }

  // 2. Buat fungsi helper untuk trigger Fetch data ke BLoC
  void _fetchData(String deviceId) {
    context.read<SensorBloc>().add(
      FetchLatestSensorDataRequested(deviceId: deviceId),
    );
  }

  List<FlSpot> _convertToSpots(List<double> history) {
    return history
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          'Monitoring - $_selectedDeviceId', // Menggunakan state lokal
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: BlocBuilder<SensorBloc, SensorState>(
        builder: (context, state) {
          if (state is SensorLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SensorFailure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                ),
              ),
            );
          }

          if (state is SensorLoaded) {
            final data = state.latestSensorData;

            final moistureSpots = _convertToSpots(state.moistureHistory);
            final tempSpots = _convertToSpots(state.tempHistory);
            final phSpots = _convertToSpots(state.phHistory);

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ==========================================
                  // DROPDOWN MANDIRI HALAMAN MONITORING
                  // ==========================================
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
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
                              '📍 Pilih Perangkat: $id',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          if (newValue != null &&
                              newValue != _selectedDeviceId) {
                            setState(() {
                              _selectedDeviceId =
                                  newValue; // Ubah state lokal halaman
                            });
                            _fetchData(
                              newValue,
                            ); // Ambil data baru berdasarkan dropdown ini
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sub-header informasi kebun
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Kondisi Aktual Kebun",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Device ID: $_selectedDeviceId",
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(
                              radius: 4,
                              backgroundColor: Colors.green,
                            ),
                            SizedBox(width: 6),
                            Text(
                              "Terhubung",
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Row Data Sensor Aktual
                  Row(
                    children: [
                      Expanded(
                        child: SensorCard(
                          title: 'Kelembaban',
                          value: '${data.moisture}',
                          unit: '%',
                          icon: Icons.water_drop_outlined,
                          gradientColors: const [
                            Colors.blue,
                            Colors.lightBlueAccent,
                          ],
                          description: 'Kadar air tanah',
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: SensorCard(
                          title: 'Suhu Tanah',
                          value: '${data.soilTemp}',
                          unit: '°C',
                          icon: Icons.thermostat_outlined,
                          gradientColors: const [Colors.orange, Colors.amber],
                          description: 'Suhu sekitar akar',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SensorCard(
                    title: 'Derajat Keasaman (pH Tanah)',
                    value: '${data.ph}',
                    unit: ' pH',
                    icon: Icons.science_outlined,
                    gradientColors: const [
                      Colors.purple,
                      Colors.deepPurpleAccent,
                    ],
                    description: 'Tingkat kesuburan nutrisi makro',
                  ),

                  const SizedBox(height: 32),
                  const Text(
                    "Grafik Analisis Sensor",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Perubahan data kondisi lingkungan dalam beberapa waktu terakhir",
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 12),

                  // 1. GRAFIK KELEMBABAN
                  const Text(
                    "Riwayat Kelembaban (%)",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SensorChart(spots: moistureSpots, lineColor: Colors.blue),
                  const SizedBox(height: 24),

                  // 2. GRAFIK SUHU
                  const Text(
                    "Riwayat Suhu (°C)",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SensorChart(spots: tempSpots, lineColor: Colors.orange),
                  const SizedBox(height: 24),

                  // 3. GRAFIK PH TANAH
                  const Text(
                    "Riwayat pH Tanah",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SensorChart(spots: phSpots, lineColor: Colors.purple),
                  const SizedBox(height: 32),
                ],
              ),
            );
          }
          return const Center(child: Text("Gagal memuat data"));
        },
      ),
    );
  }
}
