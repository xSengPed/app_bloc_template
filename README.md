# Flutter Clean Architecture Template with BLoC

A Flutter project template following Clean Architecture principles with BLoC state management and automated feature generation.

## Features

- Clean Architecture structure
- BLoC pattern for state management
- Dependency Injection with get_it and injectable
- Automated feature generation script
- Complete test coverage setup
- Error handling with Either pattern (dartz)
- Code generation support (freezed, json_serializable, retrofit)

## Project Structure

```
lib/
├── config/
│   └── injection.dart           # Dependency injection setup
├── core/
│   ├── error/
│   │   ├── exceptions.dart      # Exception definitions
│   │   └── failures.dart        # Failure definitions
│   ├── network/
│   │   └── network_info.dart    # Network connectivity check
│   ├── usecases/
│   │   └── usecase.dart         # Base UseCase class
│   └── utils/
│       └── constants.dart       # App constants
└── features/
    └── [feature_name]/
        └── [sub_feature_name]/
            ├── data/
            │   ├── datasources/  # Remote & Local data sources
            │   ├── models/       # Data models
            │   └── repositories/ # Repository implementations
            ├── domain/
            │   ├── entities/     # Business entities
            │   ├── repositories/ # Repository interfaces
            │   └── usecases/     # Business logic
            └── presentation/
                ├── bloc/         # BLoC (events, states, bloc)
                ├── pages/        # UI pages
                └── widgets/      # Reusable widgets
```

## Getting Started

### Prerequisites

- Flutter SDK (>=3.9.2)
- Dart SDK

### Installation

1. Clone the repository
2. Install dependencies:

```bash
flutter pub get
```

3. Generate code:

```bash
dart run build_runner build --delete-conflicting-outputs
```

4. Run the app:

```bash
flutter run
```

## Feature Generation

This template includes a powerful feature generator that creates a complete feature following Clean Architecture principles.

### Usage

```bash
dart run scripts/feature_generator.dart <feature_name>/<sub_feature_name>
```

### Example

```bash
dart run scripts/feature_generator.dart auth/login
```

This will generate:

```
lib/features/auth/login/
├── data/
│   ├── datasources/
│   │   └── login_remote_data_source.dart
│   ├── models/
│   │   └── login_model.dart
│   └── repositories/
│       └── login_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── login_entity.dart
│   ├── repositories/
│   │   └── login_repository.dart
│   └── usecases/
│       └── get_login.dart
└── presentation/
    ├── bloc/
    │   ├── login_bloc.dart
    │   ├── login_event.dart
    │   └── login_state.dart
    └── pages/
        └── login_page.dart

test/features/auth/login/
├── domain/
│   └── usecases/
│       └── get_login_test.dart
└── presentation/
    └── bloc/
        └── login_bloc_test.dart
```

### After Generating a Feature

1. Run pub get (if needed):
```bash
flutter pub get
```

2. Generate code:
```bash
dart run build_runner build --delete-conflicting-outputs
```

3. Implement your business logic in the generated files

4. Run tests:
```bash
flutter test test/features/<feature_name>/<sub_feature_name>
```

## Architecture Layers

### Domain Layer (Business Logic)
- **Entities**: Core business objects
- **Repositories**: Abstract interfaces for data operations
- **UseCases**: Contains business logic for specific use cases

### Data Layer (Data Management)
- **Models**: Data transfer objects extending entities
- **DataSources**: API calls and local storage
- **Repositories**: Implementation of domain repository interfaces

### Presentation Layer (UI)
- **BLoC**: State management (Events, States, Bloc)
- **Pages**: Screen-level widgets
- **Widgets**: Reusable UI components

## Testing

Run all tests:
```bash
flutter test
```

Run tests with coverage:
```bash
flutter test --coverage
```

Run specific test file:
```bash
flutter test test/features/counter/presentation/bloc/counter_bloc_test.dart
```

## Dependencies

### Main Dependencies
- **flutter_bloc**: State management
- **get_it**: Dependency injection
- **injectable**: Code generation for dependency injection
- **dio**: HTTP client
- **dartz**: Functional programming (Either, Option)
- **equatable**: Value equality

### Dev Dependencies
- **bloc_test**: Testing BLoCs
- **mocktail**: Mocking
- **build_runner**: Code generation
- **freezed**: Code generation for data classes
- **json_serializable**: JSON serialization

## Code Generation

This project uses code generation for:
- Dependency injection (injectable)
- JSON serialization (json_serializable)
- Data classes (freezed)
- API clients (retrofit)

Run code generation:
```bash
dart run build_runner build --delete-conflicting-outputs
```

Watch for changes:
```bash
dart run build_runner watch --delete-conflicting-outputs
```

## Clean Architecture Principles

1. **Dependency Rule**: Dependencies point inward. Inner layers know nothing about outer layers.
2. **Separation of Concerns**: Each layer has distinct responsibilities.
3. **Testability**: Business logic is independent of frameworks and UI.
4. **Independence**: The architecture doesn't depend on libraries, frameworks, or external agents.

## Best Practices

1. **Always use UseCases**: Business logic should be in UseCases, not in BLoCs
2. **Repository Pattern**: Data access logic should be in repositories
3. **Either for Error Handling**: Use Either<Failure, Success> for operations that can fail
4. **Test Everything**: Write tests for UseCases, BLoCs, and Repositories
5. **Single Responsibility**: Each class should have one reason to change
6. **Dependency Injection**: Use injectable annotations for automatic DI setup

## Example: Counter Feature

The template includes a complete counter feature example demonstrating:
- Domain entities
- Repository pattern
- UseCase implementation
- BLoC state management
- Unit tests for BLoC and UseCases

Check the counter feature for reference:
- Implementation: `lib/features/counter/`
- Tests: `test/features/counter/`

## Documentation

- [Architecture Guide](docs/ARCHITECTURE.md)
- [Feature Generation Guide](docs/FEATURE_GENERATION.md)
- [Testing Guide](docs/TESTING.md)

## Contributing

1. Follow the existing code structure
2. Write tests for new features
3. Use the feature generator for consistency
4. Follow Flutter style guide

## License

This project is a template for Flutter applications.
