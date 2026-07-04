import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/time_formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../core/widgets/section_title.dart';
import '../../../data/models/session_summary.dart';
import '../../../data/repositories/session_repository.dart';
import '../../history/screens/history_screen.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) => ResponsiveScaffold(
    child: ListenableBuilder(
      listenable: SessionRepository.instance,
      builder: (context, _) => FutureBuilder<_StatsData>(
        future: _load(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          return ListView(
            children: [
              Text(
                context.l10n.stats,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.statsDescription,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth >= 520
                      ? (constraints.maxWidth - 12) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _MetricCard(
                        width: width,
                        label: context.l10n.today,
                        value: formatDuration(
                          data.stats.todaySeconds,
                          context.l10n,
                        ),
                      ),
                      _MetricCard(
                        width: width,
                        label: context.l10n.week,
                        value: formatDuration(
                          data.stats.weekSeconds,
                          context.l10n,
                        ),
                      ),
                      _MetricCard(
                        width: width,
                        label: context.l10n.month,
                        value: formatDuration(
                          data.stats.monthSeconds,
                          context.l10n,
                        ),
                      ),
                      _MetricCard(
                        width: width,
                        label: context.l10n.allTime,
                        value: formatDuration(
                          data.stats.totalSeconds,
                          context.l10n,
                        ),
                      ),
                      _MetricCard(
                        width: width,
                        label: data.stats.bestDay == null
                            ? context.l10n.bestDay
                            : context.l10n.bestDayWithDate(
                                formatDate(data.stats.bestDay!),
                              ),
                        value: formatDuration(
                          data.stats.bestDaySeconds,
                          context.l10n,
                        ),
                      ),
                      _MetricCard(
                        width: width,
                        label: context.l10n.averagePerActiveDay,
                        value: formatDuration(
                          data.stats.averagePerDaySeconds,
                          context.l10n,
                        ),
                      ),
                      _MetricCard(
                        width: width,
                        label: context.l10n.sessions,
                        value: '${data.stats.sessionCount}',
                      ),
                      _MetricCard(
                        width: width,
                        label: context.l10n.partialSessions,
                        value: '${data.stats.partialCount}',
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SectionTitle(context.l10n.latestSessions),
                  TextButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => const HistoryScreen(),
                      ),
                    ),
                    child: Text(context.l10n.viewAll),
                  ),
                ],
              ),
              if (data.sessions.isEmpty)
                AppCard(
                  child: Text(
                    context.l10n.noSessionsYet,
                    textAlign: TextAlign.center,
                  ),
                )
              else
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      for (
                        var index = 0;
                        index < data.sessions.length;
                        index++
                      ) ...[
                        _StatsSessionRow(session: data.sessions[index]),
                        if (index < data.sessions.length - 1)
                          const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );

  Future<_StatsData> _load() async => _StatsData(
    stats: await SessionRepository.instance.getStatistics(),
    sessions: await SessionRepository.instance.getLatestSessions(10),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.width,
    required this.label,
    required this.value,
  });
  final double width;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    ),
  );
}

class _StatsSessionRow extends StatelessWidget {
  const _StatsSessionRow({required this.session});
  final SessionSummary session;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      session.type.name == 'focus'
          ? Icons.center_focus_strong
          : Icons.timer_outlined,
    ),
    title: Text(formatDate(session.date)),
    subtitle: Text(
      session.isFinished ? context.l10n.finished : context.l10n.partial,
    ),
    trailing: Text(
      session.isFinished
          ? formatDuration(session.completedSeconds, context.l10n)
          : '${formatDuration(session.completedSeconds, context.l10n)} / ${formatDuration(session.plannedSeconds, context.l10n)}',
      style: Theme.of(context).textTheme.titleLarge,
    ),
  );
}

class _StatsData {
  const _StatsData({required this.stats, required this.sessions});
  final SessionStatistics stats;
  final List<SessionSummary> sessions;
}
