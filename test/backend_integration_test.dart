import 'dart:io';

import 'package:campus_pulse/data/exception/app_exception.dart';
import 'package:campus_pulse/data/network/network_services_api.dart';
import 'package:campus_pulse/data/repository/auth_repository.dart';
import 'package:campus_pulse/data/repository/event_repository.dart';
import 'package:campus_pulse/data/repository/user_repository.dart';
import 'package:campus_pulse/data/storage/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs the real repositories against a live backend. Skipped unless a URL is given.
///
/// Start the backend with throw-away data (in-memory H2 + demo events), then:
///   flutter test test/backend_integration_test.dart --dart-define=API_BASE_URL=http://localhost:8081
const _baseUrl = String.fromEnvironment('API_BASE_URL');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // flutter_test replaces HttpClient with one that always answers 400; use the real one.
  HttpOverrides.global = null;

  group('backend integration', skip: _baseUrl.isEmpty ? 'Set --dart-define=API_BASE_URL' : null, () {
    late TokenStorage tokens;
    late AuthRepository auth;
    late UserRepository users;
    late EventRepository events;

    setUp(() async {
      tokens = TokenStorage(); // no secure-storage plugin in tests: stays in memory
      final api = NetworkServicesApi(tokens: tokens, baseUrl: _baseUrl);
      auth = AuthRepository(api, tokens);
      users = UserRepository(api);
      events = EventRepository(api);
    });

    final email = 'flutter.${DateTime.now().microsecondsSinceEpoch}@college.edu';
    const password = 'password123';

    test('health', () async {
      expect(await auth.isServerUp(), isTrue);
    });

    test('register, profile, events, save/unsave, refresh, logout', () async {
      // register
      final user = await auth.register(email: email, password: password);
      expect(user.email, email);
      expect(user.role, 'STUDENT');
      expect(tokens.hasSession, isTrue);

      // duplicate email -> 409 with a message
      await expectLater(
        auth.register(email: email, password: password),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 409)),
      );

      // weak password -> field error
      await expectLater(
        auth.register(email: 'x.${DateTime.now().microsecondsSinceEpoch}@college.edu', password: 'short'),
        throwsA(isA<ApiException>().having((e) => e.displayMessage, 'message', contains('8'))),
      );

      // profile
      final me = await users.getProfile();
      expect(me.id, user.id);
      final updated = await users.updateProfile(
        fullName: 'Flutter Tester',
        program: 'B.Tech CSE',
        studyYear: '3rd Year',
        interests: ['AI', 'Design'],
      );
      expect(updated.fullName, 'Flutter Tester');
      // The server normalizes interests to lowercase.
      expect(updated.interests, ['ai', 'design']);
      expect(updated.programSummary, 'B.Tech CSE | 3rd Year');

      // events
      final page = await events.list();
      expect(page.items, isNotEmpty, reason: 'start the backend with app.seed.demo-data=true');
      final hackathons = await events.list(category: 'Hackathon');
      expect(hackathons.items.every((e) => e.category == 'Hackathon'), isTrue);
      final searched = await events.list(query: page.items.first.title.split(' ').first);
      expect(searched.items, isNotEmpty);
      expect(await events.recommended(limit: 3), isNotNull);

      final first = page.items.first;
      expect((await events.get(first.id)).id, first.id);

      // save / unsave
      final saved = await events.save(first.id);
      expect(saved.saved, isTrue);
      expect((await events.saved()).map((e) => e.id), contains(first.id));
      final unsaved = await events.unsave(first.id);
      expect(unsaved.saved, isFalse);
      expect(await events.saved(), isEmpty);

      // students can't create events
      await expectLater(
        events.create(
          title: 'Nope',
          category: 'Workshop',
          mode: 'Online',
          deadline: DateTime.now().add(const Duration(days: 3)),
        ),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 403)),
      );

      // an expired access token is transparently refreshed
      await tokens.save(accessToken: 'garbage.token.value', refreshToken: tokens.refreshToken!);
      final oldRefresh = tokens.refreshToken;
      expect((await users.getProfile()).id, user.id);
      expect(tokens.refreshToken, isNot(oldRefresh), reason: 'refresh tokens rotate');

      // logout revokes the session
      final refreshBeforeLogout = tokens.refreshToken!;
      await auth.logout();
      expect(tokens.hasSession, isFalse);
      await tokens.save(accessToken: 'garbage.token.value', refreshToken: refreshBeforeLogout);
      expect(await auth.restoreSession(), isNull, reason: 'revoked refresh token must not restore');
    });

    test('login: wrong password then correct password', () async {
      await expectLater(
        auth.login(email: email, password: 'wrong-password'),
        throwsA(isA<UnauthorizedException>()),
      );
      final user = await auth.login(email: email, password: password);
      expect(user.email, email);
      expect((await auth.restoreSession())?.email, email);
    });
  });
}
