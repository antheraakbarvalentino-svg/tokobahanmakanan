import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';
  static const String _adminInitializedKey = 'admin_initialized';

  /// Initialize admin user if not exists
  Future<void> initializeAdminUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final initialized = prefs.getBool(_adminInitializedKey) ?? false;
      
      if (initialized) return;

      final usersJson = prefs.getString(_usersKey) ?? '{}';
      final users = jsonDecode(usersJson) as Map<String, dynamic>;

      // Create default admin if no users exist
      if (users.isEmpty) {
        final adminUser = User(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          nama: 'Administrator',
          email: 'admin@tokobahan.com',
          password: 'admin123456',
          noTelepon: '08123456789',
          alamat: 'Toko Bahan Makanan',
          role: UserRole.admin,
        );

        users[adminUser.email] = adminUser.toJson();
        await prefs.setString(_usersKey, jsonEncode(users));
      }

      await prefs.setBool(_adminInitializedKey, true);
    } catch (e) {
      print('Error initializing admin: $e');
    }
  }

  /// Register user baru
  Future<Map<String, dynamic>> register({
    required String nama,
    required String email,
    required String password,
    required String noTelepon,
    required String alamat,
    UserRole role = UserRole.kasir,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Get existing users
      final usersJson = prefs.getString(_usersKey) ?? '{}';
      final users = jsonDecode(usersJson) as Map<String, dynamic>;

      // Check if email already exists
      if (users.containsKey(email)) {
        return {
          'success': false,
          'message': 'Email sudah terdaftar',
        };
      }

      // Create new user
      final user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nama: nama,
        email: email,
        password: password,
        noTelepon: noTelepon,
        alamat: alamat,
        role: role,
      );

      // Save user
      users[email] = user.toJson();
      await prefs.setString(_usersKey, jsonEncode(users));

      return {
        'success': true,
        'message': 'Registrasi berhasil',
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  /// Login user
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Get existing users
      final usersJson = prefs.getString(_usersKey) ?? '{}';
      final users = jsonDecode(usersJson) as Map<String, dynamic>;

      // Check if user exists
      if (!users.containsKey(email)) {
        return {
          'success': false,
          'message': 'Email tidak terdaftar',
        };
      }

      // Check password
      final userData = users[email] as Map<String, dynamic>;
      if (userData['password'] != password) {
        return {
          'success': false,
          'message': 'Password salah',
        };
      }

      // Create user object
      final user = User.fromJson(userData);

      // Save current user
      await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));

      return {
        'success': true,
        'message': 'Login berhasil',
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currentUserKey);
    } catch (e) {
      print('Error logout: $e');
    }
  }

  /// Get current logged in user
  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_currentUserKey);
      
      if (userJson == null) {
        return null;
      }

      final userData = jsonDecode(userJson) as Map<String, dynamic>;
      return User.fromJson(userData);
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  /// Get all users
  Future<List<User>> getAllUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey) ?? '{}';
      final users = jsonDecode(usersJson) as Map<String, dynamic>;
      
      return users.values
          .map((u) => User.fromJson(u as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  /// Update user profile
  Future<Map<String, dynamic>> updateUser(User updatedUser) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Update in users list
      final usersJson = prefs.getString(_usersKey) ?? '{}';
      final users = jsonDecode(usersJson) as Map<String, dynamic>;
      
      users[updatedUser.email] = updatedUser.toJson();
      await prefs.setString(_usersKey, jsonEncode(users));

      // Update current user
      await prefs.setString(_currentUserKey, jsonEncode(updatedUser.toJson()));

      return {
        'success': true,
        'message': 'Profil berhasil diupdate',
        'user': updatedUser,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  /// Update user role (Admin only)
  Future<bool> updateUserRole(String userId, UserRole newRole) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey) ?? '{}';
      final users = jsonDecode(usersJson) as Map<String, dynamic>;
      
      User? targetUser;
      String? targetEmail;
      
      for (var entry in users.entries) {
        final user = User.fromJson(entry.value as Map<String, dynamic>);
        if (user.id == userId) {
          targetUser = user;
          targetEmail = entry.key as String;
          break;
        }
      }
      
      if (targetUser == null || targetEmail == null) return false;
      
      final updatedUser = targetUser.copyWith(role: newRole);
      users[targetEmail] = updatedUser.toJson();
      await prefs.setString(_usersKey, jsonEncode(users));
      
      return true;
    } catch (e) {
      print('Error updating user role: $e');
      return false;
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }

  /// Check if current user is admin
  Future<bool> isAdmin() async {
    final user = await getCurrentUser();
    return user?.role == UserRole.admin;
  }

  /// Validate email format
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  /// Validate password (minimum 6 characters)
  static bool isValidPassword(String password) {
    return password.length >= 6;
  }
}
