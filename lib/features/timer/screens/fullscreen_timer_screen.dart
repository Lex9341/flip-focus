import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/time_formatters.dart';
import '../../../data/models/running_checkpoint.dart';
import '../../../data/models/timer_session.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../data/services/feedback_service.dart';
import '../../../data/services/screen_awake_service.dart';
import '../controllers/timer_controller.dart';

class FullscreenTimerScreen extends StatefulWidget {
  const FullscreenTimerScreen({
    required this.plannedSeconds,
    this.resumeCheckpoint,
    super.key,
  });

  final int plannedSeconds;
  final RunningCheckpoint? resumeCheckpoint;

  @override
  State<FullscreenTimerScreen> createState() => _FullscreenTimerScreenState();
}

class _FullscreenTimerScreenState extends State<FullscreenTimerScreen>
    with WidgetsBindingObserver {
  late final DateTime _startedAt;
  late final CountdownController _controller;
  Timer? _overlayTimer;
  Timer? _checkpointTimer;
  bool _showOverlay = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final resume = widget.resumeCheckpoint;
    _startedAt = resume?.startedAt ?? DateTime.now();
    _controller = CountdownController(
      plannedSeconds: widget.plannedSeconds,
      initialAccumulatedSeconds: resume?.accumulatedSeconds ?? 0,
      onFinished: () => _save(isFinished: true),
    )..addListener(_refresh);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    unawaited(ScreenAwakeService.instance.enterFullscreenTimer());
    _controller.start();
    unawaited(_persistCheckpoint());
    _checkpointTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => unawaited(_persistCheckpoint()),
    );
  }

  Future<void> _persistCheckpoint() async {
    if (_saved) return;
    await SessionRepository.instance.saveCheckpoint(
      RunningCheckpoint(
        type: CheckpointType.timer,
        startedAt: _startedAt,
        savedAt: DateTime.now(),
        wasRunning: _controller.isRunning,
        plannedSeconds: widget.plannedSeconds,
        accumulatedSeconds: _controller.completedSeconds,
      ),
    );
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _revealControls() {
    _overlayTimer?.cancel();
    setState(() => _showOverlay = true);
    if (_controller.isRunning) {
      _overlayTimer = Timer(const Duration(milliseconds: 2600), () {
        if (mounted) setState(() => _showOverlay = false);
      });
    }
  }

  Future<void> _togglePause() async {
    if (_controller.isRunning) {
      await _controller.pause();
      _overlayTimer?.cancel();
    } else {
      _controller.resume();
      _revealControls();
    }
    unawaited(_persistCheckpoint());
  }

  Future<void> _save({required bool isFinished}) async {
    if (_saved) return;
    _saved = true;
    final endedAt = DateTime.now();
    await SessionRepository.instance.saveTimerSession(
      TimerSession(
        id: _startedAt.microsecondsSinceEpoch.toString(),
        createdAt: _startedAt,
        startedAt: _startedAt,
        endedAt: endedAt,
        plannedSeconds: widget.plannedSeconds,
        completedSeconds: isFinished
            ? widget.plannedSeconds
            : _controller.completedSeconds,
        isFinished: isFinished,
        sessionType: SessionType.timer,
      ),
    );
    await SessionRepository.instance.clearCheckpoint();
    if (isFinished) await FeedbackService.instance.notifyTimerCompleted();
  }

  Future<void> _clear() async {
    await _controller.pause();
    await _save(isFinished: false);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _overlayTimer?.cancel();
    _checkpointTimer?.cancel();
    _controller
      ..removeListener(_refresh)
      ..dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    unawaited(ScreenAwakeService.instance.leaveFullscreenTimer());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      unawaited(_controller.synchronize().then((_) => _persistCheckpoint()));
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _saved,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _clear();
    },
    child: Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _controller.isFinished ? null : _revealControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Text(
                    formatClock(_controller.remainingSeconds),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 132,
                      fontWeight: FontWeight.w300,
                      letterSpacing: -5,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
            AnimatedOpacity(
              opacity: _showOverlay && !_controller.isFinished ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: IgnorePointer(
                ignoring: !_showOverlay || _controller.isFinished,
                child: ColoredBox(
                  color: const Color(0x66000000),
                  child: Center(
                    child: Wrap(
                      spacing: 16,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: _togglePause,
                          icon: Icon(
                            _controller.isRunning
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                          label: Text(
                            _controller.isRunning
                                ? context.l10n.pause
                                : context.l10n.resume,
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _clear,
                          icon: const Icon(Icons.clear_rounded),
                          label: Text(context.l10n.clear),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_controller.isFinished)
              ColoredBox(
                color: AppColors.background,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.hourglass_bottom_rounded,
                        size: 44,
                        color: AppColors.accent,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        context.l10n.sessionComplete,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(context.l10n.done),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
