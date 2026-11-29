import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anggur/logic/auth_bloc/auth_bloc.dart';
import 'package:mobile_anggur/logic/auth_bloc/auth_event.dart';
import 'package:mobile_anggur/logic/auth_bloc/auth_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated && state.actionMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.actionMessage!),
                backgroundColor: Colors.green,
              ),
            );
            setState(() {
              _isEditing = false;
              _passwordController.clear();
            });
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AuthAuthenticated) {
            final currentUser = state.user;

            // Set text controller jika sedang tidak dalam mode edit
            if (!_isEditing) {
              _usernameController.text = currentUser.username;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.blue.shade100,
                        child: Text(
                          // PENGAMAN: Cek dulu apakah username kosong atau tidak
                          currentUser.username.trim().isNotEmpty
                              ? currentUser.username
                                    .trim()
                                    .substring(0, 1)
                                    .toUpperCase()
                              : '',
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Informasi Role (Read Only)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.verified_user),
                        title: const Text('Role'),
                        subtitle: Text(
                          currentUser.role.toUpperCase(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Input Username
                    TextFormField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        labelText: 'Username',
                        border: const OutlineInputBorder(),
                        enabled: _isEditing,
                        prefixIcon: const Icon(Icons.person),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Username tidak boleh kosong'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Input Ubah Password (Hanya muncul jika mode edit aktif)
                    if (_isEditing)
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password Baru (Isi jika ingin ganti)',
                          border: OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock),
                        ),
                      ),

                    if (_isEditing) const SizedBox(height: 16),

                    // Tombol Aksi
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: _isEditing
                          ? Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        setState(() => _isEditing = false),
                                    child: const Text('Batal'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      if (_formKey.currentState!.validate()) {
                                        // 1. Cek jika username berubah
                                        if (_usernameController.text.trim() !=
                                            currentUser.username) {
                                          context.read<AuthBloc>().add(
                                            UpdateOwnProfileRequested(
                                              oldUsername: currentUser.username,
                                              newUsername: _usernameController
                                                  .text
                                                  .trim(),
                                            ),
                                          );
                                        }
                                        // 2. Cek jika input password diisi
                                        if (_passwordController
                                            .text
                                            .isNotEmpty) {
                                          context.read<AuthBloc>().add(
                                            UpdateOwnPasswordRequested(
                                              username: _usernameController.text
                                                  .trim(),
                                              newPassword:
                                                  _passwordController.text,
                                            ),
                                          );
                                        }
                                      }
                                    },
                                    child: const Text('Simpan'),
                                  ),
                                ),
                              ],
                            )
                          : ElevatedButton.icon(
                              onPressed: () =>
                                  setState(() => _isEditing = true),
                              icon: const Icon(Icons.edit),
                              label: const Text('Ubah Profil / Password'),
                            ),
                    ),
                  ],
                ),
              ),
            );
          }

          return const Center(child: Text('Anda belum terautentikasi.'));
        },
      ),
    );
  }
}
