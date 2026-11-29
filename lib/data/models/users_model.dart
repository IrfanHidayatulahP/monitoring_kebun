class UserModel {
  final int? id;
  final String username;
  final String role; // 'superadmin' atau 'admin'
  final String? fcmToken;
  final String? password; // Tambahkan field password jika diperlukan

  UserModel({
    this.id,
    required this.username,
    required this.role,
    this.fcmToken,
    this.password,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?,
      username: json['username'] ?? '',
      role: json['role'] ?? 'admin',
      fcmToken: json['fcm_token'] ?? json['fcmToken'],
      password: json['password'] ?? null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'username': username,
      'role': role,
      if (fcmToken != null) 'fcm_token': fcmToken,
      if (password != null) 'password': password,
    };
  }
}
