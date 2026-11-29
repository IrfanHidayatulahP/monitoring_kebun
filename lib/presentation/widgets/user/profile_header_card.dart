import 'package:flutter/material.dart';
import 'package:mobile_anggur/data/models/users_model.dart';

class ProfileHeaderCard extends StatelessWidget {
  final UserModel user;
  const ProfileHeaderCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final isSuperadmin = user.role.toLowerCase() == 'superadmin';

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        // Background Dekoratif Melengkung bawah
        Container(
          height: 100,
          margin: const EdgeInsets.only(bottom: 50),
          decoration: BoxDecoration(
            color: Colors.indigo.shade600,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
        ),
        // Avatar dan Informasi Nama
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 46,
                backgroundColor: isSuperadmin
                    ? Colors.indigo.shade50
                    : Colors.amber.shade50,
                child: Icon(
                  isSuperadmin ? Icons.workspace_premium : Icons.person_outline,
                  size: 46,
                  color: isSuperadmin
                      ? Colors.indigo.shade700
                      : Colors.amber.shade800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              user.username,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isSuperadmin
                  ? '🔒 Sistem Super Administrator'
                  : '⚙️ Manajemen Administrator',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

extension on String {
  toLowerCase() {}
}
