import 'package:campus_pulse/data/model/campus_models.dart';
import 'package:campus_pulse/data/network/api_config.dart';
import 'package:campus_pulse/data/network/base_api_service.dart';

List<T> _list<T>(dynamic data, T Function(Map<String, dynamic>) f) =>
    ((data as List?) ?? const []).map((e) => f(e as Map<String, dynamic>)).toList();

/// Notifications, teams, AI posts, resume and growth endpoints.
class CampusRepository {
  CampusRepository(this._api);
  final BaseApiService _api;

  // ---- notifications ----
  Future<({List<NotificationModel> items, int unread})> notifications({int limit = 50}) async {
    final d = await _api.get(Endpoints.notifications, query: {'limit': limit}) as Map<String, dynamic>;
    return (items: _list(d['items'], NotificationModel.fromJson), unread: (d['unread'] as num?)?.toInt() ?? 0);
  }

  Future<int> unreadCount() async {
    final d = await _api.get(Endpoints.notificationsUnread) as Map<String, dynamic>;
    return (d['unread'] as num?)?.toInt() ?? 0;
  }

  Future<void> markRead(int id) => _api.post(Endpoints.notificationRead(id), null);
  Future<void> markAllRead() => _api.post(Endpoints.notificationsReadAll, null);

  Future<({int devicesReached, bool firebaseEnabled})> testPush() async {
    final d = await _api.post(Endpoints.notificationsTestPush, null) as Map<String, dynamic>;
    return (devicesReached: (d['devicesReached'] as num?)?.toInt() ?? 0, firebaseEnabled: (d['firebaseEnabled'] as bool?) ?? false);
  }

  // ---- teams ----
  Future<List<TeamModel>> teams({int? eventId}) async =>
      _list(await _api.get(Endpoints.teams, query: {'eventId': eventId, 'open': 'true'}), TeamModel.fromJson);
  Future<List<TeamModel>> myTeams() async => _list(await _api.get(Endpoints.teamsMine), TeamModel.fromJson);
  Future<List<TeamModel>> suggestions() async => _list(await _api.get(Endpoints.teamsSuggestions), TeamModel.fromJson);

  Future<TeamModel> createTeam({
    required String name,
    required int eventId,
    required List<String> lookingFor,
    required int maxMembers,
  }) async =>
      TeamModel.fromJson(await _api.post(Endpoints.teams, {
        'name': name,
        'eventId': eventId,
        'lookingFor': lookingFor,
        'maxMembers': maxMembers,
      }) as Map<String, dynamic>);

  Future<TeamModel> join(int id) async =>
      TeamModel.fromJson(await _api.post(Endpoints.teamJoin(id), null) as Map<String, dynamic>);
  Future<List<JoinRequestModel>> requests(int id) async =>
      _list(await _api.get(Endpoints.teamRequests(id)), JoinRequestModel.fromJson);
  Future<void> approve(int id, int req) => _api.post(Endpoints.teamRequestApprove(id, req), null);
  Future<void> reject(int id, int req) => _api.post(Endpoints.teamRequestReject(id, req), null);
  Future<List<TeammateModel>> teammates(int id) async =>
      _list(await _api.get(Endpoints.teamTeammates(id)), TeammateModel.fromJson);
  Future<void> leave(int id) => _api.delete(Endpoints.teamLeave(id));

  // ---- AI posts / resume ----
  Future<PostModel> generatePost({required int eventId, required String tone, String? role, String? notes}) async =>
      PostModel.fromJson(await _api.post(Endpoints.postsGenerate, {
        'eventId': eventId,
        'tone': tone,
        if (role != null && role.trim().isNotEmpty) 'role': role.trim(),
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      }) as Map<String, dynamic>);

  Future<List<PostModel>> posts({String type = 'LINKEDIN'}) async =>
      _list(await _api.get(Endpoints.posts, query: {'type': type}), PostModel.fromJson);

  Future<void> setShared(int id, bool shared) => _api.patch(Endpoints.postShared(id), {'shared': shared});
  Future<void> deletePost(int id) => _api.delete(Endpoints.post(id));

  Future<ResumeModel> resume() async =>
      ResumeModel.fromJson(await _api.get(Endpoints.resume) as Map<String, dynamic>);
  Future<List<PostModel>> generateAchievements({int? eventId}) async =>
      _list(await _api.post(Endpoints.resumeGenerate, {'eventId': ?eventId}), PostModel.fromJson);

  Future<void> addResumeItem({
    required String type,
    required String title,
    String? description,
    required String startDate,
    String? endDate,
  }) =>
      _api.post(Endpoints.resumeItems, {
        'type': type,
        'title': title,
        if (description != null && description.isNotEmpty) 'description': description,
        'startDate': startDate,
        if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
      });
  Future<void> deleteResumeItem(int id) => _api.delete(Endpoints.resumeItem(id));

  Future<GrowthModel> growth() async =>
      GrowthModel.fromJson(await _api.get(Endpoints.growth) as Map<String, dynamic>);

  Future<CertificateModel> checkIn(int eventId, String token) async =>
      CertificateModel.fromJson(await _api.post(Endpoints.eventCheckin(eventId), {'token': token}) as Map<String, dynamic>);
  Future<List<CertificateModel>> certificates() async => _list(await _api.get(Endpoints.certificates), CertificateModel.fromJson);
  Future<SkillGapModel> skillGap() async =>
      SkillGapModel.fromJson(await _api.get(Endpoints.skillGap) as Map<String, dynamic>);

  Future<RoadmapModel> roadmap() async =>
      RoadmapModel.fromJson(await _api.get(Endpoints.roadmap) as Map<String, dynamic>);

  Future<ChatReply> assistantChat(String message, List<Map<String, String>> history) async =>
      ChatReply.fromJson(await _api.post(Endpoints.assistantChat, {
        'message': message,
        if (history.isNotEmpty) 'history': history,
      }) as Map<String, dynamic>);
}
