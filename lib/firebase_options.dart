// File generated manually from the Firebase console config for the
// "makwa-90662" project. Regenerate with the FlutterFire CLI
// (`flutterfire configure`) if platform configs change, or to add iOS/macOS.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for iOS. '
          'Run `flutterfire configure` to add an iOS app to this project.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBj6J4QwBgaK3DQeO5ZSUbg5y4tP4nEKT4',
    appId: '1:590174409114:web:81fb61789228d7f362ea23',
    messagingSenderId: '590174409114',
    projectId: 'makwa-90662',
    authDomain: 'makwa-90662.firebaseapp.com',
    storageBucket: 'makwa-90662.firebasestorage.app',
    measurementId: 'G-GN61G19SH7',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDuuHWgdBScqnDsSgIfVqBER-elvrGjKYg',
    appId: '1:590174409114:android:25ae20c07bfce0bf62ea23',
    messagingSenderId: '590174409114',
    projectId: 'makwa-90662',
    storageBucket: 'makwa-90662.firebasestorage.app',
  );
}
