import 'dart:async';

import 'package:flutter/foundation.dart';

typedef Clock = DateTime Function();

class CountdownController extends ChangeNotifier {
  CountdownController({
    required this.plannedSeconds,
    required this.onFinished,
    this.tickInterval = const Duration(milliseconds: 250),
    int initialAccumulatedSeconds = 0,
    Clock? clock,
  }) : _clock = clock ?? DateTime.now,
       _accumulatedActive = Duration(
         seconds: initialAccumulatedSeconds.clamp(0, plannedSeconds),
       );

  final int plannedSeconds;
  final Future<void> Function() onFinished;
  final Duration tickInterval;
  final Clock _clock;

  Timer? _ticker;
  DateTime? _activeStartedAt;
  Duration _accumulatedActive;
  bool _completionTriggered = false;

  bool isRunning = false;
  bool isFinished = false;
  DateTime? expectedEndAt;

  Duration get _plannedDuration => Duration(seconds: plannedSeconds);

  Duration get _activeDuration {
    var duration = _accumulatedActive;
    if (isRunning && _activeStartedAt != null) {
      final currentSegment = _clock().difference(_activeStartedAt!);
      if (!currentSegment.isNegative) duration += currentSegment;
    }
    if (duration > _plannedDuration) return _plannedDuration;
    return duration;
  }

  int get completedSeconds => isFinished
      ? plannedSeconds
      : _activeDuration.inMilliseconds ~/ Duration.millisecondsPerSecond;

  int get remainingSeconds {
    final remaining = _plannedDuration - _activeDuration;
    if (remaining <= Duration.zero) return 0;
    return (remaining.inMilliseconds + Duration.millisecondsPerSecond - 1) ~/
        Duration.millisecondsPerSecond;
  }

  void start() => resume();

  void resume() {
    if (isFinished || isRunning) return;
    final now = _clock();
    _activeStartedAt = now;
    expectedEndAt = now.add(_plannedDuration - _accumulatedActive);
    isRunning = true;
    _ticker?.cancel();
    _ticker = Timer.periodic(tickInterval, (_) => unawaited(synchronize()));
    notifyListeners();
  }

  Future<void> pause() async {
    if (!isRunning) return;
    await synchronize();
    if (isFinished) return;
    final now = _clock();
    final activeStartedAt = _activeStartedAt;
    if (activeStartedAt != null) {
      final segment = now.difference(activeStartedAt);
      if (!segment.isNegative) _accumulatedActive += segment;
    }
    if (_accumulatedActive > _plannedDuration) {
      _accumulatedActive = _plannedDuration;
    }
    _activeStartedAt = null;
    expectedEndAt = null;
    isRunning = false;
    _ticker?.cancel();
    notifyListeners();
  }

  Future<void> synchronize() async {
    if (!isRunning || isFinished) return;
    final endAt = expectedEndAt;
    if (endAt != null && !_clock().isBefore(endAt)) {
      _accumulatedActive = _plannedDuration;
      _activeStartedAt = null;
      expectedEndAt = null;
      isRunning = false;
      isFinished = true;
      _ticker?.cancel();
      notifyListeners();
      if (!_completionTriggered) {
        _completionTriggered = true;
        await onFinished();
      }
      return;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
