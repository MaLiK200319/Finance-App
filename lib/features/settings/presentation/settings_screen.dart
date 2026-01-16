import 'package:finance/core/services/secure_storage_service.dart';
import 'package:finance/core/theme/app_colors.dart';
import 'package:finance/core/theme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final isDark = themeMode == ThemeMode.dark;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Settings',
          style: theme.appBarTheme.titleTextStyle,
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        iconTheme: theme.appBarTheme.iconTheme,
      ),
      body: ListView(
        children: [
          _buildSectionHeader('General'),
          _buildListTile(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            trailing: Switch(
              value: isDark,
              onChanged: (val) {
                ref
                    .read(themeModeControllerProvider.notifier)
                    .setMode(val ? ThemeMode.dark : ThemeMode.light);
              },
              activeColor: AppColors.primary,
            ),
          ),
          _buildListTile(
            icon: Icons.notifications_none,
            title: 'Notifications',
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: (val) {
                setState(() {
                  _notificationsEnabled = val;
                });
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(val
                        ? 'Notifications enabled'
                        : 'Notifications disabled')));
              },
              activeColor: AppColors.primary,
            ),
          ),
          _buildSectionHeader('Security & AI'),
          _buildListTile(
            icon: Icons.key,
            title: 'Gemini API Key',
            subtitle: 'Stored securely on device',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text(
                      'To update key, please sign out and sign in again.')));
            },
          ),
          _buildListTile(
            icon: Icons.lock_outline,
            title: 'Privacy Policy',
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: theme.cardTheme.color,
                  title:
                      Text('Privacy Policy', style: theme.textTheme.titleLarge),
                  content: Text(
                      'Your data is stored locally on your device. We do not share your personal financial data with third parties. AI features use Google Gemini API with anonymized context.',
                      style: theme.textTheme.bodyMedium),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
          _buildSectionHeader('Account'),
          _buildListTile(
            icon: Icons.logout,
            title: 'Sign Out',
            subtitle: 'Removes API Key from this device',
            iconColor: AppColors.error,
            textColor: AppColors.error,
            onTap: () async {
              await ref.read(secureStorageServiceProvider).clearApiKey();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              "Finance AI v1.0.0\nBuilt with Flutter & Riverpod",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: theme.textTheme.bodySmall?.color?.withOpacity(0.5),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.bodySmall?.color,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    Color? iconColor,
    Color? textColor,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);

    return Container(
      color: theme.cardTheme.color ?? theme.colorScheme.surface,
      child: ListTile(
        leading: Icon(icon,
            color: iconColor ??
                theme.iconTheme.color ??
                theme.textTheme.bodyLarge?.color),
        title: Text(
          title,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w500,
            color: textColor ?? theme.textTheme.bodyLarge?.color,
          ),
        ),
        subtitle: subtitle != null
            ? Text(subtitle,
                style: GoogleFonts.inter(
                    fontSize: 12, color: theme.textTheme.bodyMedium?.color))
            : null,
        trailing: trailing ??
            Icon(Icons.chevron_right,
                size: 18, color: theme.textTheme.bodyMedium?.color),
        onTap: onTap,
      ),
    );
  }
}
