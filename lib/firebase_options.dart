// File generated manually from the Firebase console config for the
// "wacher" project. Regenerate with the FlutterFire CLI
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
    apiKey: 'AIzaSyBlL9kxJosl0UaWQAaamqFW2EZIWbtzk9w',
    appId: '1:504618938907:web:3f1d45245cc4099adb7ebe',
    messagingSenderId: '504618938907',
    projectId: 'wacher',
    authDomain: 'wacher.firebaseapp.com',
    storageBucket: 'wacher.firebasestorage.app',
    measurementId: 'G-SRNK6FQ8KN',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCBSt6lr_9gQoreIV1FLnOFh1y1wKAsj-Y',
    appId: '1:504618938907:android:f9a0e7bd5e4f1a42db7ebe',
    messagingSenderId: '504618938907',
    projectId: 'wacher',
    storageBucket: 'wacher.firebasestorage.app',
  );
}
