import 'package:bloc/bloc.dart';
import 'package:campus_pulse/data/exception/app_exception.dart';
import 'package:campus_pulse/data/model/user_model.dart';
import 'package:campus_pulse/data/repository/user_repository.dart';

class ProfileState {
  const ProfileState({this.user, this.saving = false});

  final UserModel? user;
  final bool saving;

  String get name => (user?.fullName.isNotEmpty ?? false) ? user!.fullName : 'Student';
  String get email => user?.email ?? '';
  List<String> get interests => user?.interests ?? const [];
}

class StudentProfileCubit extends Cubit<ProfileState> {
  StudentProfileCubit(this._repository) : super(const ProfileState());

  final UserRepository _repository;

  /// Used by the auth listener when someone signs in.
  void setUser(UserModel user) => emit(ProfileState(user: user));

  void clear() => emit(const ProfileState());

  Future<void> refresh() async {
    try {
      emit(ProfileState(user: await _repository.getProfile()));
    } on AppException {
      // Keep showing the profile we already have.
    }
  }

  /// Returns null on success, otherwise a message to show the user.
  Future<String?> update({
    String? fullName,
    String? program,
    String? studyYear,
    List<String>? interests,
    List<String>? skills,
    String? careerGoal,
    String? college,
    bool? notifyDeadlines,
    bool? notifyNewEvents,
    int? reminderDays,
  }) async {
    emit(ProfileState(user: state.user, saving: true));
    try {
      final user = await _repository.updateProfile(
        fullName: fullName,
        program: program,
        studyYear: studyYear,
        interests: interests,
        skills: skills,
        careerGoal: careerGoal,
        college: college,
        notifyDeadlines: notifyDeadlines,
        notifyNewEvents: notifyNewEvents,
        reminderDays: reminderDays,
      );
      emit(ProfileState(user: user));
      return null;
    } on AppException catch (e) {
      emit(ProfileState(user: state.user));
      return e.displayMessage;
    }
  }
}
