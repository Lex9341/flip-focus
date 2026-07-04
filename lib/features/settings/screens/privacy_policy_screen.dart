import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/responsive_scaffold.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final statements = [
      l10n.privacyAccountsOptional,
      l10n.privacyLocalStorage,
      l10n.privacyDataStoredOnServer,
      l10n.privacyBackendSync,
      l10n.privacyAccountDeletion,
      l10n.privacyNoPayments,
      l10n.privacyNoAnalytics,
      l10n.privacyLocalDeviceApis,
      l10n.privacyNoSale,
      l10n.privacyFutureFeatures,
      l10n.privacyFutureUpdate,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyPolicy)),
      body: ResponsiveScaffold(
        child: ListView(
          children: [
            Text(
              l10n.privacyPolicy,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.privacyIntro,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            AppCard(
              child: Column(
                children: [
                  for (var index = 0; index < statements.length; index++) ...[
                    _PolicyStatement(text: statements[index]),
                    if (index < statements.length - 1)
                      const Divider(height: 24),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PolicyStatement extends StatelessWidget {
  const _PolicyStatement({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(Icons.circle, size: 8, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 12),
      Expanded(child: Text(text)),
    ],
  );
}
