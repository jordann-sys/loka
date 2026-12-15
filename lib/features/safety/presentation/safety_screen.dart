import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/loka_colors.dart';
import '../../../app/theme/loka_spacing.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/date_time_formatter.dart';
import '../../../core/widgets/loka_badge.dart';
import '../../../core/widgets/loka_button.dart';
import '../../../core/widgets/loka_card.dart';
import '../../../core/widgets/loka_state_views.dart';
import '../../../core/widgets/loka_text_field.dart';
import '../../../core/widgets/sos_hold_button.dart';
import '../../../shared/models/safety_models.dart';
import '../../authentication/presentation/auth_controller.dart';
import 'safety_controller.dart';

class SafetyScreen extends ConsumerStatefulWidget {
  const SafetyScreen({super.key});

  @override
  ConsumerState<SafetyScreen> createState() => _SafetyScreenState();
}

class _SafetyScreenState extends ConsumerState<SafetyScreen> {
  Timer? _countdownTimer;
  int? _countdownSeconds;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _activateSos() {
    final user = ref.read(authControllerProvider).user;
    ref.read(safetyControllerProvider.notifier).triggerSos(
          userName: user?.displayName ?? 'Alya Pratama',
          lokaId: user?.lokaId ?? 'LOKA-DEMO01',
        );
  }

  void _startCountdown() {
    if (_countdownSeconds != null) return;
    setState(() => _countdownSeconds = 3);
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if ((_countdownSeconds ?? 0) <= 1) {
        timer.cancel();
        setState(() => _countdownSeconds = null);
        _activateSos();
      } else {
        setState(() => _countdownSeconds = (_countdownSeconds ?? 1) - 1);
      }
    });
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    setState(() => _countdownSeconds = null);
  }

  Future<void> _confirmSafe() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm You Are Safe?'),
        content: const Text(
          'Ending this emergency will notify your emergency contacts that you are safe and archive the event.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep Active'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: LokaColors.success,
              minimumSize: const Size(110, 42),
            ),
            child: const Text('Yes, I\'m Safe'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(safetyControllerProvider.notifier).resolveActiveSos();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('SOS resolved. Contacts notified that you are safe.'),
        ),
      );
    }
  }

  void _openAddContactSheet() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final channelController = TextEditingController();
    final relationController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: LokaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LokaSpacing.radiusXl),
        ),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            LokaSpacing.lg,
            0,
            LokaSpacing.lg,
            MediaQuery.of(sheetContext).viewInsets.bottom + LokaSpacing.lg,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Add Emergency Contact',
                  style: Theme.of(sheetContext).textTheme.headlineSmall,
                ),
                const SizedBox(height: LokaSpacing.md),
                LokaTextField(
                  controller: nameController,
                  label: 'Full Name',
                  hintText: 'Trusted family member or friend',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Enter a contact name.'
                      : null,
                ),
                const SizedBox(height: LokaSpacing.sm),
                LokaTextField(
                  controller: channelController,
                  label: 'Phone or Email',
                  hintText: '+62 812... or name@example.com',
                  prefixIcon: Icons.contact_phone_outlined,
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Enter a valid phone number or email.'
                      : null,
                ),
                const SizedBox(height: LokaSpacing.sm),
                LokaTextField(
                  controller: relationController,
                  label: 'Relationship',
                  hintText: 'Parent, Partner, Sibling, Friend',
                  prefixIcon: Icons.favorite_border_rounded,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Specify relationship.'
                      : null,
                ),
                const SizedBox(height: LokaSpacing.lg),
                LokaButton(
                  label: 'Save Contact',
                  onPressed: () {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    ref.read(safetyControllerProvider.notifier).addContact(
                          name: nameController.text,
                          phoneOrEmail: channelController.text,
                          relationship: relationController.text,
                        );
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      channelController.dispose();
      relationController.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final safetyState = ref.watch(safetyControllerProvider);
    final activeEvent = safetyState.activeEvent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety & SOS'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: LokaSpacing.md),
            child: LokaBadge(
              label: safetyState.hasActiveSos ? 'SOS Active' : 'Protected',
              tone: safetyState.hasActiveSos
                  ? LokaBadgeTone.emergency
                  : LokaBadgeTone.success,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: LokaSpacing.screenPadding,
        children: [
          if (activeEvent != null)
            _ActiveSosCard(
              event: activeEvent,
              onOpenTracking: () => context.push(
                '${RoutePaths.emergencyTracking}/${activeEvent.eventId}',
              ),
              onResolve: _confirmSafe,
            )
          else
            LokaCard(
              padding: const EdgeInsets.all(LokaSpacing.lg),
              child: Column(
                children: [
                  Text(
                    'Emergency SOS',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: LokaSpacing.xs),
                  Text(
                    safetyState.triggerMode == SosTriggerMode.holdTwoSeconds
                        ? 'Press and hold for 2 seconds. Release early to cancel.'
                        : 'Tap to start a 3-second countdown before alerting contacts.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: LokaSpacing.md),
                  SegmentedButton<SosTriggerMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: SosTriggerMode.holdTwoSeconds,
                        label: Text('Hold 2s'),
                      ),
                      ButtonSegment(
                        value: SosTriggerMode.countdownThreeSeconds,
                        label: Text('3s Countdown'),
                      ),
                    ],
                    selected: {safetyState.triggerMode},
                    onSelectionChanged: (sel) {
                      _cancelCountdown();
                      ref
                          .read(safetyControllerProvider.notifier)
                          .setTriggerMode(sel.first);
                    },
                  ),
                  const SizedBox(height: LokaSpacing.lg),
                  if (safetyState.triggerMode == SosTriggerMode.holdTwoSeconds)
                    SosHoldButton(onTriggered: _activateSos)
                  else if (_countdownSeconds != null)
                    Column(
                      children: [
                        Container(
                          width: 152,
                          height: 152,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: LokaColors.emergency,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$_countdownSeconds',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                  fontSize: 48,
                                  color: Colors.white,
                                ),
                          ),
                        ),
                        const SizedBox(height: LokaSpacing.md),
                        LokaButton(
                          label: 'Cancel Countdown',
                          variant: LokaButtonVariant.ghost,
                          onPressed: _cancelCountdown,
                        ),
                      ],
                    )
                  else
                    GestureDetector(
                      onTap: _startCountdown,
                      child: Container(
                        width: 156,
                        height: 156,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: LokaColors.emergencySoft,
                          boxShadow: [
                            BoxShadow(
                              color:
                                  LokaColors.emergency.withValues(alpha: 0.2),
                              blurRadius: 24,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 130,
                          height: 130,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: LokaColors.emergency,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.sos_rounded,
                                size: 38,
                                color: Colors.white,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'TAP FOR SOS',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: LokaSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Emergency Contacts',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextButton.icon(
                onPressed: _openAddContactSheet,
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: LokaSpacing.xs),
          if (safetyState.contacts.isEmpty)
            LokaEmptyView(
              icon: Icons.health_and_safety_outlined,
              accentColor: LokaColors.emergency,
              title: 'No Emergency Contacts',
              description:
                  'Add trusted family members or friends to receive instant SOS alerts.',
              actionLabel: 'Add Contact',
              onAction: _openAddContactSheet,
            )
          else
            ...safetyState.contacts.map(
              (contact) => Padding(
                padding: const EdgeInsets.only(bottom: LokaSpacing.sm),
                child: LokaCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(
                              color: LokaColors.emergencySoft,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.shield_rounded,
                              color: LokaColors.emergency,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: LokaSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  contact.name,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                Text(
                                  '${contact.relationship} • ${contact.phoneOrEmail}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          LokaBadge(
                            label: contact.isVerified ? 'Verified' : 'Pending',
                            tone: contact.isVerified
                                ? LokaBadgeTone.success
                                : LokaBadgeTone.warning,
                          ),
                          IconButton(
                            tooltip: 'Remove contact',
                            onPressed: () => ref
                                .read(safetyControllerProvider.notifier)
                                .removeContact(contact.id),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: LokaColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: contact.notifyPush,
                        onChanged: (_) => ref
                            .read(safetyControllerProvider.notifier)
                            .toggleContactPush(contact.id),
                        title: const Text('Push & Live Tracking Alert'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: LokaSpacing.md),
          LokaCard(
            elevated: false,
            backgroundColor: LokaColors.surfaceMuted,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.local_phone_outlined,
                      color: LokaColors.emergency,
                    ),
                    const SizedBox(width: LokaSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Local Emergency Call (${AppConstants.defaultEmergencyNumber})',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            'Manual dial action — LOKA never claims automatic emergency dispatch without official APIs.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LokaSpacing.sm),
                LokaButton(
                  label:
                      'Dial ${AppConstants.defaultEmergencyNumber} (Copy Number)',
                  variant: LokaButtonVariant.ghost,
                  icon: Icons.call_outlined,
                  onPressed: () async {
                    await Clipboard.setData(
                      const ClipboardData(
                        text: AppConstants.defaultEmergencyNumber,
                      ),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Emergency number 112 copied. Device dialer integration connects natively on physical phone.',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: LokaSpacing.lg),
          Text(
            'SOS Event History',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: LokaSpacing.xs),
          if (safetyState.pastEvents.isEmpty)
            const LokaCard(
              elevated: false,
              child: Text('No past emergency events recorded.'),
            )
          else
            ...safetyState.pastEvents.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: LokaSpacing.sm),
                child: LokaCard(
                  onTap: () => context.push(
                    '${RoutePaths.emergencyTracking}/${event.eventId}',
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        color: LokaColors.success,
                      ),
                      const SizedBox(width: LokaSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${event.eventId} • ${event.locationLabel}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              DateFormat('MMM d, HH:mm')
                                  .format(event.activatedAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const LokaBadge(
                        label: 'Resolved',
                        tone: LokaBadgeTone.success,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActiveSosCard extends StatelessWidget {
  const _ActiveSosCard({
    required this.event,
    required this.onOpenTracking,
    required this.onResolve,
  });

  final SosEvent event;
  final VoidCallback onOpenTracking;
  final VoidCallback onResolve;

  @override
  Widget build(BuildContext context) {
    final (statusLabel, statusTone) = switch (event.status) {
      SosDeliveryStatus.queued => ('Queued', LokaBadgeTone.warning),
      SosDeliveryStatus.sent => ('Sent', LokaBadgeTone.primary),
      SosDeliveryStatus.delivered => ('Delivered', LokaBadgeTone.success),
      SosDeliveryStatus.resolved => ('Resolved', LokaBadgeTone.success),
    };

    return LokaCard(
      backgroundColor: LokaColors.emergencySoft,
      borderColor: LokaColors.emergency.withValues(alpha: 0.4),
      padding: const EdgeInsets.all(LokaSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: LokaColors.emergency,
                size: 28,
              ),
              const SizedBox(width: LokaSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SOS Alert Active',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: LokaColors.emergency,
                          ),
                    ),
                    Text(
                      '${event.eventId} • ${DateTimeFormatter.relativeFreshness(event.activatedAt)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              LokaBadge(label: statusLabel, tone: statusTone),
            ],
          ),
          const SizedBox(height: LokaSpacing.md),
          Text(
            'Sharing live GPS (±${event.accuracyMeters.toStringAsFixed(0)}m) near ${event.locationLabel} with ${event.notifiedContactNames.length} emergency contact(s).',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: LokaColors.textPrimary,
                ),
          ),
          const SizedBox(height: LokaSpacing.md),
          LokaButton(
            label: 'Open Emergency Tracking View',
            variant: LokaButtonVariant.emergency,
            icon: Icons.radar_rounded,
            onPressed: onOpenTracking,
          ),
          const SizedBox(height: LokaSpacing.xs),
          LokaButton(
            label: 'Copy Tracking Link',
            variant: LokaButtonVariant.ghost,
            icon: Icons.link_rounded,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: event.trackingUrl));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Copied ${event.trackingUrl}')),
              );
            },
          ),
          const SizedBox(height: LokaSpacing.xs),
          LokaButton(
            label: 'I\'m Safe — End Emergency',
            variant: LokaButtonVariant.secondary,
            icon: Icons.check_circle_outline_rounded,
            onPressed: onResolve,
          ),
        ],
      ),
    );
  }
}
