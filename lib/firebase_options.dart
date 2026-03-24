import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions? get maybeCurrentPlatform {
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
      default:
        return null;
    }
  }

  static FirebaseOptions get currentPlatform {
    final FirebaseOptions? options = maybeCurrentPlatform;
    if (options != null) {
      return options;
    }

    throw UnsupportedError(
      'Firebase has not been configured for this platform.',
    );
  }

  static bool get isConfigured {
    final FirebaseOptions? options = maybeCurrentPlatform;
    if (options == null) {
      return false;
    }

    return !_isPlaceholder(options.apiKey) &&
        !_isPlaceholder(options.appId) &&
        !_isPlaceholder(options.messagingSenderId) &&
        !_isPlaceholder(options.projectId);
  }

  static bool _isPlaceholder(String value) {
    return value.startsWith('REPLACE_WITH_FIREBASE');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDcr94SatM3xhLO8mc1O0OM1W3OA4XXZTc',
    appId: '1:86040217249:web:95358cca65be39b70792e0',
    messagingSenderId: '86040217249',
    projectId: 'studentapp-37358',
    authDomain: 'studentapp-37358.firebaseapp.com',
    storageBucket: 'studentapp-37358.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAlZJ_BKvG7OLq_I8isQT6lH4c2RZligXc',
    appId: '1:86040217249:android:ca6633d8bf45aabc0792e0',
    messagingSenderId: '86040217249',
    projectId: 'studentapp-37358',
    storageBucket: 'studentapp-37358.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBydwV1lgMDGfdDFh-gleTPLl4onFz-zFc',
    appId: '1:86040217249:ios:35a7ae6243a66ccc0792e0',
    messagingSenderId: '86040217249',
    projectId: 'studentapp-37358',
    storageBucket: 'studentapp-37358.firebasestorage.app',
    iosBundleId: 'com.example.campusEventApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBydwV1lgMDGfdDFh-gleTPLl4onFz-zFc',
    appId: '1:86040217249:ios:35a7ae6243a66ccc0792e0',
    messagingSenderId: '86040217249',
    projectId: 'studentapp-37358',
    storageBucket: 'studentapp-37358.firebasestorage.app',
    iosBundleId: 'com.example.campusEventApp',
  );
}
