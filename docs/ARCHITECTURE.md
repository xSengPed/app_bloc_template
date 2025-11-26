# Clean Architecture Guide

## Overview

This project follows Clean Architecture principles, which separates the codebase into distinct layers with clear dependencies flowing inward.

## Architecture Layers

### 1. Domain Layer (Innermost)

The domain layer contains the business logic and is completely independent of any framework or external dependencies.

#### Components:

**Entities**
- Pure Dart classes representing business objects
- No dependencies on Flutter or external packages (except Equatable)
- Immutable data structures

```dart
class Counter extends Equatable {
  final int value;

  const Counter({required this.value});

  @override
  List<Object?> get props => [value];
}
```

**Repository Interfaces**
- Abstract classes defining data operations
- Return `Either<Failure, Success>` for error handling
- No implementation details

```dart
abstract class CounterRepository {
  Future<Either<Failure, Counter>> getCounter();
  Future<Either<Failure, Counter>> increment();
}
```

**UseCases**
- Single-responsibility business logic
- One class per use case
- Calls repository methods

```dart
class GetCounter implements UseCase<Counter, NoParams> {
  final CounterRepository repository;

  GetCounter(this.repository);

  @override
  Future<Either<Failure, Counter>> call(NoParams params) async {
    return await repository.getCounter();
  }
}
```

### 2. Data Layer (Middle)

The data layer implements the domain layer interfaces and handles data from various sources.

#### Components:

**Models**
- Extend domain entities
- Include JSON serialization/deserialization
- Convert between API data and entities

```dart
class CounterModel extends Counter {
  const CounterModel({required super.value});

  factory CounterModel.fromJson(Map<String, dynamic> json) {
    return CounterModel(value: json['value'] as int);
  }

  Map<String, dynamic> toJson() {
    return {'value': value};
  }
}
```

**DataSources**
- Handle raw data operations (API calls, database queries)
- Throw exceptions on errors
- No business logic

```dart
abstract class CounterRemoteDataSource {
  Future<CounterModel> getCounter();
}

class CounterRemoteDataSourceImpl implements CounterRemoteDataSource {
  final Dio dio;

  @override
  Future<CounterModel> getCounter() async {
    final response = await dio.get('/counter');
    return CounterModel.fromJson(response.data);
  }
}
```

**Repository Implementations**
- Implement domain repository interfaces
- Coordinate between data sources
- Convert exceptions to failures
- Handle caching logic

```dart
class CounterRepositoryImpl implements CounterRepository {
  final CounterRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, Counter>> getCounter() async {
    try {
      final result = await remoteDataSource.getCounter();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
```

### 3. Presentation Layer (Outermost)

The presentation layer handles UI and user interactions using the BLoC pattern.

#### Components:

**Events**
- User actions or system events
- Immutable classes

```dart
abstract class CounterEvent extends Equatable {
  const CounterEvent();
}

class IncrementCounterEvent extends CounterEvent {
  @override
  List<Object?> get props => [];
}
```

**States**
- Represent UI states
- Immutable classes
- Include data needed for UI

```dart
abstract class CounterState extends Equatable {
  const CounterState();
}

class CounterLoaded extends CounterState {
  final Counter counter;

  const CounterLoaded(this.counter);

  @override
  List<Object?> get props => [counter];
}
```

**BLoC**
- Business Logic Component
- Receives events, calls use cases, emits states
- No direct UI references

```dart
class CounterBloc extends Bloc<CounterEvent, CounterState> {
  final IncrementCounter incrementCounter;

  CounterBloc({required this.incrementCounter}) : super(CounterInitial()) {
    on<IncrementCounterEvent>(_onIncrement);
  }

  Future<void> _onIncrement(
    IncrementCounterEvent event,
    Emitter<CounterState> emit,
  ) async {
    emit(CounterLoading());
    final result = await incrementCounter(NoParams());
    result.fold(
      (failure) => emit(CounterError(failure.message)),
      (counter) => emit(CounterLoaded(counter)),
    );
  }
}
```

**Pages & Widgets**
- UI components
- Listen to BLoC states
- Dispatch events to BLoC

```dart
class CounterPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CounterBloc>()..add(GetCounterEvent()),
      child: BlocBuilder<CounterBloc, CounterState>(
        builder: (context, state) {
          if (state is CounterLoaded) {
            return Text('${state.counter.value}');
          }
          return CircularProgressIndicator();
        },
      ),
    );
  }
}
```

## Data Flow

### Request Flow (User Action → Data)

1. **User Interaction** → Widget
2. **Widget** → Dispatches Event to BLoC
3. **BLoC** → Calls UseCase
4. **UseCase** → Calls Repository (interface)
5. **Repository Implementation** → Calls DataSource
6. **DataSource** → Makes API call or database query
7. **DataSource** ← Returns Model or throws Exception
8. **Repository** ← Converts to Entity or Failure
9. **UseCase** ← Returns Either<Failure, Entity>
10. **BLoC** ← Emits new State
11. **Widget** ← Rebuilds with new State

### Dependency Direction

```
Presentation → Domain ← Data
     ↓                    ↓
   BLoC              Repository Impl
     ↓                    ↓
  UseCase            DataSource
     ↓
 Repository Interface
     ↓
   Entity
```

## Error Handling

### Failures (Domain Layer)

```dart
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure([String message = 'Server error']) : super(message);
}
```

### Exceptions (Data Layer)

```dart
class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'Server exception']);
}
```

### Conversion (Repository)

```dart
try {
  final data = await dataSource.getData();
  return Right(data);
} on ServerException catch (e) {
  return Left(ServerFailure(e.message));
} on NetworkException catch (e) {
  return Left(NetworkFailure(e.message));
}
```

## Dependency Injection

Using `get_it` and `injectable` for automatic dependency injection:

```dart
@LazySingleton(as: CounterRepository)
class CounterRepositoryImpl implements CounterRepository { }

@lazySingleton
class GetCounter implements UseCase<Counter, NoParams> { }

@injectable
class CounterBloc extends Bloc<CounterEvent, CounterState> { }
```

Generate injection code:
```bash
dart run build_runner build
```

## Testing Strategy

### Domain Layer Tests
- Test UseCases with mocked repositories
- Verify correct repository calls
- Test error handling

### Data Layer Tests
- Test repository implementations with mocked data sources
- Test model serialization/deserialization
- Test exception to failure conversion

### Presentation Layer Tests
- Test BLoCs with mocked use cases
- Use bloc_test for clean BLoC testing
- Verify state emissions

## Best Practices

1. **Keep Domain Pure**: No Flutter or framework dependencies in domain layer
2. **One UseCase Per Action**: Each use case should do one thing
3. **Immutable Data**: Use const constructors and final fields
4. **Either for Errors**: Always return Either<Failure, Success> for operations that can fail
5. **Dependency Injection**: Use injectable for automatic DI
6. **Test Coverage**: Aim for high test coverage, especially in domain layer
7. **Named Parameters**: Use named parameters for better code readability
8. **Equatable**: Extend Equatable for value equality

## Common Patterns

### Pagination

```dart
class GetPaginatedData implements UseCase<PaginatedList, PaginationParams> {
  @override
  Future<Either<Failure, PaginatedList>> call(PaginationParams params) {
    return repository.getData(
      page: params.page,
      limit: params.limit,
    );
  }
}
```

### Caching

```dart
class DataRepositoryImpl implements DataRepository {
  final RemoteDataSource remote;
  final LocalDataSource local;

  @override
  Future<Either<Failure, Data>> getData() async {
    try {
      final remoteData = await remote.getData();
      await local.cacheData(remoteData);
      return Right(remoteData);
    } on NetworkException {
      try {
        final localData = await local.getCachedData();
        return Right(localData);
      } on CacheException {
        return Left(CacheFailure());
      }
    }
  }
}
```

### Form Validation

```dart
class ValidateLoginParams extends Equatable {
  final String email;
  final String password;

  const ValidateLoginParams({
    required this.email,
    required this.password,
  });

  Either<Failure, ValidLoginParams> validate() {
    if (!email.contains('@')) {
      return Left(ValidationFailure('Invalid email'));
    }
    if (password.length < 6) {
      return Left(ValidationFailure('Password too short'));
    }
    return Right(this);
  }
}
```
