import 'package:flutter/material.dart';
import '../models/user.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'history_page.dart';
import 'settings_page.dart';
import 'dashboard_page.dart';
import 'kasir_transaksi_page.dart';

class MainNavigationPage extends StatefulWidget {
  final User user;

  const MainNavigationPage({super.key, required this.user});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  late User _user;
  int _selectedIndex = 0;
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _initializePages();
  }

  void _initializePages() {
    _pages = [
      // Index 0: Home or Dashboard based on role
      _user.role == UserRole.admin
          ? DashboardPage(user: _user)
          : HomePage(user: _user),

      // Index 1: Kasir/Transaksi for all users
      KasirTransaksiPage(user: _user),

      // Index 2: History
      const HistoryPage(),

      // Index 3: Profile
      ProfilePage(user: _user),

      // Index 4: Settings
      const SettingsPage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_selectedIndex != 0) {
          setState(() {
            _selectedIndex = 0;
          });
          return false;
        }
        return true;
      },
      child: Scaffold(
        body: _pages[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt),
              label: 'Transaksi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'Riwayat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profil',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Pengaturan',
            ),
          ],
        ),
      ),
    );
  }
}
