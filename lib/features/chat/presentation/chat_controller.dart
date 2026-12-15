import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../shared/models/chat_models.dart';
import '../../../shared/models/friend_models.dart';

final chatControllerProvider =
    NotifierProvider<ChatController, List<ChatConversation>>(ChatController.new);

class ChatController extends Notifier<List<ChatConversation>> {
  static const _uuid = Uuid();

  @override
  List<ChatConversation> build() {
    final now = DateTime.now();
    return [
      ChatConversation(
        id: 'conv_nadia',
        friendId: 'f1',
        title: 'Nadia Kusuma',
        initials: 'NK',
        accentColor: const Color(0xFF5B67F1),
        isGroup: false,
        participantCount: 2,
        unreadCount: 2,
        isMuted: false,
        messages: [
          ChatMessage(
            id: 'm1',
            senderId: 'f1',
            senderName: 'Nadia Kusuma',
            text: 'Hey! I just arrived at Braga Creative Hub.',
            sentAt: now.subtract(const Duration(minutes: 14)),
            isFromMe: false,
            locationTag: 'Braga Creative Hub',
          ),
          ChatMessage(
            id: 'm2',
            senderId: 'me',
            senderName: 'You',
            text: 'Nice, I can see you on LOKA! Heading over in 10 mins.',
            sentAt: now.subtract(const Duration(minutes: 11)),
            isFromMe: true,
          ),
          ChatMessage(
            id: 'm3',
            senderId: 'f1',
            senderName: 'Nadia Kusuma',
            text: 'Awesome, grab a seat near the patio when you get here.',
            sentAt: now.subtract(const Duration(minutes: 3)),
            isFromMe: false,
          ),
        ],
      ),
      ChatConversation(
        id: 'conv_campus',
        title: 'Campus Crew',
        initials: 'CC',
        accentColor: const Color(0xFF22B573),
        isGroup: true,
        participantCount: 3,
        unreadCount: 1,
        isMuted: false,
        messages: [
          ChatMessage(
            id: 'm4',
            senderId: 'f2',
            senderName: 'Raka Mahendra',
            text: 'Library east wing has open tables right now.',
            sentAt: now.subtract(const Duration(minutes: 28)),
            isFromMe: false,
            locationTag: 'ITB Ganesa Campus',
          ),
          ChatMessage(
            id: 'm5',
            senderId: 'f1',
            senderName: 'Nadia Kusuma',
            text: 'Sharing my live route until 5 PM today.',
            sentAt: now.subtract(const Duration(minutes: 18)),
            isFromMe: false,
          ),
        ],
      ),
      ChatConversation(
        id: 'conv_family',
        title: 'Family',
        initials: 'FM',
        accentColor: const Color(0xFFF59E0B),
        isGroup: true,
        participantCount: 3,
        unreadCount: 0,
        isMuted: false,
        messages: [
          ChatMessage(
            id: 'm6',
            senderId: 'f3',
            senderName: 'Dewi Anggraini',
            text: 'Let me know once you reach home safely tonight.',
            sentAt: now.subtract(const Duration(hours: 2)),
            isFromMe: false,
          ),
        ],
      ),
    ];
  }

  void markAsRead(String conversationId) {
    state = state.map((conv) {
      if (conv.id != conversationId) return conv;
      return conv.copyWith(unreadCount: 0);
    }).toList();
  }

  void toggleMute(String conversationId) {
    state = state.map((conv) {
      if (conv.id != conversationId) return conv;
      return conv.copyWith(isMuted: !conv.isMuted);
    }).toList();
  }

  void sendMessage({
    required String conversationId,
    required String text,
    String? locationTag,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final newMessage = ChatMessage(
      id: 'm_${_uuid.v4().substring(0, 8)}',
      senderId: 'me',
      senderName: 'You',
      text: trimmed,
      sentAt: DateTime.now(),
      isFromMe: true,
      isRead: true,
      locationTag: locationTag,
    );

    state = state.map((conv) {
      if (conv.id != conversationId) return conv;
      return conv.copyWith(
        unreadCount: 0,
        messages: [...conv.messages, newMessage],
      );
    }).toList();
  }

  String openOrCreateDirectConversation(FriendItem friend) {
    final existing = state.where((c) => c.friendId == friend.id).firstOrNull;
    if (existing != null) {
      return existing.id;
    }
    final newId = 'conv_${friend.id}';
    final created = ChatConversation(
      id: newId,
      friendId: friend.id,
      title: friend.displayName,
      initials: friend.initials,
      accentColor: friend.accentColor,
      isGroup: false,
      participantCount: 2,
      unreadCount: 0,
      isMuted: false,
      messages: const [],
    );
    state = [created, ...state];
    return newId;
  }

  void deleteConversation(String conversationId) {
    state = state.where((c) => c.id != conversationId).toList();
  }
}
