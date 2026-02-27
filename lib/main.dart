import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'parent/app/parent_app.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Android automatically displays the notification from the FCM `notification`
  // payload when the app is in the background — no need to show a local
  // notification here. Doing so causes a duplicate notification to appear.
  // The local notification service is only used for foreground messages
  // (handled in ParentPushBootstrapService via FirebaseMessaging.onMessage).
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  runApp(const ParentApp());
}
