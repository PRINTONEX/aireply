class NotificationData {
  final String key;
  final String packageName;
  final String appName;
  final String sender;
  final String message;
  final int timestamp;
  final String conversationTitle;
  final bool hasDirectReply;
  final String remoteInputKey;
  bool isRead;
  bool isReplied;
  String? replyText;
  String? replyStatus;

  NotificationData({
    required this.key,
    required this.packageName,
    required this.appName,
    required this.sender,
    required this.message,
    required this.timestamp,
    this.conversationTitle = '',
    this.hasDirectReply = false,
    this.remoteInputKey = '',
    this.isRead = false,
    this.isReplied = false,
    this.replyText,
    this.replyStatus,
  });

  NotificationData copyWith({
    String? key,
    String? packageName,
    String? appName,
    String? sender,
    String? message,
    int? timestamp,
    String? conversationTitle,
    bool? hasDirectReply,
    String? remoteInputKey,
    bool? isRead,
    bool? isReplied,
    String? replyText,
    String? replyStatus,
  }) {
    return NotificationData(
      key: key ?? this.key,
      packageName: packageName ?? this.packageName,
      appName: appName ?? this.appName,
      sender: sender ?? this.sender,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      conversationTitle: conversationTitle ?? this.conversationTitle,
      hasDirectReply: hasDirectReply ?? this.hasDirectReply,
      remoteInputKey: remoteInputKey ?? this.remoteInputKey,
      isRead: isRead ?? this.isRead,
      isReplied: isReplied ?? this.isReplied,
      replyText: replyText ?? this.replyText,
      replyStatus: replyStatus ?? this.replyStatus,
    );
  }
}
