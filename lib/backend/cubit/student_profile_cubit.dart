import 'package:bloc/bloc.dart';

class StudentProfileCubit extends Cubit<String> {
  StudentProfileCubit() : super('Simran Gangwar');

  void updateName(String name) {
    final value = name.trim();
    if (value.isNotEmpty && value != state) emit(value);
  }
}
