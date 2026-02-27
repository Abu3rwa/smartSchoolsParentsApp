import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../../../firebase_options.dart';
import 'parent_local_notification_service.dart';
import '../../auth/application/parent_session_controller.dart';
import '../../messages/application/parent_messages_notifier.dart';
import '../../updates/application/updates_notifier.dart';

class ParentPushBootstrapService {
  static const Duration _deviceTokenResyncInterval = Duration(minutes: 5);

  bool _initialized = false;
  Timer? _deviceTokenResyncTimer;
  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _foregroundMessageSubscription;
  StreamSubscription<RemoteMessage>? _openedAppMessageSubscription;
  final ParentLocalNotificationService _localNotificationService =
      ParentLocalNotificationService();

  Future<void> initialize({
    required ParentSessionController sessionController,
    required ParentMessagesNotifier messagesNotifier,
    required UpdatesNotifier updatesNotifier,
    GoRouter? router,
  }) async {
    if (_initialized) return;
    _initialized = true;

    final firebaseReady = await _tryInitializeFirebase();
    if (!firebaseReady) return;

    final messaging = FirebaseMessaging.instance;
    await _localNotificationService.initialize();
    await _requestPermissionIfNeeded(messaging);
    // Request local notification permission on Android 13+
    await _localNotificationService.requestNotificationPermission();
    await _configureForegroundPresentation(messaging);
    await _syncCurrentDeviceToken(sessionController, messaging);
    await sessionController.syncPushDeviceRegistration();
    _startPeriodicDeviceTokenResync(sessionController, messaging);

    _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = messaging.onTokenRefresh.listen((token) {
      if (kDebugMode) {
        debugPrint('FCM token refreshed: $token');
      }
      unawaited(sessionController.updatePushDeviceToken(token));
    });

    _openedAppMessageSubscription?.cancel();
    _openedAppMessageSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      (message) {
        _handleIncomingMessage(
          message: message,
          messagesNotifier: messagesNotifier,
          updatesNotifier: updatesNotifier,
          router: router,
        );
      },
    );

    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleIncomingMessage(
        message: initialMessage,
        messagesNotifier: messagesNotifier,
        updatesNotifier: updatesNotifier,
        router: router,
      );
    }

    _foregroundMessageSubscription?.cancel();
    _foregroundMessageSubscription = FirebaseMessaging.onMessage.listen((
      message,
    ) {
      unawaited(
        _localNotificationService.showNotificationFromRemoteMessage(message),
      );
      _handleIncomingMessage(
        message: message,
        messagesNotifier: messagesNotifier,
        updatesNotifier: updatesNotifier,
      );
    });
  }

  Future<void> dispose() async {
    _deviceTokenResyncTimer?.cancel();
    _deviceTokenResyncTimer = null;
    await _tokenRefreshSubscription?.cancel();
    await _foregroundMessageSubscription?.cancel();
    await _openedAppMessageSubscription?.cancel();
    _tokenRefreshSubscription = null;
    _foregroundMessageSubscription = null;
    _openedAppMessageSubscription = null;
    _initialized = false;
  }

  void _startPeriodicDeviceTokenResync(
    ParentSessionController sessionController,
    FirebaseMessaging messaging,
  ) {
    _deviceTokenResyncTimer?.cancel();
    _deviceTokenResyncTimer = Timer.periodic(_deviceTokenResyncInterval, (_) {
      unawaited(_resyncDeviceToken(sessionController, messaging));
    });
  }

  Future<void> _resyncDeviceToken(
    ParentSessionController sessionController,
    FirebaseMessaging messaging,
  ) async {
    await _syncCurrentDeviceToken(sessionController, messaging);
    await sessionController.syncPushDeviceRegistration();
  }

  Future<void> _syncCurrentDeviceToken(
    ParentSessionController sessionController,
    FirebaseMessaging messaging,
  ) async {
    try {
      // Ensure FCM auto-init is enabled (required after any disable or fresh install)
      await messaging.setAutoInitEnabled(true);

      final token = await messaging.getToken();
      if (kDebugMode) {
        debugPrint('[PushBootstrap] FCM token: $token');
      }

      await sessionController.updatePushDeviceToken(token);
    } catch (e, st) {
      // Keep bootstrap resilient when messaging token is temporarily unavailable.
      debugPrint('[PushBootstrap] ❌ Error syncing device token: $e');
      debugPrint('[PushBootstrap] StackTrace: $st');
    }
  }

  Future<void> _requestPermissionIfNeeded(FirebaseMessaging messaging) async {
    if (kIsWeb) return;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        try {
          await messaging.requestPermission(
            alert: true,
            badge: true,
            sound: true,
            provisional: false,
          );
        } catch (_) {
          // Best-effort permission request.
        }
        return;
      default:
        return;
    }
  }

  Future<void> _configureForegroundPresentation(
    FirebaseMessaging messaging,
  ) async {
    try {
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (_) {
      // Best-effort foreground presentation setup.
    }
  }

  void _handleIncomingMessage({
    required RemoteMessage message,
    required ParentMessagesNotifier messagesNotifier,
    required UpdatesNotifier updatesNotifier,
    GoRouter? router,
  }) {
    final messageType = (message.data['type'] ?? '')
        .toString()
        .trim()
        .toLowerCase();

    if (messageType == 'message') {
      final threadId = (message.data['threadId'] ?? '').toString().trim();
      if (threadId.isNotEmpty && router != null) {
        // Navigate directly to the specific thread
        router.go('/messages/$threadId');
      } else {
        unawaited(messagesNotifier.refresh());
      }
      return;
    }

    if (updatesNotifier.hasLoaded) {
      unawaited(updatesNotifier.refresh());
      return;
    }
    unawaited(updatesNotifier.load());
  }

  Future<bool> _tryInitializeFirebase() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PushBootstrap] Firebase initialization failed: $e');
      }
      return false;
    }
  }
}
