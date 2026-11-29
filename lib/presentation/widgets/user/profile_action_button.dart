import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anggur/data/models/users_model.dart';
import 'package:mobile_anggur/logic/auth_bloc/auth_bloc.dart';
import 'package:mobile_anggur/logic/auth_bloc/auth_event.dart';

class ProfileActionButtons extends StatelessWidget {
  final UserModel user;
  const ProfileActionButtons({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.indigo.shade600, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: Icon(
              Icons.edit_outlined,
              color: Colors.indigo.shade600,
              size: 20,
            ),
            label: Text(
              'Ubah Nama',
              style: TextStyle(
                color: Colors.indigo.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () => _showEditUsernameDialog(context),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.white,
              size: 20,
            ),
            label: const Text(
              'Hapus Akun',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () => _showDeleteConfirmation(context),
          ),
        ),
      ],
    );
  }

  void _showEditUsernameDialog(BuildContext context) {
    final editController = TextEditingController(text: user.username);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Ubah Username',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: editController,
          decoration: InputDecoration(
            labelText: 'Username Baru',
            prefixIcon: const Icon(Icons.alternate_email),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Batal', style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              context.read<AuthBloc>().add(
                UpdateUsernameRequested(
                  oldUsername: user.username,
                  newUsername: editController.text, 
                  newRole: user.role,
                ),
              );
              Navigator.pop(dialogContext);
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text(
              'Hapus Permanen',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          'Tindakan ini tidak bisa dibatalkan. Apakah Anda yakin ingin menghapus akun ${user.username} dari sistem?',
          style: const TextStyle(color: Colors.black87, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Batal',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            onPressed: () {
              context.read<AuthBloc>().add(DeleteUserRequested(user.username));
              Navigator.pop(dialogContext);
            },
            child: const Text(
              'Ya, Hapus',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
