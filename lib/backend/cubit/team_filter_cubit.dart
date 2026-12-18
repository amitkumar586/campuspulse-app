import 'package:bloc/bloc.dart';

class TeamFilterCubit extends Cubit<bool> {
  TeamFilterCubit() : super(false);

  void showMyTeams(bool value) => emit(value);
}
