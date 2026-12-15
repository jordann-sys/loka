import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/loka_colors.dart';
import '../../../app/theme/loka_spacing.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/date_time_formatter.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/loka_avatar.dart';
import '../../../core/widgets/loka_badge.dart';
import '../../../core/widgets/loka_button.dart';
import '../../../core/widgets/loka_card.dart';
import '../../../core/widgets/loka_text_field.dart';
import '../../authentication/presentation/auth_controller.dart';
import '../../home/presentation/places_history_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _editDisplayName(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController(text: currentName);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Display Name'),
          content: Form(
            key: formKey,
            child: LokaTextField(
              controller: controller,
              label: 'Display Name',
              prefixIcon: Icons.badge_outlined,
              validator: LokaValidators.displayName,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(96, 42)),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final user = ref.read(authControllerProvider).user;
      if (user != null) {
        await ref
            .read(authControllerProvider.notifier)
            .updateProfile(user.copyWith(displayName: controller.text.trim()));
      }
    }
    controller.dispose();
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sign Out of LOKA?'),
          content: const Text(
            'Your session will end and location sharing will stay paused until you sign back in.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: LokaColors.emergency,
                minimumSize: const Size(100, 42),
              ),
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final placesState = ref.watch(placesHistoryControllerProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: LokaSpacing.md),
            child: LokaBadge(
              label: 'UI Preview',
              tone: LokaBadgeTone.primary,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: LokaSpacing.screenPadding,
        children: [
          LokaCard(
            padding: const EdgeInsets.all(LokaSpacing.lg),
            child: Column(
              children: [
                Row(
                  children: [
                    LokaAvatar(
                      initials: user?.initials ?? 'LK',
                      photoUrl: user?.photoUrl,
                      size: 64,
                      statusColor: (user?.ghostMode ?? false)
                          ? LokaColors.warning
                          : (user?.sharingEnabled ?? true)
                              ? LokaColors.success
                              : LokaColors.textSecondary,
                    ),
                    const SizedBox(width: LokaSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.displayName ?? 'LOKA Member',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '@${user?.username ?? 'member'}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user?.email ?? '',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit display name',
                      onPressed: user == null
                          ? null
                          : () => _editDisplayName(
                                context,
                                ref,
                                user.displayName,
                              ),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: LokaSpacing.md),
                const Divider(),
                const SizedBox(height: LokaSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Unique ID: ${user?.lokaId ?? '-'}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          if (user != null)
                            Text(
                              'Joined ${DateTimeFormatter.joinedDate(user.createdAt)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: user == null
                          ? null
                          : () async {
                              await Clipboard.setData(
                                ClipboardData(text: user.lokaId),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Copied ${user.lokaId}.'),
                                ),
                              );
                            },
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text('Copy ID'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: LokaSpacing.lg),
          Text(
            'Privacy & Sharing Controls',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: LokaSpacing.xs),
          LokaCard(
            padding: const EdgeInsets.symmetric(vertical: LokaSpacing.xs),
            child: Column(
              children: [
                SwitchListTile(
                  value: user?.sharingEnabled ?? true,
                  onChanged: authState.isSubmitting
                      ? null
                      : (value) => ref
                          .read(authControllerProvider.notifier)
                          .toggleLocationSharing(value),
                  title: const Text('Share Real-Time Location'),
                  subtitle: const Text(
                    'Only approved friends can see your location when enabled.',
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  value: user?.ghostMode ?? false,
                  onChanged: authState.isSubmitting
                      ? null
                      : (value) => ref
                          .read(authControllerProvider.notifier)
                          .toggleGhostMode(value),
                  title: const Text('Ghost Mode'),
                  subtitle: const Text(
                    'Temporarily freeze or hide your live location updates.',
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  value: placesState.historyConsentEnabled,
                  onChanged: (value) => ref
                      .read(placesHistoryControllerProvider.notifier)
                      .toggleConsent(value),
                  title: const Text('Location History Consent'),
                  subtitle: Text(
                    'Retain visited places for ${placesState.retentionDays} days.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: LokaSpacing.lg),
          Text(
            'Places & Timeline',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: LokaSpacing.xs),
          LokaCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.place_outlined,
                    color: LokaColors.primary,
                  ),
                  title: const Text('Saved Places & Geofencing'),
                  subtitle: Text(
                    '${placesState.places.length} places configured',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(RoutePaths.savedPlaces),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.route_rounded,
                    color: LokaColors.primary,
                  ),
                  title: const Text('Location History'),
                  subtitle: Text(
                    '${placesState.historyEntries.length} recorded visits',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(RoutePaths.locationHistory),
                ),
              ],
            ),
          ),
          const SizedBox(height: LokaSpacing.lg),
          LokaCard(
            elevated: false,
            backgroundColor: LokaColors.surfaceMuted,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.hub_outlined, color: LokaColors.primary),
                const SizedBox(width: LokaSpacing.sm),
                Expanded(
                  child: Text(
                    'UI/UX Showcase Mode: Riverpod controllers currently use isolated mock/local state so your backend teammate can swap in Firebase Auth, Cloud Firestore, Google Maps, and FCM cleanly.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: LokaSpacing.xl),
          LokaButton(
            label: 'Sign Out',
            variant: LokaButtonVariant.ghost,
            icon: Icons.logout_rounded,
            isLoading: authState.isSubmitting,
            onPressed: () => _confirmSignOut(context, ref),
          ),
          const SizedBox(height: LokaSpacing.lg),
        ],
      ),
    );
  }
}
