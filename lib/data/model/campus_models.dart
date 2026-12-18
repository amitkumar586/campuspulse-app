DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse('$v')?.toLocal();
List<String> _strings(dynamic v) => ((v as List?) ?? const []).map((e) => '$e').toList();
int _int(dynamic v) => (v as num?)?.toInt() ?? 0;

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.detail,
    required this.unread,
    required this.createdAt,
    this.eventId,
  });

  final int id;
  final String type;
  final String title;
  final String detail;
  final bool unread;
  final DateTime? createdAt;
  final int? eventId;

  factory NotificationModel.fromJson(Map<String, dynamic> j) => NotificationModel(
        id: _int(j['id']),
        type: (j['type'] as String?) ?? 'ANNOUNCEMENT',
        title: (j['title'] as String?) ?? '',
        detail: (j['detail'] as String?) ?? '',
        unread: (j['unread'] as bool?) ?? false,
        createdAt: _date(j['createdAt']),
        eventId: (j['eventId'] as num?)?.toInt(),
      );

  NotificationModel asRead() => NotificationModel(
      id: id, type: type, title: title, detail: detail, unread: false, createdAt: createdAt, eventId: eventId);
}

class TeamMember {
  const TeamMember({required this.id, required this.name, this.program});
  final int id;
  final String name;
  final String? program;
  factory TeamMember.fromJson(Map<String, dynamic> j) =>
      TeamMember(id: _int(j['id']), name: (j['name'] as String?) ?? '', program: j['program'] as String?);
}

class TeamModel {
  const TeamModel({
    required this.id,
    required this.name,
    required this.eventId,
    required this.eventTitle,
    required this.leaderId,
    required this.leaderName,
    required this.lookingFor,
    required this.maxMembers,
    required this.memberCount,
    required this.members,
    required this.myStatus,
    this.matchPercent,
  });

  final int id;
  final String name;
  final int eventId;
  final String eventTitle;
  final int leaderId;
  final String leaderName;
  final List<String> lookingFor;
  final int maxMembers;
  final int memberCount;
  final List<TeamMember> members;

  /// LEADER | MEMBER | PENDING | DECLINED | NONE
  final String myStatus;
  final int? matchPercent;

  bool get isLeader => myStatus == 'LEADER';
  bool get isMember => myStatus == 'LEADER' || myStatus == 'MEMBER';
  int get spotsLeft => maxMembers - memberCount;

  factory TeamModel.fromJson(Map<String, dynamic> j) => TeamModel(
        id: _int(j['id']),
        name: (j['name'] as String?) ?? '',
        eventId: _int(j['eventId']),
        eventTitle: (j['eventTitle'] as String?) ?? '',
        leaderId: _int(j['leaderId']),
        leaderName: (j['leaderName'] as String?) ?? '',
        lookingFor: _strings(j['lookingFor']),
        maxMembers: _int(j['maxMembers']),
        memberCount: _int(j['memberCount']),
        members: ((j['members'] as List?) ?? const [])
            .map((e) => TeamMember.fromJson(e as Map<String, dynamic>))
            .toList(),
        myStatus: (j['myStatus'] as String?) ?? 'NONE',
        matchPercent: (j['matchPercent'] as num?)?.toInt(),
      );
}

class JoinRequestModel {
  const JoinRequestModel(
      {required this.id, required this.userId, required this.name, this.program, this.skills = const [], this.status = 'PENDING'});
  final int id;
  final int userId;
  final String name;
  final String? program;
  final List<String> skills;
  final String status;
  factory JoinRequestModel.fromJson(Map<String, dynamic> j) => JoinRequestModel(
        id: _int(j['id']),
        userId: _int(j['userId']),
        name: (j['name'] as String?) ?? '',
        program: j['program'] as String?,
        skills: _strings(j['skills']),
        status: (j['status'] as String?) ?? 'PENDING',
      );
}

class TeammateModel {
  const TeammateModel({required this.id, required this.name, this.program, this.skills = const [], this.matchPercent});
  final int id;
  final String name;
  final String? program;
  final List<String> skills;
  final int? matchPercent;
  factory TeammateModel.fromJson(Map<String, dynamic> j) => TeammateModel(
        id: _int(j['id']),
        name: (j['name'] as String?) ?? '',
        program: j['program'] as String?,
        skills: _strings(j['skills']),
        matchPercent: (j['matchPercent'] as num?)?.toInt(),
      );
}

class PostModel {
  const PostModel({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.type,
    required this.tone,
    required this.content,
    required this.shared,
    required this.aiGenerated,
    this.createdAt,
  });
  final int id;
  final int? eventId;
  final String eventTitle;
  final String type;
  final String? tone;
  final String content;
  final bool shared;
  final bool aiGenerated;
  final DateTime? createdAt;

  factory PostModel.fromJson(Map<String, dynamic> j) => PostModel(
        id: _int(j['id']),
        eventId: (j['eventId'] as num?)?.toInt(),
        eventTitle: (j['eventTitle'] as String?) ?? '',
        type: (j['type'] as String?) ?? 'LINKEDIN',
        tone: j['tone'] as String?,
        content: (j['content'] as String?) ?? '',
        shared: (j['shared'] as bool?) ?? false,
        aiGenerated: (j['aiGenerated'] as bool?) ?? false,
        createdAt: _date(j['createdAt']),
      );
}

class ResumeItemModel {
  const ResumeItemModel(
      {required this.id, required this.type, required this.title, this.description, this.startDate, this.endDate});
  final int id;
  final String type;
  final String title;
  final String? description;
  final String? startDate;
  final String? endDate;
  factory ResumeItemModel.fromJson(Map<String, dynamic> j) => ResumeItemModel(
        id: _int(j['id']),
        type: (j['type'] as String?) ?? 'PROJECT',
        title: (j['title'] as String?) ?? '',
        description: j['description'] as String?,
        startDate: j['startDate'] as String?,
        endDate: j['endDate'] as String?,
      );
}

class ResumeModel {
  const ResumeModel({this.items = const [], this.achievements = const []});
  final List<ResumeItemModel> items;
  final List<PostModel> achievements;
  factory ResumeModel.fromJson(Map<String, dynamic> j) => ResumeModel(
        items: ((j['items'] as List?) ?? const [])
            .map((e) => ResumeItemModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        achievements: ((j['achievements'] as List?) ?? const [])
            .map((e) => PostModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Milestone {
  const Milestone({required this.title, required this.detail, required this.achieved});
  final String title;
  final String detail;
  final bool achieved;
}

class GrowthModel {
  const GrowthModel({
    this.registered = 0,
    this.attended = 0,
    this.saved = 0,
    this.teams = 0,
    this.postsGenerated = 0,
    this.postsShared = 0,
    this.byCategory = const {},
    this.last6Months = const [],
    this.profileStrength = 0,
    this.nextSteps = const [],
    this.milestones = const [],
    this.streakMonths = 0,
  });
  final int registered, attended, saved, teams, postsGenerated, postsShared;
  final Map<String, int> byCategory;
  final List<({String month, int registered, int attended})> last6Months;
  final int profileStrength;
  final List<String> nextSteps;
  final List<Milestone> milestones;
  final int streakMonths;

  factory GrowthModel.fromJson(Map<String, dynamic> j) => GrowthModel(
        registered: _int(j['registered']),
        attended: _int(j['attended']),
        saved: _int(j['saved']),
        teams: _int(j['teams']),
        postsGenerated: _int(j['postsGenerated']),
        postsShared: _int(j['postsShared']),
        byCategory: ((j['byCategory'] as Map?) ?? const {}).map((k, v) => MapEntry('$k', _int(v))),
        last6Months: ((j['last6Months'] as List?) ?? const []).map((e) {
          final m = e as Map<String, dynamic>;
          return (month: '${m['month']}', registered: _int(m['registered']), attended: _int(m['attended']));
        }).toList(),
        profileStrength: _int(j['profileStrength']),
        nextSteps: _strings(j['nextSteps']),
        milestones: ((j['milestones'] as List?) ?? const []).map((e) {
          final m = e as Map<String, dynamic>;
          return Milestone(
              title: '${m['title']}', detail: '${m['detail'] ?? ''}', achieved: (m['achieved'] as bool?) ?? false);
        }).toList(),
        streakMonths: _int(j['streakMonths']),
      );
}

class CertificateModel {
  const CertificateModel({
    required this.id,
    required this.code,
    required this.eventId,
    required this.eventTitle,
    required this.category,
    required this.organizer,
    required this.eventDate,
    required this.holderName,
    required this.college,
    required this.issuedAt,
    required this.verifyUrl,
  });
  final int id;
  final String code;
  final int eventId;
  final String eventTitle;
  final String category;
  final String organizer;
  final DateTime? eventDate;
  final String holderName;
  final String college;
  final DateTime? issuedAt;
  final String verifyUrl;

  factory CertificateModel.fromJson(Map<String, dynamic> j) => CertificateModel(
        id: _int(j['id']),
        code: (j['code'] as String?) ?? '',
        eventId: _int(j['eventId']),
        eventTitle: (j['eventTitle'] as String?) ?? '',
        category: (j['category'] as String?) ?? '',
        organizer: (j['organizer'] as String?) ?? '',
        eventDate: _date(j['eventDate']),
        holderName: (j['holderName'] as String?) ?? '',
        college: (j['college'] as String?) ?? '',
        issuedAt: _date(j['issuedAt']),
        verifyUrl: (j['verifyUrl'] as String?) ?? '',
      );
}

class SkillItem {
  const SkillItem({required this.skill, required this.have, this.source});
  final String skill;
  final bool have;
  final String? source;
  factory SkillItem.fromJson(Map<String, dynamic> j) =>
      SkillItem(skill: (j['skill'] as String?) ?? '', have: (j['have'] as bool?) ?? false, source: j['source'] as String?);
}

class GapEvent {
  const GapEvent({
    required this.eventId,
    required this.title,
    required this.category,
    required this.organizer,
    required this.deadline,
    required this.closes,
    required this.reason,
  });
  final int eventId;
  final String title;
  final String category;
  final String? organizer;
  final DateTime? deadline;
  final List<String> closes;
  final String reason;
  factory GapEvent.fromJson(Map<String, dynamic> j) => GapEvent(
        eventId: _int(j['eventId']),
        title: (j['title'] as String?) ?? '',
        category: (j['category'] as String?) ?? '',
        organizer: j['organizer'] as String?,
        deadline: _date(j['deadline']),
        closes: _strings(j['closes']),
        reason: (j['reason'] as String?) ?? '',
      );
}

class SkillGapModel {
  const SkillGapModel({
    this.goal,
    this.coverage = 0,
    this.summary = '',
    this.aiGenerated = false,
    this.skills = const [],
    this.events = const [],
  });
  final String? goal;
  final int coverage;
  final String summary;
  final bool aiGenerated;
  final List<SkillItem> skills;
  final List<GapEvent> events;
  factory SkillGapModel.fromJson(Map<String, dynamic> j) => SkillGapModel(
        goal: j['goal'] as String?,
        coverage: _int(j['coverage']).clamp(0, 100),
        summary: (j['summary'] as String?) ?? '',
        aiGenerated: (j['aiGenerated'] as bool?) ?? false,
        skills: ((j['skills'] as List?) ?? const []).map((e) => SkillItem.fromJson(e as Map<String, dynamic>)).toList(),
        events: ((j['events'] as List?) ?? const []).map((e) => GapEvent.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class RoadmapStep {
  const RoadmapStep({
    required this.order,
    required this.eventId,
    required this.title,
    required this.category,
    required this.organizer,
    required this.startsAt,
    required this.deadline,
    required this.registered,
    required this.closes,
    required this.coverageAfter,
    required this.clashWith,
  });
  final int order;
  final int eventId;
  final String title;
  final String category;
  final String? organizer;
  final DateTime? startsAt;
  final DateTime? deadline;
  final bool registered;
  final List<String> closes;
  final int coverageAfter;
  final String? clashWith;
  factory RoadmapStep.fromJson(Map<String, dynamic> j) => RoadmapStep(
        order: _int(j['order']),
        eventId: _int(j['eventId']),
        title: (j['title'] as String?) ?? '',
        category: (j['category'] as String?) ?? '',
        organizer: j['organizer'] as String?,
        startsAt: _date(j['startsAt']),
        deadline: _date(j['deadline']),
        registered: (j['registered'] as bool?) ?? false,
        closes: _strings(j['closes']),
        coverageAfter: _int(j['coverageAfter']).clamp(0, 100),
        clashWith: j['clashWith'] as String?,
      );
}

class RoadmapModel {
  const RoadmapModel({
    required this.goal,
    required this.coverageNow,
    required this.coveragePlanned,
    required this.totalSkills,
    required this.haveSkills,
    required this.summary,
    required this.selfStudy,
    required this.steps,
  });
  final String goal;
  final int coverageNow;
  final int coveragePlanned;
  final int totalSkills;
  final int haveSkills;
  final String summary;
  final List<String> selfStudy;
  final List<RoadmapStep> steps;
  factory RoadmapModel.fromJson(Map<String, dynamic> j) => RoadmapModel(
        goal: (j['goal'] as String?) ?? '',
        coverageNow: _int(j['coverageNow']).clamp(0, 100),
        coveragePlanned: _int(j['coveragePlanned']).clamp(0, 100),
        totalSkills: _int(j['totalSkills']),
        haveSkills: _int(j['haveSkills']),
        summary: (j['summary'] as String?) ?? '',
        selfStudy: _strings(j['selfStudy']),
        steps: ((j['steps'] as List?) ?? const []).map((e) => RoadmapStep.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class ChatEvent {
  const ChatEvent({
    required this.id,
    required this.title,
    required this.category,
    this.mode,
    this.location,
    this.deadline,
    this.registered = false,
  });
  final int id;
  final String title;
  final String category;
  final String? mode;
  final String? location;
  final DateTime? deadline;
  final bool registered;
  factory ChatEvent.fromJson(Map<String, dynamic> j) => ChatEvent(
        id: _int(j['id']),
        title: (j['title'] as String?) ?? '',
        category: (j['category'] as String?) ?? '',
        mode: j['mode'] as String?,
        location: j['location'] as String?,
        deadline: _date(j['deadline']),
        registered: (j['registered'] as bool?) ?? false,
      );
}

class ChatReply {
  const ChatReply({required this.reply, this.aiGenerated = false, this.events = const []});
  final String reply;
  final bool aiGenerated;
  final List<ChatEvent> events;
  factory ChatReply.fromJson(Map<String, dynamic> j) => ChatReply(
        reply: (j['reply'] as String?) ?? '',
        aiGenerated: (j['aiGenerated'] as bool?) ?? false,
        events: ((j['events'] as List?) ?? const []).map((e) => ChatEvent.fromJson(e as Map<String, dynamic>)).toList(),
      );
}
