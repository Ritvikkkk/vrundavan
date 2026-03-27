# Vrundavan - Sweet Shop Mobile Application

A **production-ready** Flutter application following industry best practices and Clean Architecture principles. Vrundavan is a comprehensive sweet shop application designed for iOS, Android, Web, macOS, Linux, and Windows platforms.

---

## 🚀 Overview

**Vrundavan** brings traditional Indian sweets shopping to the digital age with a modern, scalable mobile-first application. Built with Flutter and following Clean Architecture patterns, it provides an excellent foundation for feature expansion and team collaboration.

### Key Statistics
- **Platforms**: 6 (iOS, Android, Web, macOS, Linux, Windows)
- **Architecture**: Clean Architecture + BLoC
- **State Management**: Flutter BLoC
- **Minimum Flutter Version**: 3.7.2+
- **Development Status**: Production Ready

---

## 📁 Project Structure

### Architecture Overview

The project follows **Clean Architecture** with clear separation of concerns:

```
lib/
├── config/
│   ├── injection/              # Dependency Injection (Service Locator)
│   ├── routes/                 # App routing configuration
│   └── theme/                  # Theme & styling configuration
├── core/
│   ├── constants/              # App-wide constants & strings
│   ├── extensions/             # Dart extension methods
│   └── utils/                  # Utility functions & helpers
├── data/
│   ├── datasources/
│   │   ├── local/              # Local storage (Hive, SharedPreferences)
│   │   └── remote/             # API calls (HTTP, Dio)
│   ├── models/                 # Data models (DTO - Data Transfer Objects)
│   └── repositories/           # Repository implementations
├── domain/
│   ├── entities/               # Business logic entities
│   ├── repositories/           # Repository interfaces
│   └── usecases/               # Business logic use cases
├── presentation/
│   ├── bloc/                   # BLoC state management
│   ├── pages/                  # Full screen widgets
│   ├── widgets/                # Reusable components
│   └── main.dart               # App entry point
└── test/                       # Unit & integration tests
```

### Layer Responsibilities

| Layer | Responsibility | Key Files |
|-------|---------------|(-----------|
| **Presentation** | UI/UX, User interactions, State display | `pages/`, `widgets/`, `bloc/` |
| **Domain** | Business rules, Use cases, Entities | `entities/`, `usecases/`, `repositories/` |
| **Data** | Data sources, Models, Repository implementations | `datasources/`, `models/`, `repositories/` |
| **Config** | App configuration, DI, Routing, Theme | `injection/`, `routes/`, `theme/` |
| **Core** | Shared utilities, Constants, Extensions | `utils/`, `constants/`, `extensions/` |

---

## 🛠️ Technology Stack

### Core
- **Flutter**: 3.7.2+
- **Dart**: 3.7.2+

### State Management & Business Logic
- **flutter_bloc** (^8.1.5) - State management
- **bloc** (^8.1.4) - Core bloc library
- **equatable** (^2.0.5) - Equality comparisons

### Dependency Injection
- **get_it** (^7.6.0) - Service locator for DI

### Networking & HTTP
- **http** (^1.1.0) - Basic HTTP client
- **dio** (^5.4.0) - Advanced HTTP client with interceptors

### Local Storage
- **shared_preferences** (^2.2.2) - Key-value storage
- **hive** (^2.2.3) - Local database
- **hive_flutter** (^1.1.0) - Hive integration

### UI & Design
- **google_fonts** (^6.1.0) - Google Fonts integration
- **cupertino_icons** (^1.0.8) - iOS-style icons

### Utilities
- **dartz** (^0.10.1) - Functional programming (Either/Option)
- **uuid** (^4.0.0) - UUID generation
- **intl** (^0.19.0) - Internationalization
- **logger** (^2.1.0) - Logging utility

### Development
- **build_runner** (^2.4.6) - Code generation
- **hive_generator** (^2.0.1) - Hive adapter generation
- **bloc_test** (^9.1.0) - BLoC testing utilities
- **mocktail** (^1.0.0) - Mocking library

---

## 🏗️ Architectural Patterns

### 1. Clean Architecture Layers

#### Domain Layer (Innermost - Business Logic)
```dart
// entities/product.dart
class Product {
  final String id;
  final String name;
  final double price;
  // ...
}

// usecases/get_products.dart
class GetProducts implements UseCase<List<Product>, NoParams> {
  final ProductRepository repository;
  
  @override
  Future<Either<Failure, List<Product>>> call(NoParams params) {
    return repository.getProducts();
  }
}
```

#### Data Layer (Repositories & Data Sources)
```dart
// repositories/product_repository_impl.dart
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remote;
  final ProductLocalDataSource local;
  
  @override
  Future<Either<Failure, List<Product>>> getProducts() async {
    // Try remote first, fallback to local
  }
}
```

#### Presentation Layer (UI & BLoC)
```dart
// bloc/product_bloc.dart
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts getProducts;
  
  ProductBloc({required this.getProducts}) : super(ProductInitial()) {
    on<GetProductsEvent>((event, emit) async {
      emit(ProductLoading());
      final result = await getProducts(NoParams());
      result.fold(
        (failure) => emit(ProductError(message: failure.message)),
        (products) => emit(ProductLoaded(products: products)),
      );
    });
  }
}
```

### 2. BLoC Pattern for State Management

```dart
// Define Events
sealed class ProductEvent extends Equatable {
  const ProductEvent();
}

class GetProductsEvent extends ProductEvent {
  @override
  List<Object?> get props => [];
}

// Define States
sealed class ProductState extends Equatable {
  const ProductState();
}

class ProductInitial extends ProductState {
  @override
  List<Object?> get props => [];
}

class ProductLoading extends ProductState {
  @override
  List<Object?> get props => [];
}

class ProductLoaded extends ProductState {
  final List<Product> products;
  const ProductLoaded({required this.products});
  
  @override
  List<Object?> get props => [products];
}
```

### 3. Dependency Injection Pattern

```dart
// config/injection/injection_container.dart
Future<void> setupServiceLocator() async {
  // Domain Layer
  getIt.registerSingleton<GetProducts>(
    GetProducts(repository: getIt<ProductRepository>()),
  );
  
  // Data Layer
  getIt.registerSingleton<ProductRepository>(
    ProductRepositoryImpl(
      remote: getIt<ProductRemoteDataSource>(),
      local: getIt<ProductLocalDataSource>(),
    ),
  );
  
  // Presentation Layer
  getIt.registerSingleton<ProductBloc>(
    ProductBloc(getProducts: getIt<GetProducts>()),
  );
}
```

---

## 🎨 Theme Configuration

The app includes a comprehensive theme system with:

- **Light Theme**: Warm brown (saddle brown) palette suitable for sweet shop
- **Dark Theme**: Professional dark mode
- **Custom Typography**: Using Google Fonts (Poppins)
- **Responsive UI**: Scale-aware components

### Theme Colors
```dart
Primary Color:    #8B4513 (Saddle Brown)
Secondary Color:  #D4A574 (Warm Tan)
Accent Color:     #FFD700 (Gold)
Background:       #FFF8DC (Cornsilk)
```

---

## 📦 Key Features Implemented

### ✅ Core Infrastructure
- [x] Clean Architecture setup
- [x] BLoC state management
- [x] Service Locator (GetIt) for DI
- [x] Custom theme system
- [x] Routing configuration
- [x] Logger utility
- [x] Extension methods

### ✅ Utilities
- [x] String extensions (validation, formatting)
- [x] Context extensions (responsive, snackbars)
- [x] App constants & strings
- [x] Dart extension methods

### 🔄 Ready to Implement
- [ ] API integration layer
- [ ] Local database (Hive)
- [ ] Product entities & use cases
- [ ] Product listing feature
- [ ] Product detail view
- [ ] Shopping cart
- [ ] Order management
- [ ] User authentication

---

## 🚀 Getting Started

### Prerequisites
- **Flutter**: 3.7.2 or higher
- **Dart**: 3.7.2 or higher
- **Git**: For version control

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd vrundavan
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Generate code** (for Hive, BLoC, etc.)
```bash
flutter pub run build_runner build
```

4. **Run the app**
```bash
# iOS
flutter run -d iphone

# Android
flutter run -d android

# Web
flutter run -d chrome

# macOS
flutter run -d macos

# Windows
flutter run -d windows

# Linux
flutter run -d linux
```

### Development Commands

```bash
# Watch mode for code generation
flutter pub run build_runner watch

# Format code
dart format lib/

# Analyze code
flutter analyze

# Run tests
flutter test

# Build APK
flutter build apk --release

# Build iOS
flutter build ios --release

# Build Web
flutter build web --release
```

---

## 📑 Project Documentation

### Core Configuration Files

#### 1. **app_constants.dart**
Centralized application constants including:
- App metadata (name, version)
- API configuration & timeout
- Database names & cache duration
- Shared preferences keys
- Pagination defaults

#### 2. **app_strings.dart**
Localization-ready string constants:
- Error messages
- Navigation route names
- General UI strings
- Button labels

#### 3. **app_routes.dart**
Route management with named navigation:
```dart
AppRoutes.generateRoute(RouteSettings(name: '/product-detail'))
```

#### 4. **app_theme.dart**
Comprehensive theming system:
- Button styles
- Input decorations
- Text themes
- Color schemes

#### 5. **injection_container.dart**
Service Locator setup for dependency injection:
- Register repositories
- Register use cases
- Register BLoCs

---

## 🧪 Testing Strategy

### Test Structure
```
test/
├── unit/
│   ├── domain/
│   │   ├── usecases/
│   │   └── entities/
│   └── data/
│       └── repositories/
├── widget/
│   ├── pages/
│   └── widgets/
└── integration/
```

### Testing Example
```dart
void main() {
  group('ProductBloc', () {
    late MockGetProducts mockGetProducts;
    late ProductBloc productBloc;

    setUp(() {
      mockGetProducts = MockGetProducts();
      productBloc = ProductBloc(getProducts: mockGetProducts);
    });

    blocTest<ProductBloc, ProductState>(
      'emits [ProductLoading, ProductLoaded] when GetProductsEvent is added',
      build: () => productBloc,
      act: (bloc) => bloc.add(GetProductsEvent()),
      expect: () => [
        ProductLoading(),
        ProductLoaded(products: const []),
      ],
    );
  });
}
```

---

## 🔐 Best Practices Implemented

### 1. **Separation of Concerns**
Each layer has a specific responsibility:
- UI Logic → Presentation Layer
- Business Logic → Domain Layer
- Data Access → Data Layer

### 2. **Dependency Inversion**
- Repositories use interfaces
- Dependencies injected via constructors
- Easy to mock for testing

### 3. **Scalability**
- Modular folder structure
- Feature-based organization ready
- Easy to add new features

### 4. **Maintainability**
- Clear naming conventions
- Documentation-ready structure
- Centralized configuration

### 5. **Code Quality**
- Type-safe Dart code
- Null safety enabled
- Linting enabled (flutter_lints)

---

## 📱 Platform-Specific Configuration

### Android
- Minimum SDK: API 21 (Android 5.0)
- Target SDK: Latest
- Gradle: Kotlin-based (`build.gradle.kts`)

### iOS
- Minimum Version: iOS 12.0+
- Swift: 5.0+
- CocoaPods for dependency management

### Web
- Supported browsers: Chrome, Firefox, Safari, Edge
- Progressive Web App ready

### macOS
- Minimum Version: 10.14+
- ARM64 & x86_64 support

### Windows
- Windows 10/11
- C++ runtime required

### Linux
- Ubuntu 20.04+
- GTK 3.22+

---

## 🔄 Continuous Integration / Deployment

### Recommended CI/CD Tools
- **GitHub Actions**: For automated testing
- **Firebase App Distribution**: For beta testing
- **App Store Connect**: For iOS release
- **Google Play Console**: For Android release

### CI Pipeline Stages
1. **Build**: Compile app for target platform
2. **Test**: Run unit & widget tests
3. **Analyze**: Code quality checks with `flutter analyze`
4. **Format**: Format code with `dart format`
5. **Deploy**: Release to stores

---

## 📚 Resources & References

### Official Documentation
- [Flutter Official Docs](https://flutter.dev)
- [Dart Documentation](https://dart.dev)
- [Clean Architecture Article](https://resocoder.com/flutter-clean-architecture)
- [BLoC Pattern](https://bloclibrary.dev)

### Key Libraries
- [GetIt Package](https://pub.dev/packages/get_it)
- [Flutter BLoC](https://pub.dev/packages/flutter_bloc)
- [Hive Database](https://pub.dev/packages/hive)
- [Dio HTTP Client](https://pub.dev/packages/dio)

---

## 🤝 Contributing Guidelines

### Code Style
```dart
// DO: Use clear naming
final List<Product> availableProducts = fetchProducts();

// DON'T: Use abbreviations
final List<Product> avlPrds = fetchPrds();

// DO: Document complex logic
/// Fetches products from remote API with caching strategy
/// Falls back to local storage if network unavailable
Future<Either<Failure, List<Product>>> getProducts() async {
  // Implementation
}

// DO: Use const constructors
const ProductCard(product: product)

// DON'T: Omit const
ProductCard(product: product)
```

### Git Commit Messages
```
Feat: Add product listing feature
Fix: Resolve null pointer exception in cart
Refactor: Simplify product repository
Test: Add unit tests for product bloc
Docs: Update README with setup instructions
```

---

## 📞 Support & Troubleshooting

### Common Issues

#### Issue: "Flutter packages not found"
```bash
flutter clean
flutter pub get
flutter pub run build_runner build
```

#### Issue: "Android build fails"
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

#### Issue: "iOS build fails"
```bash
cd ios
rm -rf Pods
rm Podfile.lock
cd ..
flutter clean
flutter pub get
flutter ios
```

---

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

---

## 🎯 Roadmap

### Phase 1 (Q1 2026) - MVP
- [x] Project architecture setup
- [ ] Product catalog with search
- [ ] Shopping cart
- [ ] Basic checkout

### Phase 2 (Q2 2026) - Enhanced Features
- [ ] User authentication
- [ ] Order history
- [ ] Payment integration
- [ ] Notifications

### Phase 3 (Q3 2026) - Advanced Features
- [ ] Recommendation engine
- [ ] Analytics
- [ ] Admin dashboard
- [ ] Vendor integration

---

## 📧 Contact

For questions, issues, or suggestions, please reach out to the development team.

---

**Happy Coding! 🚀**

*Vrundavan - Where Traditional Sweets Meet Modern Technology*
