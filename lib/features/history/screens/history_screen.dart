import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/time_formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../data/models/session_summary.dart';
import '../../../data/repositories/session_repository.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _deleteSession(
    BuildContext context,
    SessionSummary session,
  ) async {
    final l10n = context.l10n;
    final confirmed = await _confirm(
      context,
      title: l10n.deleteSessionConfirmTitle,
      message: l10n.deleteSessionConfirmMessage,
    );
    if (!confirmed) return;
    await SessionRepository.instance.deleteSession(session.id, session.type);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.sessionDeleted)));
    }
  }

  Future<void> _deleteAll(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await _confirm(
      context,
      title: l10n.deleteAllConfirmTitle,
      message: l10n.deleteAllConfirmMessage,
    );
    if (!confirmed) return;
    await SessionRepository.instance.deleteAllSessions();
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.allSessionsDeleted)));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.history),
      actions: [
        ListenableBuilder(
          listenable: SessionRepository.instance,
          builder: (context, _) => FutureBuilder<List<SessionSummary>>(
            future: SessionRepository.instance.getAllSessions(),
            builder: (context, snapshot) {
              final hasSessions = (snapshot.data ?? const []).isNotEmpty;
              return IconButton(
                icon: const Icon(Icons.delete_sweep_outlined),
                tooltip: context.l10n.deleteAll,
                onPressed: hasSessions ? () => _deleteAll(context) : null,
              );
            },
          ),
        ),
      ],
    ),
    body: ResponsiveScaffold(
      child: ListenableBuilder(
        listenable: SessionRepository.instance,
        builder: (context, _) => FutureBuilder<List<SessionSummary>>(
          future: SessionRepository.instance.getAllSessions(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final sessions = snapshot.data!;
            if (sessions.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    context.l10n.historyEmpty,
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return ListView.separated(
              itemCount: sessions.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _HistoryRow(
                session: sessions[index],
                onDelete: () => _deleteSession(context, sessions[index]),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.session, required this.onDelete});

  final SessionSummary session;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final duration = session.isFinished
        ? formatDuration(session.completedSeconds, l10n)
        : '${formatDuration(session.completedSeconds, l10n)} / '
              '${formatDuration(session.plannedSeconds, l10n)}';
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Icon(
          session.type.name == 'focus'
              ? Icons.center_focus_strong
              : Icons.timer_outlined,
        ),
        title: Text(formatDate(session.date)),
        subtitle: Text(session.isFinished ? l10n.finished : l10n.partial),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(duration, style: Theme.of(context).textTheme.titleMedium),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.delete,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
