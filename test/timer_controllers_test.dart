import 'package:flip_focus/data/models/completion_sound.dart';
import 'package:flip_focus/data/repositories/app_preferences_repository.dart';
import 'package:flip_focus/data/services/feedback_service.dart';
import 'package:flip_focus/features/focus/controllers/focus_timer_controller.dart';
import 'package:flip_focus/features/timer/controllers/timer_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPreferencesRepository.instance.initialize();
    await AppPreferencesRepository.instance.setCompletionSound(
      CompletionSound.softBell,
    );
    await AppPreferencesRepository.instance.setVibrationEnabled(false);
    FeedbackService.instance.soundPlayerOverride = null;
  });

  tearDown(() {
    FeedbackService.instance.soundPlayerOverride = null;
  });

  test('timer completes from real elapsed time and only once', () async {
    final clock = _FakeClock();
    var completions = 0;
    final controller = CountdownController(
      plannedSeconds: 10,
      clock: clock.call,
      tickInterval: const Duration(days: 1),
      onFinished: () async => completions++,
    );
    addTearDown(controller.dispose);

    controller.start();
    clock.advance(const Duration(seconds: 12));
    await controller.synchronize();
    await controller.synchronize();

    expect(controller.isFinished, isTrue);
    expect(controller.remainingSeconds, 0);
    expect(controller.completedSeconds, 10);
    expect(completions, 1);
  });

  test('partial clear uses real active elapsed time', () async {
    final clock = _FakeClock();
    final controller = CountdownController(
      plannedSeconds: 30 * 60,
      clock: clock.call,
      tickInterval: const Duration(days: 1),
      onFinished: () async {},
    );
    addTearDown(controller.dispose);

    controller.start();
    clock.advance(const Duration(minutes: 18));
    await controller.pause();

    expect(controller.completedSeconds, 18 * 60);
    expect(controller.remainingSeconds, 12 * 60);
    expect(controller.isFinished, isFalse);
  });

  test('pause does not increase completed time', () async {
    final clock = _FakeClock();
    final controller = CountdownController(
      plannedSeconds: 60,
      clock: clock.call,
      tickInterval: const Duration(days: 1),
      onFinished: () async {},
    );
    addTearDown(controller.dispose);

    controller.start();
    clock.advance(const Duration(seconds: 15));
    await controller.pause();
    clock.advance(const Duration(minutes: 5));

    expect(controller.completedSeconds, 15);
    expect(controller.remainingSeconds, 45);
  });

  test('resume continues from accumulated active time', () async {
    final clock = _FakeClock();
    final controller = CountdownController(
      plannedSeconds: 60,
      clock: clock.call,
      tickInterval: const Duration(days: 1),
      onFinished: () async {},
    );
    addTearDown(controller.dispose);

    controller.start();
    clock.advance(const Duration(seconds: 15));
    await controller.pause();
    clock.advance(const Duration(minutes: 2));
    controller.resume();
    clock.advance(const Duration(seconds: 20));
    await controller.synchronize();

    expect(controller.completedSeconds, 35);
    expect(controller.remainingSeconds, 25);
  });

  test('countdown resumes from an initial accumulated checkpoint', () async {
    final clock = _FakeClock();
    final controller = CountdownController(
      plannedSeconds: 60,
      initialAccumulatedSeconds: 40,
      clock: clock.call,
      tickInterval: const Duration(days: 1),
      onFinished: () async {},
    );
    addTearDown(controller.dispose);

    expect(controller.completedSeconds, 40);
    expect(controller.remainingSeconds, 20);

    controller.start();
    clock.advance(const Duration(seconds: 5));
    await controller.synchronize();

    expect(controller.completedSeconds, 45);
  });

  test(
    'countdown clamps an initial accumulated checkpoint to the plan',
    () async {
      final controller = CountdownController(
        plannedSeconds: 60,
        initialAccumulatedSeconds: 999,
        onFinished: () async {},
      );
      addTearDown(controller.dispose);

      expect(controller.completedSeconds, 60);
      expect(controller.remainingSeconds, 0);
    },
  );

  test('focus controller resumes mid-break with prior progress', () async {
    final clock = _FakeClock();
    final controller = FocusTimerController(
      focusSeconds: 10,
      breakSeconds: 5,
      cyclesPlanned: 2,
      initialPhase: FocusPhase.breakTime,
      initialRemainingInPhaseSeconds: 3,
      initialCyclesCompleted: 1,
      initialFocusCompletedSeconds: 10,
      clock: clock.call,
      tickInterval: const Duration(days: 1),
      onFinished: () async {},
    );
    addTearDown(controller.dispose);

    expect(controller.phase, FocusPhase.breakTime);
    expect(controller.remainingSeconds, 3);
    expect(controller.totalFocusCompletedSeconds, 10);

    controller.start();
    clock.advance(const Duration(seconds: 3));
    await controller.synchronize();

    expect(controller.phase, FocusPhase.focus);
    expect(controller.totalFocusCompletedSeconds, 10);
  });

  test('focus background elapsed crosses phases but excludes breaks', () async {
    final clock = _FakeClock();
    final controller = FocusTimerController(
      focusSeconds: 10,
      breakSeconds: 5,
      cyclesPlanned: 2,
      clock: clock.call,
      tickInterval: const Duration(days: 1),
      onFinished: () async {},
    );
    addTearDown(controller.dispose);

    controller.start();
    clock.advance(const Duration(seconds: 25));
    await controller.synchronize();

    expect(controller.isFinished, isTrue);
    expect(controller.cyclesCompleted, 2);
    expect(controller.totalFocusCompletedSeconds, 20);
  });

  test('silent mode does not trigger completion sound call', () async {
    await AppPreferencesRepository.instance.setCompletionSound(
      CompletionSound.silent,
    );
    var soundCalls = 0;
    FeedbackService.instance.soundPlayerOverride = (_) async => soundCalls++;

    await FeedbackService.instance.notifyTimerCompleted();

    expect(soundCalls, 0);
  });

  test('timer completion calls selected completion sound service', () async {
    final clock = _FakeClock();
    String? playedAsset;
    FeedbackService.instance.soundPlayerOverride = (assetPath) async {
      playedAsset = assetPath;
    };
    final controller = CountdownController(
      plannedSeconds: 1,
      clock: clock.call,
      tickInterval: const Duration(days: 1),
      onFinished: FeedbackService.instance.notifyTimerCompleted,
    );
    addTearDown(controller.dispose);

    controller.start();
    clock.advance(const Duration(seconds: 2));
    await controller.synchronize();

    expect(playedAsset, CompletionSound.softBell.assetPath);
  });

  test('test completion sound reports platform audio failures', () async {
    FeedbackService.instance.soundPlayerOverride = (_) async {
      throw PlatformException(code: 'audio_error');
    };

    final result = await FeedbackService.instance.testCompletionSound();

    expect(result, CompletionSoundPlaybackResult.unavailable);
  });
}

class _FakeClock {
  DateTime now = DateTime(2026, 6, 22, 12);

  DateTime call() => now;

  void advance(Duration duration) => now = now.add(duration);
}
