/// App-wide constant values.
///
/// Use this file for static strings, sizes, durations, route names,
/// API endpoints, asset paths, and any other compile-time constants
/// that need to be reused across the app.
class AppConstants {
  AppConstants._();

  // App
  static const String appName = 'Sample';

  // Spacing
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 14.0;

  // Animation
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
}

class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
}
