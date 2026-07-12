import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/notification_data.dart';

/// Bridges communication between Flutter and native Android
/// NotificationListenerService via MethodChannel and EventChannel.
class NotificationBridge {
  static const String _replyChannel = 'com.kangleiinnovations.aireply/reply';
  static const String _eventsChannel = 'com.kangleiinnovations.aireply/events';

  static final NotificationBridge _instance = NotificationBridge._internal();
  factory NotificationBridge() => _instance;
  NotificationBridge._internal();

  final MethodChannel _replyMethodChannel = const MethodChannel(_replyChannel);
  final EventChannel _eventChannel = const EventChannel(_eventsChannel);

  final StreamController<NotificationData> _notificationController =
      StreamController<NotificationData>.broadcast();

  StreamSubscription? _eventSubscription;

  /// Stream of incoming notifications from the native listener
  Stream<NotificationData> get onNotificationReceived =>
      _notificationController.stream;

  /// Initialize the bridge and start listening for native events
  Future<void> init() async {
    try {
      _eventSubscription = _eventChannel
          .receiveBroadcastStream()
          .listen(_handleNativeEvent, onError: (error) {
        debugPrint('EventChannel error: $error');
      });
      debugPrint('NotificationBridge initialized');
    } catch (e) {
      debugPrint('NotificationBridge init error: $e');
    }
  }

  /// Handle incoming events from native side
  void _handleNativeEvent(dynamic event) {
    if (event is Map) {
      try {
        final notification = NotificationData(
          key: event['key'] as String? ?? '',
          packageName: event['packageName'] as String? ?? '',
          appName: event['appName'] as String? ?? '',
          sender: event['sender'] as String? ?? '',
          message: event['message'] as String? ?? '',
          timestamp: int.tryParse(event['timestamp']?.toString() ?? '0') ?? 0,
          conversationTitle: event['conversationTitle'] as String? ?? '',
          hasDirectReply: event['hasDirectReply']?.toString() == 'true',
          remoteInputKey: event['remoteInputKey'] as String? ?? '',
        );
        _notificationController.add(notification);
        debugPrint('Notification received via bridge: ${notification.sender} - ${notification.message}');
      } catch (e) {
        debugPrint('Error parsing notification event: $e');
      }
    }
  }

  /// Send a reply to a notification via native RemoteInput
  Future<bool> sendReply({
    required String key,
    required String replyText,
  }) async {
    try {
      final result = await _replyMethodChannel.invokeMethod<bool>('sendReply', {
        'key': key,
        'replyText': replyText,
      });
      debugPrint('Reply sent via bridge: $replyText -> $result');
      return result ?? false;
    } catch (e) {
      debugPrint('Error sending reply via bridge: $e');
      return false;
    }
  }

  /// Open Android Notification Listener Settings so the user can grant
  /// the app permission to read notifications.
  Future<bool> openNotificationListenerSettings() async {
    try {
      await _replyMethodChannel.invokeMethod<void>(
        'openNotificationListenerSettings',
      );
      return true;
    } catch (e) {
      debugPrint('Error opening notification listener settings: $e');
      return false;
    }
  }

  /// Open Android Battery Optimization Settings so the user can
  /// disable battery optimization for the app.
  Future<bool> openBatteryOptimizationSettings() async {
    try {
      await _replyMethodChannel.invokeMethod<void>(
        'openBatteryOptimizationSettings',
      );
      return true;
    } catch (e) {
      debugPrint('Error opening battery optimization settings: $e');
      return false;
    }
  }

  /// Start the background foreground service
  Future<bool> startService() async {
    try {
      await _replyMethodChannel.invokeMethod<void>('startService');
      return true;
    } catch (e) {
      debugPrint('Error starting service: $e');
      return false;
    }
  }

  /// Stop the background foreground service
  Future<bool> stopService() async {
    try {
      await _replyMethodChannel.invokeMethod<void>('stopService');
      return true;
    } catch (e) {
      debugPrint('Error stopping service: $e');
      return false;
    }
  }

  /// Dismiss a notification from the notification shade
  Future<bool> dismissNotification(String key) async {
    try {
      final result = await _replyMethodChannel.invokeMethod<bool>(
        'dismissNotification',
        {'key': key},
      );
      return result ?? false;
    } catch (e) {
      debugPrint('Error dismissing notification: $e');
      return false;
    }
  }

  /// Clean up resources
  void dispose() {
    _eventSubscription?.cancel();
    _notificationController.close();
  }
}
