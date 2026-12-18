import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Public Firebase client identifiers for the Android app (from google-services.json).
class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBve7lcF4p_dUYoo44dpcEkeOYQTS-QV20',
    appId: '1:427544394823:android:614b2ada578c134f888562',
    messagingSenderId: '427544394823',
    projectId: 'campuspulse-9c1b0',
    storageBucket: 'campuspulse-9c1b0.firebasestorage.app',
  );
}
