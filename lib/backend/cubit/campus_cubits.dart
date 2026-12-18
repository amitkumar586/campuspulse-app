import 'package:bloc/bloc.dart';
import 'package:campus_pulse/data/exception/app_exception.dart';
import 'package:campus_pulse/data/model/campus_models.dart';
import 'package:campus_pulse/data/repository/campus_repository.dart';

String _msg(Object e) => e is AppException ? e.displayMessage : 'Something went wrong';

// ---------------------------------------------------------------- notifications
class NotificationsState {
  const NotificationsState({this.items = const [], this.unread = 0, this.loading = false, this.error});
  final List<NotificationModel> items;
  final int unread;
  final bool loading;
  final String? error;
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repo) : super(const NotificationsState());
  final CampusRepository _repo;

  Future<void> load() async {
    emit(NotificationsState(items: state.items, unread: state.unread, loading: true));
    try {
      final r = await _repo.notifications();
      emit(NotificationsState(items: r.items, unread: r.unread));
    } on AppException catch (e) {
      emit(NotificationsState(items: state.items, unread: state.unread, error: e.displayMessage));
    }
  }

  Future<void> refreshUnread() async {
    try {
      final n = await _repo.unreadCount();
      emit(NotificationsState(items: state.items, unread: n));
    } on AppException {/* ignore */}
  }

  Future<void> markRead(NotificationModel n) async {
    if (!n.unread) return;
    emit(NotificationsState(
      items: state.items.map((e) => e.id == n.id ? e.asRead() : e).toList(),
      unread: (state.unread - 1).clamp(0, 9999),
    ));
    try {
      await _repo.markRead(n.id);
    } on AppException {/* ignore */}
  }

  Future<void> markAllRead() async {
    emit(NotificationsState(items: state.items.map((e) => e.asRead()).toList(), unread: 0));
    try {
      await _repo.markAllRead();
    } on AppException {/* ignore */}
  }

  Future<String> testPush() async {
    try {
      final r = await _repo.testPush();
      await load();
      if (!r.firebaseEnabled) return 'Push is not enabled on the server yet; an in-app alert was created.';
      return r.devicesReached == 0
          ? 'No registered device found for your account.'
          : 'Test push sent to ${r.devicesReached} device(s).';
    } catch (e) {
      return _msg(e);
    }
  }

  void clear() => emit(const NotificationsState());
}

// ---------------------------------------------------------------- teams
class TeamsState {
  const TeamsState({this.mine = const [], this.suggestions = const [], this.browse = const [], this.loading = false, this.error});
  final List<TeamModel> mine;
  final List<TeamModel> suggestions;
  final List<TeamModel> browse;
  final bool loading;
  final String? error;
}

class TeamsCubit extends Cubit<TeamsState> {
  TeamsCubit(this._repo) : super(const TeamsState());
  final CampusRepository _repo;
  int? _eventId;

  CampusRepository get repo => _repo;

  Future<void> load({int? eventId, bool keepEvent = false}) async {
    if (!keepEvent) _eventId = eventId;
    emit(TeamsState(mine: state.mine, suggestions: state.suggestions, browse: state.browse, loading: true));
    try {
      final r = await Future.wait([_repo.myTeams(), _repo.suggestions(), _repo.teams(eventId: _eventId)]);
      emit(TeamsState(mine: r[0], suggestions: r[1], browse: r[2]));
    } on AppException catch (e) {
      emit(TeamsState(mine: state.mine, suggestions: state.suggestions, browse: state.browse, error: e.displayMessage));
    }
  }

  /// Runs [action], reloads, returns null on success or an error message.
  Future<String?> _do(Future<void> Function() action) async {
    try {
      await action();
      await load(keepEvent: true);
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  Future<String?> create({required String name, required int eventId, required List<String> lookingFor, required int maxMembers}) =>
      _do(() => _repo.createTeam(name: name, eventId: eventId, lookingFor: lookingFor, maxMembers: maxMembers));
  Future<String?> join(int id) => _do(() => _repo.join(id));
  Future<String?> leave(int id) => _do(() => _repo.leave(id));
  Future<String?> approve(int id, int req) => _do(() => _repo.approve(id, req));
  Future<String?> reject(int id, int req) => _do(() => _repo.reject(id, req));

  void clear() => emit(const TeamsState());
}

// ---------------------------------------------------------------- posts + resume
class ContentState {
  const ContentState({this.resume = const ResumeModel(), this.posts = const [], this.loading = false, this.generating = false, this.error});
  final ResumeModel resume;
  final List<PostModel> posts;
  final bool loading;
  final bool generating;
  final String? error;
  ContentState copy({ResumeModel? resume, List<PostModel>? posts, bool? loading, bool? generating, String? error}) =>
      ContentState(
        resume: resume ?? this.resume,
        posts: posts ?? this.posts,
        loading: loading ?? false,
        generating: generating ?? false,
        error: error,
      );
}

class ContentCubit extends Cubit<ContentState> {
  ContentCubit(this._repo) : super(const ContentState());
  final CampusRepository _repo;

  Future<void> load() async {
    emit(state.copy(loading: true));
    try {
      final r = await Future.wait([_repo.resume(), _repo.posts()]);
      emit(state.copy(resume: r[0] as ResumeModel, posts: r[1] as List<PostModel>));
    } on AppException catch (e) {
      emit(state.copy(error: e.displayMessage));
    }
  }

  Future<({PostModel? post, String? error})> generatePost({required int eventId, required String tone, String? role, String? notes}) async {
    emit(state.copy(generating: true));
    try {
      final p = await _repo.generatePost(eventId: eventId, tone: tone, role: role, notes: notes);
      emit(state.copy(posts: [p, ...state.posts]));
      return (post: p, error: null);
    } catch (e) {
      emit(state.copy());
      return (post: null, error: _msg(e));
    }
  }

  Future<void> markShared(PostModel p) async {
    try {
      await _repo.setShared(p.id, true);
    } catch (_) {}
    await load();
  }

  Future<String?> generateAchievements() async {
    emit(state.copy(generating: true));
    try {
      await _repo.generateAchievements();
      await load();
      return null;
    } catch (e) {
      emit(state.copy());
      return _msg(e);
    }
  }

  Future<String?> addItem({required String type, required String title, String? description, required String startDate, String? endDate}) async {
    try {
      await _repo.addResumeItem(type: type, title: title, description: description, startDate: startDate, endDate: endDate);
      await load();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  Future<String?> deleteItem(int id) async {
    try {
      await _repo.deleteResumeItem(id);
      await load();
      return null;
    } catch (e) {
      return _msg(e);
    }
  }

  void clear() => emit(const ContentState());
}

// ---------------------------------------------------------------- growth
class GrowthState {
  const GrowthState({this.growth, this.loading = false, this.error});
  final GrowthModel? growth;
  final bool loading;
  final String? error;
}

class GrowthCubit extends Cubit<GrowthState> {
  GrowthCubit(this._repo) : super(const GrowthState());
  final CampusRepository _repo;

  Future<void> load() async {
    emit(GrowthState(growth: state.growth, loading: true));
    try {
      emit(GrowthState(growth: await _repo.growth()));
    } on AppException catch (e) {
      emit(GrowthState(growth: state.growth, error: e.displayMessage));
    }
  }

  void clear() => emit(const GrowthState());
}

// ---------------------------------------------------------------- certificates
class CertificatesState {
  const CertificatesState({this.items = const [], this.loading = false, this.error});
  final List<CertificateModel> items;
  final bool loading;
  final String? error;
}

class CertificatesCubit extends Cubit<CertificatesState> {
  CertificatesCubit(this._repo) : super(const CertificatesState());
  final CampusRepository _repo;

  Future<void> load() async {
    emit(CertificatesState(items: state.items, loading: true));
    try {
      emit(CertificatesState(items: await _repo.certificates()));
    } on AppException catch (e) {
      emit(CertificatesState(items: state.items, error: e.displayMessage));
    }
  }

  /// Checks in; returns the certificate or an error message.
  Future<({CertificateModel? cert, String? error})> checkIn(int eventId, String token) async {
    try {
      final c = await _repo.checkIn(eventId, token);
      await load();
      return (cert: c, error: null);
    } catch (e) {
      return (cert: null, error: _msg(e));
    }
  }

  void clear() => emit(const CertificatesState());
}

// ---------------------------------------------------------------- skill gap
class SkillGapState {
  const SkillGapState({this.data, this.loading = false, this.error});
  final SkillGapModel? data;
  final bool loading;
  final String? error;
}

class SkillGapCubit extends Cubit<SkillGapState> {
  SkillGapCubit(this._repo) : super(const SkillGapState());
  final CampusRepository _repo;

  Future<void> load() async {
    emit(SkillGapState(data: state.data, loading: true));
    try {
      emit(SkillGapState(data: await _repo.skillGap()));
    } on AppException catch (e) {
      emit(SkillGapState(data: state.data, error: e.displayMessage));
    }
  }

  void clear() => emit(const SkillGapState());
}

// ---------------------------------------------------------------- roadmap
class RoadmapState {
  const RoadmapState({this.data, this.loading = false, this.error});
  final RoadmapModel? data;
  final bool loading;
  final String? error;
}

class RoadmapCubit extends Cubit<RoadmapState> {
  RoadmapCubit(this._repo) : super(const RoadmapState());
  final CampusRepository _repo;

  Future<void> load() async {
    emit(RoadmapState(data: state.data, loading: true));
    try {
      emit(RoadmapState(data: await _repo.roadmap()));
    } on AppException catch (e) {
      emit(RoadmapState(data: state.data, error: e.displayMessage));
    } catch (_) {
      emit(RoadmapState(data: state.data, error: 'Could not plan your path. Please try again.'));
    }
  }

  void clear() => emit(const RoadmapState());
}

// ---------------------------------------------------------------- assistant chat
class ChatMessage {
  const ChatMessage({required this.fromStudent, required this.text, this.ai = false, this.events = const [], this.isError = false, this.retryText});
  final bool fromStudent;
  final String text;
  final bool ai;
  final List<ChatEvent> events;
  final bool isError;
  final String? retryText;
}

class ChatState {
  const ChatState({this.messages = const [], this.waiting = false});
  final List<ChatMessage> messages;
  final bool waiting;
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._repo) : super(const ChatState());
  final CampusRepository _repo;

  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || state.waiting) return;
    // Drop a previous error bubble when retrying.
    final hadError = state.messages.any((m) => m.isError);
    final base = state.messages.where((m) => !m.isError).toList();
    // A retry re-sends the failed question, so drop its earlier copy instead of showing it twice.
    if (hadError && base.isNotEmpty && base.last.fromStudent && base.last.text == text) {
      base.removeLast();
    }
    final history = [
      for (final m in base.where((m) => m.text.isNotEmpty).toList().reversed.take(6).toList().reversed)
        {'role': m.fromStudent ? 'student' : 'assistant', 'text': m.text},
    ];
    emit(ChatState(messages: [...base, ChatMessage(fromStudent: true, text: text)], waiting: true));
    try {
      final r = await _repo.assistantChat(text, history);
      emit(ChatState(messages: [...state.messages, ChatMessage(fromStudent: false, text: r.reply, ai: r.aiGenerated, events: r.events)]));
    } catch (_) {
      emit(ChatState(messages: [
        ...state.messages,
        ChatMessage(fromStudent: false, text: 'I could not reach the server, please try again.', isError: true, retryText: text),
      ]));
    }
  }

  void clear() => emit(const ChatState());
}
