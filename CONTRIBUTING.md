# Contribution Guidelines

## Code Style

### Naming Conventions

```dart
// Classes: PascalCase
class ProductRepository { }
class UserBloc { }

// Variables & Functions: camelCase
String userName = 'John';
void fetchProducts() { }

// Constants: camelCase (not UPPER_CASE in Dart)
const String appName = 'Vrundavan';
const int maxRetries = 3;

// Private members: leading underscore
String _internalData = '';
void _privateMethod() { }
```

### Formatting

```bash
# Format all Dart files
dart format lib/

# Enable auto-format on save in VS Code
# Add to settings.json:
"[dart]": {
  "editor.formatOnSave": true,
  "editor.defaultFormatter": "Dart-Code.dart-code"
}
```

### Documentation

```dart
/// Documentation for classes, methods, and important functions
/// Use /// for public API documentation
/// 
/// Example:
///   ```dart
///   final products = await getProducts();
///   ```
class Product {
  /// Product identifier
  final String id;

  /// Default constructor
  Product({required this.id});
}

// TODO: Comments for future improvements
// FIXME: Comments for known issues
// HACK: Comments for temporary solutions
```

---

## Commit Message Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types
- **feat**: New feature
- **fix**: Bug fix
- **refactor**: Code refactoring
- **perf**: Performance improvement
- **test**: Adding tests
- **docs**: Documentation
- **style**: Code style changes
- **chore**: Build, dependencies, etc.

### Examples
```
feat(product): add product listing with pagination

Implement product listing feature with infinite scroll pagination.
Integrate with ProductRepository and implement ProductBloc.

Closes #123
```

```
fix(cart): resolve null pointer in cart total calculation

The cart total calculation was throwing NPE when cart is empty.
Added null check before summing prices.

Fixes #456
```

---

## Pull Request Process

1. **Create Feature Branch**
   ```bash
   git checkout -b feat/product-listing
   # or
   git checkout -b fix/cart-calculation
   ```

2. **Make Changes**
   - One feature per PR
   - Write tests for new code
   - Follow architecture guidelines

3. **Before Submitting**
   ```bash
   # Format code
   dart format lib/
   
   # Run analysis
   flutter analyze
   
   # Run tests
   flutter test
   
   # Build for target platform
   flutter build apk --release
   ```

4. **Create Pull Request**
   - Descriptive title
   - Clear description of changes
   - Link related issues
   - Request reviewers

5. **Code Review**
   - Address feedback
   - Keep commits organized
   - Rebase if needed

6. **Merge**
   - Squash commits if requested
   - Delete feature branch
   - Close related issues

---

## Testing Requirements

### Test Coverage
- Unit tests: All business logic
- Widget tests: Critical UI components
- Integration tests: Feature flows

### Minimum Coverage
- Domain layer: 100%
- Use Cases: 100%
- BLoCs: 80%+
- Widgets: 60%+

### Writing Tests

```dart
void main() {
  group('Feature', () {
    late FeatureBloc featureBloc;
    late MockFeatureRepository mockRepository;

    setUp(() {
      mockRepository = MockFeatureRepository();
      featureBloc = FeatureBloc(repository: mockRepository);
    });

    tearDown(() => featureBloc.close());

    test('should emit states when successful', () async {
      // Arrange
      when(() => mockRepository.getData())
          .thenAnswer((_) async => Right(testData));

      // Act
      featureBloc.add(FetchDataEvent());

      // Assert
      await expectLater(
        featureBloc.stream,
        emits(DataLoaded(data: testData)),
      );
    });

    blocTest<FeatureBloc, FeatureState>(
      'should emit [Loading, Loaded] when successful',
      build: () => featureBloc,
      act: (bloc) => bloc.add(FetchDataEvent()),
      expect: () => [
        FeatureLoading(),
        FeatureLoaded(data: testData),
      ],
    );
  });
}
```

---

## Code Review Checklist

- [ ] Code follows naming conventions
- [ ] No magic numbers or strings
- [ ] Error handling implemented
- [ ] Tests written and passing
- [ ] No console logs left
- [ ] Performance considerations
- [ ] Accessibility checks
- [ ] Platform-specific testing
- [ ] Documentation updated
- [ ] No breaking changes

---

## Performance Guidelines

### Do's
```dart
// ✅ Use const constructors
const SizedBox(height: 16)
const ProductCard(product: product)

// ✅ Use ListView.builder for lists
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemTile(item: items[index]),
)

// ✅ Use shouldRebuild in selectors
BlocSelector<ProductBloc, ProductState, List<Product>>(
  selector: (state) => (state as ProductLoaded).products,
  builder: (context, products) => ProductList(products),
)

// ✅ Cache images
Image.network(
  'url',
  cacheHeight: 300,
  cacheWidth: 300,
)
```

### Don'ts
```dart
// ❌ Avoid rebuild() calls
setState(() { });  // If possible, use BLoC instead

// ❌ Avoid nested if statements
// Use early returns instead

// ❌ Avoid creating widgets in build
// Create static/const widgets instead

// ❌ Avoid heavy computations in build
// Use compute() or move to BLoC
```

---

## Git Workflow

### Feature Development

```bash
# 1. Create and checkout feature branch
git checkout -b feat/your-feature

# 2. Make commits
git add .
git commit -m "feat: implement feature"

# 3. Push to remote
git push origin feat/your-feature

# 4. Create Pull Request on GitHub

# 5. After merge, clean up
git checkout main
git pull origin main
git branch -d feat/your-feature
```

### Handling Conflicts

```bash
# 1. Update main
git fetch origin
git rebase origin/main

# 2. Resolve conflicts in editor

# 3. Continue rebase
git add .
git rebase --continue

# 4. Force push
git push origin feat/your-feature --force-with-lease
```

---

## Issue Reporting

### Bug Report Template
```markdown
## Description
Clear description of the bug

## Steps to Reproduce
1. Step 1
2. Step 2
3. ...

## Expected Behavior
What should happen

## Actual Behavior
What actually happens

## Screenshots
If applicable

## Environment
- Flutter: [version]
- Dart: [version]
- Device: [device info]
- OS: [iOS/Android/Web/etc]
```

### Feature Request Template
```markdown
## Description
Clear description of feature

## Motivation
Why this feature is needed

## Proposed Solution
How it could be implemented

## Alternative Solutions
Other approaches considered

## Additional Context
Any other relevant information
```

---

## Resources

- [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- [Flutter Best Practices](https://flutter.dev/docs/testing/best-practices)
- [Clean Code Principles](https://www.oreilly.com/library/view/clean-code-a/9780136083238/)
- [Design Patterns](https://refactoring.guru/design-patterns)

---

## Questions?

Contact the development team or create an issue for clarification.

**Happy Contributing! 🚀**