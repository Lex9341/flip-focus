import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/time_formatters.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../core/widgets/section_title.dart';
import '../../../data/models/session_summary.dart';
import '../../../data/repositories/session_repository.dart';
import '../../timer/screens/fullscreen_timer_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _minutes = 25;
  late Future<List<SessionSummary>> _recentSessions;

  @override
  void initState() {
    super.initState();
    SessionRepository.instance.addListener(_onRepositoryChanged);
    _reload();
  }

  void _onRepositoryChanged() {
    if (mounted) setState(_reload);
  }

  @override
  void dispose() {
    SessionRepository.instance.removeListener(_onRepositoryChanged);
    super.dispose();
  }

  void _reload() {
    _recentSessions = SessionRepository.instance.getLatestSessions();
  }

  Future<void> _chooseCustomTime() async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: _minutes.toString());
    final value = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          String? errorText;
          final parsed = int.tryParse(controller.text);
          if (controller.text.isNotEmpty &&
              (parsed == null || parsed <= 0 || parsed > 1440)) {
            errorText = l10n.customTimeInvalid;
          }
          return AlertDialog(
            title: Text(l10n.customTime),
            content: TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              onChanged: (_) => setDialogState(() {}),
              decoration: InputDecoration(
                labelText: l10n.minutesInput,
                errorText: errorText,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: errorText != null || parsed == null
                    ? null
                    : () => Navigator.pop(context, parsed),
                child: Text(l10n.set),
              ),
            ],
          );
        },
      ),
    );
    controller.dispose();
    if (value != null && mounted) setState(() => _minutes = value);
  }

  Future<void> _startTimer() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => FullscreenTimerScreen(plannedSeconds: _minutes * 60),
      ),
    );
    if (mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) => ResponsiveScaffold(
    child: ListView(
      children: [
        Text(
          context.l10n.appTitle,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.chooseTimeDescription,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        SectionTitle(context.l10n.timer),
        AppCard(
          child: Column(
            children: [
              Text(
                context.l10n.minutesValue(_minutes),
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final minutes in AppConstants.quickMinutes)
                    ChoiceChip(
                      label: Text('$minutes'),
                      selected: _minutes == minutes,
                      onSelected: (_) => setState(() => _minutes = minutes),
                    ),
                  ActionChip(
                    label: Text(context.l10n.custom),
                    avatar: const Icon(Icons.tune, size: 18),
                    onPressed: _chooseCustomTime,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: context.l10n.start,
                icon: Icons.play_arrow_rounded,
                onPressed: _startTimer,
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        SectionTitle(context.l10n.recentSessions),
        FutureBuilder<List<SessionSummary>>(
          future: _recentSessions,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            final sessions = snapshot.data ?? const [];
            if (sessions.isEmpty) {
              return AppCard(
                child: Column(
                  children: [
                    const Icon(Icons.hourglass_empty_rounded, size: 34),
                    const SizedBox(height: 10),
                    Text(
                      context.l10n.completedTimeEmpty,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }
            return AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: Column(
                children: [
                  for (var index = 0; index < sessions.length; index++) ...[
                    _SessionRow(session: sessions[index]),
                    if (index < sessions.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    ),
  );
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});
  final SessionSummary session;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final duration = session.isFinished
        ? formatDuration(session.completedSeconds, l10n)
        : '${formatDuration(session.completedSeconds, l10n)} / ${formatDuration(session.plannedSeconds, l10n)}';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(formatDate(session.date)),
      subtitle: Text(session.type.name == 'focus' ? l10n.focus : l10n.timer),
      trailing: Text(duration, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}
