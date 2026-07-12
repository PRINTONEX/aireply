import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../providers/app_providers.dart';
import '../core/theme.dart';
import '../core/constants.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Appearance
          Text(
            'APPEARANCE',
            style: AppTheme.sectionTitle(isDark: isDark),
          ),
          const SizedBox(height: 8),
          _SettingsCard(
            isDark: isDark,
            children: [
              _SettingsTile(
                icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                title: 'Dark Mode',
                subtitle: isDark ? 'Dark theme active' : 'Light theme active',
                isDark: isDark,
                trailing: Switch(
                  value: isDark,
                  onChanged: (_) {
                    ref.read(settingsProvider.notifier).toggleDarkMode();
                  },
                  activeColor: AppTheme.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Service
          Text(
            'SERVICE',
            style: AppTheme.sectionTitle(isDark: isDark),
          ),
          const SizedBox(height: 8),
          _SettingsCard(
            isDark: isDark,
            children: [
              _SettingsTile(
                icon: Icons.notifications_active_rounded,
                title: 'Auto-Reply Service',
                subtitle: settings.serviceEnabled ? 'Service is running' : 'Service is off',
                isDark: isDark,
                trailing: Switch(
                  value: settings.serviceEnabled,
                  onChanged: (v) {
                    ref.read(settingsProvider.notifier).toggleService();
                  },
                  activeColor: AppTheme.successColor,
                ),
              ),
              _SettingsDivider(isDark: isDark),
              _SettingsTile(
                icon: Icons.reply_rounded,
                title: 'Auto-Reply Enabled',
                subtitle: settings.autoReplyEnabled ? 'Active' : 'Paused',
                isDark: isDark,
                trailing: Switch(
                  value: settings.autoReplyEnabled,
                  onChanged: (_) {
                    ref.read(settingsProvider.notifier).toggleAutoReply();
                  },
                  activeColor: AppTheme.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Permissions
          Text(
            'PERMISSIONS',
            style: AppTheme.sectionTitle(isDark: isDark),
          ),
          const SizedBox(height: 8),
          _SettingsCard(
            isDark: isDark,
            children: [
              _SettingsTile(
                icon: Icons.notifications_outlined,
                title: 'Notification Access',
                subtitle: 'Required to read notifications',
                isDark: isDark,
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  // Open notification listener settings
                },
              ),
              _SettingsDivider(isDark: isDark),
              _SettingsTile(
                icon: Icons.battery_std_rounded,
                title: 'Battery Optimization',
                subtitle: 'Disable for reliable background operation',
                isDark: isDark,
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  // Open battery optimization settings
                },
              ),
              _SettingsDivider(isDark: isDark),
              _SettingsTile(
                icon: Icons.power_settings_new_rounded,
                title: 'Foreground Service',
                subtitle: 'Keeps app running in background',
                isDark: isDark,
                trailing: Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Data Management
          Text(
            'DATA MANAGEMENT',
            style: AppTheme.sectionTitle(isDark: isDark),
          ),
          const SizedBox(height: 8),
          _SettingsCard(
            isDark: isDark,
            children: [
              _SettingsTile(
                icon: Icons.backup_rounded,
                title: 'Export Backup',
                subtitle: 'Save all settings and data',
                isDark: isDark,
                trailing: Icon(Icons.download_rounded),
                onTap: () => _exportBackup(context, ref),
              ),
              _SettingsDivider(isDark: isDark),
              _SettingsTile(
                icon: Icons.restore_rounded,
                title: 'Import Backup',
                subtitle: 'Restore from a backup file',
                isDark: isDark,
                trailing: Icon(Icons.upload_rounded),
                onTap: () => _importBackup(context, ref),
              ),
              _SettingsDivider(isDark: isDark),
              _SettingsTile(
                icon: Icons.file_download_rounded,
                title: 'Export Logs',
                subtitle: 'Share logs for debugging',
                isDark: isDark,
                trailing: Icon(Icons.chevron_right),
                onTap: () => _exportLogs(context, ref),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Testing
          Text(
            'TESTING',
            style: AppTheme.sectionTitle(isDark: isDark),
          ),
          const SizedBox(height: 8),
          _SettingsCard(
            isDark: isDark,
            children: [
              _SettingsTile(
                icon: Icons.wifi_tethering_rounded,
                title: 'Test AI Connection',
                subtitle: 'Verify provider connectivity',
                isDark: isDark,
                trailing: Icon(Icons.chevron_right),
                onTap: () => _testAIConnection(context, ref),
              ),
              _SettingsDivider(isDark: isDark),
              _SettingsTile(
                icon: Icons.notification_important_rounded,
                title: 'Test Notification Detection',
                subtitle: 'Check if notifications are being detected',
                isDark: isDark,
                trailing: Icon(Icons.chevron_right),
              ),
              _SettingsDivider(isDark: isDark),
              _SettingsTile(
                icon: Icons.send_rounded,
                title: 'Test Auto-Reply',
                subtitle: 'Send a test reply via RemoteInput',
                isDark: isDark,
                trailing: Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // About
          Text(
            'ABOUT',
            style: AppTheme.sectionTitle(isDark: isDark),
          ),
          const SizedBox(height: 8),
          _SettingsCard(
            isDark: isDark,
            children: [
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                title: 'Version',
                subtitle: AppConstants.appVersion,
                isDark: isDark,
              ),
              _SettingsDivider(isDark: isDark),
              _SettingsTile(
                icon: Icons.description_outlined,
                title: 'Privacy Policy',
                isDark: isDark,
                trailing: Icon(Icons.open_in_new),
              ),
              _SettingsDivider(isDark: isDark),
              _SettingsTile(
                icon: Icons.code_rounded,
                title: 'Open Source Licenses',
                isDark: isDark,
                trailing: Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: AppConstants.appName,
                  applicationVersion: AppConstants.appVersion,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _exportBackup(BuildContext context, WidgetRef ref) async {
    try {
      final backupJson = await ref.read(backupProvider).exportBackup();
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/aireply_backup_${DateTime.now().millisecondsSinceEpoch}.json');
      await file.writeAsString(backupJson);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Backup exported successfully!'),
          backgroundColor: AppTheme.successColor,
          action: SnackBarAction(
            label: 'Share',
            onPressed: () {
              SharePlus.instance.share(ShareParams(text: backupJson));
            },
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Backup failed: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  void _importBackup(BuildContext context, WidgetRef ref) async {
    // Show a dialog to paste backup JSON
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Backup'),
        content: TextField(
          controller: controller,
          maxLines: 10,
          decoration: const InputDecoration(
            hintText: 'Paste backup JSON here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Restore'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final success = await ref.read(backupProvider).importBackup(result);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Backup restored!' : 'Restore failed - invalid backup'),
          backgroundColor: success ? AppTheme.successColor : AppTheme.errorColor,
        ),
      );
      if (success) {
        ref.invalidate(settingsProvider);
        ref.invalidate(aiProvidersProvider);
        ref.invalidate(conversationsProvider);
        ref.invalidate(logsProvider);
        ref.invalidate(analyticsProvider);
      }
    }
  }

  void _exportLogs(BuildContext context, WidgetRef ref) {
    // Navigate to logs screen first, then export from there
    // For now, just show a message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Go to Logs screen to export logs')),
    );
  }

  void _testAIConnection(BuildContext context, WidgetRef ref) async {
    final providers = ref.read(aiProvidersProvider);
    if (providers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No AI providers configured')),
      );
      return;
    }

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: const Text('Testing AI providers...'),
        duration: const Duration(seconds: 30),
      ),
    );

    for (final provider in providers) {
      if (!provider.isEnabled) continue;
      final success = await ref.read(aiProvidersProvider.notifier).testProvider(provider);
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(success
              ? '✓ ${provider.name} connected'
              : '✗ ${provider.name} failed'),
          backgroundColor: success ? AppTheme.successColor : AppTheme.errorColor,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

class _SettingsCard extends StatelessWidget {
  final bool isDark;
  final List<Widget> children;

  const _SettingsCard({required this.isDark, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration(isDark: isDark),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isDark;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.isDark,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppTheme.infoColor),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  final bool isDark;

  const _SettingsDivider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.5,
      indent: 52,
      color: isDark ? Colors.grey[800] : Colors.grey[200],
    );
  }
}
