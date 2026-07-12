class Conversation {
  final String id;
  final String appName;
  final String packageName;
  final String contactName;
  final String lastMessage;
  final String lastReply;
  final int lastTimestamp;
  final int messageCount;
  final int replyCount;
  bool isArchived;
  String? customPrompt;

  Conversation({
    required this.id,
    required this.appName,
    required this.packageName,
    required this.contactName,
    this.lastMessage = '',
    this.lastReply = '',
    this.lastTimestamp = 0,
    this.messageCount = 0,
    this.replyCount = 0,
    this.isArchived = false,
    this.customPrompt,
  });

  Conversation copyWith({
    String? id,
    String? appName,
    String? packageName,
    String? contactName,
    String? lastMessage,
    String? lastReply,
    int? lastTimestamp,
    int? messageCount,
    int? replyCount,
    bool? isArchived,
    String? customPrompt,
  }) {
    return Conversation(
      id: id ?? this.id,
      appName: appName ?? this.appName,
      packageName: packageName ?? this.packageName,
      contactName: contactName ?? this.contactName,
      lastMessage: lastMessage ?? this.lastMessage,
      lastReply: lastReply ?? this.lastReply,
      lastTimestamp: lastTimestamp ?? this.lastTimestamp,
      messageCount: messageCount ?? this.messageCount,
      replyCount: replyCount ?? this.replyCount,
      isArchived: isArchived ?? this.isArchived,
      customPrompt: customPrompt ?? this.customPrompt,
    );
  }
}
