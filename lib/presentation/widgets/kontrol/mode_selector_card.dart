import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anggur/logic/device_control/device_control_bloc.dart';
import 'package:mobile_anggur/logic/device_control/device_control_event.dart';

class ModeSelectorCard extends StatelessWidget {
  final bool isAutoMode;
  final String deviceId;

  const ModeSelectorCard({
    super.key,
    required this.isAutoMode,
    required this.deviceId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        title: const Text(
          'Mode Penyiraman Otomatis',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            isAutoMode
                ? 'Aktif: Penyiraman diatur otomatis oleh kecerdasan sistem berdasarkan parameter sensor tanah.'
                : 'Nonaktif: Kamu memegang kendali penuh. Katup air di bawah bisa dibuka/tutup manual.',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
        value: isAutoMode,
        activeColor: Colors.blue.shade600,
        activeTrackColor: Colors.blue.shade100,
        onChanged: (bool value) {
          context.read<DeviceControlBloc>().add(
            ChangeWateringModeRequested(
              deviceId: deviceId,
              targetMode: value ? 'Auto' : 'Manual',
            ),
          );
        },
      ),
    );
  }
}
