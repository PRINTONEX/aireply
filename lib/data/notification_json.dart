import '../models/notification_data.dart';
import '../models/app_settings.dart';
import '../models/conversation.dart';
import '../models/ai_provider_model.dart';
import '../models/log_entry.dart';
import '../models/analytics_data.dart';

// ═══════════════════════════════════════════════════════════════════════
// NotificationData
// ═══════════════════════════════════════════════════════════════════════

extension NotificationDataJson on NotificationData {
  Map<String, dynamic> toJson() => {
        'key': key,
        'packageName': packageName,
        'appName': appName,
        'sender': sender,
        'message': message,
        'timestamp': timestamp,
        'conversationTitle': conversationTitle,
        'hasDirectReply': hasDirectReply,
        'remoteInputKey': remoteInputKey,
        'isRead': isRead,
        'isReplied': isReplied,
        'replyText': replyText,
        'replyStatus': replyStatus,
      };

  static NotificationData fromJson(Map<String, dynamic> json) => NotificationData(
        key: json['key'] as String,
        packageName: json['packageName'] as String? ?? '',
        appName: json['appName'] as String? ?? '',
        sender: json['sender'] as String? ?? '',
        message: json['message'] as String? ?? '',
        timestamp: json['timestamp'] as int? ?? 0,
        conversationTitle: json['conversationTitle'] as String? ?? '',
        hasDirectReply: json['hasDirectReply'] as bool? ?? false,
        remoteInputKey: json['remoteInputKey'] as String? ?? '',
        isRead: json['isRead'] as bool? ?? false,
        isReplied: json['isReplied'] as bool? ?? false,
        replyText: json['replyText'] as String?,
        replyStatus: json['replyStatus'] as String?,
      );
}

// ═══════════════════════════════════════════════════════════════════════
// AppSettings
// ═══════════════════════════════════════════════════════════════════════

extension AppSettingsJson on AppSettings {
  Map<String, dynamic> toJson() => {
        'isDarkMode': isDarkMode,
        'serviceEnabled': serviceEnabled,
        'defaultDelaySeconds': defaultDelaySeconds,
        'autoReplyEnabled': autoReplyEnabled,
        'defaultProviderId': defaultProviderId,
        'globalPrompt': globalPrompt,
        'ignoreGroups': ignoreGroups,
        'ignoreArchived': ignoreArchived,
        'onlyUnknownContacts': onlyUnknownContacts,
        'businessHoursStart': businessHoursStart,
        'businessHoursEnd': businessHoursEnd,
        'cooldownMinutes': cooldownMinutes,
        'preventDuplicateReplies': preventDuplicateReplies,
        'selectedLanguage': selectedLanguage,
      };

  static AppSettings fromJson(Map<String, dynamic> json) => AppSettings(
        isDarkMode: json['isDarkMode'] as bool? ?? false,
        serviceEnabled: json['serviceEnabled'] as bool? ?? false,
        defaultDelaySeconds: json['defaultDelaySeconds'] as int? ?? 5,
        autoReplyEnabled: json['autoReplyEnabled'] as bool? ?? true,
        defaultProviderId: json['defaultProviderId'] as String? ?? '',
        globalPrompt: json['globalPrompt'] as String? ?? '',
        ignoreGroups: json['ignoreGroups'] as bool? ?? false,
        ignoreArchived: json['ignoreArchived'] as bool? ?? false,
        onlyUnknownContacts: json['onlyUnknownContacts'] as bool? ?? false,
        businessHoursStart: json['businessHoursStart'] as String?,
        businessHoursEnd: json['businessHoursEnd'] as String?,
        cooldownMinutes: json['cooldownMinutes'] as int? ?? 5,
        preventDuplicateReplies: json['preventDuplicateReplies'] as bool? ?? true,
        selectedLanguage: json['selectedLanguage'] as String?,
      );
}

// ═══════════════════════════════════════════════════════════════════════
// Conversation
// ═══════════════════════════════════════════════════════════════════════

extension ConversationJson on Conversation {
  Map<String, dynamic> toJson() => {
        'id': id,
        'appName': appName,
        'packageName': packageName,
        'contactName': contactName,
        'lastMessage': lastMessage,
        'lastReply': lastReply,
        'lastTimestamp': lastTimestamp,
        'messageCount': messageCount,
        'replyCount': replyCount,
        'isArchived': isArchived,
        'customPrompt': customPrompt,
      };

  static Conversation fromJson(Map<String, dynamic> json) => Conversation(
        id: json['id'] as String,
        appName: json['appName'] as String? ?? '',
        packageName: json['packageName'] as String? ?? '',
        contactName: json['contactName'] as String? ?? '',
        lastMessage: json['lastMessage'] as String? ?? '',
        lastReply: json['lastReply'] as String? ?? '',
        lastTimestamp: json['lastTimestamp'] as int? ?? 0,
        messageCount: json['messageCount'] as int? ?? 0,
        replyCount: json['replyCount'] as int? ?? 0,
        isArchived: json['isArchived'] as bool? ?? false,
        customPrompt: json['customPrompt'] as String?,
      );
}

// ═══════════════════════════════════════════════════════════════════════
// AIProviderModel
// ═══════════════════════════════════════════════════════════════════════

extension AIProviderModelJson on AIProviderModel {
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'apiKey': apiKey,
        'baseUrl': baseUrl,
        'model': model,
        'temperature': temperature,
        'maxTokens': maxTokens,
        'isEnabled': isEnabled,
        'priority': priority,
        'providerType': providerType,
        'createdAt': createdAt.toIso8601String(),
      };

  static AIProviderModel fromJson(Map<String, dynamic> json) => AIProviderModel(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        apiKey: json['apiKey'] as String? ?? '',
        baseUrl: json['baseUrl'] as String? ?? '',
        model: json['model'] as String? ?? '',
        temperature: (json['temperature'] as num?)?.toDouble() ?? 0.7,
        maxTokens: json['maxTokens'] as int? ?? 150,
        isEnabled: json['isEnabled'] as bool? ?? true,
        priority: json['priority'] as int? ?? 0,
        providerType: json['providerType'] as String,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
      );
}

// ═══════════════════════════════════════════════════════════════════════
// LogEntry
// ═══════════════════════════════════════════════════════════════════════

extension LogEntryJson on LogEntry {
  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp,
        'level': level,
        'message': message,
        'details': details,
        'appName': appName,
        'sender': sender,
      };

  static LogEntry fromJson(Map<String, dynamic> json) => LogEntry(
        id: json['id'] as String,
        timestamp: json['timestamp'] as int,
        level: json['level'] as String? ?? 'INFO',
        message: json['message'] as String,
        details: json['details'] as String?,
        appName: json['appName'] as String?,
        sender: json['sender'] as String?,
      );
}

// ═══════════════════════════════════════════════════════════════════════
// AnalyticsData
// ═══════════════════════════════════════════════════════════════════════

extension AnalyticsDataJson on AnalyticsData {
  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'messagesReceived': messagesReceived,
        'repliesSent': repliesSent,
        'repliesFailed': repliesFailed,
        'totalCharactersSaved': totalCharactersSaved,
      };

  static AnalyticsData fromJson(Map<String, dynamic> json) => AnalyticsData(
        id: json['id'] as String,
        date: json['date'] as int,
        messagesReceived: json['messagesReceived'] as int? ?? 0,
        repliesSent: json['repliesSent'] as int? ?? 0,
        repliesFailed: json['repliesFailed'] as int? ?? 0,
        totalCharactersSaved: json['totalCharactersSaved'] as int? ?? 0,
      );
}
