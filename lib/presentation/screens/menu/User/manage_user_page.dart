import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anggur/presentation/widgets/user/add_user_button.dart';
import 'package:mobile_anggur/presentation/widgets/user/empty_user_placeholder.dart';
import 'package:mobile_anggur/presentation/widgets/user/user_list_tile.dart';
import '../../../../logic/auth_bloc/auth_bloc.dart';
import '../../../../logic/auth_bloc/auth_event.dart';
import '../../../../logic/auth_bloc/auth_state.dart';

class ManageUsersPage extends StatefulWidget {
  const ManageUsersPage({super.key});

  @override
  State<ManageUsersPage> createState() => _ManageUsersPageState();
}

class _ManageUsersPageState extends State<ManageUsersPage> {
  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(FetchAllUsersRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Kelola Pengguna',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        centerTitle: true,
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated && state.actionMessage != null) {
            _showStatusSnackBar(
              context,
              state.actionMessage!,
              Colors.green.shade600,
              Icons.check_circle_outline,
            );
          } else if (state is AuthError) {
            _showStatusSnackBar(
              context,
              state.message,
              Colors.redAccent,
              Icons.error_outline,
            );
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo),
              ),
            );
          }

          if (state is AuthAuthenticated) {
            final users = state.usersList;

            if (users.isEmpty) {
              return const EmptyUserPlaceholder();
            }

            return ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              itemCount: users.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return UserListTile(user: users[index]);
              },
            );
          }

          return Center(
            child: Text(
              "Gagal memuat data dari database.",
              style: TextStyle(color: Colors.red.shade400),
            ),
          );
        },
      ),
      floatingActionButton: const ExtendedAddUserButton(),
    );
  }

  void _showStatusSnackBar(
    BuildContext context,
    String message,
    Color bgColor,
    IconData icon,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
