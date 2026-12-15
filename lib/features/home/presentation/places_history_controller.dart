import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../shared/models/place_models.dart';

class PlacesHistoryState {
  const PlacesHistoryState({
    required this.places,
    required this.historyEntries,
    required this.historyConsentEnabled,
    required this.retentionDays,
  });

  final List<SavedPlace> places;
  final List<LocationHistoryEntry> historyEntries;
  final bool historyConsentEnabled;
  final int retentionDays;

  PlacesHistoryState copyWith({
    List<SavedPlace>? places,
    List<LocationHistoryEntry>? historyEntries,
    bool? historyConsentEnabled,
    int? retentionDays,
  }) {
    return PlacesHistoryState(
      places: places ?? this.places,
      historyEntries: historyEntries ?? this.historyEntries,
      historyConsentEnabled:
          historyConsentEnabled ?? this.historyConsentEnabled,
      retentionDays: retentionDays ?? this.retentionDays,
    );
  }
}

final placesHistoryControllerProvider =
    NotifierProvider<PlacesHistoryController, PlacesHistoryState>(
  PlacesHistoryController.new,
);

class PlacesHistoryController extends Notifier<PlacesHistoryState> {
  static const _uuid = Uuid();

  @override
  PlacesHistoryState build() {
    final now = DateTime.now();
    return PlacesHistoryState(
      historyConsentEnabled: true,
      retentionDays: 14,
      places: const [
        SavedPlace(
          id: 'p1',
          name: 'Home',
          address: 'Jl. Tubagus Ismail No. 18',
          category: PlaceCategory.home,
          radiusMeters: 150,
          mapX: 0.44,
          mapY: 0.47,
          notifyOnArrival: true,
          notifyOnDeparture: true,
          isSharedWithCircle: true,
        ),
        SavedPlace(
          id: 'p2',
          name: 'Campus',
          address: 'Jl. Ganesa No. 10',
          category: PlaceCategory.school,
          radiusMeters: 250,
          mapX: 0.72,
          mapY: 0.27,
          notifyOnArrival: true,
          notifyOnDeparture: false,
          isSharedWithCircle: true,
        ),
        SavedPlace(
          id: 'p3',
          name: 'Studio Office',
          address: 'Jl. Ir. H. Juanda No. 82',
          category: PlaceCategory.office,
          radiusMeters: 180,
          mapX: 0.22,
          mapY: 0.68,
          notifyOnArrival: false,
          notifyOnDeparture: false,
          isSharedWithCircle: false,
        ),
      ],
      historyEntries: [
        LocationHistoryEntry(
          id: 'h1',
          placeTitle: 'Home',
          areaSubtitle: 'Tubagus Ismail • Stayed 9h 15m',
          arrivedAt: now.subtract(const Duration(hours: 11)),
          departedAt: now.subtract(const Duration(hours: 2)),
          distanceKm: 0.0,
          modeLabel: 'Saved Place',
        ),
        LocationHistoryEntry(
          id: 'h2',
          placeTitle: 'Campus Library',
          areaSubtitle: 'Ganesa • 4.2 km route',
          arrivedAt: now.subtract(const Duration(hours: 1, minutes: 45)),
          departedAt: now.subtract(const Duration(minutes: 35)),
          distanceKm: 4.2,
          modeLabel: 'Commute',
        ),
        LocationHistoryEntry(
          id: 'h3',
          placeTitle: 'Dago Creative Space',
          areaSubtitle: 'Juanda • Current area',
          arrivedAt: now.subtract(const Duration(minutes: 25)),
          departedAt: null,
          distanceKm: 1.8,
          modeLabel: 'Active',
        ),
      ],
    );
  }

  void toggleConsent(bool enabled) {
    state = state.copyWith(historyConsentEnabled: enabled);
  }

  void setRetentionDays(int days) {
    state = state.copyWith(retentionDays: days);
  }

  void clearHistory() {
    state = state.copyWith(historyEntries: const []);
  }

  void togglePlaceArrival(String placeId) {
    state = state.copyWith(
      places: state.places.map((p) {
        if (p.id != placeId) return p;
        return p.copyWith(notifyOnArrival: !p.notifyOnArrival);
      }).toList(),
    );
  }

  void togglePlaceDeparture(String placeId) {
    state = state.copyWith(
      places: state.places.map((p) {
        if (p.id != placeId) return p;
        return p.copyWith(notifyOnDeparture: !p.notifyOnDeparture);
      }).toList(),
    );
  }

  void togglePlaceShare(String placeId) {
    state = state.copyWith(
      places: state.places.map((p) {
        if (p.id != placeId) return p;
        return p.copyWith(isSharedWithCircle: !p.isSharedWithCircle);
      }).toList(),
    );
  }

  void addPlace({
    required String name,
    required String address,
    required PlaceCategory category,
    required int radiusMeters,
    required bool isSharedWithCircle,
  }) {
    final created = SavedPlace(
      id: 'p_${_uuid.v4().substring(0, 6)}',
      name: name.trim(),
      address: address.trim(),
      category: category,
      radiusMeters: radiusMeters,
      mapX: 0.56,
      mapY: 0.72,
      notifyOnArrival: true,
      notifyOnDeparture: false,
      isSharedWithCircle: isSharedWithCircle,
    );
    state = state.copyWith(places: [...state.places, created]);
  }

  void removePlace(String placeId) {
    state = state.copyWith(
      places: state.places.where((p) => p.id != placeId).toList(),
    );
  }
}
