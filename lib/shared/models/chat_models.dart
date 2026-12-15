import 'package:flutter/material.dart';

/// Direct or circle chat thread displayed in the Chat tab.
class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.title,
    required this.initials,
    required this.accentColor,
    required this.isGroup,
    required this.participantCount,
    required this.unreadCount,
    required this.isMuted,
    required this.messages,
    this.friendId,
  });

  final String id;
  final String title;
  final String initials;
  final Color accentColor;
  final bool isGroup;
  final int participantCount;
  final int unreadCount;
  final bool isMuted;
  final List<ChatMessage> messages;
  final String? friendId;

  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  ChatConversation copyWith({
    int? unreadCount,
    bool? isMuted,
    List<ChatMessage>? messages,
  }) {
    return ChatConversation(
      id: id,
      title: title,
      initials: initials,
      accentColor: accentColor,
      isGroup: isGroup,
      participantCount: participantCount,
      unreadCount: unreadCount ?? this.unreadCount,
      isMuted: isMuted ?? this.isMuted,
      messages: messages ?? this.messages,
      friendId: friendId,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.sentAt,
    required this.isFromMe,
    this.isRead = true,
    this.locationTag,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime sentAt;
  final bool isFromMe;
  final bool isRead;
  final String? locationTag;
}
