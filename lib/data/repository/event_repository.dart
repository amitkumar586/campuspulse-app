import 'package:campus_pulse/data/model/event_model.dart';
import 'package:campus_pulse/data/network/api_config.dart';
import 'package:campus_pulse/data/network/base_api_service.dart';

/// /api/v1/events/*
class EventRepository {
  EventRepository(this._api);

  final BaseApiService _api;

  /// [category] is "Hackathon" | "Workshop" | "Internship"; null or "All" means no filter.
  Future<PageModel<EventModel>> list({
    String? category,
    String? query,
    String? mode,
    String? difficulty,
    String? location,
    String? skill,
    int page = 0,
    int size = 20,
  }) async {
    final data = await _api.get(Endpoints.events, query: {
      if (category != null && category != 'All') 'category': category,
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (mode != null && mode != 'All') 'mode': mode,
      if (difficulty != null && difficulty != 'All') 'difficulty': difficulty,
      if (location != null && location.trim().isNotEmpty) 'location': location.trim(),
      if (skill != null && skill.trim().isNotEmpty) 'skill': skill.trim(),
      'page': page,
      'size': size,
    });
    return PageModel.fromJson(data as Map<String, dynamic>, EventModel.fromJson);
  }

  Future<List<EventModel>> recommended({int limit = 5}) async {
    final data = await _api.get(Endpoints.eventsRecommended, query: {'limit': limit});
    return _list(data);
  }

  Future<List<EventModel>> saved() async {
    final data = await _api.get(Endpoints.eventsSaved);
    return _list(data);
  }

  Future<List<EventModel>> registered() async =>
      _list(await _api.get(Endpoints.eventsRegistered));

  Future<EventModel> register(int id) async => EventModel.fromJson(
      await _api.post(Endpoints.eventRegister(id), null) as Map<String, dynamic>);

  Future<EventModel> cancelRegistration(int id) async => EventModel.fromJson(
      await _api.delete(Endpoints.eventRegister(id)) as Map<String, dynamic>);

  Future<EventModel> markAttended(int id) async => EventModel.fromJson(
      await _api.post(Endpoints.eventAttended(id), null) as Map<String, dynamic>);

  Future<EventModel> get(int id) async {
    final data = await _api.get(Endpoints.event(id));
    return EventModel.fromJson(data as Map<String, dynamic>);
  }

  Future<EventModel> save(int id) async {
    final data = await _api.post(Endpoints.eventSave(id), null);
    return EventModel.fromJson(data as Map<String, dynamic>);
  }

  Future<EventModel> unsave(int id) async {
    final data = await _api.delete(Endpoints.eventSave(id));
    return EventModel.fromJson(data as Map<String, dynamic>);
  }

  /// Admin only (the backend answers 403 for students). There is no UI for this yet.
  Future<EventModel> create({
    required String title,
    required String category,
    required String mode,
    required DateTime deadline,
    String? description,
    List<String> tags = const [],
  }) async {
    final data = await _api.post(Endpoints.events, {
      'title': title,
      'category': category,
      'mode': mode,
      'deadline': deadline.toUtc().toIso8601String(),
      'description': ?description,
      'tags': tags,
    });
    return EventModel.fromJson(data as Map<String, dynamic>);
  }

  List<EventModel> _list(dynamic data) => ((data as List?) ?? const [])
      .map((e) => EventModel.fromJson(e as Map<String, dynamic>))
      .toList();
}
