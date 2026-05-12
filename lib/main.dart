import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/user.dart';
import 'pages/login_page.dart';
import 'pages/main_navigation_page.dart';
import 'pages/produk_management_page.dart';
import 'pages/riwayat_transaksi_page.dart';
import 'pages/splash_screen.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = AuthService();
  await authService.initializeAdminUser();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toko Bahan Makanan',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/splash': (context) => const SplashScreen(),
      },
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/home':
            final user = settings.arguments as User;
            return MaterialPageRoute(
              builder: (context) => MainNavigationPage(user: user),
            );
          case '/produk-management':
            return MaterialPageRoute(
              builder: (context) => const ProdukManagementPage(),
            );
          case '/riwayat-transaksi':
            return MaterialPageRoute(
              builder: (context) => const RiwayatTransaksiPage(),
            );
          default:
            return null;
        }
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 2));

    final prefs = await SharedPreferences.getInstance();
    final currentUserJson = prefs.getString('current_user');

    if (!mounted) return;

    if (currentUserJson == null) {
      Navigator.of(context).pushReplacementNamed('/login');
      return;
    }

    try {
      final userData = jsonDecode(currentUserJson) as Map<String, dynamic>;
      final user = User.fromJson(userData);
      Navigator.of(context).pushReplacementNamed('/home', arguments: user);
    } catch (_) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}

