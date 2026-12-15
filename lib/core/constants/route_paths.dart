/// Named route paths used by GoRouter across the app.
abstract final class RoutePaths {
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';

  static const String home = '/home';
  static const String savedPlaces = '/home/places';
  static const String locationHistory = '/home/history';

  static const String friends = '/friends';
  static const String chat = '/chat';
  static const String safety = '/safety';
  static const String emergencyTracking = '/safety/tracking';
  static const String profile = '/profile';
}
