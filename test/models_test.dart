import 'package:flip_focus/data/models/focus_session.dart';
import 'package:flip_focus/data/models/timer_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('TimerSession round-trips and preserves partial time', () {
    final now = DateTime(2026, 6, 22, 10);
    final session = TimerSession(
      id: 'timer-1',
      createdAt: now,
      startedAt: now,
      endedAt: now.add(const Duration(minutes: 18)),
      plannedSeconds: 30 * 60,
      completedSeconds: 18 * 60,
      isFinished: false,
      sessionType: SessionType.timer,
    );

    final restored = TimerSession.fromJson(session.toJson());
    expect(restored.completedSeconds, 18 * 60);
    expect(restored.plannedSeconds, 30 * 60);
    expect(restored.isFinished, isFalse);
    expect(restored.copyWith(isFinished: true).isFinished, isTrue);
  });

  test('FocusSession round-trips focus-only completed time', () {
    final now = DateTime(2026, 6, 22, 10);
    final session = FocusSession(
      id: 'focus-1',
      createdAt: now,
      endedAt: now.add(const Duration(minutes: 55)),
      focusSeconds: 25 * 60,
      breakSeconds: 5 * 60,
      cyclesPlanned: 2,
      cyclesCompleted: 2,
      totalFocusCompletedSeconds: 50 * 60,
      isFinished: true,
    );

    final restored = FocusSession.fromJson(session.toJson());
    expect(restored.totalFocusCompletedSeconds, 50 * 60);
    expect(restored.breakSeconds, 5 * 60);
    expect(restored.copyWith(cyclesCompleted: 1).cyclesCompleted, 1);
  });
}
