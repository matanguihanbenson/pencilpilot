import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/models/account.dart';
import '../../core/state/account_state.dart';
import '../../core/state/catalog_state.dart';
import '../../shared/account/account_gate.dart';
import '../../shared/account/cloud_backup.dart';
import '../../shared/toast/toast_queue.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';

const profileSignInKey = ValueKey('profile-sign-in');
const profileSignOutKey = ValueKey('profile-sign-out');
const profileBackupKey = ValueKey('profile-backup');
const profileProKey = ValueKey('profile-pro');

/// Who the app thinks you are, and the two things an account is for (D-073).
///
/// A guest sees a placeholder that explains what staying a guest costs (nothing
/// local) and what it unlocks: cloud backup and Pro. A signed-in user sees the
/// account and can sign out. Neither state hides the drawing count, because the
/// drawings are the user's either way.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(accountProvider);
    final account = state.account;
    final drawings = ref.watch(drawingsProvider).where((drawing) => !drawing.isDeleted).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile', maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      // Reading the stored session takes the first frame of a launch. Waiting
      // for it keeps a signed-in user from seeing the guest placeholder, then
      // their account a moment later (D-076).
      body: state.restoring
          ? Center(
              child: Text(
                'Loading your profile',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          : ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (account == null)
            const _GuestCard()
          else
            _AccountCard(account: account),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(title: 'On this device'),
          AppCard(
            child: Row(
              children: [
                const Icon(Icons.draw_outlined, color: AppColors.paper),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    drawings == 1 ? '1 drawing saved' : '$drawings drawings saved',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Drawings and photos stay on this device. Nothing is uploaded until cloud backup is connected.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.paperDim),
          ),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(title: 'Account'),
          ListTile(
            key: profileBackupKey,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.cloud_upload_outlined),
            title: const Text('Back up drawings to the cloud'),
            subtitle: Text(
              account == null
                  ? 'Sign in first. Your drawings stay on this device until you do.'
                  : 'Cloud backup opens when the account service is connected.',
            ),
            onTap: () => requestCloudBackup(context, ref),
          ),
          ListTile(
            key: profileProKey,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.workspace_premium_outlined),
            title: const Text('PencilPilot Pro'),
            subtitle: Text(
              account == null ? 'Sign in to subscribe.' : 'Plans and purchases open in a later update.',
            ),
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.paywall),
          ),
          if (account != null) ...[
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton.icon(
              key: profileSignOutKey,
              onPressed: () async {
                await ref.read(accountProvider.notifier).signOut();
                if (!context.mounted) return;
                ref.read(toastQueueProvider.notifier).success(
                      'Signed out. Your drawings stay on this device.',
                    );
              },
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
            ),
          ],
        ],
      ),
    );
  }
}

class _GuestCard extends ConsumerWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.sunny,
                child: Icon(Icons.person_outline, color: AppColors.ink),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text('You are tracing as a guest', style: theme.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No account, no sign-in, and every drawing is yours on this device. Sign in only when you want '
            'cloud backup or PencilPilot Pro.',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            key: profileSignInKey,
            onPressed: () => requireAccount(
              context,
              ref,
              reason: 'to back up drawings or to subscribe',
            ),
            child: const Text('Sign in'),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.sunny,
            child: Text(
              account.initial,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(account.displayName, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  account.email,
                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.paperDim),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  account.methodLabel,
                  style: theme.textTheme.labelSmall?.copyWith(color: AppColors.paperDim),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
