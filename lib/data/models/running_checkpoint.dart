enum CheckpointType { timer, focus }

/// A snapshot of an in-progress timer or focus session, persisted so the app
/// can offer to resume it (or save it as partial) after the process is
/// killed instead of losing the running session entirely.
class RunningCheckpoint {
  const RunningCheckpoint({
    required this.type,
    required this.startedAt,
    required this.savedAt,
    required this.wasRunning,
    required this.plannedSeconds,
    required this.accumulatedSeconds,
    this.breakSeconds = 0,
    this.cyclesPlanned = 1,
    this.cyclesCompleted = 0,
    this.isBreakPhase = false,
    this.remainingInPhaseSeconds = 0,
    this.focusCompletedSeconds = 0,
  });

  final CheckpointType type;
  final DateTime startedAt;
  final DateTime savedAt;
  final bool wasRunning;

  /// Timer: the planned countdown length. Focus: the per-cycle focus length.
  final int plannedSeconds;

  /// Timer only: active seconds accumulated before this checkpoint.
  final int accumulatedSeconds;

  final int breakSeconds;
  final int cyclesPlanned;
  final int cyclesCompleted;
  final bool isBreakPhase;
  final int remainingInPhaseSeconds;
  final int focusCompletedSeconds;

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'startedAt': startedAt.toIso8601String(),
    'savedAt': savedAt.toIso8601String(),
    'wasRunning': wasRunning,
    'plannedSeconds': plannedSeconds,
    'accumulatedSeconds': accumulatedSeconds,
    'breakSeconds': breakSeconds,
    'cyclesPlanned': cyclesPlanned,
    'cyclesCompleted': cyclesCompleted,
    'isBreakPhase': isBreakPhase,
    'remainingInPhaseSeconds': remainingInPhaseSeconds,
    'focusCompletedSeconds': focusCompletedSeconds,
  };

  factory RunningCheckpoint.fromJson(Map<String, dynamic> json) =>
      RunningCheckpoint(
        type: CheckpointType.values.byName(json['type'] as String),
        startedAt: DateTime.parse(json['startedAt'] as String),
        savedAt: DateTime.parse(json['savedAt'] as String),
        wasRunning: json['wasRunning'] as bool,
        plannedSeconds: json['plannedSeconds'] as int,
        accumulatedSeconds: json['accumulatedSeconds'] as int,
        breakSeconds: json['breakSeconds'] as int? ?? 0,
        cyclesPlanned: json['cyclesPlanned'] as int? ?? 1,
        cyclesCompleted: json['cyclesCompleted'] as int? ?? 0,
        isBreakPhase: json['isBreakPhase'] as bool? ?? false,
        remainingInPhaseSeconds: json['remainingInPhaseSeconds'] as int? ?? 0,
        focusCompletedSeconds: json['focusCompletedSeconds'] as int? ?? 0,
      );
}
