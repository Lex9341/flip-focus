import 'package:wakelock_plus/wakelock_plus.dart';

import '../repositories/app_preferences_repository.dart';

class ScreenAwakeService {
  ScreenAwakeService._();
  static final instance = ScreenAwakeService._();

  Future<void> enterFullscreenTimer() async {
    try {
      if (AppPreferencesRepository.instance.keepScreenAwakeEnabled) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } on Object {
      // Wakelock support differs by platform; a failure must not stop a timer.
    }
  }

  Future<void> leaveFullscreenTimer() async {
    try {
      await WakelockPlus.disable();
    } on Object {
      // Best-effort cleanup on unsupported platforms.
    }
  }
}
