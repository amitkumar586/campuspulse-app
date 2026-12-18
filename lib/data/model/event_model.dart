/// Mirrors the backend's EventResponse.
class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.category,
    required this.mode,
    required this.deadline,
    this.description,
    this.tags = const [],
    this.matchPercent,
    this.saved = false,
    this.location,
    this.difficulty,
    this.startsAt,
    this.organizer,
    this.registrationUrl,
    this.registered = false,
    this.attended = false,
    this.status,
  });

  final int id;
  final String title;

  /// "Hackathon" | "Workshop" | "Internship"
  final String category;

  /// "Online" | "Campus" | "Hybrid"
  final String mode;
  final String? description;

  /// UTC instant.
  final DateTime deadline;
  final List<String> tags;

  /// Null when it can't be computed (no interests or no tags): hide the badge.
  final int? matchPercent;
  final bool saved;
  final String? location;
  final String? difficulty;
  final DateTime? startsAt;
  final String? organizer;
  final String? registrationUrl;
  final bool registered;
  final bool attended;
  final String? status;

  factory EventModel.fromJson(Map<String, dynamic> json) => EventModel(
        id: (json['id'] as num).toInt(),
        title: (json['title'] as String?) ?? '',
        category: (json['category'] as String?) ?? '',
        mode: (json['mode'] as String?) ?? '',
        description: json['description'] as String?,
        deadline: DateTime.parse(json['deadline'] as String).toUtc(),
        tags: ((json['tags'] as List?) ?? const []).map((e) => '$e').toList(),
        matchPercent: (json['matchPercent'] as num?)?.toInt(),
        saved: (json['saved'] as bool?) ?? false,
        location: json['location'] as String?,
        difficulty: json['difficulty'] as String?,
        startsAt: json['startsAt'] == null ? null : DateTime.tryParse('${json['startsAt']}')?.toUtc(),
        organizer: json['organizer'] as String?,
        registrationUrl: json['registrationUrl'] as String?,
        registered: (json['registered'] as bool?) ?? false,
        attended: (json['attended'] as bool?) ?? false,
        status: json['status'] as String?,
      );

  EventModel copyWith({bool? saved}) => EventModel(
        location: location,
        difficulty: difficulty,
        startsAt: startsAt,
        organizer: organizer,
        registrationUrl: registrationUrl,
        registered: registered,
        attended: attended,
        status: status,
        id: id,
        title: title,
        category: category,
        mode: mode,
        description: description,
        deadline: deadline,
        tags: tags,
        matchPercent: matchPercent,
        saved: saved ?? this.saved,
      );

  Duration get timeLeft => deadline.difference(DateTime.now().toUtc());

  bool get isClosed => timeLeft.isNegative;

  /// Closes within 3 days.
  bool get isUrgent => !isClosed && timeLeft < const Duration(days: 3);

  bool get closesThisWeek => !isClosed && timeLeft < const Duration(days: 7);

  /// "Deadline in 3 days", "Deadline in 5 hours", "Deadline passed".
  String get deadlineLabel {
    final left = timeLeft;
    if (left.isNegative) return 'Deadline passed';
    if (left.inDays >= 1) {
      final days = left.inDays;
      return 'Deadline in $days ${days == 1 ? 'day' : 'days'}';
    }
    if (left.inHours >= 1) {
      final hours = left.inHours;
      return 'Deadline in $hours ${hours == 1 ? 'hour' : 'hours'}';
    }
    return 'Deadline in under an hour';
  }

  /// "Hackathon | Online"
  String get typeLabel => '$category | $mode';
}

class PageModel<T> {
  const PageModel({
    required this.items,
    required this.page,
    required this.size,
    required this.totalItems,
    required this.totalPages,
  });

  final List<T> items;
  final int page;
  final int size;
  final int totalItems;
  final int totalPages;

  factory PageModel.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) =>
      PageModel(
        items: ((json['items'] as List?) ?? const [])
            .map((e) => itemFromJson(e as Map<String, dynamic>))
            .toList(),
        page: (json['page'] as num?)?.toInt() ?? 0,
        size: (json['size'] as num?)?.toInt() ?? 0,
        totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
        totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      );
}
