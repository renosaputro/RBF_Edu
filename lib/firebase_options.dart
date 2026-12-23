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
    apiKey: 'AIzaSyAWTXBC7IIbXbQST_AS8SvPTWivu3zUm8A',
    appId: '1:392252842842:web:35766d1f1df3305a428963',
    messagingSenderId: '392252842842',
    projectId: 'belajarku-1f32f',
    authDomain: 'belajarku-1f32f.firebaseapp.com',
    storageBucket: 'belajarku-1f32f.firebasestorage.app',
    measurementId: 'G-6DENYX54E3',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyANxQ4OBBIsHD3--_8x8zaJrqf0zd9ImPA',
    appId: '1:392252842842:android:3fcc3df030177ad0428963',
    messagingSenderId: '392252842842',
    projectId: 'belajarku-1f32f',
    storageBucket: 'belajarku-1f32f.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDQA1qJuTGig4zcPs_Zr4Oc95C_LT-_41k',
    appId: '1:392252842842:ios:e85f26fc9fd15c40428963',
    messagingSenderId: '392252842842',
    projectId: 'belajarku-1f32f',
    storageBucket: 'belajarku-1f32f.firebasestorage.app',
    iosBundleId: 'com.example.belajarku',
  );
}
