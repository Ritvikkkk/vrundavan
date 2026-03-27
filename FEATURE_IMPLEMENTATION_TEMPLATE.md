# Feature Implementation Template

Complete step-by-step guide for implementing a new feature following Clean Architecture.

## Example: Implementing Product Listing Feature

---

## Step 1: Define Domain Layer (Business Logic)

### 1.1 Create Entity

**File**: `lib/domain/entities/product.dart`

```dart
/// Product entity representing a sweet shop product
class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String category;
  final double rating;
  final String imageUrl;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    required this.rating,
    required this.imageUrl,
  });
}
```

### 1.2 Create Repository Interface

**File**: `lib/domain/repositories/product_repository.dart`

```dart
import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/product.dart';

abstract class ProductRepository {
  /// Get list of all products
  /// Returns [Either<Failure, List<Product>>] for error handling
  Future<Either<Failure, List<Product>>> getProducts();

  /// Get single product by ID
  Future<Either<Failure, Product>> getProductById(String id);

  /// Search products by query
  Future<Either<Failure, List<Product>>> searchProducts(String query);
}
```

### 1.3 Create Use Case

**File**: `lib/domain/usecases/get_products.dart`

```dart
import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';
import '../../lib/domain/usecases/usecase.dart';

class GetProducts implements UseCase<List<Product>, NoParams> {
  final ProductRepository repository;

  GetProducts({required this.repository});

  @override
  Future<Either<Failure, List<Product>>> call(NoParams params) {
    return repository.getProducts();
  }
}
```

### 1.4 Write Domain Layer Tests

**File**: `test/domain/usecases/get_products_test.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vrundavan/domain/entities/product.dart';
import 'package:vrundavan/domain/repositories/product_repository.dart';
import 'package:vrundavan/domain/usecases/get_products.dart';
import 'package:vrundavan/domain/usecases/usecase.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late GetProducts getProducts;
  late MockProductRepository mockProductRepository;

  setUp(() {
    mockProductRepository = MockProductRepository();
    getProducts = GetProducts(repository: mockProductRepository);
  });

  group('GetProducts', () {
    final tProducts = [
      Product(
        id: '1',
        name: 'Gulab Jamun',
        description: 'Sweet dumplings',
        price: 150,
        stock: 10,
        category: 'Traditional',
        rating: 4.5,
        imageUrl: 'url',
      ),
    ];

    test(
      'should get products from repository',
      () async {
        // Arrange
        when(() => mockProductRepository.getProducts())
            .thenAnswer((_) async => Right(tProducts));

        // Act
        final result = await getProducts(NoParams());

        // Assert
        expect(result, Right(tProducts));
        verify(() => mockProductRepository.getProducts()).called(1);
        verifyNoMoreInteractions(mockProductRepository);
      },
    );

    test(
      'should return error when repository fails',
      () async {
        // Arrange
        final tFailure = ServerFailure(message: 'Server error');
        when(() => mockProductRepository.getProducts())
            .thenAnswer((_) async => Left(tFailure));

        // Act
        final result = await getProducts(NoParams());

        // Assert
        expect(result, Left(tFailure));
      },
    );
  });
}
```

---

## Step 2: Implement Data Layer

### 2.1 Create Models (DTOs)

**File**: `lib/data/models/product_model.dart`

```dart
import '../../domain/entities/product.dart';

/// Product Data Transfer Object (DTO)
/// Extends Product entity with serialization
class ProductModel extends Product {
  ProductModel({
    required super.id,
    required super.name,
    required super.description,
    required super.price,
    required super.stock,
    required super.category,
    required super.rating,
    required super.imageUrl,
  });

  /// Factory constructor for JSON deserialization (API response)
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      category: json['category'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category': category,
      'rating': rating,
      'imageUrl': imageUrl,
    };
  }
}
```

### 2.2 Create Remote Data Source

**File**: `lib/data/datasources/remote/product_remote_datasource.dart`

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> getProductById(String id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final http.Client client;

  ProductRemoteDataSourceImpl({required this.client});

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await client
          .get(
            Uri.parse('${AppConstants.baseUrl}/products'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List;
        return decoded
            .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(
          message: 'Failed to fetch products (${response.statusCode})',
        );
      }
    } catch (e) {
      throw ServerException(message: 'Error: ${e.toString()}');
    }
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    try {
      final response = await client
          .get(
            Uri.parse('${AppConstants.baseUrl}/products/$id'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return ProductModel.fromJson(decoded);
      } else {
        throw ServerException(message: 'Failed to fetch product');
      }
    } catch (e) {
      throw ServerException(message: 'Error: ${e.toString()}');
    }
  }
}
```

### 2.3 Create Local Data Source

**File**: `lib/data/datasources/local/product_local_datasource.dart`

```dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../core/errors/exceptions.dart';
import '../../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getProducts();
  Future<void> cacheProducts(List<ProductModel> products);
  Future<void> clearCache();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  static const String cachedProductsKey = 'cached_products';
  final SharedPreferences sharedPreferences;

  ProductLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final jsonString = sharedPreferences.getString(cachedProductsKey);
      if (jsonString != null) {
        final decoded = jsonDecode(jsonString) as List;
        return decoded
            .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw CacheException(message: 'No cached products found');
      }
    } catch (e) {
      throw CacheException(message: 'Error reading cache: ${e.toString()}');
    }
  }

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    try {
      final jsonString = jsonEncode(products.map((p) => p.toJson()).toList());
      await sharedPreferences.setString(cachedProductsKey, jsonString);
    } catch (e) {
      throw CacheException(message: 'Error caching products: ${e.toString()}');
    }
  }

  @override
  Future<void> clearCache() async {
    await sharedPreferences.remove(cachedProductsKey);
  }
}
```

### 2.4 Implement Repository

**File**: `lib/data/repositories/product_repository_impl.dart`

```dart
import 'package:dartz/dartz.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/local/product_local_datasource.dart';
import '../datasources/remote/product_remote_datasource.dart';
import '../models/product_model.dart';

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
      // Try to fetch from remote first
      final remoteProducts = await remoteDataSource.getProducts();
      
      // Cache locally for offline access
      await localDataSource.cacheProducts(remoteProducts);
      
      return Right(remoteProducts);
    } on ServerException catch (e) {
      // Fallback to local cache if remote fails
      try {
        final localProducts = await localDataSource.getProducts();
        return Right(localProducts);
      } on CacheException catch (_) {
        return Left(ServerFailure(message: e.message));
      }
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(String id) async {
    try {
      final product = await remoteDataSource.getProductById(id);
      return Right(product);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchProducts(String query) async {
    try {
      final products = await remoteDataSource.getProducts();
      final filtered = products
          .where((p) =>
              p.name.toLowerCase().contains(query.toLowerCase()) ||
              p.description.toLowerCase().contains(query.toLowerCase()))
          .toList();
      return Right(filtered);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
```

---

## Step 3: Create Presentation Layer (BLoC & UI)

### 3.1 Define Events & States

**File**: `lib/presentation/bloc/product/product_event.dart`

```dart
import 'package:equatable/equatable.dart';

sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

class FetchProductsEvent extends ProductEvent {
  const FetchProductsEvent();
}

class RefreshProductsEvent extends ProductEvent {
  const RefreshProductsEvent();
}

class SearchProductsEvent extends ProductEvent {
  final String query;
  const SearchProductsEvent({required this.query});

  @override
  List<Object?> get props => [query];
}
```

**File**: `lib/presentation/bloc/product/product_state.dart`

```dart
import 'package:equatable/equatable.dart';
import '../../../domain/entities/product.dart';

sealed class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {
  const ProductInitial();
}

class ProductLoading extends ProductState {
  const ProductLoading();
}

class ProductLoaded extends ProductState {
  final List<Product> products;
  const ProductLoaded({required this.products});

  @override
  List<Object?> get props => [products];
}

class ProductError extends ProductState {
  final String message;
  const ProductError({required this.message});

  @override
  List<Object?> get props => [message];
}
```

### 3.2 Create BLoC

**File**: `lib/presentation/bloc/product/product_bloc.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_products.dart';
import '../../../domain/usecases/usecase.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts getProducts;

  ProductBloc({required this.getProducts}) : super(const ProductInitial()) {
    on<FetchProductsEvent>(_onFetchProducts);
    on<RefreshProductsEvent>(_onRefreshProducts);
    on<SearchProductsEvent>(_onSearchProducts);
  }

  Future<void> _onFetchProducts(
    FetchProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    if (state is ProductLoaded) return; // Don't refetch if already loaded

    emit(const ProductLoading());

    final result = await getProducts(NoParams());

    result.fold(
      (failure) => emit(ProductError(message: failure.message)),
      (products) => emit(ProductLoaded(products: products)),
    );
  }

  Future<void> _onRefreshProducts(
    RefreshProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());

    final result = await getProducts(NoParams());

    result.fold(
      (failure) => emit(ProductError(message: failure.message)),
      (products) => emit(ProductLoaded(products: products)),
    );
  }

  Future<void> _onSearchProducts(
    SearchProductsEvent event,
    Emitter<ProductState> emit,
  ) async {
    if (event.query.isEmpty) {
      final result = await getProducts(NoParams());
      result.fold(
        (failure) => emit(ProductError(message: failure.message)),
        (products) => emit(ProductLoaded(products: products)),
      );
    } else {
      // Search logic here
      emit(const ProductLoading());
      // Filter products locally or make API call
    }
  }
}
```

### 3.3 Create UI Widgets

**File**: `lib/presentation/widgets/product_card.dart`

```dart
import 'package:flutter/material.dart';
import '../../domain/entities/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  const ProductCard({
    Key? key,
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
              child: Image.network(
                product.imageUrl,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹${product.price}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF8B4513),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text('${product.rating}'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onAddToCart,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text('Add to Cart'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**File**: `lib/presentation/pages/product_list_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../presentation/bloc/product/product_bloc.dart';
import '../../presentation/bloc/product/product_event.dart';
import '../../presentation/bloc/product/product_state.dart';
import '../../presentation/widgets/product_card.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({Key? key}) : super(key: key);

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  @override
  void initState() {
    super.initState();
    // Fetch products when page initializes
    context.read<ProductBloc>().add(const FetchProductsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        elevation: 0,
      ),
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          if (state is ProductLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ProductLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<ProductBloc>().add(const RefreshProductsEvent());
              },
              child: GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: state.products.length,
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return ProductCard(
                    product: product,
                    onTap: () {
                      // Navigate to product details
                    },
                    onAddToCart: () {
                      // Handle add to cart
                    },
                  );
                },
              ),
            );
          } else if (state is ProductError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 50, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProductBloc>().add(const FetchProductsEvent());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
```

---

## Step 4: Setup Dependency Injection

**Update**: `lib/config/injection/injection_container.dart`

```dart
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  // External
  final httpClient = http.Client();
  getIt.registerSingleton<http.Client>(httpClient);

  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  // Data Layer
  getIt.registerSingleton<ProductRemoteDataSource>(
    ProductRemoteDataSourceImpl(client: getIt<http.Client>()),
  );

  getIt.registerSingleton<ProductLocalDataSource>(
    ProductLocalDataSourceImpl(
      sharedPreferences: getIt<SharedPreferences>(),
    ),
  );

  getIt.registerSingleton<ProductRepository>(
    ProductRepositoryImpl(
      remoteDataSource: getIt<ProductRemoteDataSource>(),
      localDataSource: getIt<ProductLocalDataSource>(),
    ),
  );

  // Domain Layer
  getIt.registerSingleton<GetProducts>(
    GetProducts(repository: getIt<ProductRepository>()),
  );

  // Presentation Layer
  getIt.registerSingleton<ProductBloc>(
    ProductBloc(getProducts: getIt<GetProducts>()),
  );
}
```

---

## Step 5: Update Main File

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: BlocProvider(
        create: (context) => getIt<ProductBloc>(),
        child: const ProductListPage(),
      ),
    );
  }
}
```

---

## Step 6: Testing

### Unit Test for Repository

**File**: `test/data/repositories/product_repository_impl_test.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  late ProductRepositoryImpl repository;
  late MockProductRemoteDataSource mockRemoteDataSource;
  late MockProductLocalDataSource mockLocalDataSource;

  setUp(() {
    mockRemoteDataSource = MockProductRemoteDataSource();
    mockLocalDataSource = MockProductLocalDataSource();
    repository = ProductRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
  });

  group('ProductRepository', () {
    test('should return products from remote', () async {
      final tProducts = [ProductModel(...)];
      when(() => mockRemoteDataSource.getProducts())
          .thenAnswer((_) async => tProducts);

      final result = await repository.getProducts();

      expect(result, Right(tProducts));
      verify(() => mockRemoteDataSource.getProducts()).called(1);
      verify(() => mockLocalDataSource.cacheProducts(tProducts)).called(1);
    });
  });
}
```

### Widget Test

**File**: `test/presentation/pages/product_list_page_test.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  late MockProductBloc mockProductBloc;

  setUp(() {
    mockProductBloc = MockProductBloc();
  });

  testWidgets('displays loading indicator when loading', (WidgetTester tester) async {
    when(() => mockProductBloc.state).thenReturn(const ProductLoading());

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<ProductBloc>.value(
          value: mockProductBloc,
          child: const ProductListPage(),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
```

---

## Checklist for Feature Completion

- [ ] Domain layer (entity, repository interface, use case)
- [ ] Domain layer tests (100% coverage)
- [ ] Data layer (models, data sources, repository impl)
- [ ] Data layer tests (70%+ coverage)
- [ ] Presentation layer (BLoC, events, states)
- [ ] Presentation layer widgets
- [ ] Presentation layer tests (50%+ coverage)
- [ ] Dependency injection setup
- [ ] Integration with main.dart
- [ ] Code formatting (`dart format lib/`)
- [ ] Code analysis (`flutter analyze`)
- [ ] Manual testing on device/emulator
- [ ] Documentation updated
- [ ] Code review completed

---

**This template ensures consistency and demonstrates best practices for feature implementation.**