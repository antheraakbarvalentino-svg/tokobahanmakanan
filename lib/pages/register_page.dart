import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/animations.dart';

class RegisterPage extends StatefulWidget {
  final Function(bool) onAuthChanged;

  const RegisterPage({
    super.key,
    required this.onAuthChanged,
  });

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _noTeleponController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  final authService = AuthService();

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _noTeleponController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  void _register() async {
    // Validation
    if (_namaController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _noTeleponController.text.isEmpty ||
        _alamatController.text.isEmpty) {
      _showSnackBar('Semua field harus diisi');
      return;
    }

    if (!AuthService.isValidEmail(_emailController.text)) {
      _showSnackBar('Format email tidak valid');
      return;
    }

    if (!AuthService.isValidPassword(_passwordController.text)) {
      _showSnackBar('Password minimal 6 karakter');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackBar('Password dan konfirmasi password tidak sama');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final result = await authService.register(
      nama: _namaController.text,
      email: _emailController.text,
      password: _passwordController.text,
      noTelepon: _noTeleponController.text,
      alamat: _alamatController.text,
    );

    setState(() {
      _isLoading = false;
    });

    if (result['success']) {
      _showSnackBar(result['message']);
      // Auto login setelah register
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        widget.onAuthChanged(true);
      }
    } else {
      _showSnackBar(result['message']);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade400, Colors.green.shade600],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  // Back Button
                  SlideInAnimation(
                    direction: SlideDirection.fromLeft,
                    duration: const Duration(milliseconds: 600),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Title
                  FadeInAnimation(
                    duration: const Duration(milliseconds: 800),
                    delay: 0.2,
                    child: const Text(
                      'Buat Akun Baru',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeInAnimation(
                    duration: const Duration(milliseconds: 800),
                    delay: 0.3,
                    child: const Text(
                      'Daftar untuk memulai berbelanja',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Nama Field
                  SlideInAnimation(
                    direction: SlideDirection.fromLeft,
                    duration: const Duration(milliseconds: 700),
                    child: _buildTextField(
                      controller: _namaController,
                      label: 'Nama Lengkap',
                      icon: Icons.person,
                      hint: 'Masukkan nama lengkap Anda',
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Email Field
                  SlideInAnimation(
                    direction: SlideDirection.fromLeft,
                    duration: const Duration(milliseconds: 700),
                    child: _buildTextField(
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.email,
                      hint: 'Masukkan email Anda',
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Password Field
                  SlideInAnimation(
                    direction: SlideDirection.fromLeft,
                    duration: const Duration(milliseconds: 700),
                    child: _buildPasswordField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: 'Minimal 6 karakter',
                      obscure: _obscurePassword,
                      onToggle: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Confirm Password Field
                  SlideInAnimation(
                    direction: SlideDirection.fromLeft,
                    duration: const Duration(milliseconds: 700),
                    child: _buildPasswordField(
                      controller: _confirmPasswordController,
                      label: 'Konfirmasi Password',
                      hint: 'Ulangi password Anda',
                      obscure: _obscureConfirmPassword,
                      onToggle: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // No Telepon Field
                  SlideInAnimation(
                    direction: SlideDirection.fromLeft,
                    duration: const Duration(milliseconds: 700),
                    child: _buildTextField(
                      controller: _noTeleponController,
                      label: 'No. Telepon',
                      icon: Icons.phone,
                      hint: 'Masukkan nomor telepon',
                      keyboardType: TextInputType.phone,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Alamat Field
                  SlideInAnimation(
                    direction: SlideDirection.fromLeft,
                    duration: const Duration(milliseconds: 700),
                    child: _buildTextField(
                      controller: _alamatController,
                      label: 'Alamat',
                      icon: Icons.location_on,
                      hint: 'Masukkan alamat lengkap',
                      maxLines: 2,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Register Button
                  ScaleAnimation(
                    duration: const Duration(milliseconds: 600),
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.app_registration),
                      label: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.green,
                                ),
                              ),
                            )
                          : const Text('Daftar'),
                      onPressed: _isLoading ? null : _register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Login Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Sudah punya akun? ',
                        style: TextStyle(color: Colors.white),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          'Masuk di sini',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: const Icon(Icons.lock),
        suffixIcon: IconButton(
          icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
