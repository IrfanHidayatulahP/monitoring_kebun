// user_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anggur/data/models/users_model.dart';
import 'package:mobile_anggur/logic/auth_bloc/auth_bloc.dart';
import 'package:mobile_anggur/logic/auth_bloc/auth_event.dart';
import 'package:mobile_anggur/logic/auth_bloc/auth_state.dart';
import 'package:mobile_anggur/presentation/widgets/user/profile_action_button.dart';
import 'package:mobile_anggur/presentation/widgets/user/profile_detail_row.dart';
import 'package:mobile_anggur/presentation/widgets/user/profile_header_card.dart';

class UserDetailPage extends StatefulWidget {
  final UserModel user;

  const UserDetailPage({super.key, required this.user});

  @override
  State<UserDetailPage> createState() => _UserDetailPageState();
}

class _UserDetailPageState extends State<UserDetailPage> {
  late String _currentRole;

  @override
  void initState() {
    super.initState();
    _currentRole = widget.user.role;
  }

  void _showChangeRoleDialog(BuildContext context) {
    String selectedRole = _currentRole.toLowerCase();
    final List<String> roleOptions = ['superadmin', 'admin'];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Ubah Role Pengguna',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pilih hak akses baru untuk pengguna ini:',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedRole,
                        isExpanded: true,
                        items: roleOptions.map((String role) {
                          return DropdownMenuItem<String>(
                            value: role,
                            child: Text(role.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          if (newValue != null) {
                            setDialogState(() {
                              selectedRole = newValue;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext);

                    // MEMICU EVENT KHUSUS UPDATE ROLE
                    context.read<AuthBloc>().add(
                      UpdateUserRoleRequested(
                        username: widget.user.username,
                        newRole: selectedRole,
                      ),
                    );

                    setState(() {
                      _currentRole = selectedRole;
                    });
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Profil Pengguna',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.indigo.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated && state.actionMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.actionMessage!),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
          }
        },
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              ProfileHeaderCard(user: widget.user),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 8),
                      child: Text(
                        'INFORMASI AKUN',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          ProfileDetailRow(
                            icon: Icons.fingerprint,
                            label: 'ID Akun',
                            value: widget.user.id != null
                                ? '#${widget.user.id}'
                                : '-',
                          ),
                          const Divider(height: 24),
                          ProfileDetailRow(
                            icon: Icons.alternate_email,
                            label: 'Username',
                            value: widget.user.username,
                          ),
                          const Divider(height: 24),

                          // Deteksi tap untuk ganti role
                          InkWell(
                            onTap: () => _showChangeRoleDialog(context),
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4.0,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: ProfileDetailRow(
                                      icon: Icons.admin_panel_settings_outlined,
                                      label: 'Hak Akses / Role',
                                      value: _currentRole.toUpperCase(),
                                      isBadge: true,
                                      badgeColor:
                                          _currentRole.toLowerCase() ==
                                              'superadmin'
                                          ? Colors.indigo.shade600
                                          : Colors.blueGrey.shade700,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                    color: Colors.blueGrey,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const Divider(height: 24),
                          ProfileDetailRow(
                            icon: Icons.ad_units_outlined,
                            label: 'Token FCM',
                            value: widget.user.fcmToken ?? 'Tidak Terdeteksi',
                            isLongText: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Hanya menampilkan tombol aksi bawaan lainnya (seperti Hapus Akun)
                    // Pastikan tombol edit username di dalam widget ini sudah dinonaktifkan/dibuang.
                    ProfileActionButtons(user: widget.user),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension on String {
  toLowerCase() {}
}
