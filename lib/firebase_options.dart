// lib/firebase_options.dart
// Replace this with your own Firebase options.
//
// To generate this file, run the following command in your terminal:
//   flutterfire configure

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC70e-c8gSZCsmer40QwAeFdwDcE9xj6T4',
    appId: '1:424551286760:web:9842b7b93653791fd8065d',
    messagingSenderId: '424551286760',
    projectId: 'wealth-tracker-app-7baef',
    authDomain: 'wealth-tracker-app-7baef.firebaseapp.com',
    storageBucket: 'wealth-tracker-app-7baef.firebasestorage.app',
    measurementId: 'G-GX8F62XCD1',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC0bPWWZZKuN0grwMgbA0o5QVQpeNd40qw',
    appId: '1:424551286760:android:5be052e28abf733cd8065d',
    messagingSenderId: '424551286760',
    projectId: 'wealth-tracker-app-7baef',
    storageBucket: 'wealth-tracker-app-7baef.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA6UoBo1UMLnWhok5mE3_9DsIR0K3gwFJQ',
    appId: '1:424551286760:ios:688af9f3dc076101d8065d',
    messagingSenderId: '424551286760',
    projectId: 'wealth-tracker-app-7baef',
    storageBucket: 'wealth-tracker-app-7baef.firebasestorage.app',
    iosBundleId: 'com.example.wealthTracker',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyA6UoBo1UMLnWhok5mE3_9DsIR0K3gwFJQ',
    appId: '1:424551286760:ios:688af9f3dc076101d8065d',
    messagingSenderId: '424551286760',
    projectId: 'wealth-tracker-app-7baef',
    storageBucket: 'wealth-tracker-app-7baef.firebasestorage.app',
    iosBundleId: 'com.example.wealthTracker',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyC70e-c8gSZCsmer40QwAeFdwDcE9xj6T4',
    appId: '1:424551286760:web:d1b32c7f25c7e711d8065d',
    messagingSenderId: '424551286760',
    projectId: 'wealth-tracker-app-7baef',
    authDomain: 'wealth-tracker-app-7baef.firebaseapp.com',
    storageBucket: 'wealth-tracker-app-7baef.firebasestorage.app',
    measurementId: 'G-H4ERQVK630',
  );

}