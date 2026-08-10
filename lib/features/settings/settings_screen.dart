import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/app_text_field.dart';
import '../../data/repositories/auth_repository.dart';

class SettingsScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeModeChanged;
  final ThemeMode currentThemeMode;

  const SettingsScreen({
    super.key,
    required this.onThemeModeChanged,
    required this.currentThemeMode,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void _showChangePasswordDialog() {
    final newPassCtrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Password', style: AppTypography.titleLarge(isDark: isDark)),
        content: AppTextField(
          label: 'New Password',
          hint: 'At least 6 characters',
          controller: newPassCtrl,
          isPassword: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (newPassCtrl.text.length >= 6) {
                await context.read<AuthRepository>().updatePassword(newPassCtrl.text);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password updated successfully!')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondaryGold),
            child: Text('Update', style: AppTypography.buttonText(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    final confirmCtrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Account ⚠️', style: AppTypography.titleLarge(isDark: isDark).copyWith(color: AppColors.error)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This action is irreversible. All your profile details and saved resumes will be deleted permanently.',
              style: AppTypography.bodyMedium(isDark: isDark),
            ),
            const SizedBox(height: 12),
            Text('Type DELETE to confirm:', style: AppTypography.titleMedium(isDark: isDark).copyWith(fontSize: 13)),
            const SizedBox(height: 6),
            TextField(
              controller: confirmCtrl,
              decoration: const InputDecoration(hintText: 'DELETE'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (confirmCtrl.text.trim() == 'DELETE') {
                Navigator.pop(context);
                await context.read<AuthRepository>().deleteAccount();
                if (mounted) context.go('/login');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete Permanently', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: AppTypography.titleLarge(isDark: isDark)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            // Profile Info Shortcut
            SectionCard(
              onTap: () => context.push('/my-info'),
              child: Row(
                children: [
                  const Icon(Icons.person_outline, color: AppColors.secondaryGold, size: 24),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Edit My Information', style: AppTypography.titleMedium(isDark: isDark)),
                        Text('Update master profile & experience entries', style: AppTypography.bodyMedium(isDark: isDark).copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textSecondaryLight),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Appearance Mode
            Text('Appearance', style: AppTypography.caption(isDark: isDark)),
            const SizedBox(height: 8),
            SectionCard(
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    title: Text('System Default', style: AppTypography.titleMedium(isDark: isDark)),
                    value: ThemeMode.system,
                    groupValue: widget.currentThemeMode,
                    activeColor: AppColors.secondaryGold,
                    onChanged: (mode) => widget.onThemeModeChanged(mode!),
                  ),
                  RadioListTile<ThemeMode>(
                    title: Text('Light Mode ☀️', style: AppTypography.titleMedium(isDark: isDark)),
                    value: ThemeMode.light,
                    groupValue: widget.currentThemeMode,
                    activeColor: AppColors.secondaryGold,
                    onChanged: (mode) => widget.onThemeModeChanged(mode!),
                  ),
                  RadioListTile<ThemeMode>(
                    title: Text('Dark Mode 🌙', style: AppTypography.titleMedium(isDark: isDark)),
                    value: ThemeMode.dark,
                    groupValue: widget.currentThemeMode,
                    activeColor: AppColors.secondaryGold,
                    onChanged: (mode) => widget.onThemeModeChanged(mode!),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Account & Danger Zone
            Text('Account', style: AppTypography.caption(isDark: isDark)),
            const SizedBox(height: 8),
            SectionCard(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.lock_reset_outlined, color: AppColors.secondaryGold),
                    title: Text('Change Password', style: AppTypography.titleMedium(isDark: isDark)),
                    onTap: _showChangePasswordDialog,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout_outlined, color: AppColors.warning),
                    title: Text('Log Out', style: AppTypography.titleMedium(isDark: isDark).copyWith(color: AppColors.warning)),
                    onTap: () async {
                      final confirm = await ConfirmDialog.show(
                        context,
                        title: 'Log Out',
                        message: 'Are you sure you want to log out?',
                        confirmLabel: 'Log Out',
                        isDestructive: false,
                      );
                      if (confirm == true && mounted) {
                        await context.read<AuthRepository>().logout();
                        context.go('/login');
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.delete_forever_outlined, color: AppColors.error),
                    title: Text('Delete Account', style: AppTypography.titleMedium(isDark: isDark).copyWith(color: AppColors.error)),
                    onTap: _showDeleteAccountDialog,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // App Version Info
            Center(
              child: Text(
                'ResumeCraft v1.0.0 (Build 1)',
                style: AppTypography.caption(isDark: isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
