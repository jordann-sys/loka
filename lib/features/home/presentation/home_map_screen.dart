import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/loka_colors.dart';
import '../../../app/theme/loka_spacing.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/date_time_formatter.dart';
import '../../../core/widgets/loka_avatar.dart';
import '../../../core/widgets/loka_badge.dart';
import '../../../core/widgets/loka_button.dart';
import '../../../core/widgets/loka_card.dart';
import '../../../shared/models/friend_models.dart';
import '../../../shared/models/place_models.dart';
import '../../authentication/presentation/auth_controller.dart';
import '../../chat/presentation/chat_controller.dart';
import '../../friends/presentation/friends_controller.dart';
import '../../safety/presentation/safety_controller.dart';
import 'places_history_controller.dart';

class HomeMapScreen extends ConsumerStatefulWidget {
  const HomeMapScreen({super.key});

  @override
  ConsumerState<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends ConsumerState<HomeMapScreen> {
  final TransformationController _mapController = TransformationController();
  String? _focusedFriendId;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _recenterMap() {
    _mapController.value = Matrix4.identity();
    setState(() => _focusedFriendId = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Map centered on your current position.')),
    );
  }

  void _openFriendDetails(FriendItem friend) {
    setState(() => _focusedFriendId = friend.id);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: LokaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LokaSpacing.radiusXl),
        ),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, modalRef, _) {
            final latestFriend = modalRef
                    .watch(friendsControllerProvider)
                    .friends
                    .where((f) => f.id == friend.id)
                    .firstOrNull ??
                friend;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  LokaSpacing.lg,
                  0,
                  LokaSpacing.lg,
                  LokaSpacing.lg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        LokaAvatar(
                          initials: latestFriend.initials,
                          size: 54,
                          backgroundColor:
                              latestFriend.accentColor.withValues(alpha: 0.14),
                          foregroundColor: latestFriend.accentColor,
                          statusColor: latestFriend.isLive
                              ? LokaColors.success
                              : LokaColors.warning,
                        ),
                        const SizedBox(width: LokaSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                latestFriend.displayName,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text(
                                '@${latestFriend.username} • ${latestFriend.placeLabel}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        LokaBadge(
                          label: latestFriend.isLive ? 'Live' : 'Stale',
                          tone: latestFriend.isLive
                              ? LokaBadgeTone.success
                              : LokaBadgeTone.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: LokaSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: _MetricTile(
                            icon: Icons.schedule_rounded,
                            label: 'Updated',
                            value: DateTimeFormatter.relativeFreshness(
                              latestFriend.updatedAt,
                            ),
                          ),
                        ),
                        const SizedBox(width: LokaSpacing.xs),
                        Expanded(
                          child: _MetricTile(
                            icon: Icons.gps_fixed_rounded,
                            label: 'Accuracy',
                            value:
                                '±${latestFriend.accuracyMeters.toStringAsFixed(0)}m',
                          ),
                        ),
                        const SizedBox(width: LokaSpacing.xs),
                        Expanded(
                          child: _MetricTile(
                            icon: Icons.battery_charging_full_rounded,
                            label: 'Battery',
                            value: latestFriend.batteryPercent != null
                                ? '${latestFriend.batteryPercent}%'
                                : 'Hidden',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: LokaSpacing.md),
                    LokaCard(
                      elevated: false,
                      padding: const EdgeInsets.symmetric(
                        horizontal: LokaSpacing.md,
                        vertical: 4,
                      ),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: latestFriend.sharingMyLocation,
                        onChanged: (_) => modalRef
                            .read(friendsControllerProvider.notifier)
                            .toggleShareWithFriend(latestFriend.id),
                        title: const Text('Share My Location With Them'),
                        subtitle: Text(
                          latestFriend.sharingMyLocation
                              ? 'They can see your live position.'
                              : 'Hidden from this friend only.',
                        ),
                      ),
                    ),
                    const SizedBox(height: LokaSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: LokaButton(
                            label: 'Message',
                            icon: Icons.chat_bubble_outline_rounded,
                            onPressed: () {
                              final convId = modalRef
                                  .read(chatControllerProvider.notifier)
                                  .openOrCreateDirectConversation(latestFriend);
                              Navigator.of(sheetContext).pop();
                              context.push('${RoutePaths.chat}/$convId');
                            },
                          ),
                        ),
                        const SizedBox(width: LokaSpacing.sm),
                        Expanded(
                          child: LokaButton(
                            label: 'Coordinates',
                            variant: LokaButtonVariant.secondary,
                            icon: Icons.pin_drop_outlined,
                            onPressed: () {
                              Navigator.of(sheetContext).pop();
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${latestFriend.displayName}: ${latestFriend.latitude.toStringAsFixed(4)}, ${latestFriend.longitude.toStringAsFixed(4)}',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final friendsState = ref.watch(friendsControllerProvider);
    final placesState = ref.watch(placesHistoryControllerProvider);
    final safetyState = ref.watch(safetyControllerProvider);

    final sharingEnabled = user?.sharingEnabled ?? true;
    final ghostMode = user?.ghostMode ?? false;
    final visibleFriends = friendsState.visibleFriends;

    final (statusLabel, statusTone, statusColor) = ghostMode
        ? ('Ghost Mode', LokaBadgeTone.warning, LokaColors.warning)
        : sharingEnabled
            ? ('Live', LokaBadgeTone.success, LokaColors.success)
            : ('Paused', LokaBadgeTone.neutral, LokaColors.textSecondary);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              transformationController: _mapController,
              minScale: 0.85,
              maxScale: 2.6,
              boundaryMargin: const EdgeInsets.all(80),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final height = constraints.maxHeight;
                  return SizedBox(
                    width: width,
                    height: height,
                    child: CustomPaint(
                      painter: _CityMapPainter(),
                      child: Stack(
                        children: [
                          ...placesState.places.map(
                            (place) => Positioned(
                              left: (width * place.mapX) - 22,
                              top: (height * place.mapY) - 22,
                              child: _SavedPlacePin(
                                place: place,
                                onTap: () =>
                                    context.push(RoutePaths.savedPlaces),
                              ),
                            ),
                          ),
                          // Current user marker near center.
                          Positioned(
                            left: (width * 0.48) - 34,
                            top: (height * 0.46) - 34,
                            child: _UserPin(
                              initials: user?.initials ?? 'ME',
                              ghostMode: ghostMode,
                              sharingEnabled: sharingEnabled,
                            ),
                          ),
                          ...visibleFriends.map(
                            (friend) => Positioned(
                              left: (width * friend.mapX) - 28,
                              top: (height * friend.mapY) - 28,
                              child: _FriendMapPin(
                                friend: friend,
                                isSelected: _focusedFriendId == friend.id,
                                onTap: () => _openFriendDetails(friend),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    LokaSpacing.md,
                    LokaSpacing.sm,
                    LokaSpacing.md,
                    0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: LokaCard(
                          onTap: () => context.go(RoutePaths.profile),
                          padding: const EdgeInsets.symmetric(
                            horizontal: LokaSpacing.sm,
                            vertical: LokaSpacing.xs,
                          ),
                          child: Row(
                            children: [
                              LokaAvatar(
                                initials: user?.initials ?? 'LK',
                                size: 36,
                                statusColor: statusColor,
                              ),
                              const SizedBox(width: LokaSpacing.xs),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user?.displayName ?? 'LOKA Member',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    Text(
                                      '${visibleFriends.length} friends on map',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: LokaSpacing.xs),
                              LokaBadge(
                                label: statusLabel,
                                tone: statusTone,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: LokaSpacing.xs),
                      _SosQuickPill(
                        isActive: safetyState.hasActiveSos,
                        onTap: () => context.go(RoutePaths.safety),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: LokaSpacing.xs),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: LokaSpacing.md,
                    ),
                    children: [
                      _FilterPill(
                        label: 'All (${friendsState.friends.length})',
                        selected: friendsState.selectedCircleId == null,
                        onTap: () => ref
                            .read(friendsControllerProvider.notifier)
                            .selectCircleFilter(null),
                      ),
                      const SizedBox(width: LokaSpacing.xs),
                      ...friendsState.circles.map(
                        (circle) => Padding(
                          padding: const EdgeInsets.only(right: LokaSpacing.xs),
                          child: _FilterPill(
                            label: circle.name,
                            selected:
                                friendsState.selectedCircleId == circle.id,
                            dotColor: circle.color,
                            onTap: () => ref
                                .read(friendsControllerProvider.notifier)
                                .selectCircleFilter(circle.id),
                          ),
                        ),
                      ),
                      _FilterPill(
                        label: 'Places',
                        icon: Icons.place_outlined,
                        selected: false,
                        onTap: () => context.push(RoutePaths.savedPlaces),
                      ),
                      const SizedBox(width: LokaSpacing.xs),
                      _FilterPill(
                        label: 'History',
                        icon: Icons.route_rounded,
                        selected: false,
                        onTap: () => context.push(RoutePaths.locationHistory),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: LokaSpacing.md,
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _FloatingMapIconButton(
                          tooltip: ghostMode
                              ? 'Disable Ghost Mode'
                              : 'Enable Ghost Mode',
                          icon: ghostMode
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_outlined,
                          active: ghostMode,
                          activeColor: LokaColors.warning,
                          onTap: () => ref
                              .read(authControllerProvider.notifier)
                              .toggleGhostMode(!ghostMode),
                        ),
                        const SizedBox(height: LokaSpacing.xs),
                        _FloatingMapIconButton(
                          tooltip: sharingEnabled
                              ? 'Pause location sharing'
                              : 'Resume location sharing',
                          icon: sharingEnabled
                              ? Icons.sensors_rounded
                              : Icons.sensors_off_rounded,
                          active: sharingEnabled && !ghostMode,
                          onTap: () => ref
                              .read(authControllerProvider.notifier)
                              .toggleLocationSharing(!sharingEnabled),
                        ),
                        const SizedBox(height: LokaSpacing.xs),
                        _FloatingMapIconButton(
                          tooltip: 'Center map',
                          icon: Icons.my_location_rounded,
                          onTap: _recenterMap,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: LokaSpacing.sm),
                SizedBox(
                  height: 112,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(
                      LokaSpacing.md,
                      0,
                      LokaSpacing.md,
                      LokaSpacing.md,
                    ),
                    itemCount: visibleFriends.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: LokaSpacing.sm),
                    itemBuilder: (context, index) {
                      final friend = visibleFriends[index];
                      return SizedBox(
                        width: 220,
                        child: LokaCard(
                          onTap: () => _openFriendDetails(friend),
                          padding: const EdgeInsets.all(LokaSpacing.sm),
                          child: Row(
                            children: [
                              LokaAvatar(
                                initials: friend.initials,
                                size: 42,
                                backgroundColor:
                                    friend.accentColor.withValues(alpha: 0.14),
                                foregroundColor: friend.accentColor,
                                statusColor: friend.isLive
                                    ? LokaColors.success
                                    : LokaColors.warning,
                              ),
                              const SizedBox(width: LokaSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      friend.displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    Text(
                                      friend.placeLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${DateTimeFormatter.relativeFreshness(friend.updatedAt)}${friend.batteryPercent != null ? ' • ${friend.batteryPercent}%' : ''}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: friend.isLive
                                                ? LokaColors.success
                                                : LokaColors.warning,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SosQuickPill extends StatelessWidget {
  const _SosQuickPill({
    required this.isActive,
    required this.onTap,
  });

  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? LokaColors.emergency : LokaColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LokaSpacing.radiusLg),
        side: BorderSide(
          color: isActive ? LokaColors.emergency : LokaColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LokaSpacing.radiusLg),
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: LokaSpacing.sm),
          child: Row(
            children: [
              Icon(
                Icons.sos_rounded,
                color: isActive ? Colors.white : LokaColors.emergency,
                size: 22,
              ),
              if (isActive) ...[
                const SizedBox(width: 4),
                Text(
                  'ACTIVE',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? LokaColors.primary : LokaColors.surface,
      borderRadius: BorderRadius.circular(LokaSpacing.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LokaSpacing.radiusPill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: LokaSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(LokaSpacing.radiusPill),
            border: Border.all(
              color: selected ? LokaColors.primary : LokaColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ] else if (icon != null) ...[
                Icon(
                  icon,
                  size: 15,
                  color: selected ? Colors.white : LokaColors.textPrimary,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: selected ? Colors.white : LokaColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingMapIconButton extends StatelessWidget {
  const _FloatingMapIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.active = false,
    this.activeColor = LokaColors.primary,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? activeColor : LokaColors.surface,
        shape: const CircleBorder(
          side: BorderSide(color: LokaColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: LokaSpacing.floatingShadow,
            ),
            child: Icon(
              icon,
              size: 21,
              color: active ? Colors.white : LokaColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _UserPin extends StatelessWidget {
  const _UserPin({
    required this.initials,
    required this.ghostMode,
    required this.sharingEnabled,
  });

  final String initials;
  final bool ghostMode;
  final bool sharingEnabled;

  @override
  Widget build(BuildContext context) {
    final pinColor = ghostMode
        ? LokaColors.warning
        : sharingEnabled
            ? LokaColors.primary
            : LokaColors.textSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: pinColor.withValues(alpha: 0.16),
          ),
          alignment: Alignment.center,
          child: LokaAvatar(
            initials: initials,
            size: 46,
            backgroundColor: pinColor,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _FriendMapPin extends StatelessWidget {
  const _FriendMapPin({
    required this.friend,
    required this.isSelected,
    required this.onTap,
  });

  final FriendItem friend;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? LokaColors.primary : Colors.white,
              boxShadow: LokaSpacing.floatingShadow,
            ),
            child: LokaAvatar(
              initials: friend.initials,
              size: 46,
              backgroundColor: friend.accentColor.withValues(alpha: 0.16),
              foregroundColor: friend.accentColor,
              statusColor:
                  friend.isLive ? LokaColors.success : LokaColors.warning,
            ),
          ),
          const SizedBox(height: 3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: LokaColors.surface,
              borderRadius: BorderRadius.circular(LokaSpacing.radiusPill),
              border: Border.all(color: LokaColors.border),
              boxShadow: LokaSpacing.cardShadow,
            ),
            child: Text(
              friend.displayName.split(' ').first,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: LokaColors.textPrimary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedPlacePin extends StatelessWidget {
  const _SavedPlacePin({
    required this.place,
    required this.onTap,
  });

  final SavedPlace place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = switch (place.category) {
      PlaceCategory.home => Icons.home_rounded,
      PlaceCategory.school => Icons.school_rounded,
      PlaceCategory.office => Icons.work_rounded,
      PlaceCategory.custom => Icons.star_rounded,
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: LokaColors.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(LokaSpacing.radiusPill),
          border: Border.all(color: LokaColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: LokaColors.primary),
            const SizedBox(width: 4),
            Text(
              place.name,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: LokaColors.textPrimary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(LokaSpacing.sm),
      decoration: BoxDecoration(
        color: LokaColors.surfaceMuted,
        borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: LokaColors.primary),
          const SizedBox(height: 6),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}

class _CityMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFEEF1FA);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final parkPaint = Paint()..color = const Color(0xFFDDF3E8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.56, size.height * 0.14, 150, 120),
        const Radius.circular(28),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.08, size.height * 0.54, 130, 140),
        const Radius.circular(32),
      ),
      parkPaint,
    );

    final riverPaint = Paint()
      ..color = const Color(0xFFD5E4FF)
      ..strokeWidth = 22
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final riverPath = Path()
      ..moveTo(-20, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.58,
        size.width + 20,
        size.height * 0.44,
      );
    canvas.drawPath(riverPath, riverPaint);

    final minorGrid = Paint()
      ..color = const Color(0xFFE3E7F5)
      ..strokeWidth = 1.2;
    const step = 48.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), minorGrid);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), minorGrid);
    }

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(0, size.height * 0.33),
      Offset(size.width, size.height * 0.25),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.27, 0),
      Offset(size.width * 0.55, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.72, 0),
      Offset(size.width * 0.65, size.height),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
