import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../core/widgets/section_title.dart';
import 'fullscreen_focus_screen.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  int _focusMinutes = 25;
  int _breakMinutes = 5;
  int _cycles = 4;

  Future<void> _start() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => FullscreenFocusScreen(
          focusSeconds: _focusMinutes * 60,
          breakSeconds: _breakMinutes * 60,
          cycles: _cycles,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ResponsiveScaffold(
    child: ListView(
      children: [
        Text(
          context.l10n.focus,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.focusDescription,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        SectionTitle(context.l10n.sessionPlan),
        AppCard(
          child: Column(
            children: [
              _NumberSetting(
                label: context.l10n.focus,
                value: _focusMinutes,
                valueText: context.l10n.minutesValue(_focusMinutes),
                minimum: 1,
                maximum: 120,
                step: 5,
                onChanged: (value) => setState(() => _focusMinutes = value),
              ),
              const Divider(height: 28),
              _NumberSetting(
                label: context.l10n.breakLabel,
                value: _breakMinutes,
                valueText: context.l10n.minutesValue(_breakMinutes),
                minimum: 1,
                maximum: 30,
                step: 1,
                onChanged: (value) => setState(() => _breakMinutes = value),
              ),
              const Divider(height: 28),
              _NumberSetting(
                label: context.l10n.cycles,
                value: _cycles,
                valueText: '$_cycles',
                minimum: 1,
                maximum: 12,
                step: 1,
                onChanged: (value) => setState(() => _cycles = value),
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                label: context.l10n.start,
                icon: Icons.play_arrow_rounded,
                onPressed: _start,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _NumberSetting extends StatelessWidget {
  const _NumberSetting({
    required this.label,
    required this.value,
    required this.valueText,
    required this.minimum,
    required this.maximum,
    required this.step,
    required this.onChanged,
  });

  final String label;
  final int value;
  final String valueText;
  final int minimum;
  final int maximum;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(label, style: Theme.of(context).textTheme.titleLarge),
      ),
      IconButton(
        onPressed: value > minimum
            ? () => onChanged((value - step).clamp(minimum, maximum))
            : null,
        icon: const Icon(Icons.remove_circle_outline),
      ),
      SizedBox(width: 78, child: Text(valueText, textAlign: TextAlign.center)),
      IconButton(
        onPressed: value < maximum
            ? () => onChanged((value + step).clamp(minimum, maximum))
            : null,
        icon: const Icon(Icons.add_circle_outline),
      ),
    ],
  );
}
