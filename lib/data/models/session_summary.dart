import 'timer_session.dart';

class SessionSummary {
  const SessionSummary({
    required this.id,
    required this.date,
    required this.plannedSeconds,
    required this.completedSeconds,
    required this.isFinished,
    required this.type,
  });

  final String id;
  final DateTime date;
  final int plannedSeconds;
  final int completedSeconds;
  final bool isFinished;
  final SessionType type;
}

class SessionStatistics {
  const SessionStatistics({
    required this.todaySeconds,
    required this.weekSeconds,
    required this.monthSeconds,
    required this.totalSeconds,
    required this.bestDaySeconds,
    required this.bestDay,
    required this.averagePerDaySeconds,
    required this.sessionCount,
    required this.partialCount,
  });

  final int todaySeconds;
  final int weekSeconds;
  final int monthSeconds;
  final int totalSeconds;
  final int bestDaySeconds;
  final DateTime? bestDay;
  final int averagePerDaySeconds;
  final int sessionCount;
  final int partialCount;
}
