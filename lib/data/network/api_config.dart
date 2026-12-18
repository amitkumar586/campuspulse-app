import 'package:flutter/foundation.dart';

/// Where the CampusPulse backend lives.
///
/// Override at build/run time for a real device or a deployed server:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
class ApiConfig {
  ApiConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    // The Android emulator reaches the host machine through 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  static const Duration timeout = Duration(seconds: 20);
}

/// Every backend route in one place (all under /api/v1).
class Endpoints {
  Endpoints._();

  static const String _v1 = '/api/v1';

  static const String health = '$_v1/health';

  static const String register = '$_v1/auth/register';
  static const String login = '$_v1/auth/login';
  static const String firebaseLogin = '$_v1/auth/firebase';
  static const String devices = '$_v1/devices';
  static const String refresh = '$_v1/auth/refresh';
  static const String logout = '$_v1/auth/logout';

  static const String me = '$_v1/me';

  static const String events = '$_v1/events';
  static const String eventsRecommended = '$_v1/events/recommended';
  static const String eventsSaved = '$_v1/events/saved';
  static String event(int id) => '$_v1/events/$id';
  static String eventSave(int id) => '$_v1/events/$id/save';

  static const String eventsRegistered = '$_v1/events/registered';
  static String eventRegister(int id) => '$_v1/events/$id/register';
  static String eventAttended(int id) => '$_v1/events/$id/attended';

  static const String notifications = '$_v1/notifications';
  static const String notificationsUnread = '$_v1/notifications/unread-count';
  static const String notificationsReadAll = '$_v1/notifications/read-all';
  static const String notificationsTestPush = '$_v1/notifications/test-push';
  static String notificationRead(int id) => '$_v1/notifications/$id/read';

  static const String teams = '$_v1/teams';
  static const String teamsMine = '$_v1/teams/mine';
  static const String teamsSuggestions = '$_v1/teams/suggestions';
  static String teamJoin(int id) => '$_v1/teams/$id/join';
  static String teamRequests(int id) => '$_v1/teams/$id/requests';
  static String teamRequestApprove(int id, int req) => '$_v1/teams/$id/requests/$req/approve';
  static String teamRequestReject(int id, int req) => '$_v1/teams/$id/requests/$req/reject';
  static String teamTeammates(int id) => '$_v1/teams/$id/teammates';
  static String teamLeave(int id) => '$_v1/teams/$id/leave';

  static const String posts = '$_v1/posts';
  static const String postsGenerate = '$_v1/posts/generate';
  static String postShared(int id) => '$_v1/posts/$id/shared';
  static String post(int id) => '$_v1/posts/$id';

  static const String resume = '$_v1/resume';
  static const String resumeGenerate = '$_v1/resume/achievements/generate';
  static const String resumeItems = '$_v1/resume/items';
  static String resumeItem(int id) => '$_v1/resume/items/$id';

  static const String growth = '$_v1/me/growth';
  static String eventCheckin(int id) => '$_v1/events/$id/checkin';
  static const String certificates = '$_v1/certificates';
  static const String skillGap = '$_v1/me/skill-gap';
  static const String roadmap = '$_v1/me/roadmap';
  static const String assistantChat = '$_v1/assistant/chat';
}
