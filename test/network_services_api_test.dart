import 'dart:convert';

import 'package:campus_pulse/data/exception/app_exception.dart';
import 'package:campus_pulse/data/network/network_services_api.dart';
import 'package:campus_pulse/data/storage/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// In-memory TokenStorage (no platform plugin needed).
class _MemoryTokens extends TokenStorage {
  _MemoryTokens({String? access, String? refresh}) {
    _a = access;
    _r = refresh;
  }

  String? _a;
  String? _r;

  @override
  String? get accessToken => _a;
  @override
  String? get refreshToken => _r;
  @override
  bool get hasSession => _r != null;

  @override
  Future<void> save({required String accessToken, required String refreshToken}) async {
    _a = accessToken;
    _r = refreshToken;
  }

  @override
  Future<void> clear() async {
    _a = null;
    _r = null;
  }
}

http.Response _json(int status, Object body) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    );

Map<String, dynamic> _ok(Object? data) => {'success': true, 'message': 'ok', 'data': data};

void main() {
  test('returns the envelope data and sends the Bearer token', () async {
    String? auth;
    final api = NetworkServicesApi(
      tokens: _MemoryTokens(access: 'A1', refresh: 'R1'),
      baseUrl: 'http://host:8080',
      client: MockClient((request) async {
        auth = request.headers['Authorization'];
        expect(request.url.toString(), 'http://host:8080/api/v1/events?q=ai&page=0');
        return _json(200, _ok({'hello': 'world'}));
      }),
    );

    final data = await api.get('/api/v1/events', query: {'q': 'ai', 'page': 0, 'category': null});
    expect(data, {'hello': 'world'});
    expect(auth, 'Bearer A1');
  });

  test('refreshes once on 401, retries, and stores the rotated tokens', () async {
    final tokens = _MemoryTokens(access: 'old', refresh: 'R1');
    final calls = <String>[];
    final api = NetworkServicesApi(
      tokens: tokens,
      baseUrl: 'http://host',
      client: MockClient((request) async {
        calls.add('${request.method} ${request.url.path} ${request.headers['Authorization'] ?? ''}');
        if (request.url.path == '/api/v1/auth/refresh') {
          expect(jsonDecode(request.body), {'refreshToken': 'R1'});
          return _json(200, _ok({'accessToken': 'new', 'refreshToken': 'R2'}));
        }
        return request.headers['Authorization'] == 'Bearer new'
            ? _json(200, _ok('fine'))
            : _json(401, {'success': false, 'message': 'Authentication required'});
      }),
    );

    expect(await api.get('/api/v1/me'), 'fine');
    expect(tokens.refreshToken, 'R2');
    expect(calls, [
      'GET /api/v1/me Bearer old',
      'POST /api/v1/auth/refresh ',
      'GET /api/v1/me Bearer new',
    ]);
  });

  test('concurrent 401s share a single refresh (tokens rotate, so a second would fail)', () async {
    var refreshCalls = 0;
    final api = NetworkServicesApi(
      tokens: _MemoryTokens(access: 'old', refresh: 'R1'),
      baseUrl: 'http://host',
      client: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/refresh') {
          refreshCalls++;
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return _json(200, _ok({'accessToken': 'new', 'refreshToken': 'R2'}));
        }
        return request.headers['Authorization'] == 'Bearer new'
            ? _json(200, _ok('fine'))
            : _json(401, {'success': false, 'message': 'x'});
      }),
    );

    final results = await Future.wait([api.get('/a'), api.get('/b'), api.get('/c')]);
    expect(results, ['fine', 'fine', 'fine']);
    expect(refreshCalls, 1);
  });

  test('a rejected refresh clears the session and notifies the app', () async {
    final tokens = _MemoryTokens(access: 'old', refresh: 'dead');
    var expired = false;
    final api = NetworkServicesApi(
      tokens: tokens,
      baseUrl: 'http://host',
      onSessionExpired: () => expired = true,
      client: MockClient((request) async =>
          _json(401, {'success': false, 'message': 'Invalid refresh token'})),
    );

    await expectLater(api.get('/api/v1/me'), throwsA(isA<UnauthorizedException>()));
    expect(tokens.hasSession, isFalse);
    expect(expired, isTrue);
  });

  test('a 401 from login (auth: false) is a plain error and does not refresh', () async {
    var refreshed = false;
    final api = NetworkServicesApi(
      tokens: _MemoryTokens(refresh: 'R1'),
      baseUrl: 'http://host',
      client: MockClient((request) async {
        if (request.url.path.endsWith('/refresh')) refreshed = true;
        return _json(401, {'success': false, 'message': 'Invalid email or password'});
      }),
    );

    await expectLater(
      api.post('/api/v1/auth/login', {'email': 'a@b.c', 'password': 'x'}, auth: false),
      throwsA(isA<UnauthorizedException>()
          .having((e) => e.displayMessage, 'message', 'Invalid email or password')),
    );
    expect(refreshed, isFalse);
  });

  test('validation errors surface the field messages', () async {
    final api = NetworkServicesApi(
      tokens: _MemoryTokens(),
      baseUrl: 'http://host',
      client: MockClient((request) async => _json(400, {
            'success': false,
            'message': 'Validation failed',
            'errors': {'password': 'Password must be 8 to 72 characters'},
          })),
    );

    await expectLater(
      api.post('/api/v1/auth/register', {}, auth: false),
      throwsA(isA<ApiException>()
          .having((e) => e.displayMessage, 'message', 'Password must be 8 to 72 characters')),
    );
  });

  test('connection failures become NoInternetException', () async {
    final api = NetworkServicesApi(
      tokens: _MemoryTokens(),
      baseUrl: 'http://host',
      client: MockClient((request) async => throw http.ClientException('refused')),
    );
    await expectLater(api.get('/x', auth: false), throwsA(isA<NoInternetException>()));
  });
}
