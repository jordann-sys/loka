import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../shared/models/friend_models.dart';

class FriendsUiState {
  const FriendsUiState({
    required this.friends,
    required this.requests,
    required this.circles,
    required this.blockedIds,
    this.selectedCircleId,
  });

  final List<FriendItem> friends;
  final List<FriendRequestItem> requests;
  final List<CircleGroup> circles;
  final Set<String> blockedIds;
  final String? selectedCircleId;

  List<FriendItem> get visibleFriends {
    final active = friends.where((f) => !blockedIds.contains(f.id)).toList();
    if (selectedCircleId == null) return active;
    final circle = circles.where((c) => c.id == selectedCircleId).firstOrNull;
    if (circle == null) return active;
    return active.where((f) => circle.memberIds.contains(f.id)).toList();
  }

  FriendsUiState copyWith({
    List<FriendItem>? friends,
    List<FriendRequestItem>? requests,
    List<CircleGroup>? circles,
    Set<String>? blockedIds,
    String? selectedCircleId,
    bool clearSelectedCircle = false,
  }) {
    return FriendsUiState(
      friends: friends ?? this.friends,
      requests: requests ?? this.requests,
      circles: circles ?? this.circles,
      blockedIds: blockedIds ?? this.blockedIds,
      selectedCircleId: clearSelectedCircle
          ? null
          : (selectedCircleId ?? this.selectedCircleId),
    );
  }
}

final friendsControllerProvider =
    NotifierProvider<FriendsController, FriendsUiState>(FriendsController.new);

class FriendsController extends Notifier<FriendsUiState> {
  static const _uuid = Uuid();

  @override
  FriendsUiState build() {
    final now = DateTime.now();
    return FriendsUiState(
      blockedIds: const {},
      friends: [
        FriendItem(
          id: 'f1',
          lokaId: 'LOKA-N4D1A9',
          displayName: 'Nadia Kusuma',
          username: 'nadia_k',
          initials: 'NK',
          accentColor: const Color(0xFF5B67F1),
          latitude: -6.9147,
          longitude: 107.6098,
          mapX: 0.28,
          mapY: 0.34,
          placeLabel: 'Braga Creative Hub',
          accuracyMeters: 9.2,
          updatedAt: now.subtract(const Duration(seconds: 25)),
          isLive: true,
          sharingWithMe: true,
          sharingMyLocation: true,
          batteryPercent: 86,
          circleIds: const ['c1', 'c2'],
        ),
        FriendItem(
          id: 'f2',
          lokaId: 'LOKA-R8F12B',
          displayName: 'Raka Mahendra',
          username: 'raka_m',
          initials: 'RM',
          accentColor: const Color(0xFF22B573),
          latitude: -6.8915,
          longitude: 107.6107,
          mapX: 0.72,
          mapY: 0.27,
          placeLabel: 'ITB Ganesa Campus',
          accuracyMeters: 14.0,
          updatedAt: now.subtract(const Duration(minutes: 2)),
          isLive: true,
          sharingWithMe: true,
          sharingMyLocation: true,
          batteryPercent: 62,
          circleIds: const ['c2'],
        ),
        FriendItem(
          id: 'f3',
          lokaId: 'LOKA-D3V17C',
          displayName: 'Dewi Anggraini',
          username: 'dewi_ang',
          initials: 'DA',
          accentColor: const Color(0xFFF59E0B),
          latitude: -6.9022,
          longitude: 107.6188,
          mapX: 0.67,
          mapY: 0.62,
          placeLabel: 'Cihampelas Walk',
          accuracyMeters: 28.5,
          updatedAt: now.subtract(const Duration(minutes: 19)),
          isLive: false,
          sharingWithMe: true,
          sharingMyLocation: true,
          batteryPercent: 18,
          circleIds: const ['c1'],
        ),
      ],
      requests: [
        FriendRequestItem(
          id: 'r1',
          lokaId: 'LOKA-B9M21Q',
          displayName: 'Bima Wijaya',
          username: 'bima_w',
          initials: 'BW',
          accentColor: const Color(0xFF8291FF),
          sentAt: now.subtract(const Duration(minutes: 42)),
          mutualCount: 3,
        ),
        FriendRequestItem(
          id: 'r2',
          lokaId: 'LOKA-S7P44Z',
          displayName: 'Salsa Putri',
          username: 'salsa_p',
          initials: 'SP',
          accentColor: const Color(0xFFE53945),
          sentAt: now.subtract(const Duration(hours: 3)),
          mutualCount: 1,
        ),
      ],
      circles: const [
        CircleGroup(
          id: 'c1',
          name: 'Family',
          description: 'Core family safety & arrival alerts',
          color: Color(0xFF5B67F1),
          memberIds: ['f1', 'f3'],
        ),
        CircleGroup(
          id: 'c2',
          name: 'Campus Crew',
          description: 'Daily commute & study spots',
          color: Color(0xFF22B573),
          memberIds: ['f1', 'f2'],
        ),
      ],
    );
  }

  void selectCircleFilter(String? circleId) {
    if (circleId == null) {
      state = state.copyWith(clearSelectedCircle: true);
    } else {
      state = state.copyWith(selectedCircleId: circleId);
    }
  }

  void toggleShareWithFriend(String friendId) {
    state = state.copyWith(
      friends: state.friends.map((friend) {
        if (friend.id != friendId) return friend;
        return friend.copyWith(sharingMyLocation: !friend.sharingMyLocation);
      }).toList(),
    );
  }

  void acceptRequest(String requestId) {
    final req = state.requests.where((r) => r.id == requestId).firstOrNull;
    if (req == null) return;

    final newFriend = FriendItem(
      id: 'f_${req.id}',
      lokaId: req.lokaId,
      displayName: req.displayName,
      username: req.username,
      initials: req.initials,
      accentColor: req.accentColor,
      latitude: -6.9102,
      longitude: 107.6145,
      mapX: 0.36,
      mapY: 0.65,
      placeLabel: 'Dago Junction',
      accuracyMeters: 11.4,
      updatedAt: DateTime.now(),
      isLive: true,
      sharingWithMe: true,
      sharingMyLocation: true,
      batteryPercent: 79,
    );

    state = state.copyWith(
      friends: [newFriend, ...state.friends],
      requests: state.requests.where((r) => r.id != requestId).toList(),
    );
  }

  void rejectRequest(String requestId) {
    state = state.copyWith(
      requests: state.requests.where((r) => r.id != requestId).toList(),
    );
  }

  void removeFriend(String friendId) {
    state = state.copyWith(
      friends: state.friends.where((f) => f.id != friendId).toList(),
      circles: state.circles
          .map(
            (c) => c.copyWith(
              memberIds: c.memberIds.where((id) => id != friendId).toList(),
            ),
          )
          .toList(),
    );
  }

  void blockFriend(String friendId) {
    state = state.copyWith(
      blockedIds: {...state.blockedIds, friendId},
    );
  }

  void createCircle({
    required String name,
    required String description,
    required List<String> memberIds,
  }) {
    final palette = [
      const Color(0xFF5B67F1),
      const Color(0xFF22B573),
      const Color(0xFFF59E0B),
      const Color(0xFF8291FF),
    ];
    final color = palette[state.circles.length % palette.length];
    final created = CircleGroup(
      id: 'c_${_uuid.v4().substring(0, 6)}',
      name: name.trim(),
      description: description.trim().isEmpty
          ? 'Private location & chat circle'
          : description.trim(),
      color: color,
      memberIds: memberIds,
    );
    state = state.copyWith(circles: [...state.circles, created]);
  }
}
