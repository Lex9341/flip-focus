import 'package:flip_focus/data/repositories/app_preferences_repository.dart';
import 'package:flip_focus/data/models/completion_sound.dart';
import 'package:flip_focus/features/themes/controllers/theme_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('app preferences survive repository recreation', () async {
    final first = AppPreferencesRepository.instance;
    await first.initialize();
    await first.setTheme('cleanGrey');
    await first.setSoundEnabled(false);
    await first.setVibrationEnabled(false);
    await first.setKeepScreenAwakeEnabled(true);
    await first.setLanguage('ru');
    expect(ThemeController.instance.choice, AppThemeChoice.cleanGrey);

    final restored = AppPreferencesRepository();
    await restored.initialize();

    expect(restored.themeName, 'cleanGrey');
    expect(restored.soundEnabled, isFalse);
    expect(restored.completionSound, CompletionSound.silent);
    expect(restored.vibrationEnabled, isFalse);
    expect(restored.keepScreenAwakeEnabled, isTrue);
    expect(restored.language, 'ru');
  });

  test('default completion sound preference is soft bell', () async {
    final repository = AppPreferencesRepository();
    await repository.initialize();

    expect(repository.completionSound, CompletionSound.softBell);
    expect(repository.soundEnabled, isTrue);
  });

  test('selected completion sound is saved and restored', () async {
    final first = AppPreferencesRepository();
    await first.initialize();
    await first.setCompletionSound(CompletionSound.calmChime);

    final restored = AppPreferencesRepository();
    await restored.initialize();

    expect(restored.completionSound, CompletionSound.calmChime);
    expect(restored.soundEnabled, isTrue);
  });

  test('silent completion sound disables saved sound playback', () async {
    final first = AppPreferencesRepository();
    await first.initialize();
    await first.setCompletionSound(CompletionSound.silent);

    final restored = AppPreferencesRepository();
    await restored.initialize();

    expect(restored.completionSound, CompletionSound.silent);
    expect(restored.soundEnabled, isFalse);
  });
}
