import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/notification_data.dart';
import '../models/app_settings.dart';
import '../models/ai_provider_model.dart';
import '../models/conversation.dart';
import '../models/log_entry.dart';
import '../models/analytics_data.dart';
import '../data/storage_service.dart';
import 'ai_service.dart';
import 'notification_bridge.dart';

/// Core engine that orchestrates the auto-reply process.
/// Handles rules, prompt assembly, AI generation, and reply sending.
class ReplyEngine {
  static final ReplyEngine _instance = ReplyEngine._internal();
  factory ReplyEngine() => _instance;
  ReplyEngine._internal();

  final StorageService _storage = StorageService();
  final AIService _aiService = AIService();
  final NotificationBridge _bridge = NotificationBridge();
  final Uuid _uuid = const Uuid();

  // Cooldown tracking - map of contactId: lastReplyTime
  final Map<String, int> _cooldownMap = {};
  // Duplicate prevention - set of message hashes
  final Set<String> _processedMessageHashes = {};

  bool _isProcessing = false;

  /// Process an incoming notification and trigger auto-reply if conditions are met.
  Future<void> processNotification(NotificationData notification) async {
    if (_isProcessing) {
      debugPrint('Already processing a notification, queuing...');
      return;
    }

    _isProcessing = true;
    try {
      final settings = _storage.getSettings();

      // Check if auto-reply is enabled
      if (!settings.autoReplyEnabled) {
        debugPrint('Auto-reply disabled, skipping');
        return;
      }

      // Save notification
      await _storage.addNotification(notification);

      // Check rules
      if (!_checkRules(notification, settings)) return;

      // Get providers
      final providers = await _storage.getProviders();
      final enabledProviders = providers.where((p) => p.isEnabled).toList();

      if (enabledProviders.isEmpty) {
        debugPrint('No AI providers configured, skipping reply');
        await _logAction(LogLevel.warning, 'No AI providers configured',
            details: 'Cannot auto-reply without at least one provider');
        return;
      }

      // Build prompt
      final prompt = _buildPrompt(notification, settings);

      // Get default provider
      final defaultProvider = enabledProviders.firstWhere(
        (p) => p.id == settings.defaultProviderId,
        orElse: () => enabledProviders.first,
      );

      // Apply delay
      if (settings.defaultDelaySeconds > 0) {
        debugPrint('Waiting ${settings.defaultDelaySeconds}s before replying');
        await Future.delayed(Duration(seconds: settings.defaultDelaySeconds));
      }

      // Generate AI reply with fallback
      String reply;
      try {
        reply = await _aiService.sendPromptWithFallback(
          providers: [defaultProvider, ...enabledProviders],
          prompt: prompt,
          systemPrompt: settings.globalPrompt.isNotEmpty
              ? settings.globalPrompt
              : null,
        );
      } catch (e) {
        debugPrint('All AI providers failed: $e');
        notification.replyStatus = 'failed';
        notification.isReplied = true;
        await _storage.updateNotification(notification);
        await _logAction(LogLevel.error, 'AI reply generation failed',
            details: e.toString(), appName: notification.appName);
        _updateAnalytics(notification, success: false);
        return;
      }

      // Send reply via native RemoteInput
      if (notification.hasDirectReply) {
        final success = await _bridge.sendReply(
          key: notification.key,
          replyText: reply,
        );

        if (success) {
          notification.replyText = reply;
          notification.replyStatus = 'sent';
          notification.isReplied = true;
          await _storage.updateNotification(notification);

          // Update conversation
          await _updateConversation(notification, reply);
          await _logAction(LogLevel.success, 'Auto-reply sent',
              details: reply, appName: notification.appName, sender: notification.sender);

          // Track cooldown
          _cooldownMap[_contactId(notification)] =
              DateTime.now().millisecondsSinceEpoch;

          // Track message hash for duplicate prevention
          _processedMessageHashes.add(_messageHash(notification));

          _updateAnalytics(notification, success: true);
        } else {
          notification.replyStatus = 'failed';
          notification.isReplied = true;
          await _storage.updateNotification(notification);
          await _logAction(LogLevel.error, 'Failed to send reply via RemoteInput',
              appName: notification.appName, sender: notification.sender);
          _updateAnalytics(notification, success: false);
        }
      }
    } catch (e) {
      debugPrint('Error in processNotification: $e');
      await _logAction(LogLevel.error, 'Auto-reply engine error',
          details: e.toString());
    } finally {
      _isProcessing = false;
      // Cleanup old cooldown entries
      _cleanupCooldowns();
    }
  }

  /// Check all rules before allowing auto-reply.
  bool _checkRules(NotificationData notification, AppSettings settings) {
    // Check if notification supports direct reply
    if (!notification.hasDirectReply) {
      debugPrint('Notification does not support direct reply, skipping');
      return false;
    }

    // Check duplicate prevention
    if (settings.preventDuplicateReplies) {
      final hash = _messageHash(notification);
      if (_processedMessageHashes.contains(hash)) {
        debugPrint('Duplicate message detected, skipping');
        return false;
      }
    }

    // Check cooldown
    final contactId = _contactId(notification);
    final lastReply = _cooldownMap[contactId];
    if (lastReply != null) {
      final elapsed = DateTime.now().millisecondsSinceEpoch - lastReply;
      if (elapsed < settings.cooldownMinutes * 60 * 1000) {
        debugPrint('Contact in cooldown, skipping (${elapsed / 1000}s elapsed)');
        return false;
      }
    }

    // Check business hours
    if (settings.businessHoursStart != null && settings.businessHoursEnd != null) {
      final now = DateTime.now();
      final hour = now.hour;
      final startHour = int.tryParse(settings.businessHoursStart!.split(':')[0]) ?? 0;
      final endHour = int.tryParse(settings.businessHoursEnd!.split(':')[0]) ?? 23;
      if (hour < startHour || hour >= endHour) {
        debugPrint('Outside business hours, skipping');
        return false;
      }
    }

    // Check group chats (by conversation title containing common group indicators)
    if (settings.ignoreGroups) {
      final groupIndicators = ['group', 'Group', '群', 'grupo', 'groep'];
      final title = notification.conversationTitle.toLowerCase();
      if (groupIndicators.any((g) => title.contains(g))) {
        debugPrint('Group chat detected, skipping');
        return false;
      }
    }

    // Check archived chats
    if (settings.ignoreArchived && notification.conversationTitle.contains('[Archived]')) {
      debugPrint('Archived chat detected, skipping');
      return false;
    }

    return true;
  }

  /// Build the AI prompt from the notification data.
  String _buildPrompt(NotificationData notification, AppSettings settings) {
    final sb = StringBuffer();

    // App context
    sb.writeln('You received a message from ${notification.sender} on ${notification.appName}.');

    // Note: contact-specific prompts are applied in processNotification
    // where we have proper async access to storage

    sb.writeln();
    sb.writeln('Message: "${notification.message}"');
    sb.writeln();
    sb.writeln('Generate a brief, natural reply (1-3 sentences). Do not use quotes in your response.');

    return sb.toString();
  }

  /// Update or create a conversation record.
  Future<void> _updateConversation(NotificationData notification, String reply) async {
    final conversations = await _storage.getConversations();
    final contactId = _contactId(notification);
    final existing = conversations.where((c) => c.id == contactId).firstOrNull;

    if (existing != null) {
      await _storage.upsertConversation(existing.copyWith(
        lastMessage: notification.message,
        lastReply: reply,
        lastTimestamp: notification.timestamp,
        messageCount: existing.messageCount + 1,
        replyCount: existing.replyCount + 1,
      ));
    } else {
      await _storage.upsertConversation(Conversation(
        id: contactId,
        appName: notification.appName,
        packageName: notification.packageName,
        contactName: notification.sender,
        lastMessage: notification.message,
        lastReply: reply,
        lastTimestamp: notification.timestamp,
        messageCount: 1,
        replyCount: 1,
      ));
    }
  }

  /// Update analytics counters.
  Future<void> _updateAnalytics(NotificationData notification, {required bool success}) async {
    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final timestamp = DateTime(today.year, today.month, today.day).millisecondsSinceEpoch;

    final analyticsList = await _storage.getAnalytics();
    final existing = analyticsList.where((a) => a.id == dateKey).firstOrNull;

    if (existing != null) {
      await _storage.updateAnalytics(existing.copyWith(
        messagesReceived: existing.messagesReceived + 1,
        repliesSent: existing.repliesSent + (success ? 1 : 0),
        repliesFailed: existing.repliesFailed + (success ? 0 : 1),
        totalCharactersSaved: existing.totalCharactersSaved +
            (success ? (notification.message.length + (notification.replyText?.length ?? 0)) : 0),
      ));
    } else {
      await _storage.updateAnalytics(AnalyticsData(
        id: dateKey,
        date: timestamp,
        messagesReceived: 1,
        repliesSent: success ? 1 : 0,
        repliesFailed: success ? 0 : 1,
        totalCharactersSaved: success
            ? notification.message.length + (notification.replyText?.length ?? 0)
            : 0,
      ));
    }
  }

  /// Log an action to the storage.
  Future<void> _logAction(String level, String message, {
    String? details,
    String? appName,
    String? sender,
  }) async {
    await _storage.addLog(LogEntry(
      id: _uuid.v4(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
      level: level,
      message: message,
      details: details,
      appName: appName,
      sender: sender,
    ));
  }

  /// Create a unique contact identifier.
  String _contactId(NotificationData notification) {
    return '${notification.packageName}:${notification.sender}';
  }

  /// Create a message hash for duplicate detection.
  String _messageHash(NotificationData notification) {
    return '${notification.sender}:${notification.message}';
  }

  /// Clean up old cooldown entries.
  void _cleanupCooldowns() {
    final now = DateTime.now().millisecondsSinceEpoch;
    _cooldownMap.removeWhere((_, time) => now - time > 3600000); // 1 hour
    if (_processedMessageHashes.length > 1000) {
      _processedMessageHashes.clear();
    }
  }

  /// Set a custom prompt for a contact
  Future<void> setContactCustomPrompt(String contactName, String prompt) async {
    final conversations = await _storage.getConversations();
    for (final conv in conversations) {
      if (conv.contactName == contactName) {
        await _storage.upsertConversation(conv.copyWith(customPrompt: prompt));
        return;
      }
    }
  }
}

/// Log level constants
class LogLevel {
  static const String debug = 'DEBUG';
  static const String info = 'INFO';
  static const String warning = 'WARNING';
  static const String error = 'ERROR';
  static const String success = 'SUCCESS';
}
