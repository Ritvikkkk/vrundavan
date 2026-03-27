/// Application-wide constants
class AppConstants {
  // App Info
  static const String appName = 'Vrundavan';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'A local sweet shop app';

  // API Configuration
  static const String baseUrl = 'https://api.example.com';
  static const Duration apiTimeout = Duration(seconds: 30);

  // Database
  static const String dbName = 'vrundavan.db';
  static const String hiveBoxProducts = 'products_box';
  static const String hiveBoxOrders = 'orders_box';
  static const String hiveBoxCart = 'cart_box';

  // Shared Preferences Keys
  static const String spKeyAuthToken = 'auth_token';
  static const String spKeyUserId = 'user_id';
  static const String spKeyIsDarkMode = 'is_dark_mode';
  static const String spKeyLanguage = 'language';

  // Pagination
  static const int defaultPageSize = 20;
  static const int initialPage = 0;

  // Cache Duration
  static const Duration cacheDuration = Duration(minutes: 10);
}
