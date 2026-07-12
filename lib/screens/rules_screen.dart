import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../core/theme.dart';
import '../core/constants.dart';

class RulesScreen extends ConsumerWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto-Reply Rules'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Delay Rule
          _RuleCard(
            icon: Icons.timer_outlined,
            title: 'Reply Delay',
            subtitle: 'Wait before sending auto-reply',
            isDark: isDark,
            trailing: DropdownButton<int>(
              value: settings.defaultDelaySeconds,
              underline: const SizedBox(),
              items: AppConstants.delayOptions.map((sec) {
                return DropdownMenuItem(
                  value: sec,
                  child: Text(
                    sec == 0 ? 'No delay' : '${sec}s',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (v) {
                if (v != null) {
                  ref.read(settingsProvider.notifier).update(
                    settings.copyWith(defaultDelaySeconds: v),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 8),

          // Duplicate Prevention
          _RuleCard(
            icon: Icons.filter_alt_outlined,
            title: 'Prevent Duplicate Replies',
            subtitle: 'Avoid replying to the same message twice',
            isDark: isDark,
            trailing: Switch(
              value: settings.preventDuplicateReplies,
              onChanged: (v) {
                ref.read(settingsProvider.notifier).update(
                  settings.copyWith(preventDuplicateReplies: v),
                );
              },
              activeThumbColor: AppTheme.successColor,
            ),
          ),
          const SizedBox(height: 8),

          // Cooldown
          _RuleCard(
            icon: Icons.timelapse_outlined,
            title: 'Cooldown Period',
            subtitle: 'Wait time between replies to the same contact',
            isDark: isDark,
            trailing: DropdownButton<int>(
              value: settings.cooldownMinutes,
              underline: const SizedBox(),
              items: AppConstants.cooldownOptions.map((min) {
                return DropdownMenuItem(
                  value: min,
                  child: Text(
                    min == 0 ? 'No cooldown' : '$min min',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (v) {
                if (v != null) {
                  ref.read(settingsProvider.notifier).update(
                    settings.copyWith(cooldownMinutes: v),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 8),

          // Ignore Groups
          _RuleCard(
            icon: Icons.group_outlined,
            title: 'Ignore Group Chats',
            subtitle: 'Do not auto-reply to group conversations',
            isDark: isDark,
            trailing: Switch(
              value: settings.ignoreGroups,
              onChanged: (v) {
                ref.read(settingsProvider.notifier).update(
                  settings.copyWith(ignoreGroups: v),
                );
              },
              activeThumbColor: AppTheme.successColor,
            ),
          ),
          const SizedBox(height: 8),

          // Ignore Archived
          _RuleCard(
            icon: Icons.archive_outlined,
            title: 'Ignore Archived Chats',
            subtitle: 'Skip auto-reply for archived conversations',
            isDark: isDark,
            trailing: Switch(
              value: settings.ignoreArchived,
              onChanged: (v) {
                ref.read(settingsProvider.notifier).update(
                  settings.copyWith(ignoreArchived: v),
                );
              },
              activeThumbColor: AppTheme.successColor,
            ),
          ),
          const SizedBox(height: 8),

          // Business Hours
          _BusinessHoursCard(
            settings: settings,
            isDark: isDark,
            onUpdate: (updated) {
              ref.read(settingsProvider.notifier).update(updated);
            },
          ),
          const SizedBox(height: 8),

          // Only Unknown Contacts
          _RuleCard(
            icon: Icons.person_search_outlined,
            title: 'Reply Only to Unknown Contacts',
            subtitle: 'Auto-reply only to contacts not in your address book',
            isDark: isDark,
            trailing: Switch(
              value: settings.onlyUnknownContacts,
              onChanged: (v) {
                ref.read(settingsProvider.notifier).update(
                  settings.copyWith(onlyUnknownContacts: v),
                );
              },
              activeThumbColor: AppTheme.successColor,
            ),
          ),
          const SizedBox(height: 24),

          // Info Section
          Container(
            decoration: AppTheme.cardDecoration(isDark: isDark),
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, color: AppTheme.infoColor, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Rules are evaluated in order before an auto-reply is sent. '
                    'All active rules must pass for the reply to proceed.',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;
  final Widget trailing;

  const _RuleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration(isDark: isDark),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.infoColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _BusinessHoursCard extends StatefulWidget {
  final dynamic settings;
  final bool isDark;
  final Function(dynamic) onUpdate;

  const _BusinessHoursCard({
    required this.settings,
    required this.isDark,
    required this.onUpdate,
  });

  @override
  State<_BusinessHoursCard> createState() => _BusinessHoursCardState();
}

class _BusinessHoursCardState extends State<_BusinessHoursCard> {
  late bool _enabled;
  late TimeOfDay _start;
  late TimeOfDay _end;

  @override
  void initState() {
    super.initState();
    _enabled = widget.settings.businessHoursStart != null;
    _start = _parseTime(widget.settings.businessHoursStart);
    _end = _parseTime(widget.settings.businessHoursEnd);
  }

  TimeOfDay _parseTime(String? time) {
    if (time == null) return const TimeOfDay(hour: 9, minute: 0);
    final parts = time.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts[1]) ?? 0,
    );
  }

  void _update() {
    widget.onUpdate(widget.settings.copyWith(
      businessHoursStart: _enabled
          ? '${_start.hour.toString().padLeft(2, '0')}:${_start.minute.toString().padLeft(2, '0')}'
          : null,
      businessHoursEnd: _enabled
          ? '${_end.hour.toString().padLeft(2, '0')}:${_end.minute.toString().padLeft(2, '0')}'
          : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecoration(isDark: widget.isDark),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule_outlined, color: AppTheme.infoColor, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Business Hours Only',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: widget.isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      'Only auto-reply during specified hours',
                      style: TextStyle(
                        fontSize: 12,
                        color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _enabled,
                onChanged: (v) {
                  setState(() => _enabled = v);
                  _update();
                },
                activeThumbColor: AppTheme.successColor,
              ),
            ],
          ),
          if (_enabled) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: _start,
                      );
                      if (time != null) {
                        setState(() => _start = time);
                        _update();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: widget.isDark
                            ? const Color(0xFF2C2C2C)
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.wb_sunny_outlined,
                              color: AppTheme.warningColor, size: 20),
                          const SizedBox(height: 4),
                          Text(
                            'Start',
                            style: TextStyle(
                              fontSize: 11,
                              color: widget.isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                          ),
                          Text(
                            _start.format(context),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: widget.isDark
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: widget.isDark ? Colors.grey[500] : Colors.grey[400],
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: _end,
                      );
                      if (time != null) {
                        setState(() => _end = time);
                        _update();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: widget.isDark
                            ? const Color(0xFF2C2C2C)
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.nightlight_round,
                              color: AppTheme.infoColor, size: 20),
                          const SizedBox(height: 4),
                          Text(
                            'End',
                            style: TextStyle(
                              fontSize: 11,
                              color: widget.isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                          ),
                          Text(
                            _end.format(context),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: widget.isDark
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
