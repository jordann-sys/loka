import 'package:flutter/material.dart';

/// Represents an approved LOKA friend and their current location state.
class FriendItem {
  const FriendItem({
    required this.id,
    required this.lokaId,
    required this.displayName,
    required this.username,
    required this.initials,
    required this.accentColor,
    required this.latitude,
    required this.longitude,
    required this.mapX,
    required this.mapY,
    required this.placeLabel,
    required this.accuracyMeters,
    required this.updatedAt,
    required this.isLive,
    required this.sharingWithMe,
    required this.sharingMyLocation,
    this.batteryPercent,
    this.circleIds = const [],
  });

  final String id;
  final String lokaId;
  final String displayName;
  final String username;
  final String initials;
  final Color accentColor;
  final double latitude;
  final double longitude;
  /// Normalized coordinates (0.0..1.0) on the Phase 1 interactive map canvas.
  final double mapX;
  final double mapY;
  final String placeLabel;
  final double accuracyMeters;
  final DateTime updatedAt;
  final bool isLive;
  final bool sharingWithMe;
  final bool sharingMyLocation;
  final int? batteryPercent;
  final List<String> circleIds;

  FriendItem copyWith({
    bool? sharingMyLocation,
    bool? sharingWithMe,
    List<String>? circleIds,
  }) {
    return FriendItem(
      id: id,
      lokaId: lokaId,
      displayName: displayName,
      username: username,
      initials: initials,
      accentColor: accentColor,
      latitude: latitude,
      longitude: longitude,
      mapX: mapX,
      mapY: mapY,
      placeLabel: placeLabel,
      accuracyMeters: accuracyMeters,
      updatedAt: updatedAt,
      isLive: isLive,
      sharingWithMe: sharingWithMe ?? this.sharingWithMe,
      sharingMyLocation: sharingMyLocation ?? this.sharingMyLocation,
      batteryPercent: batteryPercent,
      circleIds: circleIds ?? this.circleIds,
    );
  }
}

/// Represents a pending incoming or outgoing friend request.
class FriendRequestItem {
  const FriendRequestItem({
    required this.id,
    required this.lokaId,
    required this.displayName,
    required this.username,
    required this.initials,
    required this.accentColor,
    required this.sentAt,
    this.mutualCount = 0,
  });

  final String id;
  final String lokaId;
  final String displayName;
  final String username;
  final String initials;
  final Color accentColor;
  final DateTime sentAt;
  final int mutualCount;
}

/// Private friend circle grouping approved friends.
class CircleGroup {
  const CircleGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.color,
    required this.memberIds,
  });

  final String id;
  final String name;
  final String description;
  final Color color;
  final List<String> memberIds;

  CircleGroup copyWith({
    String? name,
    String? description,
    List<String>? memberIds,
  }) {
    return CircleGroup(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color,
      memberIds: memberIds ?? this.memberIds,
    );
  }
}
