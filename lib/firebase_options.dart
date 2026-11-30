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
    apiKey: 'AIzaSyB12meAeI6dy1L3Rj-hdVm6j5PKQdeyFQo',
    appId: '1:767977943491:web:40fe6c20e1446513588d76',
    messagingSenderId: '767977943491',
    projectId: 'windenergy-station',
    authDomain: 'windenergy-station.firebaseapp.com',
    storageBucket: 'windenergy-station.firebasestorage.app',
    measurementId: 'G-GF3BS53DGV',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBCblLySSFRObp0pLqSoxPgnr75eDnS1Dc',
    appId: '1:767977943491:android:2b269604100cf1c5588d76',
    messagingSenderId: '767977943491',
    projectId: 'windenergy-station',
    storageBucket: 'windenergy-station.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAb8nSivVzAdCjjXnlcEDweHk_HxMo5qRg',
    appId: '1:767977943491:ios:7c6e4144568c4af2588d76',
    messagingSenderId: '767977943491',
    projectId: 'windenergy-station',
    storageBucket: 'windenergy-station.firebasestorage.app',
    iosBundleId: 'cd.unishabunia.gl.windenergy',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAb8nSivVzAdCjjXnlcEDweHk_HxMo5qRg',
    appId: '1:767977943491:ios:7c6e4144568c4af2588d76',
    messagingSenderId: '767977943491',
    projectId: 'windenergy-station',
    storageBucket: 'windenergy-station.firebasestorage.app',
    iosBundleId: 'cd.unishabunia.gl.windenergy',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyB12meAeI6dy1L3Rj-hdVm6j5PKQdeyFQo',
    appId: '1:767977943491:web:a766e05c47d78223588d76',
    messagingSenderId: '767977943491',
    projectId: 'windenergy-station',
    authDomain: 'windenergy-station.firebaseapp.com',
    storageBucket: 'windenergy-station.firebasestorage.app',
    measurementId: 'G-EPBYQHSYGR',
  );
}
