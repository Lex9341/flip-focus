import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../data/models/completion_sound.dart';
import '../../../data/repositories/app_preferences_repository.dart';
import '../../../data/services/feedback_service.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _chooseLanguage(BuildContext context) async {
    final preferences = AppPreferencesRepository.instance;
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(context.l10n.systemDefault),
              trailing: preferences.language == 'system'
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.pop(context, 'system'),
            ),
            ListTile(
              title: Text(context.l10n.english),
              trailing: preferences.language == 'en'
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.pop(context, 'en'),
            ),
            ListTile(
              title: Text(context.l10n.russian),
              trailing: preferences.language == 'ru'
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.pop(context, 'ru'),
            ),
          ],
        ),
      ),
    );
    if (selected != null) await preferences.setLanguage(selected);
  }

  Future<void> _chooseCompletionSound(BuildContext context) async {
    final preferences = AppPreferencesRepository.instance;
    final selected = await showModalBottomSheet<CompletionSound>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final sound in CompletionSound.values)
              ListTile(
                leading: Icon(
                  sound.isSilent
                      ? Icons.volume_off_outlined
                      : Icons.music_note_outlined,
                ),
                title: Text(sound.label),
                trailing: preferences.completionSound == sound
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.pop(context, sound),
              ),
          ],
        ),
      ),
    );
    if (selected != null) await preferences.setCompletionSound(selected);
  }

  String _languageLabel(BuildContext context, String language) =>
      switch (language) {
        'en' => context.l10n.english,
        'ru' => context.l10n.russian,
        _ => context.l10n.systemDefault,
      };

  Future<void> _testCompletionSound(BuildContext context) async {
    final result = await FeedbackService.instance.testCompletionSound();
    if (!context.mounted) return;
    if (result == CompletionSoundPlaybackResult.unavailable &&
        defaultTargetPlatform == TargetPlatform.linux) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Linux audio plugins are missing. Install GStreamer plugins to enable sounds.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.settings)),
    body: ResponsiveScaffold(
      child: ListenableBuilder(
        listenable: AppPreferencesRepository.instance,
        builder: (context, _) {
          final preferences = AppPreferencesRepository.instance;
          return ListView(
            children: [
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.language),
                      title: Text(context.l10n.language),
                      subtitle: Text(
                        _languageLabel(context, preferences.language),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _chooseLanguage(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.volume_up_outlined),
                      title: Text(context.l10n.sound),
                      subtitle: Text(preferences.completionSound.label),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _chooseCompletionSound(context),
                    ),
                    ListTile(
                      leading: const Icon(Icons.play_arrow_outlined),
                      title: const Text('Test sound'),
                      onTap: () => _testCompletionSound(context),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.vibration),
                      title: Text(context.l10n.vibration),
                      value: preferences.vibrationEnabled,
                      onChanged: preferences.setVibrationEnabled,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.light_mode_outlined),
                      title: Text(context.l10n.keepScreenAwake),
                      value: preferences.keepScreenAwakeEnabled,
                      onChanged: preferences.setKeepScreenAwakeEnabled,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: Text(context.l10n.privacyPolicy),
                      subtitle: Text(context.l10n.localDataOnly),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const PrivacyPolicyScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
