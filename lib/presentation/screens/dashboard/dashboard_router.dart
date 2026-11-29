import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/auth_bloc/auth_bloc.dart';
import '../../../logic/auth_bloc/auth_state.dart';
import 'superadmin_dashboard.dart';
import 'admin_dashboard.dart';
import '../login_screen.dart';

class DashboardRouter extends StatelessWidget {
  const DashboardRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          // Memeriksa role dari data UserModel yang dikirim backend Node.js
          final role = state.user.role.toLowerCase();

          if (role == 'superadmin') {
            return const SuperadminDashboard();
          } else if (role == 'admin') {
            return const AdminDashboard();
          } else {
            // Jika ada role asing yang tidak terdaftar
            return const Scaffold(
              body: Center(child: Text('Hak akses tidak dikenali.')),
            );
          }
        }

        // Fallback jika belum terautentikasi, kembalikan ke Login
        return const LoginScreen();
      },
    );
  }
}

extension on String {
  Object? toLowerCase() {}
}
