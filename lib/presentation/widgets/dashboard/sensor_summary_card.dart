import 'package:flutter/material.dart';

class SensorSummaryCard extends StatelessWidget {
  final double moisture;
  final double ph;
  final double soilTemp;

  const SensorSummaryCard({
    super.key,
    required this.moisture,
    required this.ph,
    required this.soilTemp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            spreadRadius: 2,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.sensors, color: Colors.green),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Monitoring Sensor',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Sensor Items Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: _buildSensorItem(
                    icon: Icons.water_drop,
                    color: Colors.blue,
                    title: 'Kelembaban',
                    value: moisture.toStringAsFixed(1),
                    unit: '%',
                  ),
                ),
                _buildVerticalDivider(),
                Expanded(
                  child: _buildSensorItem(
                    icon: Icons.science,
                    color: Colors
                        .green, // Diubah ke hijau agar senada dengan tema kebun/pH tanaman
                    title: 'pH Tanah',
                    value: ph.toStringAsFixed(1),
                    unit: 'pH',
                  ),
                ),
                _buildVerticalDivider(),
                Expanded(
                  child: _buildSensorItem(
                    icon: Icons.thermostat,
                    color: Colors
                        .orange, // Diubah ke orange agar terasa hangat/suhu
                    title: 'Suhu Tanah',
                    value: soilTemp.toStringAsFixed(1),
                    unit: '°C',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorItem({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
    required String unit,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Icon Wrapper dengan warna soft background lingkaran
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 28, color: color),
        ),
        const SizedBox(height: 12),
        // Title Sensor
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 4),
        // Value dan Unit dengan Baseline yang rapi
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 20,
                color: Colors.black87,
              ),
            ),
            const SizedBox(width: 2),
            Text(
              unit,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(height: 40, width: 1, color: Colors.grey.shade200);
  }
}
