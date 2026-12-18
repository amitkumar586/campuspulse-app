import 'package:campus_pulse/data/model/user_model.dart';
import 'package:campus_pulse/data/network/api_config.dart';
import 'package:campus_pulse/data/network/base_api_service.dart';

/// /api/v1/me
class UserRepository {
  UserRepository(this._api);

  final BaseApiService _api;

  Future<UserModel> getProfile() async {
    final data = await _api.get(Endpoints.me);
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  /// PATCH: fields left null are unchanged; an empty [interests] list clears them.
  Future<UserModel> updateProfile({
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
    final data = await _api.patch(Endpoints.me, {
      'fullName': ?fullName,
      'program': ?program,
      'studyYear': ?studyYear,
      'interests': ?interests,
      'skills': ?skills,
      'careerGoal': ?careerGoal,
      'college': ?college,
      'notifyDeadlines': ?notifyDeadlines,
      'notifyNewEvents': ?notifyNewEvents,
      'reminderDays': ?reminderDays,
    });
    return UserModel.fromJson(data as Map<String, dynamic>);
  }
}
