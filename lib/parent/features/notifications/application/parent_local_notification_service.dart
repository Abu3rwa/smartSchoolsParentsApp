import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/widgets.dart';

class ParentLocalNotificationService {
  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
        'parent_updates',
        'Parent Updates',
        description: 'Message and update alerts for parents',
        importance: Importance.high,
      );

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        break;
      default:
        return;
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
      macOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    try {
      await _plugin.initialize(settings);
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(_androidChannel);
      _initialized = true;
    } catch (e, st) {
      // Keep push bootstrap resilient if local notification setup fails.
      if (kDebugMode) {
        debugPrint('[LocalNotification] initialize() failed: $e\n$st');
      }
    }
  }

  /// Request notification permission on Android 13+
  /// Returns true if permission was granted
  Future<bool> requestNotificationPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }

    // Ensure the plugin is initialized before requesting permission.
    if (!_initialized) {
      await initialize();
    }
    if (!_initialized) return false;

    try {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidPlugin != null) {
        final granted = await androidPlugin.requestNotificationsPermission();
        if (kDebugMode) {
          debugPrint(
            '[LocalNotification] POST_NOTIFICATIONS permission granted: $granted',
          );
        }
        return granted ?? false;
      }
    } catch (e) {
      // Permission request failed, continue silently
      if (kDebugMode) {
        debugPrint(
          '[LocalNotification] requestNotificationsPermission() failed: $e',
        );
      }
    }
    return false;
  }

  Future<void> showForegroundNotification(RemoteMessage message) async {
    await showNotificationFromRemoteMessage(message);
  }

  Future<void> showNotificationFromRemoteMessage(RemoteMessage message) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (!_initialized) {
      await initialize();
    }
    if (!_initialized) return;

    final title = _resolveTitle(message);
    final body = _resolveBody(message);
    if (title.isEmpty && body.isEmpty) return;

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _androidChannel.id,
        _androidChannel.name,
        channelDescription: _androidChannel.description,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    try {
      await _plugin.show(
        _resolveNotificationId(message),
        title.isEmpty ? 'NextGen School' : title,
        body,
        details,
      );
    } catch (_) {
      // Ignore local notification rendering errors.
    }
  }

  String _resolveTitle(RemoteMessage message) {
    final fromNotification = (message.notification?.title ?? '').trim();
    if (fromNotification.isNotEmpty) return fromNotification;
    return (message.data['title'] ?? '').toString().trim();
  }

  String _resolveBody(RemoteMessage message) {
    final fromNotification = (message.notification?.body ?? '').trim();
    if (fromNotification.isNotEmpty) return fromNotification;
    return (message.data['body'] ?? '').toString().trim();
  }

  int _resolveNotificationId(RemoteMessage message) {
    final seed =
        '${message.messageId ?? ''}-${message.sentTime?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch}';
    return seed.hashCode & 0x7fffffff;
  }
}
