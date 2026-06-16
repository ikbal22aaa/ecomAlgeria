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
    apiKey: 'AIzaSyAtKjTTR9QDNpWbNkbZCZIrPtvW5k-iyhg',
    appId: '1:659635700443:web:e09143c3b4110483b282fe',
    messagingSenderId: '659635700443',
    projectId: 'ecomalgeriawebsite',
    authDomain: 'ecomalgeriawebsite.firebaseapp.com',
    storageBucket: 'ecomalgeriawebsite.firebasestorage.app',
    measurementId: 'G-2TNBMJWJ0Q',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCtKv9YWCaUmH6st4ZJXor7XrAAOq8ovqs',
    appId: '1:659635700443:android:6c24fce8dbd5bdc0b282fe',
    messagingSenderId: '659635700443',
    projectId: 'ecomalgeriawebsite',
    storageBucket: 'ecomalgeriawebsite.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDua8gP_WW1hJxPsanaq3yRmmLgdXnQzV8',
    appId: '1:659635700443:ios:278acd477ac75493b282fe',
    messagingSenderId: '659635700443',
    projectId: 'ecomalgeriawebsite',
    storageBucket: 'ecomalgeriawebsite.firebasestorage.app',
    iosBundleId: 'com.ecommerce.ecommerce_algeria_flutter',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDua8gP_WW1hJxPsanaq3yRmmLgdXnQzV8',
    appId: '1:659635700443:ios:278acd477ac75493b282fe',
    messagingSenderId: '659635700443',
    projectId: 'ecomalgeriawebsite',
    storageBucket: 'ecomalgeriawebsite.firebasestorage.app',
    iosBundleId: 'com.ecommerce.ecommerce_algeria_flutter',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAtKjTTR9QDNpWbNkbZCZIrPtvW5k-iyhg',
    appId: '1:659635700443:web:94ea3b45776b72f0b282fe',
    messagingSenderId: '659635700443',
    projectId: 'ecomalgeriawebsite',
    authDomain: 'ecomalgeriawebsite.firebaseapp.com',
    storageBucket: 'ecomalgeriawebsite.firebasestorage.app',
    measurementId: 'G-YGD8RY1B1X',
  );
}
