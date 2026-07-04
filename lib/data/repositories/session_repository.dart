import 'package:flutter/foundation.dart';

import '../local/session_local_storage.dart';
import '../models/focus_session.dart';
import '../models/running_checkpoint.dart';
import '../models/session_summary.dart';
import '../models/timer_session.dart';

class SessionRepository extends ChangeNotifier {
  SessionRepository({SessionLocalStorage? storage})
    : _storage = storage ?? SessionLocalStorage();

  static final instance = SessionRepository();
  final SessionLocalStorage _storage;

  /// Set by app startup wiring (see main.dart) to mirror local saves/deletes
  /// to the backend when the user is signed in. Left null in tests and when
  /// no account is signed in, so this repository stays fully local-first and
  /// has no compile-time dependency on networking code.
  void Function(TimerSession session)? onTimerSessionSaved;
  void Function(FocusSession session)? onFocusSessionSaved;
  void Function(String id, SessionType type)? onSessionDeleted;

  Future<void> saveTimerSession(
    TimerSession session, {
    bool mirrorToServer = true,
  }) async {
    await _storage.append(SessionLocalStorage.timerKey, session.toJson());
    notifyListeners();
    if (mirrorToServer) onTimerSessionSaved?.call(session);
  }

  Future<void> saveFocusSession(
    FocusSession session, {
    bool mirrorToServer = true,
  }) async {
    await _storage.append(SessionLocalStorage.focusKey, session.toJson());
    notifyListeners();
    if (mirrorToServer) onFocusSessionSaved?.call(session);
  }

  Future<void> deleteSession(String id, SessionType type) async {
    final key = type == SessionType.focus
        ? SessionLocalStorage.focusKey
        : SessionLocalStorage.timerKey;
    await _storage.remove(key, id);
    notifyListeners();
    onSessionDeleted?.call(id, type);
  }

  Future<void> deleteAllSessions() async {
    await _storage.clear(SessionLocalStorage.timerKey);
    await _storage.clear(SessionLocalStorage.focusKey);
    notifyListeners();
  }

  Future<void> saveCheckpoint(RunningCheckpoint checkpoint) => _storage
      .writeObject(SessionLocalStorage.checkpointKey, checkpoint.toJson());

  Future<RunningCheckpoint?> readCheckpoint() async {
    final json = await _storage.readObject(SessionLocalStorage.checkpointKey);
    if (json == null) return null;
    try {
      return RunningCheckpoint.fromJson(json);
    } on Object {
      return null;
    }
  }

  Future<void> clearCheckpoint() =>
      _storage.removeObject(SessionLocalStorage.checkpointKey);

  /// Saves an unresumed checkpoint as a partial session, then clears it.
  Future<void> discardCheckpointAsPartialSession(
    RunningCheckpoint checkpoint,
  ) async {
    final endedAt = DateTime.now();
    if (checkpoint.type == CheckpointType.timer) {
      await saveTimerSession(
        TimerSession(
          id: checkpoint.startedAt.microsecondsSinceEpoch.toString(),
          createdAt: checkpoint.startedAt,
          startedAt: checkpoint.startedAt,
          endedAt: endedAt,
          plannedSeconds: checkpoint.plannedSeconds,
          completedSeconds: checkpoint.accumulatedSeconds,
          isFinished: false,
          sessionType: SessionType.timer,
        ),
      );
    } else {
      await saveFocusSession(
        FocusSession(
          id: checkpoint.startedAt.microsecondsSinceEpoch.toString(),
          createdAt: checkpoint.startedAt,
          endedAt: endedAt,
          focusSeconds: checkpoint.plannedSeconds,
          breakSeconds: checkpoint.breakSeconds,
          cyclesPlanned: checkpoint.cyclesPlanned,
          cyclesCompleted: checkpoint.cyclesCompleted,
          totalFocusCompletedSeconds: checkpoint.focusCompletedSeconds,
          isFinished: false,
        ),
      );
    }
    await clearCheckpoint();
  }

  Future<List<TimerSession>> getTimerSessions() async => (await _storage.read(
    SessionLocalStorage.timerKey,
  )).map(_tryParseTimerSession).nonNulls.toList();

  Future<List<FocusSession>> getFocusSessions() async => (await _storage.read(
    SessionLocalStorage.focusKey,
  )).map(_tryParseFocusSession).nonNulls.toList();

  Future<List<SessionSummary>> getAllSessions() async {
    final timers = await getTimerSessions();
    final focuses = await getFocusSessions();
    final sessions = <SessionSummary>[
      ...timers.map(
        (session) => SessionSummary(
          id: session.id,
          date: session.endedAt,
          plannedSeconds: session.plannedSeconds,
          completedSeconds: session.completedSeconds,
          isFinished: session.isFinished,
          type: session.sessionType,
        ),
      ),
      ...focuses.map(
        (session) => SessionSummary(
          id: session.id,
          date: session.endedAt,
          plannedSeconds: session.focusSeconds * session.cyclesPlanned,
          completedSeconds: session.totalFocusCompletedSeconds,
          isFinished: session.isFinished,
          type: SessionType.focus,
        ),
      ),
    ]..sort((a, b) => b.date.compareTo(a.date));
    return sessions;
  }

  Future<List<SessionSummary>> getLatestSessions([int count = 3]) async =>
      (await getAllSessions()).take(count).toList();

  Future<int> getTodayTotal() async => _totalSince(
    DateTime.now().copyWith(
      hour: 0,
      minute: 0,
      second: 0,
      millisecond: 0,
      microsecond: 0,
    ),
  );

  Future<int> getWeekTotal() async =>
      _totalSince(DateTime.now().subtract(const Duration(days: 7)));

  Future<int> getMonthTotal() async {
    final now = DateTime.now();
    return _totalSince(DateTime(now.year, now.month));
  }

  Future<int> getAllTimeTotal() async => (await getAllSessions()).fold<int>(
    0,
    (total, session) => total + session.completedSeconds,
  );

  Future<int> _totalSince(DateTime start) async => (await getAllSessions())
      .where((session) => !session.date.isBefore(start))
      .fold<int>(0, (total, session) => total + session.completedSeconds);

  Future<SessionStatistics> getStatistics() async {
    final sessions = await getAllSessions();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final month = DateTime(now.year, now.month);
    final week = now.subtract(const Duration(days: 7));
    final byDay = <DateTime, int>{};
    for (final session in sessions) {
      final day = DateTime(
        session.date.year,
        session.date.month,
        session.date.day,
      );
      byDay.update(
        day,
        (value) => value + session.completedSeconds,
        ifAbsent: () => session.completedSeconds,
      );
    }
    int sum(Iterable<SessionSummary> values) =>
        values.fold(0, (total, session) => total + session.completedSeconds);
    final total = sum(sessions);
    DateTime? bestDay;
    var best = 0;
    for (final entry in byDay.entries) {
      if (entry.value > best) {
        best = entry.value;
        bestDay = entry.key;
      }
    }
    return SessionStatistics(
      todaySeconds: sum(
        sessions.where((session) => !session.date.isBefore(today)),
      ),
      weekSeconds: sum(
        sessions.where((session) => !session.date.isBefore(week)),
      ),
      monthSeconds: sum(
        sessions.where((session) => !session.date.isBefore(month)),
      ),
      totalSeconds: total,
      bestDaySeconds: best,
      bestDay: bestDay,
      averagePerDaySeconds: byDay.isEmpty ? 0 : total ~/ byDay.length,
      sessionCount: sessions.length,
      partialCount: sessions.where((session) => !session.isFinished).length,
    );
  }

  TimerSession? _tryParseTimerSession(Map<String, dynamic> json) {
    try {
      return TimerSession.fromJson(json);
    } on Object {
      return null;
    }
  }

  FocusSession? _tryParseFocusSession(Map<String, dynamic> json) {
    try {
      return FocusSession.fromJson(json);
    } on Object {
      return null;
    }
  }
}
