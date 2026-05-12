import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../utils/animations.dart';

class ProfilePage extends StatefulWidget {
  final User user;

  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late User _user;
  final AuthService _authService = AuthService();

  bool _isEditMode = false;
  bool _isLoading = false;

  late final TextEditingController _namaController;
  late final TextEditingController _emailController;
  late final TextEditingController _noTeleponController;
  late final TextEditingController _alamatController;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _namaController = TextEditingController(text: _user.nama);
    _emailController = TextEditingController(text: _user.email);
    _noTeleponController = TextEditingController(text: _user.noTelepon);
    _alamatController = TextEditingController(text: _user.alamat);
  }

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
    });
  }

  Future<void> _saveProfile() async {
    if (_namaController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _noTeleponController.text.trim().isEmpty ||
        _alamatController.text.trim().isEmpty) {
      _showErrorDialog('Semua field harus diisi');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final updatedUser = User(
        id: _user.id,
        nama: _namaController.text.trim(),
        email: _emailController.text.trim(),
        password: _user.password,
        noTelepon: _noTeleponController.text.trim(),
        alamat: _alamatController.text.trim(),
        role: _user.role,
        profileImagePath: _user.profileImagePath,
        terdaftar: _user.terdaftar,
      );

      final result = await _authService.updateUser(updatedUser);

      if (!mounted) return;

      if (result['success'] == true) {
        setState(() {
          _user = updatedUser;
          _isEditMode = false;
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil diperbarui')),
        );
      } else {
        setState(() => _isLoading = false);
        _showErrorDialog(result['message']?.toString() ?? 'Gagal update');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorDialog('Error: $e');
    }
  }

  void _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/login');
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kesalahan'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.green.shade400, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool enabled,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: enabled ? true : true,
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _noTeleponController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Profil Pengguna'),
        actions: [
          IconButton(
            icon: Icon(_isEditMode ? Icons.close : Icons.edit),
            onPressed: _toggleEditMode,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: FadeAnimation(
          duration: const Duration(milliseconds: 600),
          child: Column(
            children: [
              ScaleAnimation(
                duration: const Duration(milliseconds: 600),
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.green.shade100,
                  child: Icon(Icons.person, size: 64, color: Colors.green.shade400),
                ),
              ),
              const SizedBox(height: 24),

              if (!_isEditMode) ...[
                Text(
                  _user.nama,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  _user.email,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.phone,
                        title: 'No. Telepon',
                        value: _user.noTelepon,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.admin_panel_settings,
                        title: 'Role',
                        value: _user.role.displayName,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                _buildInfoCard(
                  icon: Icons.location_on,
                  title: 'Alamat',
                  value: _user.alamat,
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    onPressed: _logout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade400,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ] else ...[
                _buildField(
                  controller: _namaController,
                  label: 'Nama Lengkap',
                  icon: Icons.person,
                  enabled: true,
                ),
                const SizedBox(height: 16),

                _buildField(
                  controller: _emailController,
                  label: 'Email',
                  icon: Icons.email,
                  enabled: false,
                ),
                const SizedBox(height: 16),

                _buildField(
                  controller: _noTeleponController,
                  label: 'No. Telepon',
                  icon: Icons.phone,
                  enabled: true,
                ),
                const SizedBox(height: 16),

                _buildField(
                  controller: _alamatController,
                  label: 'Alamat',
                  icon: Icons.location_on,
                  enabled: true,
                  maxLines: 3,
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Simpan Perubahan'),
                    onPressed: _isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade400,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

