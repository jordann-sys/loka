import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../core/widgets/loka_state_views.dart';
import '../../../core/widgets/loka_text_field.dart';
import '../../../shared/models/friend_models.dart';
import '../../authentication/presentation/auth_controller.dart';
import '../../chat/presentation/chat_controller.dart';
import 'friends_controller.dart';

enum _FriendsTab { friends, requests, circles }

class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  final _searchController = TextEditingController();
  _FriendsTab _activeTab = _FriendsTab.friends;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _copyLokaId(String lokaId) async {
    await Clipboard.setData(ClipboardData(text: lokaId));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $lokaId to clipboard.')),
    );
  }

  void _openCreateCircleSheet(List<FriendItem> availableFriends) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final selectedIds = <String>{};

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
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                      'Create Private Circle',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: LokaSpacing.md),
                    LokaTextField(
                      controller: nameController,
                      label: 'Circle Name',
                      hintText: 'Family, Campus Crew, Commute...',
                      prefixIcon: Icons.group_work_outlined,
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Enter at least 2 characters.'
                          : null,
                    ),
                    const SizedBox(height: LokaSpacing.sm),
                    LokaTextField(
                      controller: descController,
                      label: 'Description (Optional)',
                      hintText: 'Shared map filter and group chat',
                      prefixIcon: Icons.notes_rounded,
                    ),
                    if (availableFriends.isNotEmpty) ...[
                      const SizedBox(height: LokaSpacing.md),
                      Text(
                        'Select Members',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: LokaSpacing.xs),
                      Wrap(
                        spacing: LokaSpacing.xs,
                        runSpacing: LokaSpacing.xs,
                        children: availableFriends.map((friend) {
                          final picked = selectedIds.contains(friend.id);
                          return FilterChip(
                            label: Text(friend.displayName),
                            selected: picked,
                            onSelected: (val) {
                              setModalState(() {
                                if (val) {
                                  selectedIds.add(friend.id);
                                } else {
                                  selectedIds.remove(friend.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: LokaSpacing.lg),
                    LokaButton(
                      label: 'Create Circle',
                      onPressed: () {
                        if (!(formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        ref
                            .read(friendsControllerProvider.notifier)
                            .createCircle(
                              name: nameController.text,
                              description: descController.text,
                              memberIds: selectedIds.toList(),
                            );
                        Navigator.of(sheetContext).pop();
                        setState(() => _activeTab = _FriendsTab.circles);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      descController.dispose();
    });
  }

  void _openAddByIdDialog() {
    final formKey = GlobalKey<FormState>();
    final idController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Friend by ID'),
        content: Form(
          key: formKey,
          child: LokaTextField(
            controller: idController,
            label: 'Username or LOKA ID',
            hintText: '@nadia_k or LOKA-N4D1A9',
            prefixIcon: Icons.person_search_outlined,
            validator: (v) => (v == null || v.trim().length < 3)
                ? 'Enter at least 3 characters.'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final target = idController.text.trim();
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Friend request prepared for "$target".'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(110, 42)),
            child: const Text('Send Request'),
          ),
        ],
      ),
    ).whenComplete(idController.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final friendsState = ref.watch(friendsControllerProvider);
    final lokaId = user?.lokaId ?? 'LOKA-DEMO01';

    final normalizedQuery = _query.trim().toLowerCase();
    final activeFriends = friendsState.friends
        .where((f) => !friendsState.blockedIds.contains(f.id))
        .where(
          (f) =>
              normalizedQuery.isEmpty ||
              f.displayName.toLowerCase().contains(normalizedQuery) ||
              f.username.toLowerCase().contains(normalizedQuery) ||
              f.lokaId.toLowerCase().contains(normalizedQuery),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends & Circles'),
        actions: [
          IconButton(
            tooltip: 'Add friend by ID',
            onPressed: _openAddByIdDialog,
            icon: const Icon(Icons.person_add_alt_1_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: LokaSpacing.xs),
            child: TextButton.icon(
              onPressed: () => _openCreateCircleSheet(activeFriends),
              icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
              label: const Text('Circle'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: LokaSpacing.screenPadding,
        children: [
          LokaCard(
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: LokaColors.primarySoft,
                    borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
                  ),
                  child: const Icon(
                    Icons.qr_code_2_rounded,
                    color: LokaColors.primary,
                  ),
                ),
                const SizedBox(width: LokaSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Unique LOKA ID',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        lokaId,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _copyLokaId(lokaId),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(
                      horizontal: LokaSpacing.sm,
                    ),
                  ),
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy'),
                ),
              ],
            ),
          ),
          const SizedBox(height: LokaSpacing.md),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Filter friends by name, @username, or ID',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: LokaSpacing.md),
          SegmentedButton<_FriendsTab>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: _FriendsTab.friends,
                label: Text('Friends (${activeFriends.length})'),
              ),
              ButtonSegment(
                value: _FriendsTab.requests,
                label: Text('Requests (${friendsState.requests.length})'),
              ),
              ButtonSegment(
                value: _FriendsTab.circles,
                label: Text('Circles (${friendsState.circles.length})'),
              ),
            ],
            selected: {_activeTab},
            onSelectionChanged: (selection) {
              setState(() => _activeTab = selection.first);
            },
          ),
          const SizedBox(height: LokaSpacing.md),
          switch (_activeTab) {
            _FriendsTab.friends => activeFriends.isEmpty
                ? LokaEmptyView(
                    icon: Icons.people_outline_rounded,
                    title: 'No Matching Friends',
                    description:
                        'Add friends by @username or share your LOKA ID to connect.',
                    actionLabel: 'Add Friend',
                    onAction: _openAddByIdDialog,
                  )
                : Column(
                    children: activeFriends
                        .map(
                          (friend) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: LokaSpacing.sm,
                            ),
                            child: _FriendListCard(friend: friend),
                          ),
                        )
                        .toList(),
                  ),
            _FriendsTab.requests => friendsState.requests.isEmpty
                ? const LokaEmptyView(
                    icon: Icons.mark_email_read_outlined,
                    title: 'No Pending Requests',
                    description:
                        'Incoming friend requests appear here so you can approve who sees your location.',
                  )
                : Column(
                    children: friendsState.requests
                        .map(
                          (req) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: LokaSpacing.sm,
                            ),
                            child: _RequestCard(request: req),
                          ),
                        )
                        .toList(),
                  ),
            _FriendsTab.circles => friendsState.circles.isEmpty
                ? LokaEmptyView(
                    icon: Icons.workspaces_outlined,
                    title: 'No Private Circles Yet',
                    description:
                        'Group trusted friends into private circles for focused map views and group chat.',
                    actionLabel: 'Create Circle',
                    onAction: () => _openCreateCircleSheet(activeFriends),
                  )
                : Column(
                    children: friendsState.circles
                        .map(
                          (circle) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: LokaSpacing.sm,
                            ),
                            child: _CircleCard(
                              circle: circle,
                              friends: friendsState.friends,
                            ),
                          ),
                        )
                        .toList(),
                  ),
          },
        ],
      ),
    );
  }
}

class _FriendListCard extends ConsumerWidget {
  const _FriendListCard({required this.friend});

  final FriendItem friend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LokaCard(
      child: Column(
        children: [
          Row(
            children: [
              LokaAvatar(
                initials: friend.initials,
                size: 46,
                backgroundColor: friend.accentColor.withValues(alpha: 0.14),
                foregroundColor: friend.accentColor,
                statusColor:
                    friend.isLive ? LokaColors.success : LokaColors.warning,
              ),
              const SizedBox(width: LokaSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friend.displayName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '@${friend.username} • ${friend.placeLabel}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              LokaBadge(
                label: DateTimeFormatter.relativeFreshness(friend.updatedAt),
                tone: friend.isLive
                    ? LokaBadgeTone.success
                    : LokaBadgeTone.warning,
              ),
              PopupMenuButton<String>(
                onSelected: (action) {
                  if (action == 'chat') {
                    final convId = ref
                        .read(chatControllerProvider.notifier)
                        .openOrCreateDirectConversation(friend);
                    context.push('${RoutePaths.chat}/$convId');
                  } else if (action == 'remove') {
                    ref
                        .read(friendsControllerProvider.notifier)
                        .removeFriend(friend.id);
                  } else if (action == 'block') {
                    ref
                        .read(friendsControllerProvider.notifier)
                        .blockFriend(friend.id);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'chat', child: Text('Message')),
                  PopupMenuItem(value: 'remove', child: Text('Remove friend')),
                  PopupMenuItem(value: 'block', child: Text('Block user')),
                ],
              ),
            ],
          ),
          const SizedBox(height: LokaSpacing.xs),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: friend.sharingMyLocation,
            onChanged: (_) => ref
                .read(friendsControllerProvider.notifier)
                .toggleShareWithFriend(friend.id),
            title: const Text('Share My Location'),
            subtitle: Text(
              friend.sharingMyLocation
                  ? 'Visible on ${friend.displayName.split(' ').first}\'s map'
                  : 'Paused for this friend',
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard({required this.request});

  final FriendRequestItem request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LokaCard(
      child: Column(
        children: [
          Row(
            children: [
              LokaAvatar(
                initials: request.initials,
                size: 46,
                backgroundColor: request.accentColor.withValues(alpha: 0.14),
                foregroundColor: request.accentColor,
              ),
              const SizedBox(width: LokaSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.displayName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '@${request.username} • ${request.mutualCount} mutual friends',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                DateTimeFormatter.relativeFreshness(request.sentAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: LokaSpacing.md),
          Row(
            children: [
              Expanded(
                child: LokaButton(
                  label: 'Decline',
                  variant: LokaButtonVariant.ghost,
                  onPressed: () => ref
                      .read(friendsControllerProvider.notifier)
                      .rejectRequest(request.id),
                ),
              ),
              const SizedBox(width: LokaSpacing.sm),
              Expanded(
                child: LokaButton(
                  label: 'Accept',
                  onPressed: () => ref
                      .read(friendsControllerProvider.notifier)
                      .acceptRequest(request.id),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CircleCard extends ConsumerWidget {
  const _CircleCard({
    required this.circle,
    required this.friends,
  });

  final CircleGroup circle;
  final List<FriendItem> friends;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members =
        friends.where((f) => circle.memberIds.contains(f.id)).toList();

    return LokaCard(
      onTap: () {
        ref
            .read(friendsControllerProvider.notifier)
            .selectCircleFilter(circle.id);
        context.go(RoutePaths.home);
      },
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: circle.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
            ),
            child: Icon(Icons.group_work_rounded, color: circle.color),
          ),
          const SizedBox(width: LokaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  circle.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  circle.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  '${members.length} members • Tap to view on map',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: LokaColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: LokaColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
