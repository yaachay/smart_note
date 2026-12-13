import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:smart_note/firebase_options.dart';

import 'messaging_service.dart';

abstract final class FirebaseInitializer {
  static Future<FirebaseApp>? _initialization;
  static bool _isInitialized = false;

  static bool get isInitialized => _isInitialized;

  static bool get isSupported =>
      kIsWeb ||
      switch (defaultTargetPlatform) {
        TargetPlatform.android ||
        TargetPlatform.iOS ||
        TargetPlatform.macOS ||
        TargetPlatform.windows => true,
        TargetPlatform.linux || TargetPlatform.fuchsia => false,
      };

  static Future<FirebaseApp> initialize() =>
      _initialization ??= _initializeFirebase();

  static Future<FirebaseApp> _initializeFirebase() async {
    final app = Firebase.apps.isEmpty
        ? await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          )
        : Firebase.app();
    if (!kIsWeb && FirebaseMessagingService.isSupported) {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    }
    _isInitialized = true;
    return app;
  }
}
