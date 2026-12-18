import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:campus_pulse/data/exception/app_exception.dart';
import 'package:campus_pulse/data/model/event_model.dart';
import 'package:campus_pulse/data/repository/event_repository.dart';

class EventsState {
  const EventsState({
    this.events = const [],
    this.recommended = const [],
    this.saved = const [],
    this.registered = const [],
    this.loading = false,
    this.recommendedLoading = false,
    this.error,
    this.recommendedError,
  });

  /// Result of the current Events-tab filter.
  final List<EventModel> events;

  /// Home tab "Recommended for you".
  final List<EventModel> recommended;

  /// Everything the user has saved.
  final List<EventModel> saved;

  /// Events the user registered for.
  final List<EventModel> registered;

  final bool loading;
  final bool recommendedLoading;
  final String? error;
  final String? recommendedError;

  EventsState copyWith({
    List<EventModel>? events,
    List<EventModel>? recommended,
    List<EventModel>? saved,
    List<EventModel>? registered,
    bool? loading,
    bool? recommendedLoading,
    String? Function()? error,
    String? Function()? recommendedError,
  }) =>
      EventsState(
        events: events ?? this.events,
        recommended: recommended ?? this.recommended,
        saved: saved ?? this.saved,
        registered: registered ?? this.registered,
        loading: loading ?? this.loading,
        recommendedLoading: recommendedLoading ?? this.recommendedLoading,
        error: error != null ? error() : this.error,
        recommendedError: recommendedError != null ? recommendedError() : this.recommendedError,
      );
}

class EventsCubit extends Cubit<EventsState> {
  EventsCubit(this._repository) : super(const EventsState());

  /// Pseudo-category in the Events tab that shows saved opportunities.
  static const savedCategory = 'Saved';

  final EventRepository _repository;

  // Filter last requested by the Events tab, kept so refreshes reuse it.
  String _category = 'All';
  String _query = '';
  String mode = 'All';
  String difficulty = 'All';
  String location = '';
  String skill = '';

  bool get hasAdvancedFilters => mode != 'All' || difficulty != 'All' || location.isNotEmpty || skill.isNotEmpty;

  Future<void> setFilters({String? mode, String? difficulty, String? location, String? skill}) {
    this.mode = mode ?? this.mode;
    this.difficulty = difficulty ?? this.difficulty;
    this.location = location ?? this.location;
    this.skill = skill ?? this.skill;
    return loadEvents();
  }

  // Ignore answers of requests that were superseded by a newer one.
  int _listRequest = 0;

  /// Loads everything the signed-in user sees. Call after sign-in and on pull-to-refresh.
  Future<void> refreshAll() => Future.wait([loadSaved(), loadRegistered(), loadRecommended(), loadEvents()]);

  Future<void> loadEvents({String? category, String? query}) async {
    _category = category ?? _category;
    _query = query ?? _query;
    final request = ++_listRequest;
    emit(state.copyWith(loading: true, error: () => null));

    try {
      final List<EventModel> events;
      if (_category == savedCategory) {
        final saved = await _repository.saved();
        final q = _query.trim().toLowerCase();
        events = q.isEmpty ? saved : saved.where((e) => e.title.toLowerCase().contains(q)).toList();
      } else {
        events = (await _repository.list(category: _category, query: _query, mode: mode, difficulty: difficulty, location: location, skill: skill, size: 50)).items;
      }
      if (request != _listRequest) return;
      emit(state.copyWith(events: events, loading: false));
    } on AppException catch (e) {
      if (request != _listRequest) return;
      emit(state.copyWith(loading: false, error: () => e.displayMessage));
    }
  }

  Future<void> loadRecommended({int limit = 5}) async {
    emit(state.copyWith(recommendedLoading: true, recommendedError: () => null));
    try {
      final items = await _repository.recommended(limit: limit);
      emit(state.copyWith(recommended: items, recommendedLoading: false));
    } on AppException catch (e) {
      emit(state.copyWith(recommendedLoading: false, recommendedError: () => e.displayMessage));
    }
  }

  Future<void> loadSaved() async {
    // The saved count is shown on Home and Profile, so retry once if the first attempt fails (e.g. a request that
    // raced with the token refresh right after the session was restored).
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final items = await _repository.saved();
        emit(state.copyWith(saved: items));
        return;
      } on AppException catch (e) {
        debugPrint('loadSaved attempt ${attempt + 1} failed: ${e.displayMessage}');
      } catch (e) {
        debugPrint('loadSaved attempt ${attempt + 1} crashed: $e');
      }
      await Future<void>.delayed(const Duration(milliseconds: 800));
    }
  }

  Future<void> loadRegistered() async {
    try {
      // Await first: `state` must be read AFTER the request, or this would overwrite lists that loaded meanwhile.
      final items = await _repository.registered();
      emit(state.copyWith(registered: items));
    } on AppException {/* non-critical */}
  }

  /// Fetches a single event (used when opening from a notification).
  Future<EventModel?> fetch(int id) async {
    try {
      return await _repository.get(id);
    } on AppException {
      return null;
    }
  }

  /// Returns the updated event, or null with [lastError] set.
  String? lastError;
  Future<EventModel?> _mutate(Future<EventModel> Function() action) async {
    try {
      final updated = await action();
      lastError = null;
      _apply(updated);
      loadRegistered();
      return updated;
    } on AppException catch (e) {
      lastError = e.displayMessage;
      return null;
    }
  }

  Future<EventModel?> register(EventModel e) => _mutate(() => _repository.register(e.id));
  Future<EventModel?> cancelRegistration(EventModel e) => _mutate(() => _repository.cancelRegistration(e.id));
  final Set<int> attendedIds = {};
  Future<EventModel?> markAttended(EventModel e) async {
    final r = await _mutate(() => _repository.markAttended(e.id));
    if (r != null) attendedIds.add(e.id);
    return r;
  }

  /// Saves or un-saves [event]. Returns null on success, otherwise a message to show.
  Future<String?> toggleSave(EventModel event) async {
    try {
      final updated = event.saved
          ? await _repository.unsave(event.id)
          : await _repository.save(event.id);
      _apply(updated);
      return null;
    } on AppException catch (e) {
      return e.displayMessage;
    }
  }

  /// Sign-out: drop everything belonging to the previous user.
  void reset() {
    _listRequest++;
    _category = 'All';
    _query = '';
    mode = 'All';
    difficulty = 'All';
    location = '';
    skill = '';
    emit(const EventsState());
  }

  /// Replaces [updated] everywhere it appears and syncs the saved list.
  void _apply(EventModel updated) {
    List<EventModel> swap(List<EventModel> list) =>
        list.map((e) => e.id == updated.id ? updated : e).toList();

    final saved = state.saved.where((e) => e.id != updated.id).toList();
    if (updated.saved) saved.insert(0, updated);

    var events = swap(state.events);
    // Un-saving inside the Saved filter removes the card.
    if (_category == savedCategory && !updated.saved) {
      events = events.where((e) => e.id != updated.id).toList();
    }

    emit(state.copyWith(events: events, recommended: swap(state.recommended), saved: saved, registered: swap(state.registered)));
  }
}
