# Architecture Documentation

## Overview

This document provides detailed information about the Vrundavan app architecture, design patterns, and development guidelines.

## Table of Contents
1. [Architecture Layers](#architecture-layers)
2. [Design Patterns](#design-patterns)
3. [Data Flow](#data-flow)
4. [Error Handling](#error-handling)
5. [State Management](#state-management)
6. [Testing Strategy](#testing-strategy)

---

## Architecture Layers

### 1. Presentation Layer

**Location**: `lib/presentation/`

The presentation layer is responsible for displaying UI and handling user interactions. It uses BLoC pattern for state management.

```
presentation/
├── bloc/                 # Business Logic Components (BLoC)
├── pages/                # Full-screen pages
├── widgets/              # Reusable UI components
└── main.dart
```

#### Components:

**BLoC (Business Logic Component)**
- Manages state for a specific feature
- Listens to events from UI
- Emits states to update UI
- No Flutter-specific imports (except flutter_bloc)

```dart
// Example: ProductBloc listens to ProductEvent and emits ProductState
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts getProductsUseCase;
  
  ProductBloc({required this.getProductsUseCase}) 
    : super(ProductInitial()) {
    on<GetProductsEvent>(_onGetProducts);
  }

  Future<void> _onGetProducts(
    GetProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    final result = await getProductsUseCase(NoParams());
    result.fold(
      (failure) => emit(ProductError(message: failure.message)),
      (products) => emit(ProductLoaded(products: products)),
    );
  }
}
```

**Pages**
- Scaffold-level widgets
- Connect BLoC using `BlocBuilder` / `BlocListener`
- No business logic

```dart
class ProductPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading) {
          return const LoadingWidget();
        } else if (state is ProductLoaded) {
          return ProductListView(products: state.products);
        } else if (state is ProductError) {
          return ErrorWidget(message: state.message);
        }
        return const SizedBox.shrink();
      },
    );
  }
}
```

**Widgets**
- Reusable UI components
- Pure presentation logic only
- Parametrized and testable

---

### 2. Domain Layer

**Location**: `lib/domain/`

The domain layer contains all business logic and rules. It's framework-independent (no Flutter imports except for essential types).

```
domain/
├── entities/            # Pure business objects
├── repositories/        # Abstract repository interfaces
└── usecases/            # Business logic operations
```

#### Components:

**Entities**
- Plain Dart objects representing core business models
- No serialization/deserialization logic

```dart
// domain/entities/product.dart
class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
  });
}
```

**Repository Interfaces**
- Define contracts for data operations
- Repositories return `Either<Failure, Type>` for error handling

```dart
// domain/repositories/product_repository.dart
abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts();
  Future<Either<Failure, Product>> getProductById(String id);
  Future<Either<Failure, void>> addToCart(Product product);
}
```

**Use Cases**
- Implement specific business operations
- Single Responsibility: each use case does one thing

```dart
// domain/usecases/get_products.dart
class GetProducts implements UseCase<List<Product>, NoParams> {
  final ProductRepository repository;

  GetProducts({required this.repository});

  @override
  Future<Either<Failure, List<Product>>> call(NoParams params) {
    return repository.getProducts();
  }
}
```

---

### 3. Data Layer

**Location**: `lib/data/`

The data layer handles all data operations (local and remote). It implements repository interfaces from the domain layer.

```
data/
├── datasources/
│   ├── local/          # Local storage (Hive, SharedPreferences)
│   └── remote/         # Remote API calls (HTTP, Dio)
├── models/             # DTO models with serialization
└── repositories/       # Repository implementations
```

#### Components:

**Models (DTOs)**
- Extend domain entities
- Add JSON serialization/deserialization
- Map between API responses and domain entities

```dart
// data/models/product_model.dart
class ProductModel extends Product {
  ProductModel({
    required super.id,
    required super.name,
    required super.description,
    required super.price,
    required super.stock,
    required super.category,
  });

  // From JSON (API Response)
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      category: json['category'] ?? '',
    );
  }

  // To JSON (API Request)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category': category,
    };
  }
}
```

**Data Sources**

*Remote Data Source* - API calls:
```dart
// data/datasources/remote/product_remote_datasource.dart
abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final http.Client client;
  
  ProductRemoteDataSourceImpl({required this.client});

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await client.get(
        Uri.parse('${AppConstants.baseUrl}/products'),
      ).timeout(AppConstants.apiTimeout);
      
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List;
        return decoded
            .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(message: 'Failed to fetch products');
      }
    } catch (e) {
      throw mapExceptionToFailure(e);
    }
  }
}
```

*Local Data Source* - Caching:
```dart
// data/datasources/local/product_local_datasource.dart
abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getProducts();
  Future<void> cacheProducts(List<ProductModel> products);
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  final Box<ProductModel> box;
  
  ProductLocalDataSourceImpl({required this.box});

  @override
  Future<List<ProductModel>> getProducts() async {
    return box.values.toList();
  }

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    await box.clear();
    await box.addAll(products);
  }
}
```

**Repository Implementation**

```dart
// data/repositories/product_repository_impl.dart
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Product>>> getProducts() async {
    try {
      final remoteProducts = await remoteDataSource.getProducts();
      await localDataSource.cacheProducts(remoteProducts);
      return Right(remoteProducts);
    } on ServerException catch (e) {
      try {
        final localProducts = await localDataSource.getProducts();
        return Right(localProducts);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    }
  }
}
```

---

### 4. Config Layer

**Location**: `lib/config/`

Application configuration including DI setup, routing, and theming.

```
config/
├── injection/          # Dependency Injection (Service Locator)
├── routes/             # App routing
└── theme/              # Theme configuration
```

---

### 5. Core Layer

**Location**: `lib/core/`

Shared utilities, constants, and extensions used across layers.

```
core/
├── constants/          # App constants and strings
├── errors/             # Failure and Exception classes
├── extensions/         # Dart extension methods
└── utils/              # Utility functions and helpers
```

---

## Data Flow

### Complete Data Flow Example: Fetching Products

```
UI (HomePage)
    ↓
BLoC (ProductBloc) - Listens to GetProductsEvent
    ↓
Use Case (GetProducts) - Executes business logic
    ↓
Repository Interface (ProductRepository)
    ↓
Repository Implementation (ProductRepositoryImpl)
    ├→ Remote Data Source (API Call)
    │   ↓
    │   [HTTP/Dio Request]
    │   ↓
    │   Model Conversion (ProductModel)
    │   ↓
    │   Local Cache Update
    │
    └→ Local Data Source (Cache Fallback)
        ↓
        [Hive/SharedPreferences]
    ↓
Either<Failure, List<Product>> returned
    ↓
BLoC emits ProductLoaded(products) or ProductError(failure)
    ↓
UI Updates via BlocBuilder
```

---

## Error Handling

### Failure & Exception Strategy

**Flow:**
```
Exception (Data Layer)
    ↓
Failure (Domain Layer)
    ↓
BLoC catches & emits Error State
    ↓
UI displays Error message
```

**Exception -> Failure Mapping:**
```dart
// In Data Source
try {
  // API call or DB operation
} on SocketException {
  throw NetworkException(message: 'No internet connection');
} on TimeoutException {
  throw ServerException(message: 'Request timeout');
}

// In Repository
} on ServerException catch (e) {
  return Left(ServerFailure(message: e.message));
}

// In BLoC
final result = await useCase(params);
result.fold(
  (failure) => emit(ProductError(message: failure.message)),
  (data) => emit(ProductLoaded(data: data)),
);
```

---

## State Management

### BLoC Pattern

1. **Event**: User action or external trigger
2. **BLoC**: Processes event, calls use case
3. **State**: Result of event processing
4. **Widget**: Listens to state changes via BlocBuilder

### Event/State Convention

```dart
// Events are singular/action-oriented
sealed class ProductEvent {}
class GetProductsEvent extends ProductEvent {}
class AddToCartEvent extends ProductEvent {
  final Product product;
  AddToCartEvent({required this.product});
}

// States describe state after event
sealed class ProductState {}
class ProductInitial extends ProductState {}
class ProductLoading extends ProductState {}
class ProductLoaded extends ProductState {
  final List<Product> products;
  ProductLoaded({required this.products});
}
class ProductError extends ProductState {
  final String message;
  ProductError({required this.message});
}
```

---

## Testing Strategy

### Test Pyramid

```
      /\          Unit Tests (Domain Layer)
     /  \         - Use Cases
    /    \        - Entities
   /      \
  /--------\      Widget Tests (Presentation)
 /          \     - BLoCs
/            \    - Widgets
/            \
\            /    Integration Tests
 \          /     - Full Features
  \        /      - API Integration
   \------/
```

### Example: BLoC Testing

```dart
void main() {
  group('ProductBloc', () {
    late ProductBloc productBloc;
    late MockGetProducts mockGetProducts;

    setUp(() {
      mockGetProducts = MockGetProducts();
      productBloc = ProductBloc(getProducts: mockGetProducts);
    });

    tearDown(() => productBloc.close());

    blocTest<ProductBloc, ProductState>(
      'emits [ProductLoading, ProductLoaded] when successful',
      build: () {
        when(() => mockGetProducts(any())).thenAnswer(
          (_) async => Right([Product(...)]),
        );
        return productBloc;
      },
      act: (bloc) => bloc.add(GetProductsEvent()),
      expect: () => [
        ProductLoading(),
        ProductLoaded(products: [Product(...)]),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'emits [ProductLoading, ProductError] on failure',
      build: () {
        when(() => mockGetProducts(any())).thenAnswer(
          (_) async => Left(ServerFailure(message: 'Error')),
        );
        return productBloc;
      },
      act: (bloc) => bloc.add(GetProductsEvent()),
      expect: () => [
        ProductLoading(),
        ProductError(message: 'Error'),
      ],
    );
  });
}
```

---

## Dependency Injection

### Service Locator Pattern

```dart
// Register all dependencies in setupServiceLocator()
Future<void> setupServiceLocator() async {
  // External
  final httpClient = http.Client();
  getIt.registerSingleton<http.Client>(httpClient);

  // Data Layer - Data Sources
  getIt.registerSingleton<ProductRemoteDataSource>(
    ProductRemoteDataSourceImpl(client: getIt<http.Client>()),
  );
  
  getIt.registerSingleton<ProductLocalDataSource>(
    ProductLocalDataSourceImpl(box: getIt<Box<ProductModel>>()),
  );

  // Data Layer - Repositories
  getIt.registerSingleton<ProductRepository>(
    ProductRepositoryImpl(
      remoteDataSource: getIt<ProductRemoteDataSource>(),
      localDataSource: getIt<ProductLocalDataSource>(),
    ),
  );

  // Domain Layer - Use Cases
  getIt.registerSingleton<GetProducts>(
    GetProducts(repository: getIt<ProductRepository>()),
  );

  // Presentation Layer - BLoCs
  getIt.registerSingleton<ProductBloc>(
    ProductBloc(getProducts: getIt<GetProducts>()),
  );
}
```

---

## Best Practices Checklist

- [ ] Entities are framework-independent
- [ ] Use Cases are single-responsibility
- [ ] Repository interfaces in domain layer
- [ ] Models extend entities with serialization
- [ ] Data sources handle specific data operations
- [ ] BLoCs don't import domain entities directly (use states)
- [ ] Error handling via Either/Failure
- [ ] Dependency injection for all dependencies
- [ ] Tests for all business logic
- [ ] No UI logic in BLoCs
- [ ] No business logic in widgets

---

## Common Implementations

### Adding a New Feature

1. **Create Domain Layer**
   - Entity: `domain/entities/feature.dart`
   - Use Case: `domain/usecases/get_feature.dart`
   - Repository Interface: `domain/repositories/feature_repository.dart`

2. **Create Data Layer**
   - Model: `data/models/feature_model.dart`
   - Data Source: `data/datasources/feature_datasource.dart`
   - Repository: `data/repositories/feature_repository_impl.dart`

3. **Create Presentation Layer**
   - BLoC: `presentation/bloc/feature_bloc.dart`
   - Page: `presentation/pages/feature_page.dart`
   - Widgets: `presentation/widgets/feature_widgets.dart`

4. **Register Dependencies**
   - Update `config/injection/injection_container.dart`

5. **Add Routes**
   - Update `config/routes/app_routes.dart`

---

*Last Updated: March 2026*