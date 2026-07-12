import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:share_plus/share_plus.dart';
import '../providers/app_providers.dart';
import '../models/log_entry.dart';
import '../data/notification_json.dart';
import '../core/theme.dart';

class LogsScreen extends ConsumerWidget {
  const LogsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(logsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Logs'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload_outlined),
            onPressed: () => _exportLogs(context, ref),
            tooltip: 'Export Logs',
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () => _clearLogs(context, ref),
            tooltip: 'Clear Logs',
          ),
        ],
      ),
      body: logs.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.list_alt_rounded,
                    size: 64,
                    color: isDark ? Colors.grey[600] : Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No logs yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'App activity will be logged here',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey[500] : Colors.grey[400],
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final log = logs[index];
                return _LogTile(log: log, isDark: isDark);
              },
            ),
    );
  }

  void _exportLogs(BuildContext context, WidgetRef ref) async {
    final json = await ref.read(logsProvider.notifier).export();
    final formatted = _formatLogsForExport(json);
    await SharePlus.instance.share(ShareParams(text: formatted));
  }

  String _formatLogsForExport(String json) {
    try {
      final list = jsonDecode(json) as List;
      final sb = StringBuffer();
      sb.writeln('AI Reply - Log Export');
      sb.writeln('Generated: ${DateTime.now().toIso8601String()}');
      sb.writeln('================================');
      sb.writeln();

      for (final item in list) {
        final log = LogEntryJson.fromJson(item as Map<String, dynamic>);
        final time = DateTime.fromMillisecondsSinceEpoch(log.timestamp);
        sb.writeln('[${time.toIso8601String()}] [${log.level}] ${log.message}');
        if (log.details != null) {
          sb.writeln('  Details: ${log.details}');
        }
        if (log.appName != null) {
          sb.writeln('  App: ${log.appName}');
        }
        if (log.sender != null) {
          sb.writeln('  Sender: ${log.sender}');
        }
        sb.writeln('---');
      }
      return sb.toString();
    } catch (e) {
      return json;
    }
  }

  void _clearLogs(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Logs'),
        content: const Text('Are you sure you want to clear all logs?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(logsProvider.notifier).clear();
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  final LogEntry log;
  final bool isDark;

  const _LogTile({required this.log, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final time = DateTime.fromMillisecondsSinceEpoch(log.timestamp);
    final logColor = _getLogColor(log.level);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Card(
        elevation: 0,
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: logColor.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: logColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: logColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            log.level,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: logColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          timeago.format(time),
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? Colors.grey[500]
                                : Colors.grey[500],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark
                                ? Colors.grey[600]
                                : Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      log.message,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    if (log.details != null && log.details!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF2C2C2C)
                              : Colors.grey[50],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          log.details!,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? Colors.grey[400]
                                : Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                    if (log.appName != null || log.sender != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (log.appName != null) ...[
                            Icon(Icons.app_registration_rounded,
                                size: 12,
                                color: isDark
                                    ? Colors.grey[500]
                                    : Colors.grey[400]),
                            const SizedBox(width: 4),
                            Text(
                              log.appName!,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.grey[500]
                                    : Colors.grey[400],
                              ),
                            ),
                          ],
                          if (log.sender != null) ...[
                            const SizedBox(width: 12),
                            Icon(Icons.person_rounded,
                                size: 12,
                                color: isDark
                                    ? Colors.grey[500]
                                    : Colors.grey[400]),
                            const SizedBox(width: 4),
                            Text(
                              log.sender!,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.grey[500]
                                    : Colors.grey[400],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getLogColor(String level) {
    switch (level) {
      case 'DEBUG':
        return AppTheme.infoColor;
      case 'INFO':
        return AppTheme.infoColor;
      case 'WARNING':
        return AppTheme.warningColor;
      case 'ERROR':
        return AppTheme.errorColor;
      case 'SUCCESS':
        return AppTheme.successColor;
      default:
        return Colors.grey;
    }
  }
}
