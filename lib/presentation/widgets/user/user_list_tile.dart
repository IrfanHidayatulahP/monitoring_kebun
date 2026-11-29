// =========================================================================
// WIDGET-WIDGET KOMPONEN TERPISAH
// =========================================================================

import 'package:flutter/material.dart';
import 'package:mobile_anggur/presentation/screens/menu/User/user_detail_page.dart';

/// 1. Tampilan Item List User
class UserListTile extends StatelessWidget {
  final dynamic
  user; // Ganti dengan tipe model User yang kamu gunakan, misal: 'UserModel user'

  const UserListTile({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final isSuperadmin = user.role.toLowerCase() == 'superadmin';

    final cardBorderColor = isSuperadmin
        ? Colors.indigo.shade200
        : Colors.transparent;
    final avatarBgColor = isSuperadmin
        ? Colors.indigo.shade50
        : Colors.amber.shade50;
    final avatarIconColor = isSuperadmin
        ? Colors.indigo.shade700
        : Colors.amber.shade800;
    final badgeBgColor = isSuperadmin
        ? Colors.indigo.shade600
        : Colors.blueGrey.shade100;
    final badgeTextColor = isSuperadmin
        ? Colors.white
        : Colors.blueGrey.shade800;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cardBorderColor,
          width: isSuperadmin ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: avatarBgColor,
            shape: BoxShape.circle,
          ),
          child: Icon(
            isSuperadmin ? Icons.workspace_premium : Icons.person_outline,
            color: avatarIconColor,
            size: 24,
          ),
        ),
        title: Text(
          user.username,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBgColor,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  user.role.toUpperCase(),
                  style: TextStyle(
                    color: badgeTextColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          size: 22,
          color: Colors.grey.shade400,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => UserDetailPage(user: user)),
          );
        },
      ),
    );
  }
}
