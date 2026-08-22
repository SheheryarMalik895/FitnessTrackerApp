import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAlhmxv3QqJjIn_ecsGf99pqRbNzrbPdsc',
    appId: '1:634393408186:web:d0da5987862b40c2810883',
    messagingSenderId: '634393408186',
    projectId: 'fitnesstrackapp-d83f7',
    authDomain: 'fitnesstrackapp-d83f7.firebaseapp.com',
    storageBucket: 'fitnesstrackapp-d83f7.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAlhmxv3QqJjIn_ecsGf99pqRbNzrbPdsc',
    appId: '1:634393408186:android:d0da5987862b40c2810883',
    messagingSenderId: '634393408186',
    projectId: 'fitnesstrackapp-d83f7',
    storageBucket: 'fitnesstrackapp-d83f7.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAlhmxv3QqJjIn_ecsGf99pqRbNzrbPdsc',
    appId: '1:634393408186:ios:d0da5987862b40c2810883',
    messagingSenderId: '634393408186',
    projectId: 'fitnesstrackapp-d83f7',
    storageBucket: 'fitnesstrackapp-d83f7.firebasestorage.app',
  );
}
