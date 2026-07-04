import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../repositories/app_preferences_repository.dart';

typedef CompletionSoundPlayer = Future<void> Function(String assetPath);

enum CompletionSoundPlaybackResult { played, silent, unavailable }

class FeedbackService {
  FeedbackService._();
  static final instance = FeedbackService._();

  final Set<AudioPlayer> _activePlayers = {};
  CompletionSoundPlayer? soundPlayerOverride;

  Future<void> notifyTimerCompleted() async {
    final preferences = AppPreferencesRepository.instance;
    final sound = preferences.completionSound;
    final assetPath = sound.assetPath;
    if (preferences.soundEnabled && assetPath != null) {
      await _safeCall(() async {
        await _playCompletionSound(assetPath);
      });
    }
    if (preferences.vibrationEnabled) {
      await _safeCall(HapticFeedback.vibrate);
    }
  }

  Future<CompletionSoundPlaybackResult> testCompletionSound() async {
    final preferences = AppPreferencesRepository.instance;
    final assetPath = preferences.completionSound.assetPath;
    if (!preferences.soundEnabled || assetPath == null) {
      return CompletionSoundPlaybackResult.silent;
    }
    return _playCompletionSound(assetPath);
  }

  Future<CompletionSoundPlaybackResult> _playCompletionSound(
    String assetPath,
  ) async {
    final override = soundPlayerOverride;
    if (override != null) {
      try {
        await override(assetPath);
        return CompletionSoundPlaybackResult.played;
      } on AudioPlayerException {
        return CompletionSoundPlaybackResult.unavailable;
      } on PlatformException {
        return CompletionSoundPlaybackResult.unavailable;
      }
    }

    final player = AudioPlayer();
    _activePlayers.add(player);
    try {
      await player.play(AssetSource(assetPath));
    } on AudioPlayerException {
      _activePlayers.remove(player);
      await player.dispose();
      return CompletionSoundPlaybackResult.unavailable;
    } on PlatformException {
      _activePlayers.remove(player);
      await player.dispose();
      return CompletionSoundPlaybackResult.unavailable;
    }
    unawaited(
      player.onPlayerComplete.first.then((_) async {
        _activePlayers.remove(player);
        await player.dispose();
      }),
    );
    return CompletionSoundPlaybackResult.played;
  }

  Future<void> _safeCall(Future<void> Function() callback) async {
    try {
      await callback();
    } on Object {
      // Completion feedback is optional and must never break session saving.
    }
  }
}
