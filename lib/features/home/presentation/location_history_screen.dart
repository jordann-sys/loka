import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/loka_colors.dart';
import '../../../app/theme/loka_spacing.dart';
import '../../../core/widgets/loka_badge.dart';
import '../../../core/widgets/loka_button.dart';
import '../../../core/widgets/loka_card.dart';
import '../../../core/widgets/loka_state_views.dart';
import 'places_history_controller.dart';

class LocationHistoryScreen extends ConsumerWidget {
  const LocationHistoryScreen({super.key});

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Location History?'),
        content: const Text(
          'This removes all recorded routes and visited places from your timeline.',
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
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(placesHistoryControllerProvider.notifier).clearHistory();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(placesHistoryControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Location History'),
        actions: [
          if (state.historyEntries.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context, ref),
              child: const Text(
                'Clear',
                style: TextStyle(color: LokaColors.emergency),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: LokaSpacing.screenPadding,
        children: [
          LokaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: state.historyConsentEnabled,
                  onChanged: (val) => ref
                      .read(placesHistoryControllerProvider.notifier)
                      .toggleConsent(val),
                  title: const Text('Store Personal Location History'),
                  subtitle: const Text(
                    'Only recorded with explicit consent and never visible to unauthorized users.',
                  ),
                ),
                const Divider(),
                const SizedBox(height: LokaSpacing.sm),
                Text(
                  'Retention Policy',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: LokaSpacing.xs),
                Wrap(
                  spacing: LokaSpacing.xs,
                  children: [7, 14, 30].map((days) {
                    return ChoiceChip(
                      label: Text('$days days'),
                      selected: state.retentionDays == days,
                      onSelected: (_) => ref
                          .read(placesHistoryControllerProvider.notifier)
                          .setRetentionDays(days),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: LokaSpacing.lg),
          if (!state.historyConsentEnabled)
            const LokaEmptyView(
              icon: Icons.history_toggle_off_rounded,
              title: 'Location History Paused',
              description:
                  'Your consent is currently turned off. New routes and place visits are not being recorded.',
            )
          else if (state.historyEntries.isEmpty)
            const LokaEmptyView(
              icon: Icons.route_outlined,
              title: 'No Recorded Trips',
              description:
                  'Your location timeline is empty. New visited places will appear here while history consent is enabled.',
            )
          else ...[
            Text(
              'Today\'s Timeline',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: LokaSpacing.sm),
            ...state.historyEntries.map((entry) {
              final timeText = DateFormat('HH:mm').format(entry.arrivedAt);
              final departedText = entry.departedAt != null
                  ? ' – ${DateFormat('HH:mm').format(entry.departedAt!)}'
                  : ' – Present';
              return Padding(
                padding: const EdgeInsets.only(bottom: LokaSpacing.sm),
                child: LokaCard(
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: entry.departedAt == null
                              ? LokaColors.successSoft
                              : LokaColors.primarySoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          entry.departedAt == null
                              ? Icons.my_location_rounded
                              : Icons.place_rounded,
                          color: entry.departedAt == null
                              ? LokaColors.success
                              : LokaColors.primary,
                        ),
                      ),
                      const SizedBox(width: LokaSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.placeTitle,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              entry.areaSubtitle,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$timeText$departedText',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      LokaBadge(
                        label: entry.modeLabel,
                        tone: entry.departedAt == null
                            ? LokaBadgeTone.success
                            : LokaBadgeTone.neutral,
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: LokaSpacing.md),
            LokaButton(
              label: 'Delete Location History',
              variant: LokaButtonVariant.ghost,
              icon: Icons.delete_sweep_outlined,
              onPressed: () => _confirmClear(context, ref),
            ),
          ],
        ],
      ),
    );
  }
}
