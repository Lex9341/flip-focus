import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/time_formatters.dart';
import '../../../data/models/focus_session.dart';
import '../../../data/models/running_checkpoint.dart';
import '../../../data/repositories/session_repository.dart';
import '../../../data/services/feedback_service.dart';
import '../../../data/services/screen_awake_service.dart';
import '../controllers/focus_timer_controller.dart';

class FullscreenFocusScreen extends StatefulWidget {
  const FullscreenFocusScreen({
    required this.focusSeconds,
    required this.breakSeconds,
    required this.cycles,
    this.resumeCheckpoint,
    super.key,
  });

  final int focusSeconds;
  final int breakSeconds;
  final int cycles;
  final RunningCheckpoint? resumeCheckpoint;

  @override
  State<FullscreenFocusScreen> createState() => _FullscreenFocusScreenState();
}

class _FullscreenFocusScreenState extends State<FullscreenFocusScreen>
    with WidgetsBindingObserver {
  late final DateTime _startedAt;
  late final FocusTimerController _controller;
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
    _controller = FocusTimerController(
      focusSeconds: widget.focusSeconds,
      breakSeconds: widget.breakSeconds,
      cyclesPlanned: widget.cycles,
      initialPhase: resume?.isBreakPhase ?? false
          ? FocusPhase.breakTime
          : FocusPhase.focus,
      initialRemainingInPhaseSeconds: resume?.remainingInPhaseSeconds,
      initialCyclesCompleted: resume?.cyclesCompleted ?? 0,
      initialFocusCompletedSeconds: resume?.focusCompletedSeconds ?? 0,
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
        type: CheckpointType.focus,
        startedAt: _startedAt,
        savedAt: DateTime.now(),
        wasRunning: _controller.isRunning,
        plannedSeconds: widget.focusSeconds,
        accumulatedSeconds: _controller.totalFocusCompletedSeconds,
        breakSeconds: widget.breakSeconds,
        cyclesPlanned: widget.cycles,
        cyclesCompleted: _controller.cyclesCompleted,
        isBreakPhase: _controller.phase == FocusPhase.breakTime,
        remainingInPhaseSeconds: _controller.remainingSeconds,
        focusCompletedSeconds: _controller.totalFocusCompletedSeconds,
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
    await SessionRepository.instance.saveFocusSession(
      FocusSession(
        id: _startedAt.microsecondsSinceEpoch.toString(),
        createdAt: _startedAt,
        endedAt: DateTime.now(),
        focusSeconds: widget.focusSeconds,
        breakSeconds: widget.breakSeconds,
        cyclesPlanned: widget.cycles,
        cyclesCompleted: _controller.cyclesCompleted,
        totalFocusCompletedSeconds: _controller.totalFocusCompletedSeconds,
        isFinished: isFinished,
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
  Widget build(BuildContext context) {
    final phaseLabel = _controller.phase == FocusPhase.focus
        ? context.l10n.focus
        : context.l10n.breakLabel;
    return PopScope(
      canPop: _saved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _clear();
      },
      child: Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _controller.isFinished ? null : _revealControls,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      phaseLabel,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Text(
                          formatClock(_controller.remainingSeconds),
                          style: const TextStyle(
                            fontSize: 124,
                            fontWeight: FontWeight.w300,
                            letterSpacing: -5,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    Text(
                      context.l10n.cycleProgress(
                        (_controller.cyclesCompleted + 1).clamp(
                          1,
                          widget.cycles,
                        ),
                        widget.cycles,
                      ),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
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
                          Icons.center_focus_strong,
                          size: 44,
                          color: AppColors.accent,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          context.l10n.focusComplete,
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
}
