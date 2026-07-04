import 'package:flutter/material.dart';

import 'core/routing/app_shell.dart';
import 'data/repositories/app_preferences_repository.dart';
import 'features/themes/controllers/theme_controller.dart';
import 'l10n/generated/app_localizations.dart';

class FlipFocusApp extends StatelessWidget {
  const FlipFocusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppPreferencesRepository.instance,
      builder: (context, _) {
        final language = AppPreferencesRepository.instance.language;
        return MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: ThemeController.instance.theme,
          locale: language == 'system' ? null : Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const AppShell(),
        );
      },
    );
  }
}
