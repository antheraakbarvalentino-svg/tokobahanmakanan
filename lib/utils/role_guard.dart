import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';

class RoleGuard {
  /// PushReplacement to login if unauthenticated.
  /// If authenticated but role mismatch, redirect to home (which will
  /// show pages based on role).
  static Future<bool> ensureRole({
    required BuildContext context,
    required UserRole requiredRole,
  }) async {
    final authService = AuthService();
    final user = await authService.getCurrentUser();

    if (user == null) {
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
      return false;
    }

    if (user.role != requiredRole) {
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
      return false;
    }

    return true;
  }
}


