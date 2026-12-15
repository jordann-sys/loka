/// Tracks which external integrations are configured in the current build.
///
/// Phase 1 runs with local persistence and clearly surfaces pending
/// configuration steps for Firebase, Google Maps, and push notifications.
class IntegrationStatus {
  const IntegrationStatus({
    required this.name,
    required this.isConfigured,
    required this.phaseLabel,
    required this.requirementSummary,
  });

  final String name;
  final bool isConfigured;
  final String phaseLabel;
  final String requirementSummary;
}

abstract final class BackendConfigStatus {
  static const List<IntegrationStatus> currentStatuses = [
    IntegrationStatus(
      name: 'Firebase Core & Auth',
      isConfigured: false,
      phaseLabel: 'Phase 2',
      requirementSummary:
          'Add google-services.json and initialize FirebaseOptions via FlutterFire CLI.',
    ),
    IntegrationStatus(
      name: 'Cloud Firestore & Security Rules',
      isConfigured: false,
      phaseLabel: 'Phase 2',
      requirementSummary:
          'Deploy firestore.rules and indexes for users, locations, and SOS events.',
    ),
    IntegrationStatus(
      name: 'Google Maps & Location Services',
      isConfigured: false,
      phaseLabel: 'Phase 3',
      requirementSummary:
          'Configure Maps SDK API key in AndroidManifest.xml and enable Geolocator foreground service.',
    ),
    IntegrationStatus(
      name: 'FCM Push & Cloud Functions',
      isConfigured: false,
      phaseLabel: 'Phase 5',
      requirementSummary:
          'Deploy Cloud Functions for idempotent SOS alerts and FCM notifications.',
    ),
  ];
}
