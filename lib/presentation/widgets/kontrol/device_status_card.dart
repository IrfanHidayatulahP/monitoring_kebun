import 'package:flutter/material.dart';

class DeviceStatusCard extends StatelessWidget {
  final String deviceId;
  final String mode;
  final String valveStatus;

  final ValueChanged<bool> onModeChanged;
  final ValueChanged<bool> onValveChanged;

  const DeviceStatusCard({
    super.key,
    required this.deviceId,
    required this.mode,
    required this.valveStatus,
    required this.onModeChanged,
    required this.onValveChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAuto = mode == 'Auto';
    final bool isValveOn = valveStatus == 'On';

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
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.settings_remote,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Kontrol Perangkat',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Device ID Info Box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  const Icon(Icons.memory, color: Colors.grey),
                  const SizedBox(width: 12),
                  const Text(
                    'Device ID',
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    deviceId,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Switch Mode Penyiraman
            _buildSwitchTile(
              title: 'Mode Penyiraman',
              isActive: isAuto,
              activeLabel: 'Otomatis',
              inactiveLabel: 'Manual',
              activeColor: Colors.green,
              inactiveColor: Colors.orange,
              onChanged: onModeChanged,
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Divider(height: 1),
            ),

            // Switch Valve Air
            _buildSwitchTile(
              title: 'Valve Air (Katup)',
              isActive: isValveOn,
              activeLabel: 'Terbuka (On)',
              inactiveLabel: 'Tertutup (Off)',
              activeColor: Colors.blue,
              inactiveColor: Colors.red,
              onChanged: onValveChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required bool isActive,
    required String activeLabel,
    required String inactiveLabel,
    required Color activeColor,
    required Color inactiveColor,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              // Badge Status bergaya Pill
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: (isActive ? activeColor : inactiveColor).withOpacity(
                    0.1,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isActive ? activeLabel : inactiveLabel,
                  style: TextStyle(
                    color: isActive ? activeColor : inactiveColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          Switch.adaptive(
            value: isActive,
            activeColor: activeColor,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
