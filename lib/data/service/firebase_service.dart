import 'dart:async';

import 'package:campus_pulse/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Background pushes (app closed): the system tray shows them; nothing to do in Dart.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.android);
}

/// Everything Firebase: email/password, phone OTP and Google sign-in, plus the FCM token.
/// Each sign-in returns a Firebase ID token that AuthRepository.firebaseLogin exchanges with the backend.
class FirebaseService {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// Web client ID from Firebase console > Authentication > Google (needed for Google sign-in).
  /// Pass with: --dart-define=GOOGLE_SERVER_CLIENT_ID=xxxx.apps.googleusercontent.com
  static const _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '427544394823-9oh30j17qole1bdficmm0kgrck2f0d8h.apps.googleusercontent.com',
  );

  String? _verificationId;
  int? _resendToken;
  bool _googleReady = false;

  static Future<void> init() async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.android);
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  // ---- Email / password ----------------------------------------------------------------------

  Future<String> emailSignIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    return (await cred.user!.getIdToken())!;
  }

  Future<String> emailRegister(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    return (await cred.user!.getIdToken())!;
  }

  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email.trim());

  // ---- Phone (OTP) ---------------------------------------------------------------------------

  /// Sends the SMS. [onAutoVerified] fires if Android reads the code automatically (returns the ID token).
  Future<void> sendOtp(
    String phone, {
    required void Function() onCodeSent,
    required void Function(String message) onError,
    required void Function(String idToken) onAutoVerified,
  }) {
    final completer = Completer<void>();
    _auth.verifyPhoneNumber(
      phoneNumber: phone.trim(),
      forceResendingToken: _resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        try {
          final cred = await _auth.signInWithCredential(credential);
          onAutoVerified((await cred.user!.getIdToken())!);
        } catch (e) {
          onError(_message(e));
        }
      },
      verificationFailed: (e) {
        onError(_message(e));
        if (!completer.isCompleted) completer.complete();
      },
      codeSent: (verificationId, resendToken) {
        _verificationId = verificationId;
        _resendToken = resendToken;
        onCodeSent();
        if (!completer.isCompleted) completer.complete();
      },
      codeAutoRetrievalTimeout: (verificationId) => _verificationId = verificationId,
    );
    return completer.future;
  }

  Future<String> verifyOtp(String smsCode) async {
    final id = _verificationId;
    if (id == null) throw FirebaseAuthException(code: 'no-verification', message: 'Request a code first.');
    final cred = await _auth.signInWithCredential(
      PhoneAuthProvider.credential(verificationId: id, smsCode: smsCode.trim()),
    );
    return (await cred.user!.getIdToken())!;
  }

  // ---- Google --------------------------------------------------------------------------------

  Future<String> googleSignIn() async {
    final google = GoogleSignIn.instance;
    if (!_googleReady) {
      await google.initialize(
        serverClientId: _googleServerClientId.isEmpty ? null : _googleServerClientId,
      );
      _googleReady = true;
    }
    final account = await google.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw FirebaseAuthException(code: 'google-no-token', message: 'Google did not return a token.');
    }
    final cred = await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
    return (await cred.user!.getIdToken())!;
  }

  // ---- Sign out ------------------------------------------------------------------------------

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      if (_googleReady) await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }

  // ---- FCM -----------------------------------------------------------------------------------

  /// Asks for notification permission (Android 13+) and returns this device's FCM token, or null.
  Future<String?> fcmToken() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      return await messaging.getToken();
    } catch (_) {
      return null;
    }
  }

  Stream<String> get onTokenRefresh => FirebaseMessaging.instance.onTokenRefresh;

  Future<void> deleteFcmToken() async {
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
  }

  static String _message(Object e) => friendlyError(e);

  /// Readable text for Firebase errors.
  static String friendlyError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'Invalid email or password';
        case 'email-already-in-use':
          return 'An account with this email already exists';
        case 'weak-password':
          return 'Use at least 8 characters';
        case 'invalid-phone-number':
          return 'Enter a valid phone number with country code, e.g. +91...';
        case 'invalid-verification-code':
          return 'That code is not correct';
        case 'too-many-requests':
          return 'Too many attempts. Try again later.';
        case 'network-request-failed':
          return 'No internet connection';
      }
      return e.message ?? 'Sign-in failed';
    }
    if (e is GoogleSignInException) return 'Google sign-in was cancelled or failed';
    return 'Something went wrong. Please try again.';
  }
}
