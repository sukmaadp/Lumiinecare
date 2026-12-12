import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/colors.dart';
import '../theme/app_theme.dart';

class SettingsPage extends StatelessWidget {
  final String email;

  const SettingsPage({super.key, required this.email});

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.secondaryBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.cardBackground,
                  child: Icon(Icons.person_outline, color: AppColors.secondary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Signed in as",
                        style: AppTheme.bodyStyle(
                          fontSize: 11,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      Text(
                        email,
                        style: AppTheme.bodyStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _settingsTile(
                  icon: Icons.devices_outlined,
                  title: "Device Information",
                  onTap: () => Navigator.pushNamed(context, '/device_info'),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _settingsTile(
                  icon: Icons.storage_outlined,
                  title: "Shared Preferences",
                  onTap: () => Navigator.pushNamed(context, '/shared'),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _settingsTile(
                  icon: Icons.feedback_outlined,
                  title: "Send Feedback",
                  onTap: () => Navigator.pushNamed(context, '/feedback'),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _settingsTile(
                  icon: Icons.logout_rounded,
                  title: "Sign Out",
                  isDestructive: true,
                  onTap: () => _logout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? AppColors.error : AppColors.secondary,
        size: 22,
      ),
      title: Text(
        title,
        style: AppTheme.bodyStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: isDestructive ? AppColors.error : AppColors.mainText,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.secondaryText,
      ),
      onTap: onTap,
    );
  }
}
