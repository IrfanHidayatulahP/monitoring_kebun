import 'dart:convert';
import '../../../core/network/api_client.dart';
import '../models/users_model.dart';

class AuthRepository {
  final ApiClient apiClient;

  AuthRepository({required this.apiClient});

  /// 1. LOGIN
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await apiClient.post(
      '/login',
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      final String token = jsonResponse['token'];
      final UserModel user = UserModel.fromJson(jsonResponse['user']);

      return {'token': token, 'user': user};
    } else if (response.statusCode == 401) {
      throw Exception('Username atau password salah.');
    } else {
      throw Exception('Gagal Login: ${response.statusCode}');
    }
  }

  /// 2. REGISTER (Superadmin Only)
  Future<String> register({
    required String superadminToken,
    required String username,
    required String password,
    required String role,
  }) async {
    final response = await apiClient.post(
      '/register',
      token:
          superadminToken, // Token otomatis diselipkan sebagai Bearer oleh ApiClient
      body: jsonEncode({
        'username': username,
        'password': password,
        'role': role,
      }),
    );

    final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
    if (response.statusCode == 201) {
      return jsonResponse['message'] ?? 'Pengguna berhasil didaftarkan.';
    } else {
      throw Exception(jsonResponse['message'] ?? 'Gagal mendaftarkan akun.');
    }
  }

  /// 3. GET ALL USERS (Superadmin Only)
  Future<List<UserModel>> getAllUsers(String superadminToken) async {
    final response = await apiClient.get(
      '/all-users',
      token: superadminToken, // Otomatis masuk ke header Authorization
    );

    final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
    if (response.statusCode == 200) {
      final List<dynamic> usersList = jsonResponse['users'];
      return usersList.map((userJson) => UserModel.fromJson(userJson)).toList();
    } else {
      throw Exception(jsonResponse['error'] ?? 'Gagal mengambil daftar user.');
    }
  }

  /// 4. RESET PASSWORD (Superadmin And Admin)
  Future<String> resetPassword({
    required String superadminToken,
    required String username,
    required String newPassword,
  }) async {
    final response = await apiClient.post(
      '/reset-password',
      token: superadminToken,
      body: jsonEncode({'username': username, 'newPassword': newPassword}),
    );

    final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return jsonResponse['message'];
    } else {
      throw Exception(jsonResponse['message'] ?? 'Gagal mereset password.');
    }
  }

  /// 5. UPDATE ROLE (Superadmin Only)
  Future<String> updateRole({
    required String superadminToken,
    required String username,
    required String newRole,
  }) async {
    final response = await apiClient.post(
      '/update-role',
      token: superadminToken,
      body: jsonEncode({'username': username, 'newRole': newRole}),
    );

    final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return jsonResponse['message'];
    } else {
      throw Exception(jsonResponse['message'] ?? 'Gagal memperbarui role.');
    }
  }

  /// 6. UPDATE USERNAME (Superadmin Only)
  Future<String> updateUsername({
    required String superadminToken,
    required String username,
    required String newUsername,
  }) async {
    final response = await apiClient.post(
      '/update-username',
      token: superadminToken,
      body: jsonEncode({'username': username, 'newUsername': newUsername}),
    );

    final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return jsonResponse['message'];
    } else {
      throw Exception(jsonResponse['message'] ?? 'Gagal memperbarui username.');
    }
  }

  /// 7. DELETE ACCOUNT (Superadmin Only)
  Future<String> deleteAccount({
    required String superadminToken,
    required String username,
  }) async {
    final response = await apiClient.post(
      '/delete-account',
      token: superadminToken,
      body: jsonEncode({'username': username}),
    );

    final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return jsonResponse['message'];
    } else {
      throw Exception(jsonResponse['message'] ?? 'Gagal menghapus akun.');
    }
  }

  /// 8. UPDATE FCM TOKEN (All Authenticated Users)
  Future<bool> updateFcmToken({
    required String userToken,
    required String fcmToken,
  }) async {
    final response = await apiClient.post(
      '/update-fcm',
      token: userToken,
      body: jsonEncode({'fcm_token': fcmToken}),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('FCM Update Error Status: ${response.statusCode}');
      return false;
    }
  }
}
