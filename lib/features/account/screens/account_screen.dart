import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/responsive_scaffold.dart';
import '../../../core/widgets/section_title.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/billing_repository.dart';
import '../../../data/repositories/sync_repository.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/screens/settings_screen.dart';
import '../../themes/screens/themes_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) => ResponsiveScaffold(
    child: ListView(
      children: [
        Text(
          context.l10n.account,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 24),
        AppCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: const Icon(Icons.person_outline),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.flipFocusUser),
                    const SizedBox(height: 4),
                    Text(context.l10n.freePlan),
                  ],
                ),
              ),
              Chip(label: Text(context.l10n.free)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ListenableBuilder(
          listenable: BillingRepository.instance,
          builder: (context, _) {
            final hasVip = BillingRepository.instance.hasVip;
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ThemesScreen())),
              child: AppCard(
                child: Row(
                  children: [
                    Icon(hasVip ? Icons.auto_awesome : Icons.lock_outline),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasVip
                                ? context.l10n.vipUnlocked
                                : context.l10n.vipThemeCollection,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            hasVip
                                ? context.l10n.vipUnlockedDescription
                                : context.l10n.vipDescriptionReal,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 28),
        SectionTitle(context.l10n.personalize),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: Text(context.l10n.themes),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const ThemesScreen())),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text(context.l10n.settings),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        SectionTitle(context.l10n.account),
        const _AccountAuthSection(),
      ],
    ),
  );
}

class _AccountAuthSection extends StatefulWidget {
  const _AccountAuthSection();

  @override
  State<_AccountAuthSection> createState() => _AccountAuthSectionState();
}

class _AccountAuthSectionState extends State<_AccountAuthSection> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegisterMode = false;
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });
    final auth = AuthRepository.instance;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final result = _isRegisterMode
        ? await auth.register(email, password)
        : await auth.login(email, password);
    if (!mounted) return;
    if (result.isSuccess) {
      unawaited(SyncRepository.instance.syncAfterSignIn());
    } else {
      setState(() => _errorText = result.errorMessage);
    }
    setState(() => _isSubmitting = false);
  }

  Future<void> _confirmDeleteAccount() async {
    final l10n = context.l10n;
    final deleted = await showDialog<bool>(
      context: context,
      builder: (context) => _DeleteAccountDialog(l10n: l10n),
    );
    if ((deleted ?? false) && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.accountDeleted)));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AuthRepository.instance,
    builder: (context, _) {
      final auth = AuthRepository.instance;
      final l10n = context.l10n;
      if (auth.isSignedIn) {
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.verified_user_outlined),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(l10n.signedInAs(auth.currentEmail ?? '')),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.accountSyncNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              SecondaryButton(
                label: l10n.signOut,
                onPressed: () => AuthRepository.instance.signOut(),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _confirmDeleteAccount,
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                child: Text(l10n.deleteAccount),
              ),
            ],
          ),
        );
      }

      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isRegisterMode ? l10n.createAccount : l10n.signIn,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(labelText: l10n.email),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.password),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            PrimaryButton(
              label: _isRegisterMode ? l10n.createAccount : l10n.signIn,
              onPressed: _isSubmitting ? null : _submit,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _isSubmitting
                  ? null
                  : () => setState(() {
                      _isRegisterMode = !_isRegisterMode;
                      _errorText = null;
                    }),
              child: Text(
                _isRegisterMode ? l10n.alreadyHaveAccount : l10n.needAccount,
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.l10n});
  final AppLocalizations l10n;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });
    final result = await AuthRepository.instance.deleteAccount(
      _passwordController.text,
    );
    if (!mounted) return;
    if (result.isSuccess) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _isSubmitting = false;
      _errorText = result.errorMessage;
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.l10n.deleteAccountConfirmTitle),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.l10n.deleteAccountConfirmMessage),
        const SizedBox(height: 12),
        TextField(
          controller: _passwordController,
          obscureText: true,
          autofocus: true,
          decoration: InputDecoration(labelText: widget.l10n.password),
        ),
        if (_errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            _errorText!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    ),
    actions: [
      TextButton(
        onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
        child: Text(widget.l10n.cancel),
      ),
      FilledButton(
        onPressed: _isSubmitting ? null : _confirm,
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
        child: Text(widget.l10n.deleteAccount),
      ),
    ],
  );
}
