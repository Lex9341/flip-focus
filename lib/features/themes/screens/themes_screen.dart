import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../data/repositories/app_preferences_repository.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/billing_repository.dart';
import '../controllers/theme_controller.dart';

class ThemesScreen extends StatelessWidget {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.themes)),
    body: ResponsiveScaffold(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          AppPreferencesRepository.instance,
          BillingRepository.instance,
          AuthRepository.instance,
        ]),
        builder: (context, _) {
          final hasVip = BillingRepository.instance.hasVip;
          return ListView(
            children: [
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _ThemeTile(
                      label: context.l10n.darkGrey,
                      choice: AppThemeChoice.darkGrey,
                      colors: const [Color(0xFF202124), Color(0xFF8995C7)],
                    ),
                    const Divider(height: 1),
                    _ThemeTile(
                      label: context.l10n.softLight,
                      choice: AppThemeChoice.softLight,
                      colors: const [Color(0xFFEAE8E3), Color(0xFF7C86B2)],
                    ),
                    const Divider(height: 1),
                    _ThemeTile(
                      label: context.l10n.cleanGrey,
                      choice: AppThemeChoice.cleanGrey,
                      colors: const [Color(0xFF292B2E), Color(0xFF9AA0A8)],
                    ),
                    if (hasVip) ...[
                      const Divider(height: 1),
                      _ThemeTile(
                        label: context.l10n.amberGold,
                        choice: AppThemeChoice.amberGold,
                        colors: const [Color(0xFF201C17), Color(0xFFCE9B4C)],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (hasVip)
                AppCard(
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome_outlined),
                      const SizedBox(width: 14),
                      Expanded(child: Text(context.l10n.vipUnlocked)),
                    ],
                  ),
                )
              else
                const _VipUpgradeCard(),
            ],
          );
        },
      ),
    ),
  );
}

class _VipUpgradeCard extends StatelessWidget {
  const _VipUpgradeCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final billing = BillingRepository.instance;
    final isSignedIn = AuthRepository.instance.isSignedIn;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lock_outline),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.vipThemeCollection,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(l10n.vipDescriptionReal),
                  ],
                ),
              ),
            ],
          ),
          if (billing.lastError != null) ...[
            const SizedBox(height: 10),
            Text(
              billing.lastError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          if (!isSignedIn)
            Text(l10n.signInToUpgrade, textAlign: TextAlign.center)
          else
            PrimaryButton(
              label: billing.isPurchasing ? l10n.purchasePending : l10n.upgradeToVip,
              onPressed: billing.isPurchasing ? null : billing.purchaseVip,
            ),
        ],
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.label,
    required this.choice,
    required this.colors,
  });
  final String label;
  final AppThemeChoice choice;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: () => ThemeController.instance.select(choice),
    title: Text(label),
    leading: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final color in colors)
          Container(width: 22, height: 34, color: color),
      ],
    ),
    trailing: Icon(
      ThemeController.instance.choice == choice
          ? Icons.check_circle
          : Icons.circle_outlined,
    ),
  );
}
