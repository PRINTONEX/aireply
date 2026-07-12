class AnalyticsData {
  final String id;
  final int date;
  int messagesReceived;
  int repliesSent;
  int repliesFailed;
  int totalCharactersSaved;

  AnalyticsData({
    required this.id,
    required this.date,
    this.messagesReceived = 0,
    this.repliesSent = 0,
    this.repliesFailed = 0,
    this.totalCharactersSaved = 0,
  });

  AnalyticsData copyWith({
    String? id,
    int? date,
    int? messagesReceived,
    int? repliesSent,
    int? repliesFailed,
    int? totalCharactersSaved,
  }) {
    return AnalyticsData(
      id: id ?? this.id,
      date: date ?? this.date,
      messagesReceived: messagesReceived ?? this.messagesReceived,
      repliesSent: repliesSent ?? this.repliesSent,
      repliesFailed: repliesFailed ?? this.repliesFailed,
      totalCharactersSaved: totalCharactersSaved ?? this.totalCharactersSaved,
    );
  }
}
