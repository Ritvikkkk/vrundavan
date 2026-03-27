import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';

/// Application routing configuration
class AppRoutes {
  static const String home = AppStrings.routeHome;
  static const String productDetail = AppStrings.routeProductDetail;
  static const String cart = AppStrings.routeCart;
  static const String checkout = AppStrings.routeCheckout;
  static const String orderHistory = AppStrings.routeOrderHistory;
  static const String login = AppStrings.routeLogin;
  static const String profile = AppStrings.routeProfile;

  /// Generate routes for named navigation
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return _buildRoute(const Placeholder()); // Replace with HomePage
      case productDetail:
        return _buildRoute(const Placeholder()); // Replace with ProductDetailPage
      case cart:
        return _buildRoute(const Placeholder()); // Replace with CartPage
      default:
        return _buildRoute(const Placeholder());
    }
  }

  /// Helper method to build routes with smooth transitions
  static MaterialPageRoute<dynamic> _buildRoute(Widget page) {
    return MaterialPageRoute(builder: (_) => page);
  }
}
