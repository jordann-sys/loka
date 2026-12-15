import '../../core/constants/app_constants.dart';

/// Represents a user's location point and freshness metadata.
class LocationSnapshot {
  const LocationSnapshot({
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.updatedAt,
    required this.sharingEnabled,
    this.batteryPercent,
  });

  final String userId;
  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final DateTime updatedAt;
  final bool sharingEnabled;
  final int? batteryPercent;

  bool isLive({DateTime? now}) {
    final reference = now ?? DateTime.now();
    return sharingEnabled &&
        reference.difference(updatedAt) <=
            AppConstants.liveLocationStaleThreshold;
  }
}
