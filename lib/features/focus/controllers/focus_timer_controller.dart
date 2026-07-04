import 'dart:async';

import 'package:flutter/foundation.dart';

enum FocusPhase { focus, breakTime }

typedef FocusClock = DateTime Function();

class FocusTimerController extends ChangeNotifier {
  FocusTimerController({
    required this.focusSeconds,
    required this.breakSeconds,
    required this.cyclesPlanned,
    required this.onFinished,
    this.tickInterval = const Duration(milliseconds: 250),
    FocusPhase initialPhase = FocusPhase.focus,
    int? initialRemainingInPhaseSeconds,
    int initialCyclesCompleted = 0,
    int initialFocusCompletedSeconds = 0,
    FocusClock? clock,
  }) : _clock = clock ?? DateTime.now,
       _remainingInPhase = Duration(
         seconds:
             initialRemainingInPhaseSeconds ??
             (initialPhase == FocusPhase.focus ? focusSeconds : breakSeconds),
       ),
       _focusCompleted = Duration(seconds: initialFocusCompletedSeconds),
       cyclesCompleted = initialCyclesCompleted,
       phase = initialPhase;

  final int focusSeconds;
  final int breakSeconds;
  final int cyclesPlanned;
  final Future<void> Function() onFinished;
  final Duration tickInterval;
  final FocusClock _clock;

  Timer? _ticker;
  DateTime? _lastSynchronizedAt;
  Duration _remainingInPhase;
  Duration _focusCompleted;
  bool _completionTriggered = false;

  int cyclesCompleted;
  FocusPhase phase;
  bool isRunning = false;
  bool isFinished = false;

  int get remainingSeconds {
    if (_remainingInPhase <= Duration.zero) return 0;
    return (_remainingInPhase.inMilliseconds +
            Duration.millisecondsPerSecond -
            1) ~/
        Duration.millisecondsPerSecond;
  }

  int get totalFocusCompletedSeconds =>
      _focusCompleted.inMilliseconds ~/ Duration.millisecondsPerSecond;

  void start() => resume();

  void resume() {
    if (isRunning || isFinished) return;
    _lastSynchronizedAt = _clock();
    isRunning = true;
    _ticker?.cancel();
    _ticker = Timer.periodic(tickInterval, (_) => unawaited(synchronize()));
    notifyListeners();
  }

  Future<void> pause() async {
    if (!isRunning) return;
    await synchronize();
    isRunning = false;
    _lastSynchronizedAt = null;
    _ticker?.cancel();
    notifyListeners();
  }

  Future<void> synchronize() async {
    if (!isRunning || isFinished) return;
    final now = _clock();
    final last = _lastSynchronizedAt ?? now;
    var elapsed = now.difference(last);
    _lastSynchronizedAt = now;
    if (elapsed.isNegative) elapsed = Duration.zero;
    _consume(elapsed);
    notifyListeners();
    if (isFinished && !_completionTriggered) {
      _completionTriggered = true;
      await onFinished();
    }
  }

  void _consume(Duration elapsed) {
    while (elapsed > Duration.zero && !isFinished) {
      final consumed = elapsed < _remainingInPhase
          ? elapsed
          : _remainingInPhase;
      if (phase == FocusPhase.focus) _focusCompleted += consumed;
      _remainingInPhase -= consumed;
      elapsed -= consumed;
      if (_remainingInPhase <= Duration.zero) _advancePhase();
    }
  }

  void _advancePhase() {
    if (phase == FocusPhase.focus) {
      cyclesCompleted++;
      if (cyclesCompleted >= cyclesPlanned) {
        isFinished = true;
        isRunning = false;
        _ticker?.cancel();
        _lastSynchronizedAt = null;
        return;
      }
      if (breakSeconds > 0) {
        phase = FocusPhase.breakTime;
        _remainingInPhase = Duration(seconds: breakSeconds);
      } else {
        _remainingInPhase = Duration(seconds: focusSeconds);
      }
    } else {
      phase = FocusPhase.focus;
      _remainingInPhase = Duration(seconds: focusSeconds);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
