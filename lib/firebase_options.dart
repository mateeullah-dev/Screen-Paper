import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD7BU35ew8Q29qnxXqhAWXjFCO1y2iiiRc',
    authDomain: 'screen-paper-1cc41.firebaseapp.com',
    projectId: 'screen-paper-1cc41',
    storageBucket: 'screen-paper-1cc41.firebasestorage.app',
    messagingSenderId: '357912481619',
    appId: '1:357912481619:web:793d0bbe7e2d75301d1ba6',
    measurementId: 'G-QJNX64G3G2',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAdMZelM8furFgZxoMPvmdOxBa5UbfpAN8',
    appId: '1:357912481619:android:b19f23569c2845a21d1ba6',
    messagingSenderId: '357912481619',
    projectId: 'screen-paper-1cc41',
    storageBucket: 'screen-paper-1cc41.firebasestorage.app',
  );

  // TODO: Register iOS app in Firebase Console to get these values
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: '357912481619',
    projectId: 'screen-paper-1cc41',
    storageBucket: 'screen-paper-1cc41.firebasestorage.app',
    iosBundleId: 'YOUR_BUNDLE_ID',
  );
}
