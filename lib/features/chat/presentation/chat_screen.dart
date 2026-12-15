import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/loka_colors.dart';
import '../../../app/theme/loka_spacing.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/date_time_formatter.dart';
import '../../../core/widgets/loka_avatar.dart';
import '../../../core/widgets/loka_badge.dart';
import '../../../core/widgets/loka_card.dart';
import '../../../core/widgets/loka_state_views.dart';
import '../../friends/presentation/friends_controller.dart';
import 'chat_controller.dart';

enum _ChatFilter { all, direct, circles }

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  _ChatFilter _filter = _ChatFilter.all;

  void _openNewChatSheet() {
    final friends = ref.read(friendsControllerProvider).visibleFriends;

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Start Conversation',
                  style: Theme.of(sheetContext).textTheme.headlineSmall,
                ),
                const SizedBox(height: LokaSpacing.sm),
                if (friends.isEmpty)
                  const Text('Connect with friends first to start messaging.')
                else
                  ...friends.map(
                    (friend) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: LokaAvatar(
                        initials: friend.initials,
                        backgroundColor:
                            friend.accentColor.withValues(alpha: 0.14),
                        foregroundColor: friend.accentColor,
                      ),
                      title: Text(friend.displayName),
                      subtitle: Text('@${friend.username}'),
                      onTap: () {
                        final convId = ref
                            .read(chatControllerProvider.notifier)
                            .openOrCreateDirectConversation(friend);
                        Navigator.of(sheetContext).pop();
                        context.push('${RoutePaths.chat}/$convId');
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final conversations = ref.watch(chatControllerProvider);

    final filtered = conversations.where((c) {
      return switch (_filter) {
        _ChatFilter.all => true,
        _ChatFilter.direct => !c.isGroup,
        _ChatFilter.circles => c.isGroup,
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: LokaSpacing.sm),
            child: IconButton(
              tooltip: 'New message',
              onPressed: _openNewChatSheet,
              icon: const Icon(Icons.edit_square),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: LokaSpacing.screenPadding,
        children: [
          Wrap(
            spacing: LokaSpacing.xs,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _filter == _ChatFilter.all,
                onSelected: (_) => setState(() => _filter = _ChatFilter.all),
              ),
              ChoiceChip(
                label: const Text('Direct'),
                selected: _filter == _ChatFilter.direct,
                onSelected: (_) => setState(() => _filter = _ChatFilter.direct),
              ),
              ChoiceChip(
                label: const Text('Circles'),
                selected: _filter == _ChatFilter.circles,
                onSelected: (_) =>
                    setState(() => _filter = _ChatFilter.circles),
              ),
            ],
          ),
          const SizedBox(height: LokaSpacing.md),
          if (filtered.isEmpty)
            LokaEmptyView(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'No Conversations',
              description:
                  'Start a 1:1 chat with a friend or open a circle thread.',
              actionLabel: 'New Message',
              onAction: _openNewChatSheet,
            )
          else
            ...filtered.map((conv) {
              final last = conv.lastMessage;
              return Padding(
                padding: const EdgeInsets.only(bottom: LokaSpacing.sm),
                child: LokaCard(
                  onTap: () {
                    ref
                        .read(chatControllerProvider.notifier)
                        .markAsRead(conv.id);
                    context.push('${RoutePaths.chat}/${conv.id}');
                  },
                  child: Row(
                    children: [
                      LokaAvatar(
                        initials: conv.initials,
                        size: 48,
                        backgroundColor:
                            conv.accentColor.withValues(alpha: 0.14),
                        foregroundColor: conv.accentColor,
                      ),
                      const SizedBox(width: LokaSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    conv.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                if (conv.isGroup) ...[
                                  const SizedBox(width: 6),
                                  const LokaBadge(
                                    label: 'Circle',
                                    tone: LokaBadgeTone.primary,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              last == null
                                  ? 'No messages yet — say hi!'
                                  : '${last.isFromMe ? 'You: ' : ''}${last.text}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: LokaSpacing.xs),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (last != null)
                            Text(
                              DateTimeFormatter.relativeFreshness(last.sentAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (conv.isMuted)
                                const Padding(
                                  padding: EdgeInsets.only(right: 4),
                                  child: Icon(
                                    Icons.notifications_off_outlined,
                                    size: 16,
                                    color: LokaColors.textSecondary,
                                  ),
                                ),
                              if (conv.unreadCount > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: LokaColors.primary,
                                    borderRadius: BorderRadius.circular(
                                      LokaSpacing.radiusPill,
                                    ),
                                  ),
                                  child: Text(
                                    '${conv.unreadCount}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
