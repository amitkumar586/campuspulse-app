import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:campus_pulse/data/exception/app_exception.dart';
import 'package:campus_pulse/data/network/api_config.dart';
import 'package:campus_pulse/data/network/base_api_service.dart';
import 'package:campus_pulse/data/storage/token_storage.dart';
import 'package:http/http.dart' as http;

/// `http` implementation of [BaseApiService].
///
/// - Adds the Bearer access token to authenticated calls.
/// - On a 401 it exchanges the refresh token for a new pair and retries once.
///   Refresh tokens rotate (each is single-use), so concurrent refreshes share
///   one in-flight request.
/// - If the session cannot be refreshed the tokens are cleared and
///   [onSessionExpired] fires so the app can return to the login screen.
class NetworkServicesApi implements BaseApiService {
  NetworkServicesApi({
    required this.tokens,
    http.Client? client,
    String? baseUrl,
    this.onSessionExpired,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final TokenStorage tokens;
  final http.Client _client;
  final String _baseUrl;
  void Function()? onSessionExpired;

  Future<bool>? _refreshing;

  @override
  Future<dynamic> get(String url, {Map<String, dynamic>? query, bool auth = true}) =>
      _send('GET', url, query: query, auth: auth);

  @override
  Future<dynamic> post(String url, dynamic data, {bool auth = true}) =>
      _send('POST', url, body: data, auth: auth);

  @override
  Future<dynamic> patch(String url, dynamic data, {bool auth = true}) =>
      _send('PATCH', url, body: data, auth: auth);

  @override
  Future<dynamic> delete(String url, {bool auth = true}) =>
      _send('DELETE', url, auth: auth);

  // ---------------------------------------------------------------------------

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    dynamic body,
    required bool auth,
    bool retried = false,
  }) async {
    final response = await _execute(method, path, query: query, body: body, auth: auth);

    if (response.statusCode == 401 && auth && !retried && tokens.hasSession) {
      if (await _refreshTokens()) {
        return _send(method, path, query: query, body: body, auth: auth, retried: true);
      }
      // Refresh failed: session is gone.
      throw UnauthorizedException('Your session has expired. Please sign in again.');
    }
    return _unwrap(response);
  }

  Future<http.Response> _execute(
    String method,
    String path, {
    Map<String, dynamic>? query,
    dynamic body,
    required bool auth,
  }) async {
    final uri = _uri(path, query);
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (auth && tokens.accessToken != null) 'Authorization': 'Bearer ${tokens.accessToken}',
    };
    final encoded = body == null ? null : jsonEncode(body);

    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (encoded != null) request.body = encoded;
      final streamed = await _client.send(request).timeout(ApiConfig.timeout);
      return await http.Response.fromStream(streamed).timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw RequestTimeoutException();
    } on SocketException {
      throw NoInternetException();
    } on http.ClientException {
      // Thrown instead of SocketException on web and some platforms.
      throw NoInternetException();
    }
  }

  Uri _uri(String path, Map<String, dynamic>? query) {
    final base = Uri.parse(_baseUrl);
    final params = <String, String>{
      if (query != null)
        for (final entry in query.entries)
          if (entry.value != null && '${entry.value}'.isNotEmpty) entry.key: '${entry.value}',
    };
    return base.replace(
      path: '${base.path.endsWith('/') ? base.path.substring(0, base.path.length - 1) : base.path}$path',
      queryParameters: params.isEmpty ? null : params,
    );
  }

  /// Parses the {success, message, data, errors} envelope.
  dynamic _unwrap(http.Response response) {
    Map<String, dynamic>? json;
    if (response.bodyBytes.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic>) json = decoded;
      } catch (_) {
        // Non-JSON body (proxy error page, etc.)
      }
    }

    final status = response.statusCode;
    if (status >= 200 && status < 300) return json?['data'];

    final message = json?['message'] as String?;
    final rawErrors = json?['errors'];
    final errors = rawErrors is Map
        ? rawErrors.map((k, v) => MapEntry('$k', '$v'))
        : const <String, String>{};

    if (status == 401) throw UnauthorizedException(message, errors: errors);
    if (status == 429) {
      throw ApiException(message ?? 'Too many attempts. Please wait a moment and try again.',
          statusCode: status);
    }
    throw ApiException(message, statusCode: status, errors: errors);
  }

  // ---------------------------------------------------------------------------
  // Token refresh

  Future<bool> _refreshTokens() {
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<bool> _doRefresh() async {
    final refreshToken = tokens.refreshToken;
    if (refreshToken == null) return false;
    try {
      final response = await _execute(
        'POST',
        Endpoints.refresh,
        body: {'refreshToken': refreshToken},
        auth: false,
      );
      final data = _unwrap(response);
      if (data is Map<String, dynamic> &&
          data['accessToken'] is String &&
          data['refreshToken'] is String) {
        await tokens.save(
          accessToken: data['accessToken'] as String,
          refreshToken: data['refreshToken'] as String,
        );
        return true;
      }
      await _expireSession();
      return false;
    } on ApiException {
      // The server rejected the refresh token: it's revoked, expired or reused.
      await _expireSession();
      return false;
    }
    // Network errors propagate and keep the tokens, so a flaky connection
    // doesn't sign the user out.
  }

  Future<void> _expireSession() async {
    await tokens.clear();
    onSessionExpired?.call();
  }
}
