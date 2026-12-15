import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/loka_colors.dart';
import '../../../app/theme/loka_spacing.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_time_formatter.dart';
import '../../../core/widgets/loka_badge.dart';
import '../../../core/widgets/loka_button.dart';
import '../../../core/widgets/loka_card.dart';
import '../../../core/widgets/loka_state_views.dart';
import 'safety_controller.dart';

/// Recipient-facing emergency tracking page showing live SOS telemetry.
class EmergencyTrackingScreen extends ConsumerWidget {
  const EmergencyTrackingScreen({
    super.key,
    required this.eventId,
  });

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final safetyState = ref.watch(safetyControllerProvider);
    final event = (safetyState.activeEvent?.eventId == eventId)
        ? safetyState.activeEvent
        : safetyState.pastEvents.where((e) => e.eventId == eventId).firstOrNull;

    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Emergency Tracking')),
        body: const Padding(
          padding: LokaSpacing.screenPadding,
          child: LokaErrorView(
            title: 'Tracking Link Unavailable',
            message: 'This emergency event has expired or could not be found.',
          ),
        ),
      );
    }

    final isLive = event.isActive;

    return Scaffold(
      appBar: AppBar(
        title: Text('Tracking ${event.eventId}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: LokaSpacing.md),
            child: LokaBadge(
              label: isLive ? 'LIVE SOS' : 'RESOLVED',
              tone: isLive ? LokaBadgeTone.emergency : LokaBadgeTone.success,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: LokaSpacing.screenPadding,
        children: [
          LokaCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: isLive
                        ? LokaColors.emergencySoft
                        : LokaColors.surfaceMuted,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(LokaSpacing.radiusLg),
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (isLive
                                  ? LokaColors.emergency
                                  : LokaColors.success)
                              .withValues(alpha: 0.16),
                        ),
                      ),
                      CircleAvatar(
                        radius: 28,
                        backgroundColor:
                            isLive ? LokaColors.emergency : LokaColors.success,
                        child: Icon(
                          isLive
                              ? Icons.sos_rounded
                              : Icons.verified_user_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      Positioned(
                        left: LokaSpacing.md,
                        bottom: LokaSpacing.sm,
                        child: LokaBadge(
                          label: isLive ? 'Live Location' : 'Last Known Point',
                          tone: isLive
                              ? LokaBadgeTone.emergency
                              : LokaBadgeTone.neutral,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(LokaSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.userName,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        event.locationLabel,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: LokaSpacing.sm),
                      Text(
                        'Coordinates: ${event.latitude.toStringAsFixed(5)}, ${event.longitude.toStringAsFixed(5)} (±${event.accuracyMeters.toStringAsFixed(1)}m)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Last updated: ${DateTimeFormatter.relativeFreshness(event.lastLocationUpdate)} • Activated ${DateFormat('MMM d, HH:mm').format(event.activatedAt)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: LokaSpacing.md),
          LokaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notified Trusted Contacts',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: LokaSpacing.xs),
                if (event.notifiedContactNames.isEmpty)
                  const Text('No contacts configured at activation.')
                else
                  Wrap(
                    spacing: LokaSpacing.xs,
                    runSpacing: LokaSpacing.xs,
                    children: event.notifiedContactNames
                        .map(
                          (name) => LokaBadge(
                            label: name,
                            tone: LokaBadgeTone.primary,
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: LokaSpacing.lg),
          LokaButton(
            label: 'Copy Coordinates',
            icon: Icons.copy_rounded,
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(
                  text: '${event.latitude}, ${event.longitude}',
                ),
              );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Coordinates copied.')),
              );
            },
          ),
          const SizedBox(height: LokaSpacing.xs),
          LokaButton(
            label: 'Local Emergency (${AppConstants.defaultEmergencyNumber})',
            variant: LokaButtonVariant.emergency,
            icon: Icons.local_phone_outlined,
            onPressed: () async {
              await Clipboard.setData(
                const ClipboardData(text: AppConstants.defaultEmergencyNumber),
              );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Emergency number 112 copied to clipboard.'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
