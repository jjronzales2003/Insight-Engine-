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
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyABCDEFGHIJKLMNOPQRSTUVWXYZ123456789ABC',
    appId: '1:102861472378185780755:web:5f8a3c2b1d4e5f6a7b8c9d0e',
    messagingSenderId: '102861472378185780755',
    projectId: 'insightengine-ef27e-4c2eb',
    authDomain: 'insightengine-ef27e-4c2eb.firebaseapp.com',
    storageBucket: 'insightengine-ef27e-4c2eb.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyABCDEFGHIJKLMNOPQRSTUVWXYZ123456789ABC',
    appId: '1:102861472378185780755:android:5f8a3c2b1d4e5f6a7b8c9d0e',
    messagingSenderId: '102861472378185780755',
    projectId: 'insightengine-ef27e-4c2eb',
    storageBucket: 'insightengine-ef27e-4c2eb.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyABCDEFGHIJKLMNOPQRSTUVWXYZ123456789ABC',
    appId: '1:102861472378185780755:ios:5f8a3c2b1d4e5f6a7b8c9d0e',
    messagingSenderId: '102861472378185780755',
    projectId: 'insightengine-ef27e-4c2eb',
    storageBucket: 'insightengine-ef27e-4c2eb.appspot.com',
    iosClientId:
        '102861472378185780755-abcdefghijklmnopqrstuvwxyz123456.apps.googleusercontent.com',
    iosBundleId: 'com.example.insightEngineMobile',
  );
}
