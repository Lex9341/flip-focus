import 'dart:convert';

import 'package:flip_focus/data/models/focus_session.dart';
import 'package:flip_focus/data/models/running_checkpoint.dart';
import 'package:flip_focus/data/models/timer_session.dart';
import 'package:flip_focus/data/local/session_local_storage.dart';
import 'package:flip_focus/data/repositories/session_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('repository aggregates actual timer and focus time', () async {
    final repository = SessionRepository();
    final now = DateTime.now();
    await repository.saveTimerSession(
      TimerSession(
        id: 'partial',
        createdAt: now,
        startedAt: now,
        endedAt: now,
        plannedSeconds: 1800,
        completedSeconds: 1080,
        isFinished: false,
        sessionType: SessionType.timer,
      ),
    );
    await repository.saveFocusSession(
      FocusSession(
        id: 'focus',
        createdAt: now,
        endedAt: now,
        focusSeconds: 1500,
        breakSeconds: 300,
        cyclesPlanned: 1,
        cyclesCompleted: 1,
        totalFocusCompletedSeconds: 1500,
        isFinished: true,
      ),
    );

    final stats = await repository.getStatistics();
    expect(stats.totalSeconds, 2580);
    expect(stats.todaySeconds, 2580);
    expect(stats.sessionCount, 2);
    expect(stats.partialCount, 1);
    expect(
      (await repository.getLatestSessions()).map((session) => session.type),
      containsAll([SessionType.timer, SessionType.focus]),
    );
  });

  test('corrupted timer session JSON is skipped safely', () async {
    SharedPreferences.setMockInitialValues({
      SessionLocalStorage.timerKey: ['not json'],
    });

    final repository = SessionRepository();

    expect(await repository.getTimerSessions(), isEmpty);
    expect((await repository.getStatistics()).sessionCount, 0);
  });

  test('corrupted focus session JSON is skipped safely', () async {
    SharedPreferences.setMockInitialValues({
      SessionLocalStorage.focusKey: ['{bad json'],
    });

    final repository = SessionRepository();

    expect(await repository.getFocusSessions(), isEmpty);
    expect((await repository.getStatistics()).totalSeconds, 0);
  });

  test('valid sessions still load when invalid entries exist', () async {
    final now = DateTime(2026, 6, 22, 10);
    final validTimer = TimerSession(
      id: 'valid-timer',
      createdAt: now,
      startedAt: now,
      endedAt: now,
      plannedSeconds: 1800,
      completedSeconds: 600,
      isFinished: false,
      sessionType: SessionType.timer,
    );
    final validFocus = FocusSession(
      id: 'valid-focus',
      createdAt: now,
      endedAt: now,
      focusSeconds: 1500,
      breakSeconds: 300,
      cyclesPlanned: 2,
      cyclesCompleted: 1,
      totalFocusCompletedSeconds: 1500,
      isFinished: false,
    );
    SharedPreferences.setMockInitialValues({
      SessionLocalStorage.timerKey: [
        jsonEncode(validTimer.toJson()),
        'not json',
        jsonEncode({'id': 'missing-required-fields'}),
      ],
      SessionLocalStorage.focusKey: [
        jsonEncode({'id': 'missing-required-fields'}),
        jsonEncode(validFocus.toJson()),
      ],
    });

    final repository = SessionRepository();
    final stats = await repository.getStatistics();

    expect(await repository.getTimerSessions(), hasLength(1));
    expect(await repository.getFocusSessions(), hasLength(1));
    expect(stats.totalSeconds, 2100);
    expect(stats.sessionCount, 2);
    expect(stats.partialCount, 2);
  });

  test(
    'missing required fields are ignored without breaking statistics',
    () async {
      SharedPreferences.setMockInitialValues({
        SessionLocalStorage.timerKey: [
          jsonEncode({'id': 'timer-without-time'}),
        ],
        SessionLocalStorage.focusKey: [
          jsonEncode({'id': 'focus-without-time'}),
        ],
      });

      final repository = SessionRepository();
      final stats = await repository.getStatistics();

      expect(await repository.getAllSessions(), isEmpty);
      expect(stats.totalSeconds, 0);
      expect(stats.sessionCount, 0);
    },
  );

  test('malformed stored session list returns empty history safely', () async {
    SharedPreferences.setMockInitialValues({
      SessionLocalStorage.timerKey: 'this should be a string list',
      SessionLocalStorage.focusKey: 42,
    });

    final repository = SessionRepository();

    expect(await repository.getTimerSessions(), isEmpty);
    expect(await repository.getFocusSessions(), isEmpty);
    expect((await repository.getStatistics()).sessionCount, 0);
  });

  test('deleteSession removes only the targeted session', () async {
    final now = DateTime.now();
    final repository = SessionRepository();
    await repository.saveTimerSession(
      TimerSession(
        id: 'keep',
        createdAt: now,
        startedAt: now,
        endedAt: now,
        plannedSeconds: 600,
        completedSeconds: 600,
        isFinished: true,
        sessionType: SessionType.timer,
      ),
    );
    await repository.saveTimerSession(
      TimerSession(
        id: 'remove',
        createdAt: now,
        startedAt: now,
        endedAt: now,
        plannedSeconds: 600,
        completedSeconds: 300,
        isFinished: false,
        sessionType: SessionType.timer,
      ),
    );

    await repository.deleteSession('remove', SessionType.timer);

    final remaining = await repository.getTimerSessions();
    expect(remaining, hasLength(1));
    expect(remaining.single.id, 'keep');
  });

  test('deleteAllSessions clears both timer and focus history', () async {
    final now = DateTime.now();
    final repository = SessionRepository();
    await repository.saveTimerSession(
      TimerSession(
        id: 'timer-1',
        createdAt: now,
        startedAt: now,
        endedAt: now,
        plannedSeconds: 600,
        completedSeconds: 600,
        isFinished: true,
        sessionType: SessionType.timer,
      ),
    );
    await repository.saveFocusSession(
      FocusSession(
        id: 'focus-1',
        createdAt: now,
        endedAt: now,
        focusSeconds: 1500,
        breakSeconds: 300,
        cyclesPlanned: 1,
        cyclesCompleted: 1,
        totalFocusCompletedSeconds: 1500,
        isFinished: true,
      ),
    );

    await repository.deleteAllSessions();

    expect(await repository.getAllSessions(), isEmpty);
  });

  test('checkpoint round-trips through save, read, and clear', () async {
    final repository = SessionRepository();
    final startedAt = DateTime(2026, 6, 22, 9);
    final checkpoint = RunningCheckpoint(
      type: CheckpointType.focus,
      startedAt: startedAt,
      savedAt: startedAt.add(const Duration(minutes: 3)),
      wasRunning: true,
      plannedSeconds: 1500,
      accumulatedSeconds: 180,
      breakSeconds: 300,
      cyclesPlanned: 4,
      cyclesCompleted: 1,
      isBreakPhase: true,
      remainingInPhaseSeconds: 120,
      focusCompletedSeconds: 1680,
    );

    await repository.saveCheckpoint(checkpoint);
    final read = await repository.readCheckpoint();

    expect(read, isNotNull);
    expect(read!.type, CheckpointType.focus);
    expect(read.cyclesCompleted, 1);
    expect(read.isBreakPhase, isTrue);
    expect(read.focusCompletedSeconds, 1680);

    await repository.clearCheckpoint();
    expect(await repository.readCheckpoint(), isNull);
  });

  test(
    'discardCheckpointAsPartialSession saves a partial session and clears it',
    () async {
      final repository = SessionRepository();
      final startedAt = DateTime(2026, 6, 22, 9);
      final checkpoint = RunningCheckpoint(
        type: CheckpointType.timer,
        startedAt: startedAt,
        savedAt: startedAt,
        wasRunning: false,
        plannedSeconds: 600,
        accumulatedSeconds: 240,
      );
      await repository.saveCheckpoint(checkpoint);

      await repository.discardCheckpointAsPartialSession(checkpoint);

      final sessions = await repository.getTimerSessions();
      expect(sessions, hasLength(1));
      expect(sessions.single.isFinished, isFalse);
      expect(sessions.single.completedSeconds, 240);
      expect(await repository.readCheckpoint(), isNull);
    },
  );
}
