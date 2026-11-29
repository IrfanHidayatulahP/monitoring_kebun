import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anggur/logic/device_control/device_control_bloc.dart';
import 'package:mobile_anggur/logic/device_control/device_control_event.dart';

class ValveControlCard extends StatelessWidget {
  final bool isValveOn;
  final bool isAutoMode;
  final String deviceId;

  const ValveControlCard({
    super.key,
    required this.isValveOn,
    required this.isAutoMode,
    required this.deviceId,
  });

  @override
  Widget build(BuildContext context) {
    final Color cardColor = isAutoMode
        ? Colors.grey.shade200
        : (isValveOn ? Colors.cyan.shade50 : Colors.white);
    final Color mainAccentColor = isAutoMode
        ? Colors.grey
        : (isValveOn ? Colors.cyan.shade700 : Colors.blueGrey.shade700);

    return Opacity(
      opacity: isAutoMode ? 0.65 : 1.0,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isValveOn && !isAutoMode
                ? Colors.cyan.shade300
                : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isValveOn && !isAutoMode
                  ? Colors.cyan.withOpacity(0.08)
                  : Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isValveOn && !isAutoMode
                        ? Colors.cyan.shade500
                        : Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.water_drop,
                    color: isValveOn && !isAutoMode
                        ? Colors.white
                        : Colors.grey.shade600,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status Katup Air',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isValveOn ? 'TERBUKA (Mengalir)' : 'TERTUTUP (Mati)',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: mainAccentColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: isValveOn,
                  activeColor: Colors.cyan.shade600,
                  onChanged: isAutoMode
                      ? null
                      : (bool value) {
                          context.read<DeviceControlBloc>().add(
                            ChangeValveStatusRequested(
                              deviceId: deviceId,
                              targetStatus: value ? 'On' : 'Off',
                            ),
                          );
                        },
                ),
              ],
            ),
            if (isAutoMode) ...[
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.orange.shade700,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Matikan "Mode Otomatis" di atas untuk dapat mengubah status katup ini secara mandiri.',
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
