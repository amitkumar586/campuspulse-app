import 'package:bloc/bloc.dart';

class EventFilterState {
  const EventFilterState({this.category = 'All', this.query = ''});

  final String category;
  final String query;

  EventFilterState copyWith({String? category, String? query}) =>
      EventFilterState(
        category: category ?? this.category,
        query: query ?? this.query,
      );
}

class EventFilterCubit extends Cubit<EventFilterState> {
  EventFilterCubit() : super(const EventFilterState());

  void selectCategory(String category) =>
      emit(state.copyWith(category: category));
  void search(String query) => emit(state.copyWith(query: query));
}
