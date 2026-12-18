import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:campus_pulse/data/exception/app_exception.dart';
import 'package:campus_pulse/data/model/user_model.dart';
import 'package:campus_pulse/data/repository/auth_repository.dart';
import 'package:campus_pulse/data/service/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:google_sign_in/google_sign_in.dart' show GoogleSignInException;

enum AuthStatus {
  /// App just started; the stored session has not been checked yet.
  unknown,
  unauthenticated,

  /// A sign-in / register request is in flight.
  submitting,
  authenticated,
}

class AuthState {
  const AuthState({this.status = AuthStatus.unknown, this.user, this.error});

  final AuthStatus status;
  final UserModel? user;

  /// Last sign-in / register failure, for the login screen to display.
  final String? error;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isSubmitting => status == AuthStatus.submitting;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository, this._firebase) : super(const AuthState());

  final AuthRepository _repository;
  final FirebaseService _firebase;
  StreamSubscription<String>? _tokenRefresh;

  /// A session is stored on the device (it may just be that the server could not be reached).
  bool get hasStoredSession => _repository.hasStoredSession;

  /// Splash: resume a stored session if it is still valid.
  Future<void> restoreSession() async {
    final user = await _repository.restoreSession();
    emit(user == null
        ? const AuthState(status: AuthStatus.unauthenticated)
        : AuthState(status: AuthStatus.authenticated, user: user));
    if (user != null) _syncDeviceToken();
  }

  /// Firebase email sign-in. Accounts created before Firebase fall back to the classic backend login.
  Future<void> signIn({required String email, required String password}) =>
      _authenticate(() async {
        try {
          final idToken = await _firebase.emailSignIn(email, password);
          return _repository.firebaseLogin(idToken: idToken, fcmToken: await _firebase.fcmToken());
        } on FirebaseAuthException catch (e) {
          if (e.code == 'invalid-credential' || e.code == 'user-not-found' || e.code == 'wrong-password') {
            final user = await _repository.login(email: email, password: password);
            _syncDeviceToken();
            return user;
          }
          rethrow;
        }
      });

  /// Registration: creates the Firebase account, then the backend user, sending the FCM token with it.
  Future<void> register({required String email, required String password, String? fullName}) =>
      _authenticate(() async {
        final idToken = await _firebase.emailRegister(email, password);
        return _repository.firebaseLogin(
          idToken: idToken,
          fcmToken: await _firebase.fcmToken(),
          fullName: fullName,
        );
      });

  Future<void> signInWithGoogle() => _authenticate(() async {
        final idToken = await _firebase.googleSignIn();
        return _repository.firebaseLogin(idToken: idToken, fcmToken: await _firebase.fcmToken());
      });

  /// Step 1 of phone sign-in. Returns an error message, or null when the SMS was sent.
  Future<String?> sendPhoneOtp(String phone) async {
    final done = Completer<String?>();
    await _firebase.sendOtp(
      phone,
      onCodeSent: () {
        if (!done.isCompleted) done.complete(null);
      },
      onError: (message) {
        if (!done.isCompleted) done.complete(message);
      },
      onAutoVerified: (idToken) => _authenticate(() async =>
          _repository.firebaseLogin(idToken: idToken, fcmToken: await _firebase.fcmToken())),
    );
    return done.future;
  }

  /// Step 2 of phone sign-in.
  Future<void> verifyPhoneOtp(String code) => _authenticate(() async {
        final idToken = await _firebase.verifyOtp(code);
        return _repository.firebaseLogin(idToken: idToken, fcmToken: await _firebase.fcmToken());
      });

  /// Keeps the backend's copy of this device's FCM token current (token rotation, legacy logins).
  Future<void> _syncDeviceToken() async {
    final token = await _firebase.fcmToken();
    if (token != null) await _repository.registerDevice(token);
    _tokenRefresh ??= _firebase.onTokenRefresh.listen((t) {
      if (state.isAuthenticated) _repository.registerDevice(t);
    });
  }

  Future<void> signOut() async {
    await _repository.logout();
    await _firebase.signOut();
    await _firebase.deleteFcmToken();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  /// Called by the network layer when the refresh token is rejected.
  void sessionExpired() {
    if (state.isAuthenticated) {
      emit(const AuthState(
        status: AuthStatus.unauthenticated,
        error: 'Your session has expired. Please sign in again.',
      ));
    }
  }

  void clearError() {
    if (state.error != null) {
      emit(AuthState(status: state.status, user: state.user));
    }
  }

  Future<void> _authenticate(Future<UserModel> Function() action) async {
    if (state.isSubmitting) return;
    emit(const AuthState(status: AuthStatus.submitting));
    try {
      final user = await action();
      emit(AuthState(status: AuthStatus.authenticated, user: user));
      _syncDeviceToken();
    } on AppException catch (e) {
      emit(AuthState(status: AuthStatus.unauthenticated, error: e.displayMessage));
    } on FirebaseAuthException catch (e) {
      emit(AuthState(status: AuthStatus.unauthenticated, error: FirebaseService.friendlyError(e)));
    } on GoogleSignInException catch (e) {
      emit(AuthState(status: AuthStatus.unauthenticated, error: FirebaseService.friendlyError(e)));
    } catch (_) {
      emit(const AuthState(
        status: AuthStatus.unauthenticated,
        error: 'Something went wrong. Please try again.',
      ));
    }
  }
}

