import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';
import '../models/notification_data.dart';
import '../models/app_settings.dart';
import '../models/conversation.dart';
import '../models/ai_provider_model.dart';
import '../models/log_entry.dart';
import '../models/analytics_data.dart';
import 'notification_json.dart';

/// Storage service for managing all data persistence using Hive.
/// Handles notifications, conversations, providers, settings, logs, and analytics.
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  bool _initialized = false;

  late Box<String> _settingsBoxInstance;
  late Box<String> _analyticsBoxInstance;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    await Hive.openBox<String>('settings');
    await Hive.openBox<String>('analytics');
    _settingsBoxInstance = Hive.box<String>('settings');
    _analyticsBoxInstance = Hive.box<String>('analytics');
    _initialized = true;
    debugPrint('StorageService initialized successfully');
  }

  // ─── Settings ────────────────────────────────────────────────────────

  AppSettings getSettings() {
    final json = _settingsBoxInstance.get('app_settings');
    if (json == null) return AppSettings();
    try {
      return AppSettingsJson.fromJson(jsonDecode(json));
    } catch (e) {
      debugPrint('Error parsing settings: $e');
      return AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _settingsBoxInstance.put('app_settings', jsonEncode(settings.toJson()));
    debugPrint('Settings saved');
  }

  // ─── Notifications ───────────────────────────────────────────────────

  Future<List<NotificationData>> getNotifications({int? limit}) async {
    final json = _settingsBoxInstance.get('notifications_list');
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      var items = list.map((e) => NotificationDataJson.fromJson(e)).toList();
      items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      if (limit != null && items.length > limit) {
        items = items.sublist(0, limit);
      }
      return items;
    } catch (e) {
      debugPrint('Error parsing notifications: $e');
      return [];
    }
  }

  Future<void> addNotification(NotificationData notification) async {
    final notifications = await getNotifications();
    notifications.insert(0, notification);
    if (notifications.length > 1000) {
      notifications.removeRange(1000, notifications.length);
    }
    await _saveNotifications(notifications);
  }

  Future<void> updateNotification(NotificationData notification) async {
    final notifications = await getNotifications();
    final index = notifications.indexWhere((n) => n.key == notification.key);
    if (index != -1) {
      notifications[index] = notification;
      await _saveNotifications(notifications);
    }
  }

  Future<void> _saveNotifications(List<NotificationData> notifications) async {
    final json = jsonEncode(notifications.map((n) => n.toJson()).toList());
    await _settingsBoxInstance.put('notifications_list', json);
  }

  // ─── Conversations ───────────────────────────────────────────────────

  Future<List<Conversation>> getConversations() async {
    final json = _settingsBoxInstance.get('conversations_list');
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      return list.map((e) => ConversationJson.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error parsing conversations: $e');
      return [];
    }
  }

  Future<void> upsertConversation(Conversation conversation) async {
    final conversations = await getConversations();
    final index = conversations.indexWhere((c) => c.id == conversation.id);
    if (index != -1) {
      conversations[index] = conversation;
    } else {
      conversations.insert(0, conversation);
    }
    final json = jsonEncode(conversations.map((c) => c.toJson()).toList());
    await _settingsBoxInstance.put('conversations_list', json);
  }

  Future<void> deleteConversation(String id) async {
    final conversations = await getConversations();
    conversations.removeWhere((c) => c.id == id);
    final json = jsonEncode(conversations.map((c) => c.toJson()).toList());
    await _settingsBoxInstance.put('conversations_list', json);
  }

  // ─── AI Providers ─────────────────────────────────────────────────────

  Future<List<AIProviderModel>> getProviders() async {
    final json = _settingsBoxInstance.get('providers_list');
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      return list.map((e) => AIProviderModelJson.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error parsing providers: $e');
      return [];
    }
  }

  Future<void> saveProvider(AIProviderModel provider) async {
    final providers = await getProviders();
    final index = providers.indexWhere((p) => p.id == provider.id);
    if (index != -1) {
      providers[index] = provider;
    } else {
      providers.add(provider);
    }
    final json = jsonEncode(providers.map((p) => p.toJson()).toList());
    await _settingsBoxInstance.put('providers_list', json);
  }

  Future<void> deleteProvider(String id) async {
    final providers = await getProviders();
    providers.removeWhere((p) => p.id == id);
    final json = jsonEncode(providers.map((p) => p.toJson()).toList());
    await _settingsBoxInstance.put('providers_list', json);
  }

  // ─── Logs ────────────────────────────────────────────────────────────

  Future<List<LogEntry>> getLogs({int? limit}) async {
    final json = _settingsBoxInstance.get('logs_list');
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      var items = list.map((e) => LogEntryJson.fromJson(e)).toList();
      items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      if (limit != null && items.length > limit) {
        items = items.sublist(0, limit);
      }
      return items;
    } catch (e) {
      debugPrint('Error parsing logs: $e');
      return [];
    }
  }

  Future<void> addLog(LogEntry log) async {
    final logs = await getLogs();
    logs.insert(0, log);
    if (logs.length > 500) {
      logs.removeRange(500, logs.length);
    }
    final json = jsonEncode(logs.map((l) => l.toJson()).toList());
    await _settingsBoxInstance.put('logs_list', json);
  }

  Future<void> clearLogs() async {
    await _settingsBoxInstance.put('logs_list', '[]');
  }

  Future<String> getExportLogs() async {
    return _settingsBoxInstance.get('logs_list') ?? '[]';
  }

  // ─── Analytics ────────────────────────────────────────────────────────

  Future<List<AnalyticsData>> getAnalytics() async {
    final json = _analyticsBoxInstance.get('analytics_data');
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      return list.map((e) => AnalyticsDataJson.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error parsing analytics: $e');
      return [];
    }
  }

  Future<void> updateAnalytics(AnalyticsData data) async {
    final analytics = await getAnalytics();
    final index = analytics.indexWhere((a) => a.id == data.id);
    if (index != -1) {
      analytics[index] = data;
    } else {
      analytics.add(data);
    }
    final json = jsonEncode(analytics.map((a) => a.toJson()).toList());
    await _analyticsBoxInstance.put('analytics_data', json);
  }

  // ─── Backup & Restore ────────────────────────────────────────────────

  Future<String> exportBackup() async {
    final data = {
      'settings': _settingsBoxInstance.get('app_settings'),
      'notifications': _settingsBoxInstance.get('notifications_list'),
      'conversations': _settingsBoxInstance.get('conversations_list'),
      'providers': _settingsBoxInstance.get('providers_list'),
      'logs': _settingsBoxInstance.get('logs_list'),
      'analytics': _analyticsBoxInstance.get('analytics_data'),
      'export_date': DateTime.now().toIso8601String(),
      'version': '1.0.0',
    };
    return jsonEncode(data);
  }

  Future<bool> importBackup(String jsonString) async {
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      if (data.containsKey('settings')) {
        await _settingsBoxInstance.put('app_settings', data['settings'] as String);
      }
      if (data.containsKey('notifications')) {
        await _settingsBoxInstance.put('notifications_list', data['notifications'] as String);
      }
      if (data.containsKey('conversations')) {
        await _settingsBoxInstance.put('conversations_list', data['conversations'] as String);
      }
      if (data.containsKey('providers')) {
        await _settingsBoxInstance.put('providers_list', data['providers'] as String);
      }
      if (data.containsKey('logs')) {
        await _settingsBoxInstance.put('logs_list', data['logs'] as String);
      }
      if (data.containsKey('analytics')) {
        await _analyticsBoxInstance.put('analytics_data', data['analytics'] as String);
      }
      return true;
    } catch (e) {
      debugPrint('Error importing backup: $e');
      return false;
    }
  }
}
