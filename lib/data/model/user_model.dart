/// Mirrors the backend's UserResponse.
class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.program,
    this.studyYear,
    this.interests = const [],
    this.skills = const [],
    this.careerGoal,
    this.college,
    this.notifyDeadlines = true,
    this.notifyNewEvents = true,
    this.reminderDays = 3,
  });

  final int id;
  final String fullName;
  final String email;
  final String role;
  final String? program;
  final String? studyYear;
  final List<String> interests;
  final List<String> skills;
  final String? careerGoal;
  final String? college;
  final bool notifyDeadlines;
  final bool notifyNewEvents;
  final int reminderDays;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: (json['id'] as num).toInt(),
        fullName: (json['fullName'] as String?) ?? '',
        email: (json['email'] as String?) ?? '',
        role: (json['role'] as String?) ?? 'STUDENT',
        program: json['program'] as String?,
        studyYear: json['studyYear'] as String?,
        interests: ((json['interests'] as List?) ?? const []).map((e) => '$e').toList(),
        skills: ((json['skills'] as List?) ?? const []).map((e) => '$e').toList(),
        careerGoal: json['careerGoal'] as String?,
        college: json['college'] as String?,
        notifyDeadlines: (json['notifyDeadlines'] as bool?) ?? true,
        notifyNewEvents: (json['notifyNewEvents'] as bool?) ?? true,
        reminderDays: (json['reminderDays'] as num?)?.toInt() ?? 3,
      );

  /// "B.Tech CSE | 3rd Year", or whichever part exists.
  String get programSummary {
    final parts = [program, studyYear].where((p) => p != null && p.trim().isNotEmpty);
    return parts.isEmpty ? 'Add your program and year' : parts.join(' | ');
  }
}

/// Response of register / login / refresh.
class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final UserModel user;

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      );
}
