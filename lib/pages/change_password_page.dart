import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/colors.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final TextEditingController _oldPassController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  @override
  void dispose() {
    _oldPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    final oldPass = _oldPassController.text.trim();
    final newPass = _newPassController.text.trim();
    final confirmPass = _confirmPassController.text.trim();

    if (oldPass.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
      _showMessage("Semua field wajib diisi", isError: true);
      return;
    }

    if (newPass.length < 6) {
      _showMessage("Password baru minimal 6 karakter", isError: true);
      return;
    }

    if (newPass != confirmPass) {
      _showMessage("Konfirmasi password tidak cocok", isError: true);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedPass = prefs.getString('user_password');

    if (savedPass != null && oldPass != savedPass) {
      _showMessage("Password lama salah", isError: true);
      return;
    }

    await prefs.setString('user_password', newPass);
    if (!mounted) return;
    _showMessage("Password berhasil diubah", isError: false);
    Navigator.pop(context);
  }

  void _showMessage(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(title: const Text("Change Password")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Update Security",
                style: AppTheme.headingStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
              LuxuryTextField(
                controller: _oldPassController,
                label: "Current Password",
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: true,
              ),
              const SizedBox(height: 16),
              LuxuryTextField(
                controller: _newPassController,
                label: "New Password",
                prefixIcon: Icons.lock_reset_rounded,
                obscureText: true,
              ),
              const SizedBox(height: 16),
              LuxuryTextField(
                controller: _confirmPassController,
                label: "Confirm New Password",
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: true,
              ),
              const SizedBox(height: 24),
              LuxuryButton(
                label: "Update Password",
                onPressed: _changePassword,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
