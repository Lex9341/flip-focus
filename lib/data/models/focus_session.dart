class FocusSession {
  const FocusSession({
    required this.id,
    required this.createdAt,
    required this.endedAt,
    required this.focusSeconds,
    required this.breakSeconds,
    required this.cyclesPlanned,
    required this.cyclesCompleted,
    required this.totalFocusCompletedSeconds,
    required this.isFinished,
  });

  final String id;
  final DateTime createdAt;
  final DateTime endedAt;
  final int focusSeconds;
  final int breakSeconds;
  final int cyclesPlanned;
  final int cyclesCompleted;
  final int totalFocusCompletedSeconds;
  final bool isFinished;

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'endedAt': endedAt.toIso8601String(),
    'focusSeconds': focusSeconds,
    'breakSeconds': breakSeconds,
    'cyclesPlanned': cyclesPlanned,
    'cyclesCompleted': cyclesCompleted,
    'totalFocusCompletedSeconds': totalFocusCompletedSeconds,
    'isFinished': isFinished,
  };

  factory FocusSession.fromJson(Map<String, dynamic> json) => FocusSession(
    id: json['id'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    endedAt: DateTime.parse(json['endedAt'] as String),
    focusSeconds: json['focusSeconds'] as int,
    breakSeconds: json['breakSeconds'] as int,
    cyclesPlanned: json['cyclesPlanned'] as int,
    cyclesCompleted: json['cyclesCompleted'] as int,
    totalFocusCompletedSeconds: json['totalFocusCompletedSeconds'] as int,
    isFinished: json['isFinished'] as bool,
  );

  FocusSession copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? endedAt,
    int? focusSeconds,
    int? breakSeconds,
    int? cyclesPlanned,
    int? cyclesCompleted,
    int? totalFocusCompletedSeconds,
    bool? isFinished,
  }) => FocusSession(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    endedAt: endedAt ?? this.endedAt,
    focusSeconds: focusSeconds ?? this.focusSeconds,
    breakSeconds: breakSeconds ?? this.breakSeconds,
    cyclesPlanned: cyclesPlanned ?? this.cyclesPlanned,
    cyclesCompleted: cyclesCompleted ?? this.cyclesCompleted,
    totalFocusCompletedSeconds:
        totalFocusCompletedSeconds ?? this.totalFocusCompletedSeconds,
    isFinished: isFinished ?? this.isFinished,
  );
}
