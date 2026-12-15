import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../shared/models/safety_models.dart';

class SafetyState {
  const SafetyState({
    required this.contacts,
    required this.pastEvents,
    required this.triggerMode,
    this.activeEvent,
  });

  final List<EmergencyContact> contacts;
  final List<SosEvent> pastEvents;
  final SosTriggerMode triggerMode;
  final SosEvent? activeEvent;

  bool get hasActiveSos => activeEvent != null && activeEvent!.isActive;

  SafetyState copyWith({
    List<EmergencyContact>? contacts,
    List<SosEvent>? pastEvents,
    SosTriggerMode? triggerMode,
    SosEvent? activeEvent,
    bool clearActiveEvent = false,
  }) {
    return SafetyState(
      contacts: contacts ?? this.contacts,
      pastEvents: pastEvents ?? this.pastEvents,
      triggerMode: triggerMode ?? this.triggerMode,
      activeEvent: clearActiveEvent ? null : (activeEvent ?? this.activeEvent),
    );
  }
}

final safetyControllerProvider =
    NotifierProvider<SafetyController, SafetyState>(SafetyController.new);

class SafetyController extends Notifier<SafetyState> {
  static const _uuid = Uuid();
  Timer? _deliveryTimer;

  @override
  SafetyState build() {
    ref.onDispose(() => _deliveryTimer?.cancel());

    final now = DateTime.now();
    return SafetyState(
      triggerMode: SosTriggerMode.holdTwoSeconds,
      contacts: const [
        EmergencyContact(
          id: 'ec1',
          name: 'Ibu Ratna',
          phoneOrEmail: '+62 811-2204-8890',
          relationship: 'Mother',
          isVerified: true,
          notifyPush: true,
          notifySmsFallback: true,
        ),
        EmergencyContact(
          id: 'ec2',
          name: 'Nadia Kusuma',
          phoneOrEmail: 'nadia@loka.app',
          relationship: 'Trusted Friend',
          isVerified: true,
          notifyPush: true,
          notifySmsFallback: false,
        ),
      ],
      pastEvents: [
        SosEvent(
          eventId: 'SOS-7A3F1C',
          userName: 'Alya Pratama',
          lokaId: 'LOKA-DEMO01',
          status: SosDeliveryStatus.resolved,
          latitude: -6.9147,
          longitude: 107.6098,
          accuracyMeters: 10.5,
          locationLabel: 'Braga Street, Bandung',
          activatedAt: now.subtract(const Duration(days: 6, hours: 3)),
          lastLocationUpdate: now.subtract(const Duration(days: 6, hours: 2, minutes: 48)),
          resolvedAt: now.subtract(const Duration(days: 6, hours: 2, minutes: 48)),
          trackingUrl: 'https://loka.app/sos/SOS-7A3F1C',
          notifiedContactNames: const ['Ibu Ratna', 'Nadia Kusuma'],
        ),
      ],
    );
  }

  void setTriggerMode(SosTriggerMode mode) {
    state = state.copyWith(triggerMode: mode);
  }

  void addContact({
    required String name,
    required String phoneOrEmail,
    required String relationship,
  }) {
    final created = EmergencyContact(
      id: 'ec_${_uuid.v4().substring(0, 6)}',
      name: name.trim(),
      phoneOrEmail: phoneOrEmail.trim(),
      relationship: relationship.trim(),
      isVerified: false,
      notifyPush: true,
      notifySmsFallback: true,
    );
    state = state.copyWith(contacts: [...state.contacts, created]);
  }

  void removeContact(String id) {
    state = state.copyWith(
      contacts: state.contacts.where((c) => c.id != id).toList(),
    );
  }

  void toggleContactPush(String id) {
    state = state.copyWith(
      contacts: state.contacts.map((c) {
        if (c.id != id) return c;
        return c.copyWith(notifyPush: !c.notifyPush);
      }).toList(),
    );
  }

  /// Creates an idempotent active SOS event and simulates delivery status progression.
  SosEvent triggerSos({
    required String userName,
    required String lokaId,
  }) {
    if (state.hasActiveSos) {
      return state.activeEvent!;
    }

    final shortId = _uuid.v4().replaceAll('-', '').substring(0, 6).toUpperCase();
    final eventId = 'SOS-$shortId';
    final now = DateTime.now();

    final event = SosEvent(
      eventId: eventId,
      userName: userName,
      lokaId: lokaId,
      status: SosDeliveryStatus.queued,
      latitude: -6.9065,
      longitude: 107.6132,
      accuracyMeters: 8.4,
      locationLabel: 'Jl. Dago / Tubagus Ismail Area',
      activatedAt: now,
      lastLocationUpdate: now,
      trackingUrl: 'https://loka.app/sos/$eventId',
      notifiedContactNames: state.contacts.map((c) => c.name).toList(),
    );

    state = state.copyWith(activeEvent: event);

    // Simulate backend delivery acknowledgement transitions for UI/UX preview.
    _deliveryTimer?.cancel();
    _deliveryTimer = Timer(const Duration(milliseconds: 900), () {
      final current = state.activeEvent;
      if (current == null || current.eventId != eventId) return;
      state = state.copyWith(
        activeEvent: current.copyWith(
          status: SosDeliveryStatus.sent,
          lastLocationUpdate: DateTime.now(),
        ),
      );
      _deliveryTimer = Timer(const Duration(milliseconds: 1100), () {
        final latest = state.activeEvent;
        if (latest == null || latest.eventId != eventId) return;
        state = state.copyWith(
          activeEvent: latest.copyWith(
            status: SosDeliveryStatus.delivered,
            lastLocationUpdate: DateTime.now(),
          ),
        );
      });
    });

    return event;
  }

  void resolveActiveSos() {
    _deliveryTimer?.cancel();
    final current = state.activeEvent;
    if (current == null) return;

    final resolved = current.copyWith(
      status: SosDeliveryStatus.resolved,
      resolvedAt: DateTime.now(),
      lastLocationUpdate: DateTime.now(),
    );

    state = state.copyWith(
      clearActiveEvent: true,
      pastEvents: [resolved, ...state.pastEvents],
    );
  }
}
