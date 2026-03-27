import 'package:get_it/get_it.dart';

/// Dependency Injection / Service Locator setup
/// This is where all dependencies are registered and resolved

final getIt = GetIt.instance;

/// Setup dependency injection
Future<void> setupServiceLocator() async {
  // External dependencies
  // _setupExternalDependencies();

  // Data Layer
  // _setupDataLayer();

  // Domain Layer
  // _setupDomainLayer();

  // Presentation Layer
  // _setupPresentationLayer();
}

// TODO: Implement dependency injection for data layer
// void _setupDataLayer() {
//   // Repositories
// }

// TODO: Implement dependency injection for domain layer
// void _setupDomainLayer() {
//   // Use Cases
// }

// TODO: Implement dependency injection for presentation layer
// void _setupPresentationLayer() {
//   // BLoCs
// }
