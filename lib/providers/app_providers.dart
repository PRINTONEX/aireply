import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notification_data.dart';
import '../models/app_settings.dart';
import '../models/ai_provider_model.dart';
import '../models/conversation.dart';
import '../models/log_entry.dart';
import '../models/analytics_data.dart';
import '../data/storage_service.dart';
import '../services/ai_service.dart';
import '../services/notification_bridge.dart';
import '../services/reply_engine.dart';

// ─── Service Providers ──────────────────────────────────────────────────

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final aiServiceProvider = Provider<AIService>((ref) {
  return AIService();
});

final notificationBridgeProvider = Provider<NotificationBridge>((ref) {
  return NotificationBridge();
});

final replyEngineProvider = Provider<ReplyEngine>((ref) {
  return ReplyEngine();
});

// ─── Settings Provider ──────────────────────────────────────────────────

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.read(storageServiceProvider));
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  final StorageService _storage;

  SettingsNotifier(this._storage) : super(_storage.getSettings());

  Future<void> update(AppSettings settings) async {
    state = settings;
    await _storage.saveSettings(settings);
  }

  Future<void> toggleDarkMode() async {
    final updated = state.copyWith(isDarkMode: !state.isDarkMode);
    state = updated;
    await _storage.saveSettings(updated);
  }

  Future<void> toggleAutoReply() async {
    final updated = state.copyWith(autoReplyEnabled: !state.autoReplyEnabled);
    state = updated;
    await _storage.saveSettings(updated);
  }

  Future<void> toggleService() async {
    final updated = state.copyWith(serviceEnabled: !state.serviceEnabled);
    state = updated;
    await _storage.saveSettings(updated);
  }

  Future<void> setGlobalPrompt(String prompt) async {
    final updated = state.copyWith(globalPrompt: prompt);
    state = updated;
    await _storage.saveSettings(updated);
  }
}

// ─── Notifications Provider ─────────────────────────────────────────────

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<NotificationData>>(
        (ref) {
  return NotificationsNotifier(ref.read(storageServiceProvider));
});

class NotificationsNotifier extends StateNotifier<List<NotificationData>> {
  final StorageService _storage;
  StreamSubscription? _subscription;

  NotificationsNotifier(this._storage) : super([]) {
    _loadNotifications();
    _listenToNotifications();
  }

  Future<void> _loadNotifications() async {
    state = await _storage.getNotifications(limit: 100);
  }

  void _listenToNotifications() {
    _subscription = NotificationBridge().onNotificationReceived.listen(
      (notification) {
        // Insert at the beginning
        state = [notification, ...state];
        if (state.length > 100) {
          state = state.sublist(0, 100);
        }
        // Trigger auto-reply processing
        ReplyEngine().processNotification(notification);
      },
    );
  }

  Future<void> addNotification(NotificationData notification) async {
    await _storage.addNotification(notification);
    state = await _storage.getNotifications(limit: 100);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

// ─── Conversations Provider ─────────────────────────────────────────────

final conversationsProvider =
    StateNotifierProvider<ConversationsNotifier, List<Conversation>>((ref) {
  return ConversationsNotifier(ref.read(storageServiceProvider));
});

class ConversationsNotifier extends StateNotifier<List<Conversation>> {
  final StorageService _storage;

  ConversationsNotifier(this._storage) : super([]) {
    _load();
  }

  Future<void> _load() async {
    state = await _storage.getConversations();
  }

  Future<void> refresh() async {
    state = await _storage.getConversations();
  }

  Future<void> archive(String id) async {
    final conversations = await _storage.getConversations();
    final idx = conversations.indexWhere((c) => c.id == id);
    if (idx != -1) {
      final updated = conversations[idx].copyWith(isArchived: true);
      await _storage.upsertConversation(updated);
      state = await _storage.getConversations();
    }
  }

  Future<void> delete(String id) async {
    await _storage.deleteConversation(id);
    state = await _storage.getConversations();
  }
}

// ─── AI Providers Provider ──────────────────────────────────────────────

final aiProvidersProvider =
    StateNotifierProvider<AIProvidersNotifier, List<AIProviderModel>>((ref) {
  return AIProvidersNotifier(ref.read(storageServiceProvider));
});

class AIProvidersNotifier extends StateNotifier<List<AIProviderModel>> {
  final StorageService _storage;

  AIProvidersNotifier(this._storage) : super([]) {
    _load();
  }

  Future<void> _load() async {
    state = await _storage.getProviders();
  }

  Future<void> refresh() async {
    state = await _storage.getProviders();
  }

  Future<void> saveProvider(AIProviderModel provider) async {
    await _storage.saveProvider(provider);
    state = await _storage.getProviders();
  }

  Future<void> deleteProvider(String id) async {
    await _storage.deleteProvider(id);
    state = await _storage.getProviders();
  }

  Future<void> toggleProvider(String id) async {
    final providers = await _storage.getProviders();
    final idx = providers.indexWhere((p) => p.id == id);
    if (idx != -1) {
      final updated = providers[idx].copyWith(isEnabled: !providers[idx].isEnabled);
      await _storage.saveProvider(updated);
      state = await _storage.getProviders();
    }
  }

  Future<bool> testProvider(AIProviderModel provider) async {
    return await AIService().testConnection(provider);
  }
}

// ─── Logs Provider ──────────────────────────────────────────────────────

final logsProvider = StateNotifierProvider<LogsNotifier, List<LogEntry>>((ref) {
  return LogsNotifier(ref.read(storageServiceProvider));
});

class LogsNotifier extends StateNotifier<List<LogEntry>> {
  final StorageService _storage;

  LogsNotifier(this._storage) : super([]) {
    _load();
  }

  Future<void> _load() async {
    state = await _storage.getLogs(limit: 200);
  }

  Future<void> refresh() async {
    state = await _storage.getLogs(limit: 200);
  }

  Future<void> clear() async {
    await _storage.clearLogs();
    state = [];
  }

  Future<String> export() async {
    return await _storage.getExportLogs();
  }
}

// ─── Analytics Provider ──────────────────────────────────────────────────

final analyticsProvider =
    StateNotifierProvider<AnalyticsNotifier, List<AnalyticsData>>((ref) {
  return AnalyticsNotifier(ref.read(storageServiceProvider));
});

class AnalyticsNotifier extends StateNotifier<List<AnalyticsData>> {
  final StorageService _storage;

  AnalyticsNotifier(this._storage) : super([]) {
    _load();
  }

  Future<void> _load() async {
    state = await _storage.getAnalytics();
  }

  Future<void> refresh() async {
    state = await _storage.getAnalytics();
  }

  // Get total messages received
  int get totalMessagesReceived =>
      state.fold(0, (sum, item) => sum + item.messagesReceived);

  // Get total replies sent
  int get totalRepliesSent =>
      state.fold(0, (sum, item) => sum + item.repliesSent);

  // Get total replies failed
  int get totalRepliesFailed =>
      state.fold(0, (sum, item) => sum + item.repliesFailed);

  // Get stats for a period (0=today, 1=this week, 2=this month)
  Map<String, int> getStatsForPeriod(int period) {
    final now = DateTime.now();
    final threshold = DateTime(
      now.year,
      now.month,
      period == 0 ? now.day : (period == 1 ? now.day - 7 : 1),
    ).millisecondsSinceEpoch;

    final filtered =
        state.where((a) => a.date >= threshold).toList();

    return {
      'messagesReceived': filtered.fold(0, (sum, item) => sum + item.messagesReceived),
      'repliesSent': filtered.fold(0, (sum, item) => sum + item.repliesSent),
      'repliesFailed': filtered.fold(0, (sum, item) => sum + item.repliesFailed),
    };
  }
}

// ─── Theme Mode Provider ────────────────────────────────────────────────

final themeModeProvider = Provider<ThemeMode>((ref) {
  final settings = ref.watch(settingsProvider);
  return settings.isDarkMode ? ThemeMode.dark : ThemeMode.light;
});

// ─── Backup Provider ────────────────────────────────────────────────────

final backupProvider = Provider<BackupService>((ref) {
  return BackupService(ref.read(storageServiceProvider));
});

class BackupService {
  final StorageService _storage;

  BackupService(this._storage);

  Future<String> exportBackup() async {
    return await _storage.exportBackup();
  }

  Future<bool> importBackup(String jsonString) async {
    return await _storage.importBackup(jsonString);
  }
}
