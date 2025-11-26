# Testing Guide

## Overview

This guide covers testing strategies for a Flutter Clean Architecture project using BLoC pattern.

## Testing Philosophy

1. **Test Pyramid**: More unit tests, fewer integration tests, minimal E2E tests
2. **Test Behavior**: Test what the code does, not how it does it
3. **Isolate Tests**: Each test should be independent
4. **Mock External Dependencies**: Use mocks for repositories, data sources, and APIs

## Test Structure

```
test/
└── features/
    └── [feature_name]/
        └── [sub_feature_name]/
            ├── data/
            │   ├── datasources/
            │   ├── models/
            │   └── repositories/
            ├── domain/
            │   ├── repositories/
            │   └── usecases/
            └── presentation/
                └── bloc/
```

## Testing Tools

### Dependencies

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  bloc_test: ^10.0.0
  mocktail: ^1.0.4
```

### Tools

- **flutter_test**: Flutter testing framework
- **bloc_test**: Testing BLoCs
- **mocktail**: Creating mocks
- **test**: Dart testing framework

## Unit Testing

### 1. Testing UseCases

UseCases should be tested with mocked repositories.

```dart
import 'package:app_template_bloc/core/error/failures.dart';
import 'package:app_template_bloc/core/usecases/usecase.dart';
import 'package:app_template_bloc/features/counter/domain/entities/counter.dart';
import 'package:app_template_bloc/features/counter/domain/repositories/counter_repository.dart';
import 'package:app_template_bloc/features/counter/domain/usecases/get_counter.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Create mock
class MockCounterRepository extends Mock implements CounterRepository {}

void main() {
  late GetCounter usecase;
  late MockCounterRepository mockRepository;

  setUp(() {
    mockRepository = MockCounterRepository();
    usecase = GetCounter(mockRepository);
  });

  const tCounter = Counter(value: 0);

  test('should get counter from the repository', () async {
    // arrange
    when(() => mockRepository.getCounter())
        .thenAnswer((_) async => const Right(tCounter));

    // act
    final result = await usecase(NoParams());

    // assert
    expect(result, const Right(tCounter));
    verify(() => mockRepository.getCounter());
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return failure when repository fails', () async {
    // arrange
    when(() => mockRepository.getCounter())
        .thenAnswer((_) async => const Left(CacheFailure()));

    // act
    final result = await usecase(NoParams());

    // assert
    expect(result, const Left(CacheFailure()));
    verify(() => mockRepository.getCounter());
    verifyNoMoreInteractions(mockRepository);
  });
}
```

**Key Points:**
- Use `setUp()` to initialize mocks
- Follow AAA pattern (Arrange, Act, Assert)
- Verify repository calls
- Test both success and failure cases

### 2. Testing Repository Implementations

Test repository implementations with mocked data sources.

```dart
import 'package:app_template_bloc/core/error/exceptions.dart';
import 'package:app_template_bloc/core/error/failures.dart';
import 'package:app_template_bloc/features/counter/data/datasources/counter_local_data_source.dart';
import 'package:app_template_bloc/features/counter/data/models/counter_model.dart';
import 'package:app_template_bloc/features/counter/data/repositories/counter_repository_impl.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCounterLocalDataSource extends Mock implements CounterLocalDataSource {}

void main() {
  late CounterRepositoryImpl repository;
  late MockCounterLocalDataSource mockLocalDataSource;

  setUp(() {
    mockLocalDataSource = MockCounterLocalDataSource();
    repository = CounterRepositoryImpl(mockLocalDataSource);
  });

  group('getCounter', () {
    const tCounterModel = CounterModel(value: 0);

    test('should return counter when data source succeeds', () async {
      // arrange
      when(() => mockLocalDataSource.getCounter())
          .thenAnswer((_) async => tCounterModel);

      // act
      final result = await repository.getCounter();

      // assert
      verify(() => mockLocalDataSource.getCounter());
      expect(result, equals(const Right(tCounterModel)));
    });

    test('should return CacheFailure when data source throws CacheException', () async {
      // arrange
      when(() => mockLocalDataSource.getCounter())
          .thenThrow(CacheException());

      // act
      final result = await repository.getCounter();

      // assert
      verify(() => mockLocalDataSource.getCounter());
      expect(result, equals(const Left(CacheFailure())));
    });
  });
}
```

### 3. Testing Models

Test JSON serialization and deserialization.

```dart
import 'dart:convert';

import 'package:app_template_bloc/features/counter/data/models/counter_model.dart';
import 'package:app_template_bloc/features/counter/domain/entities/counter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fixtures/fixture_reader.dart';

void main() {
  const tCounterModel = CounterModel(value: 42);

  test('should be a subclass of Counter entity', () async {
    expect(tCounterModel, isA<Counter>());
  });

  group('fromJson', () {
    test('should return a valid model from JSON', () async {
      // arrange
      final Map<String, dynamic> jsonMap = json.decode(
        fixture('counter.json'),
      );

      // act
      final result = CounterModel.fromJson(jsonMap);

      // assert
      expect(result, tCounterModel);
    });
  });

  group('toJson', () {
    test('should return a JSON map containing proper data', () async {
      // act
      final result = tCounterModel.toJson();

      // assert
      final expectedMap = {'value': 42};
      expect(result, expectedMap);
    });
  });
}
```

Create fixture file at `test/fixtures/counter.json`:
```json
{
  "value": 42
}
```

Fixture reader at `test/fixtures/fixture_reader.dart`:
```dart
import 'dart:io';

String fixture(String name) => File('test/fixtures/$name').readAsStringSync();
```

### 4. Testing BLoCs

Use `bloc_test` package for clean BLoC testing.

```dart
import 'package:app_template_bloc/core/error/failures.dart';
import 'package:app_template_bloc/core/usecases/usecase.dart';
import 'package:app_template_bloc/features/counter/domain/entities/counter.dart';
import 'package:app_template_bloc/features/counter/domain/usecases/get_counter.dart';
import 'package:app_template_bloc/features/counter/domain/usecases/increment_counter.dart';
import 'package:app_template_bloc/features/counter/presentation/bloc/counter_bloc.dart';
import 'package:app_template_bloc/features/counter/presentation/bloc/counter_event.dart';
import 'package:app_template_bloc/features/counter/presentation/bloc/counter_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetCounter extends Mock implements GetCounter {}
class MockIncrementCounter extends Mock implements IncrementCounter {}

void main() {
  late CounterBloc bloc;
  late MockGetCounter mockGetCounter;
  late MockIncrementCounter mockIncrementCounter;

  setUp(() {
    mockGetCounter = MockGetCounter();
    mockIncrementCounter = MockIncrementCounter();
    bloc = CounterBloc(
      getCounter: mockGetCounter,
      incrementCounter: mockIncrementCounter,
      decrementCounter: mockDecrementCounter,
    );
  });

  setUpAll(() {
    registerFallbackValue(NoParams());
  });

  tearDown(() {
    bloc.close();
  });

  test('initial state should be CounterInitial', () {
    expect(bloc.state, equals(CounterInitial()));
  });

  group('GetCounterEvent', () {
    const tCounter = Counter(value: 0);

    blocTest<CounterBloc, CounterState>(
      'should emit [Loading, Loaded] when data is gotten successfully',
      build: () {
        when(() => mockGetCounter(any()))
            .thenAnswer((_) async => const Right(tCounter));
        return bloc;
      },
      act: (bloc) => bloc.add(GetCounterEvent()),
      expect: () => [
        CounterLoading(),
        const CounterLoaded(tCounter),
      ],
      verify: (_) {
        verify(() => mockGetCounter(NoParams()));
      },
    );

    blocTest<CounterBloc, CounterState>(
      'should emit [Loading, Error] when getting data fails',
      build: () {
        when(() => mockGetCounter(any()))
            .thenAnswer((_) async => const Left(CacheFailure('Cache error')));
        return bloc;
      },
      act: (bloc) => bloc.add(GetCounterEvent()),
      expect: () => [
        CounterLoading(),
        const CounterError('Cache error'),
      ],
    );
  });
}
```

**Key Points:**
- Use `blocTest` for testing BLoCs
- Test initial state
- Test state emissions for each event
- Verify use case calls
- Test both success and error paths

## Test Organization

### Group Tests Logically

```dart
void main() {
  group('CounterBloc', () {
    group('GetCounterEvent', () {
      // tests for GetCounterEvent
    });

    group('IncrementCounterEvent', () {
      // tests for IncrementCounterEvent
    });
  });
}
```

### Use Descriptive Test Names

```dart
// Good
test('should return CacheFailure when cache is empty', () {});

// Bad
test('cache test', () {});
```

## Running Tests

### Run All Tests

```bash
flutter test
```

### Run Specific Test File

```bash
flutter test test/features/counter/presentation/bloc/counter_bloc_test.dart
```

### Run Tests with Coverage

```bash
flutter test --coverage
```

### View Coverage Report

```bash
# Install lcov (macOS)
brew install lcov

# Generate HTML report
genhtml coverage/lcov.info -o coverage/html

# Open in browser
open coverage/html/index.html
```

### Run Tests in Watch Mode

```bash
flutter test --watch
```

## Best Practices

### 1. Test Naming Convention

```dart
test('should [expected behavior] when [condition]', () {});
```

Examples:
```dart
test('should return Counter when repository call is successful', () {});
test('should emit [Loading, Error] when use case fails', () {});
test('should cache data when remote call is successful', () {});
```

### 2. Use const for Test Data

```dart
const tCounter = Counter(value: 42);
const tId = '123';
```

### 3. Register Fallback Values

For Mocktail with custom parameter types:

```dart
setUpAll(() {
  registerFallbackValue(NoParams());
  registerFallbackValue(const GetCounterParams(id: '1'));
});
```

### 4. Clean Up Resources

```dart
tearDown(() {
  bloc.close();
});
```

### 5. Test Edge Cases

```dart
group('edge cases', () {
  test('should handle empty list', () {});
  test('should handle null values', () {});
  test('should handle invalid data', () {});
});
```

## Common Patterns

### Testing Async Operations

```dart
test('should complete async operation', () async {
  // arrange
  when(() => mockRepository.getData())
      .thenAnswer((_) async => const Right(testData));

  // act
  final result = await usecase(NoParams());

  // assert
  expect(result, const Right(testData));
});
```

### Testing Streams

```dart
test('should emit multiple values', () async {
  // arrange
  final stream = Stream.fromIterable([1, 2, 3]);

  // act & assert
  expect(
    stream,
    emitsInOrder([1, 2, 3, emitsDone]),
  );
});
```

### Testing Exceptions

```dart
test('should throw exception', () async {
  // arrange
  when(() => mockDataSource.getData()).thenThrow(ServerException());

  // act & assert
  expect(
    () => repository.getData(),
    throwsA(isA<ServerException>()),
  );
});
```

## Widget Testing

### Basic Widget Test

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('should display counter value', (WidgetTester tester) async {
    // Build widget
    await tester.pumpWidget(
      MaterialApp(
        home: CounterPage(),
      ),
    );

    // Verify widget
    expect(find.text('0'), findsOneWidget);

    // Interact
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify result
    expect(find.text('1'), findsOneWidget);
  });
}
```

## Integration Testing

### Setup

```yaml
dev_dependencies:
  integration_test:
    sdk: flutter
```

### Example Integration Test

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:app_template_bloc/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('end-to-end test', () {
    testWidgets('complete user flow', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Perform user actions
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Verify results
      expect(find.text('Dashboard'), findsOneWidget);
    });
  });
}
```

## Coverage Goals

- **Domain Layer**: 100% coverage
- **Data Layer**: 90%+ coverage
- **Presentation Layer**: 80%+ coverage
- **Overall**: 85%+ coverage

## Troubleshooting

### Mock not working

Ensure you've registered fallback values:
```dart
setUpAll(() {
  registerFallbackValue(YourParamsClass());
});
```

### Async test timeout

Increase timeout:
```dart
test('long operation', () async {
  // test
}, timeout: const Timeout(Duration(seconds: 30)));
```

### BLoC not closing

Always close BLoCs in tearDown:
```dart
tearDown(() {
  bloc.close();
});
```

## Resources

- [Flutter Testing Documentation](https://docs.flutter.dev/testing)
- [bloc_test Package](https://pub.dev/packages/bloc_test)
- [mocktail Package](https://pub.dev/packages/mocktail)
- [Test Coverage Best Practices](https://dart.dev/guides/testing)
