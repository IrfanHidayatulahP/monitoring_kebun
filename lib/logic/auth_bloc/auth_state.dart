import '../../data/models/users_model.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

/// State Utama: Selalu pertahankan token dan data diri user aktif
class AuthAuthenticated extends AuthState {
  final String token;
  final UserModel user; // User yang sedang login saat ini
  final List<UserModel>
  usersList; // Menampung daftar user dari database (untuk Superadmin)
  final String? actionMessage; // Pesan sukses CRUD (jika ada)

  AuthAuthenticated({
    required this.token,
    required this.user,
    this.usersList = const [],
    this.actionMessage,
  });

  // Helper untuk mempermudah penggantian data tanpa menghilangkan token/user login
  AuthAuthenticated copyWith({
    List<UserModel>? usersList,
    String? actionMessage,
  }) {
    return AuthAuthenticated(
      token: this.token,
      user: this.user,
      usersList: usersList ?? this.usersList,
      actionMessage: actionMessage,
    );
  }
}
