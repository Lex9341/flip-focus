import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/completion_sound.dart';

class AppPreferencesRepository extends ChangeNotifier {
  AppPreferencesRepository();

  static final instance = AppPreferencesRepository();

  static const _themeKey = 'app_theme';
  static const _soundKey = 'sound_enabled';
  static const _completionSoundKey = 'completion_sound';
  static const _vibrationKey = 'vibration_enabled';
  static const _keepAwakeKey = 'keep_screen_awake_enabled';
  static const _languageKey = 'language';

  SharedPreferences? _preferences;
  String themeName = 'darkGrey';
  bool soundEnabled = true;
  CompletionSound completionSound = CompletionSound.softBell;
  bool vibrationEnabled = true;
  bool keepScreenAwakeEnabled = false;
  String language = 'system';

  Future<void> initialize() async {
    final preferences = _preferences ??= await SharedPreferences.getInstance();
    themeName = preferences.getString(_themeKey) ?? themeName;
    soundEnabled = preferences.getBool(_soundKey) ?? soundEnabled;
    final savedCompletionSound = preferences.getString(_completionSoundKey);
    completionSound = savedCompletionSound == null && !soundEnabled
        ? CompletionSound.silent
        : CompletionSound.fromStorageValue(savedCompletionSound);
    vibrationEnabled = preferences.getBool(_vibrationKey) ?? vibrationEnabled;
    keepScreenAwakeEnabled =
        preferences.getBool(_keepAwakeKey) ?? keepScreenAwakeEnabled;
    language = preferences.getString(_languageKey) ?? language;
    notifyListeners();
  }

  Future<void> setTheme(String value) async {
    themeName = value;
    notifyListeners();
    await _requirePreferences().setString(_themeKey, value);
  }

  Future<void> setSoundEnabled(bool value) async {
    soundEnabled = value;
    notifyListeners();
    await _requirePreferences().setBool(_soundKey, value);
  }

  Future<void> setCompletionSound(CompletionSound value) async {
    completionSound = value;
    soundEnabled = !value.isSilent;
    notifyListeners();
    final preferences = _requirePreferences();
    await preferences.setString(_completionSoundKey, value.storageValue);
    await preferences.setBool(_soundKey, soundEnabled);
  }

  Future<void> setVibrationEnabled(bool value) async {
    vibrationEnabled = value;
    notifyListeners();
    await _requirePreferences().setBool(_vibrationKey, value);
  }

  Future<void> setKeepScreenAwakeEnabled(bool value) async {
    keepScreenAwakeEnabled = value;
    notifyListeners();
    await _requirePreferences().setBool(_keepAwakeKey, value);
  }

  Future<void> setLanguage(String value) async {
    language = value;
    notifyListeners();
    await _requirePreferences().setString(_languageKey, value);
  }

  SharedPreferences _requirePreferences() {
    final preferences = _preferences;
    if (preferences == null) {
      throw StateError(
        'AppPreferencesRepository.initialize must be called first.',
      );
    }
    return preferences;
  }
}
