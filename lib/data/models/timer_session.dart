enum SessionType { timer, focus }

class TimerSession {
  const TimerSession({
    required this.id,
    required this.createdAt,
    required this.startedAt,
    required this.endedAt,
    required this.plannedSeconds,
    required this.completedSeconds,
    required this.isFinished,
    required this.sessionType,
  });

  final String id;
  final DateTime createdAt;
  final DateTime startedAt;
  final DateTime endedAt;
  final int plannedSeconds;
  final int completedSeconds;
  final bool isFinished;
  final SessionType sessionType;

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'startedAt': startedAt.toIso8601String(),
    'endedAt': endedAt.toIso8601String(),
    'plannedSeconds': plannedSeconds,
    'completedSeconds': completedSeconds,
    'isFinished': isFinished,
    'sessionType': sessionType.name,
  };

  factory TimerSession.fromJson(Map<String, dynamic> json) => TimerSession(
    id: json['id'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    startedAt: DateTime.parse(json['startedAt'] as String),
    endedAt: DateTime.parse(json['endedAt'] as String),
    plannedSeconds: json['plannedSeconds'] as int,
    completedSeconds: json['completedSeconds'] as int,
    isFinished: json['isFinished'] as bool,
    sessionType: SessionType.values.byName(json['sessionType'] as String),
  );

  TimerSession copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? endedAt,
    int? plannedSeconds,
    int? completedSeconds,
    bool? isFinished,
    SessionType? sessionType,
  }) => TimerSession(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    plannedSeconds: plannedSeconds ?? this.plannedSeconds,
    completedSeconds: completedSeconds ?? this.completedSeconds,
    isFinished: isFinished ?? this.isFinished,
    sessionType: sessionType ?? this.sessionType,
  );
}
