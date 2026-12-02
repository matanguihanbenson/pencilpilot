import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../core/models/account.dart';
import '../../core/state/account_state.dart';
import '../toast/toast_queue.dart';

const signInSheetKey = ValueKey('sign-in-sheet');
const signInGoogleKey = ValueKey('sign-in-google');
const signInEmailKey = ValueKey('sign-in-email');
const signInContinueKey = ValueKey('sign-in-continue');

/// Asks a guest to sign in, at the moment an account is actually needed: cloud
/// backup or a subscription (D-075). Returns the account when the sheet signs
/// one in, and null when the guest backs out, which leaves them exactly where
/// they were, with their work untouched.
Future<Account?> openSignInSheet(
  BuildContext context, {
  required String reason,
}) {
  return showModalBottomSheet<Account>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.charcoalRaised,
    builder: (_) => SignInSheet(reason: reason),
  );
}

class SignInSheet extends ConsumerStatefulWidget {
  const SignInSheet({super.key, required this.reason});

  /// What the sign-in is for, in the user's words: "to back up your drawings",
  /// "to subscribe to PencilPilot Pro".
  final String reason;

  @override
  ConsumerState<SignInSheet> createState() => _SignInSheetState();
}

class _SignInSheetState extends ConsumerState<SignInSheet> {
  final _email = TextEditingController();
  String? _problem;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _continueWithEmail() async {
    final account = await ref.read(accountProvider.notifier).signInWithEmail(_email.text);
    if (!mounted) return;

    if (account == null) {
      setState(() => _problem = 'Enter an email address like name@example.com.');
      return;
    }

    ref.read(toastQueueProvider.notifier).success('Signed in as ${account.email}');
    Navigator.of(context).pop(account);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A keyboard must never cover the field or the button.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      key: signInSheetKey,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + keyboard,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Sign in to continue', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'You need an account ${widget.reason}. Everything you have drawn so far stays on this device.',
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
            ),
            const SizedBox(height: AppSpacing.lg),
            // Google needs an OAuth client and the account service (OD-13).
            // Shown, explained and disabled rather than a button that fails.
            FilledButton.icon(
              key: signInGoogleKey,
              onPressed: null,
              icon: const Icon(Icons.account_circle_outlined),
              label: const Text('Continue with Google'),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Google sign-in connects when the account service is turned on.',
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.paperDim),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Text(
                    'or use email',
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.paperDim),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: signInEmailKey,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _continueWithEmail(),
              onChanged: (_) {
                if (_problem == null) return;
                setState(() => _problem = null);
              },
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'name@example.com',
                errorText: _problem,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: signInContinueKey,
              onPressed: _continueWithEmail,
              child: const Text('Continue with email'),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No email is sent and nothing is uploaded in this build. Signing in keeps the profile on this device until the account service is connected.',
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.paperDim),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
