import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/loka_colors.dart';
import '../../../app/theme/loka_spacing.dart';
import '../../../core/widgets/loka_avatar.dart';
import '../../../core/widgets/loka_state_views.dart';
import 'chat_controller.dart';

class ChatRoomScreen extends ConsumerStatefulWidget {
  const ChatRoomScreen({
    super.key,
    required this.conversationId,
  });

  final String conversationId;

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  final _messageController = TextEditingController();
  bool _attachLocationPin = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    ref.read(chatControllerProvider.notifier).sendMessage(
          conversationId: widget.conversationId,
          text: text,
          locationTag: _attachLocationPin ? 'Shared live pin' : null,
        );
    _messageController.clear();
    setState(() => _attachLocationPin = false);
  }

  @override
  Widget build(BuildContext context) {
    final conversations = ref.watch(chatControllerProvider);
    final conversation =
        conversations.where((c) => c.id == widget.conversationId).firstOrNull;

    if (conversation == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chat')),
        body: const Padding(
          padding: LokaSpacing.screenPadding,
          child: LokaErrorView(
            title: 'Conversation Unavailable',
            message: 'This conversation may have been deleted.',
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            LokaAvatar(
              initials: conversation.initials,
              size: 38,
              backgroundColor:
                  conversation.accentColor.withValues(alpha: 0.14),
              foregroundColor: conversation.accentColor,
            ),
            const SizedBox(width: LokaSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    conversation.isGroup
                        ? '${conversation.participantCount} circle members'
                        : 'Direct message',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'mute') {
                ref
                    .read(chatControllerProvider.notifier)
                    .toggleMute(conversation.id);
              } else if (value == 'delete') {
                ref
                    .read(chatControllerProvider.notifier)
                    .deleteConversation(conversation.id);
                Navigator.of(context).pop();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'mute',
                child: Text(
                  conversation.isMuted
                      ? 'Unmute notifications'
                      : 'Mute notifications',
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete conversation'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: conversation.messages.isEmpty
                ? const Center(
                    child: Padding(
                      padding: LokaSpacing.screenPadding,
                      child: LokaEmptyView(
                        icon: Icons.waving_hand_outlined,
                        title: 'Say Hello',
                        description:
                            'Send a message or attach a quick location tag below.',
                      ),
                    ),
                  )
                : ListView.separated(
                    reverse: true,
                    padding: const EdgeInsets.all(LokaSpacing.md),
                    itemCount: conversation.messages.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: LokaSpacing.sm),
                    itemBuilder: (context, index) {
                      final message = conversation.messages[
                          conversation.messages.length - 1 - index];
                      final align = message.isFromMe
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start;
                      final bubbleColor = message.isFromMe
                          ? LokaColors.primary
                          : LokaColors.surface;
                      final textColor = message.isFromMe
                          ? Colors.white
                          : LokaColors.textPrimary;

                      return Column(
                        crossAxisAlignment: align,
                        children: [
                          if (conversation.isGroup && !message.isFromMe)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3, left: 4),
                              child: Text(
                                message.senderName,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          Container(
                            constraints: const BoxConstraints(maxWidth: 290),
                            padding: const EdgeInsets.symmetric(
                              horizontal: LokaSpacing.md,
                              vertical: LokaSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              color: bubbleColor,
                              borderRadius: BorderRadius.circular(
                                LokaSpacing.radiusMd,
                              ),
                              border: message.isFromMe
                                  ? null
                                  : Border.all(color: LokaColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (message.locationTag != null) ...[
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: message.isFromMe
                                          ? Colors.white.withValues(alpha: 0.2)
                                          : LokaColors.primarySoft,
                                      borderRadius: BorderRadius.circular(
                                        LokaSpacing.radiusPill,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.location_on_rounded,
                                          size: 13,
                                          color: message.isFromMe
                                              ? Colors.white
                                              : LokaColors.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            message.locationTag!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: message.isFromMe
                                                      ? Colors.white
                                                      : LokaColors.primary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                Text(
                                  message.text,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(color: textColor),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                DateFormat('HH:mm').format(message.sentAt),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (message.isFromMe) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.done_all_rounded,
                                  size: 14,
                                  color: message.isRead
                                      ? LokaColors.primary
                                      : LokaColors.textSecondary,
                                ),
                              ],
                            ],
                          ),
                        ],
                      );
                    },
                  ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: LokaColors.surface,
              border: Border(top: BorderSide(color: LokaColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  LokaSpacing.sm,
                  LokaSpacing.xs,
                  LokaSpacing.sm,
                  LokaSpacing.xs,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FilterChip(
                      avatar: const Icon(Icons.my_location_rounded, size: 16),
                      label: const Text('Attach current area pin'),
                      selected: _attachLocationPin,
                      onSelected: (val) =>
                          setState(() => _attachLocationPin = val),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                            decoration: const InputDecoration(
                              hintText: 'Write a message...',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: LokaSpacing.md,
                                vertical: LokaSpacing.sm,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: LokaSpacing.xs),
                        IconButton.filled(
                          onPressed: _send,
                          style: IconButton.styleFrom(
                            backgroundColor: LokaColors.primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(48, 48),
                          ),
                          icon: const Icon(Icons.send_rounded),
                        ),
                      ],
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
