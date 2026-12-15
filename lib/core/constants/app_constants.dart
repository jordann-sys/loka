/// Application-wide constants for LOKA.
abstract final class AppConstants {
  static const String appName = 'LOKA';
  static const String tagline = 'Stay Connected. Stay Safe.';
  static const String currentPhase = 'Phase 1 — Foundation';

  static const Duration sosHoldDuration = Duration(seconds: 2);
  static const Duration liveLocationStaleThreshold = Duration(minutes: 5);

  static const String defaultEmergencyNumber = '112';
}
