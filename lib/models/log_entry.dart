class LogEntry {
  final String id;
  final int timestamp;
  final String level;
  final String message;
  final String? details;
  final String? appName;
  final String? sender;

  LogEntry({
    required this.id,
    required this.timestamp,
    this.level = 'INFO',
    required this.message,
    this.details,
    this.appName,
    this.sender,
  });
}

class LogLevel {
  static const String debug = 'DEBUG';
  static const String info = 'INFO';
  static const String warning = 'WARNING';
  static const String error = 'ERROR';
  static const String success = 'SUCCESS';
}
