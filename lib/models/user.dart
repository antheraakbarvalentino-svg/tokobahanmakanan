/// Role untuk pengguna
enum UserRole { admin, kasir }

extension UserRoleExtension on UserRole {
  String get displayName => this == UserRole.admin ? 'Admin' : 'Kasir';
}

/// Model untuk merepresentasikan profil pengguna
class User {
  String id;
  String nama;
  String email;
  String password;
  String noTelepon;
  String alamat;
  String? profileImagePath;
  UserRole role;
  final DateTime terdaftar;

  User({
    required this.id,
    required this.nama,
    required this.email,
    required this.password,
    required this.noTelepon,
    required this.alamat,
    this.profileImagePath,
    this.role = UserRole.kasir,
    DateTime? terdaftar,
  }) : terdaftar = terdaftar ?? DateTime.now() {
    if (nama.isEmpty) {
      throw ArgumentError('Nama tidak boleh kosong');
    }
    if (email.isEmpty) {
      throw ArgumentError('Email tidak boleh kosong');
    }
    if (noTelepon.isEmpty) {
      throw ArgumentError('No telepon tidak boleh kosong');
    }
    if (password.isEmpty) {
      throw ArgumentError('Password tidak boleh kosong');
    }
  }

  /// Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'email': email,
      'password': password,
      'noTelepon': noTelepon,
      'alamat': alamat,
      'profileImagePath': profileImagePath,
      'role': role.toString().split('.').last,
      'terdaftar': terdaftar.toIso8601String(),
    };
  }

  /// Create User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    final roleStr = json['role'] as String?;
    final role = switch (roleStr) {
      'admin' => UserRole.admin,
      'kasir' => UserRole.kasir,
      _ => UserRole.kasir,
    };

    return User(
      id: json['id'] as String,
      nama: json['nama'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      noTelepon: json['noTelepon'] as String,
      alamat: json['alamat'] as String,
      profileImagePath: json['profileImagePath'] as String?,
      role: role,
      terdaftar: DateTime.parse(json['terdaftar'] as String),
    );
  }


  /// Create a copy with modified fields
  User copyWith({
    String? nama,
    String? email,
    String? password,
    String? noTelepon,
    String? alamat,
    String? profileImagePath,
    UserRole? role,
  }) {
    return User(
      id: id,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      password: password ?? this.password,
      noTelepon: noTelepon ?? this.noTelepon,
      alamat: alamat ?? this.alamat,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      role: role ?? this.role,
      terdaftar: terdaftar,
    );
  }

  @override
  String toString() => 'User(nama: $nama, email: $email, role: ${role.displayName})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          email == other.email;

  @override
  int get hashCode => id.hashCode ^ email.hashCode;
}


