import 'package:flutter/material.dart';
import 'package:mobile_anggur/presentation/widgets/user/add_user_form.dart';

class ExtendedAddUserButton extends StatelessWidget {
  const ExtendedAddUserButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      backgroundColor: Colors.indigo.shade600,
      elevation: 4,
      onPressed: () => showDialog(
        context: context,
        builder: (dialogContext) => const AddUserDialogForm(),
      ),
      icon: const Icon(Icons.add, color: Colors.white),
      label: const Text(
        'Tambah Admin',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
