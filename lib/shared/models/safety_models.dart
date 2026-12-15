enum SosDeliveryStatus { queued, sent, delivered, resolved }

enum SosTriggerMode { holdTwoSeconds, countdownThreeSeconds }

/// Trusted emergency contact configured by the user.
class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phoneOrEmail,
    required this.relationship,
    required this.isVerified,
    required this.notifyPush,
    required this.notifySmsFallback,
  });

  final String id;
  final String name;
  final String phoneOrEmail;
  final String relationship;
  final bool isVerified;
  final bool notifyPush;
  final bool notifySmsFallback;

  EmergencyContact copyWith({
    bool? notifyPush,
    bool? notifySmsFallback,
  }) {
    return EmergencyContact(
      id: id,
      name: name,
      phoneOrEmail: phoneOrEmail,
      relationship: relationship,
      isVerified: isVerified,
      notifyPush: notifyPush ?? this.notifyPush,
      notifySmsFallback: notifySmsFallback ?? this.notifySmsFallback,
    );
  }
}

/// Represents an active or past SOS emergency event.
class SosEvent {
  const SosEvent({
    required this.eventId,
    required this.userName,
    required this.lokaId,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.locationLabel,
    required this.activatedAt,
    required this.lastLocationUpdate,
    required this.trackingUrl,
    required this.notifiedContactNames,
    this.resolvedAt,
  });

  final String eventId;
  final String userName;
  final String lokaId;
  final SosDeliveryStatus status;
  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final String locationLabel;
  final DateTime activatedAt;
  final DateTime lastLocationUpdate;
  final String trackingUrl;
  final List<String> notifiedContactNames;
  final DateTime? resolvedAt;

  bool get isActive => status != SosDeliveryStatus.resolved;

  SosEvent copyWith({
    SosDeliveryStatus? status,
    DateTime? lastLocationUpdate,
    DateTime? resolvedAt,
  }) {
    return SosEvent(
      eventId: eventId,
      userName: userName,
      lokaId: lokaId,
      status: status ?? this.status,
      latitude: latitude,
      longitude: longitude,
      accuracyMeters: accuracyMeters,
      locationLabel: locationLabel,
      activatedAt: activatedAt,
      lastLocationUpdate: lastLocationUpdate ?? this.lastLocationUpdate,
      trackingUrl: trackingUrl,
      notifiedContactNames: notifiedContactNames,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }
}
