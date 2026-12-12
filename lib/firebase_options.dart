import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// iOS-only Firebase options (project: chat-app-b0685).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      return ios;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions are only configured for iOS.',
    );
  }

  static const String iosClientId =
      '362433272635-o22egr22pe6qm0s4bro1cvr972160ss7.apps.googleusercontent.com';

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBtjhQIIkZ4K3QUSXAQumvVsrL8NFJdAEE',
    appId: '1:362433272635:ios:3010afa2300c28096df51e',
    messagingSenderId: '362433272635',
    projectId: 'chat-app-b0685',
    storageBucket: 'chat-app-b0685.firebasestorage.app',
    iosClientId: iosClientId,
    iosBundleId: 'com.example.cite2026',
  );
}
