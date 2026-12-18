import 'package:campus_pulse/data/exception/app_exception.dart';
import 'package:campus_pulse/data/model/user_model.dart';
import 'package:campus_pulse/data/network/api_config.dart';
import 'package:campus_pulse/data/network/base_api_service.dart';
import 'package:campus_pulse/data/storage/token_storage.dart';

/// /api/v1/auth/* and /api/v1/health
class AuthRepository {
  AuthRepository(this._api, this._tokens);

  final BaseApiService _api;
  final TokenStorage _tokens;

  /// Firebase sign-in (email, phone or Google): trade the Firebase ID token for this API's session.
  /// The device's FCM token is sent along so push notifications work from the first login.
  Future<UserModel> firebaseLogin({
    required String idToken,
    String? fcmToken,
    String? fullName,
  }) async {
    final data = await _api.post(
      Endpoints.firebaseLogin,
      {
        'idToken': idToken,
        'platform': 'android',
        if (fcmToken != null) 'fcmToken': fcmToken,
        if (fullName != null && fullName.trim().isNotEmpty) 'fullName': fullName.trim(),
      },
      auth: false,
    );
    return _startSession(data);
  }

  /// Registers (or refreshes) this device's FCM token for the signed-in user.
  Future<void> registerDevice(String fcmToken) async {
    try {
      await _api.post(Endpoints.devices, {'token': fcmToken, 'platform': 'android'});
    } on AppException {
      // Push is best effort; it is retried at the next sign-in or token refresh.
    }
  }

  Future<UserModel> register({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final data = await _api.post(
      Endpoints.register,
      {
        'email': email.trim(),
        'password': password,
        if (fullName != null && fullName.trim().isNotEmpty) 'fullName': fullName.trim(),
      },
      auth: false,
    );
    return _startSession(data);
  }

  Future<UserModel> login({required String email, required String password}) async {
    final data = await _api.post(
      Endpoints.login,
      {'email': email.trim(), 'password': password},
      auth: false,
    );
    return _startSession(data);
  }

  /// Returns the signed-in user if a stored session is still valid, else null.
  /// A dead session is cleared; a network failure leaves the tokens untouched.
  /// True while a refresh token is still stored (it is cleared when the server rejects it).
  bool get hasStoredSession => _tokens.hasSession;

  Future<UserModel?> restoreSession() async {
    if (!_tokens.hasSession) return null;
    try {
      final data = await _api.get(Endpoints.me);
      return UserModel.fromJson(data as Map<String, dynamic>);
    } on UnauthorizedException {
      await _tokens.clear();
      return null;
    } on AppException {
      return null;
    }
  }

  /// Revokes the refresh token on the server (best effort) and forgets it locally.
  Future<void> logout() async {
    final refreshToken = _tokens.refreshToken;
    try {
      if (refreshToken != null) {
        await _api.post(Endpoints.logout, {'refreshToken': refreshToken}, auth: false);
      }
    } on AppException {
      // Offline or already revoked: still sign out locally.
    } finally {
      await _tokens.clear();
    }
  }

  /// True when the backend answers GET /api/v1/health.
  Future<bool> isServerUp() async {
    try {
      final data = await _api.get(Endpoints.health, auth: false);
      return data is Map && data['status'] == 'UP';
    } on AppException {
      return false;
    }
  }

  Future<UserModel> _startSession(dynamic data) async {
    final session = AuthSession.fromJson(data as Map<String, dynamic>);
    await _tokens.save(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
    );
    return session.user;
  }
}
