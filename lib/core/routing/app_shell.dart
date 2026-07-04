import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../../data/models/running_checkpoint.dart';
import '../../data/repositories/session_repository.dart';
import '../../features/account/screens/account_screen.dart';
import '../../features/focus/screens/focus_screen.dart';
import '../../features/focus/screens/fullscreen_focus_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/stats/screens/stats_screen.dart';
import '../../features/timer/screens/fullscreen_timer_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  bool _checkedForRecovery = false;

  static const _screens = <Widget>[
    HomeScreen(),
    FocusScreen(),
    StatsScreen(),
    AccountScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkRecovery());
  }

  Future<void> _checkRecovery() async {
    if (_checkedForRecovery) return;
    _checkedForRecovery = true;
    final checkpoint = await SessionRepository.instance.readCheckpoint();
    if (checkpoint == null || !mounted) return;
    final l10n = context.l10n;
    final resume = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.resumeSessionTitle),
        content: Text(l10n.resumeSessionMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.discardAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.resumeAction),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (resume ?? false) {
      if (checkpoint.type == CheckpointType.timer) {
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => FullscreenTimerScreen(
              plannedSeconds: checkpoint.plannedSeconds,
              resumeCheckpoint: checkpoint,
            ),
          ),
        );
      } else {
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => FullscreenFocusScreen(
              focusSeconds: checkpoint.plannedSeconds,
              breakSeconds: checkpoint.breakSeconds,
              cycles: checkpoint.cyclesPlanned,
              resumeCheckpoint: checkpoint,
            ),
          ),
        );
      }
    } else {
      await SessionRepository.instance.discardCheckpointAsPartialSession(
        checkpoint,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: context.l10n.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.center_focus_strong_outlined),
            selectedIcon: const Icon(Icons.center_focus_strong),
            label: context.l10n.focus,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart),
            label: context.l10n.stats,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: context.l10n.account,
          ),
        ],
      ),
    );
  }
}
