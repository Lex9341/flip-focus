import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/app_preferences_repository.dart';

enum AppThemeChoice { darkGrey, softLight, cleanGrey, amberGold }

class ThemeController {
  ThemeController._();
  static final instance = ThemeController._();

  AppThemeChoice get choice => AppThemeChoice.values.firstWhere(
    (choice) => choice.name == AppPreferencesRepository.instance.themeName,
    orElse: () => AppThemeChoice.darkGrey,
  );

  ThemeData get theme => switch (choice) {
    AppThemeChoice.darkGrey => AppTheme.dark,
    AppThemeChoice.softLight => AppTheme.softLight,
    AppThemeChoice.cleanGrey => AppTheme.cleanGrey,
    AppThemeChoice.amberGold => AppTheme.amberGold,
  };

  Future<void> select(AppThemeChoice value) async {
    if (choice == value) return;
    await AppPreferencesRepository.instance.setTheme(value.name);
  }
}
