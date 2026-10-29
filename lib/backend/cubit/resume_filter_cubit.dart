import 'package:bloc/bloc.dart';

class ResumeFilterCubit extends Cubit<String> {
  ResumeFilterCubit() : super('All');

  void selectFilter(String filter) => emit(filter);
}
