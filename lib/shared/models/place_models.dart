enum PlaceCategory { home, school, office, custom }

/// Saved geofenced place owned by the current user.
class SavedPlace {
  const SavedPlace({
    required this.id,
    required this.name,
    required this.address,
    required this.category,
    required this.radiusMeters,
    required this.mapX,
    required this.mapY,
    required this.notifyOnArrival,
    required this.notifyOnDeparture,
    required this.isSharedWithCircle,
  });

  final String id;
  final String name;
  final String address;
  final PlaceCategory category;
  final int radiusMeters;
  final double mapX;
  final double mapY;
  final bool notifyOnArrival;
  final bool notifyOnDeparture;
  final bool isSharedWithCircle;

  SavedPlace copyWith({
    bool? notifyOnArrival,
    bool? notifyOnDeparture,
    bool? isSharedWithCircle,
  }) {
    return SavedPlace(
      id: id,
      name: name,
      address: address,
      category: category,
      radiusMeters: radiusMeters,
      mapX: mapX,
      mapY: mapY,
      notifyOnArrival: notifyOnArrival ?? this.notifyOnArrival,
      notifyOnDeparture: notifyOnDeparture ?? this.notifyOnDeparture,
      isSharedWithCircle: isSharedWithCircle ?? this.isSharedWithCircle,
    );
  }
}

/// Consent-gated location history entry representing a visited place or route leg.
class LocationHistoryEntry {
  const LocationHistoryEntry({
    required this.id,
    required this.placeTitle,
    required this.areaSubtitle,
    required this.arrivedAt,
    required this.departedAt,
    required this.distanceKm,
    required this.modeLabel,
  });

  final String id;
  final String placeTitle;
  final String areaSubtitle;
  final DateTime arrivedAt;
  final DateTime? departedAt;
  final double distanceKm;
  final String modeLabel;
}
