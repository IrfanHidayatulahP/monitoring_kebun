abstract class AuthEvent {}

/// Pemicu saat pengguna menekan tombol login di halaman UI
class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;

  AuthLoginRequested({required this.username, required this.password});
}

/// Pemicu saat pengguna menekan tombol keluar (logout) dari aplikasi
class AuthLogoutRequested extends AuthEvent {}

/// Ambil semua data user dari database
class FetchAllUsersRequested extends AuthEvent {}

/// Tambah user baru (Register)
class AddUserRequested extends AuthEvent {
  final String username;
  final String password;
  final String role;
  AddUserRequested({
    required this.username,
    required this.password,
    required this.role,
  });
}

/// Edit data nama username user
class UpdateUsernameRequested extends AuthEvent {
  final String oldUsername;
  final String newUsername;
  UpdateUsernameRequested({
    required this.oldUsername,
    required this.newUsername, required String newRole,
  });
}

/// Hapus akun user
class DeleteUserRequested extends AuthEvent {
  final String username;
  DeleteUserRequested(this.username);
}

/// Edit data nama username khusus dari halaman profil sendiri
class UpdateOwnProfileRequested extends AuthEvent {
  final String oldUsername;
  final String newUsername;

  UpdateOwnProfileRequested({
    required this.oldUsername,
    required this.newUsername,
  });
}

/// Ganti password dari halaman profil sendiri
class UpdateOwnPasswordRequested extends AuthEvent {
  final String username;
  final String newPassword;

  UpdateOwnPasswordRequested({
    required this.username,
    required this.newPassword,
  });
}

/// Edit khusus role pengguna (Tanpa mengubah username)
class UpdateUserRoleRequested extends AuthEvent {
  final String username;
  final String newRole;

  UpdateUserRoleRequested({
    required this.username,
    required this.newRole,
  });
}