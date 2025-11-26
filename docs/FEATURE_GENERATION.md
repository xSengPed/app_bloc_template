# Feature Generation Guide

## Overview

The feature generator script automates the creation of new features following Clean Architecture principles. It generates all necessary files for a complete feature including domain, data, and presentation layers, along with corresponding tests.

## Usage

### Basic Command

```bash
dart run scripts/feature_generator.dart <feature_name>/<sub_feature_name>
```

### Naming Convention

- Use **snake_case** for both feature name and sub-feature name
- Format: `feature_name/sub_feature_name`
- Feature name: The main domain or module (e.g., `auth`, `user`, `product`)
- Sub-feature name: The specific functionality (e.g., `login`, `profile`, `list`)

### Examples

```bash
# Authentication feature with login functionality
dart run scripts/feature_generator.dart auth/login

# User feature with profile functionality
dart run scripts/feature_generator.dart user/profile

# Product feature with list functionality
dart run scripts/feature_generator.dart product/list

# E-commerce feature with checkout
dart run scripts/feature_generator.dart ecommerce/checkout
```

## Generated Structure

For `dart run scripts/feature_generator.dart auth/login`, the following structure is created:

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

## Generated Files Explained

### Domain Layer

#### 1. Entity (`login_entity.dart`)
- Pure Dart class representing business object
- Extends Equatable for value equality
- Contains core business properties

```dart
class AuthLogin extends Equatable {
  final String id;
  // Add your entity properties here

  const AuthLogin({required this.id});

  @override
  List<Object?> get props => [id];
}
```

#### 2. Repository Interface (`login_repository.dart`)
- Abstract class defining data operations
- Returns Either<Failure, Success>
- Template methods to customize

```dart
abstract class AuthLoginRepository {
  Future<Either<Failure, AuthLogin>> getAuthLogin(String id);
  Future<Either<Failure, List<AuthLogin>>> getAllAuthLogin();
}
```

#### 3. UseCase (`get_login.dart`)
- Contains business logic
- Calls repository methods
- Includes parameter class

```dart
@lazySingleton
class GetAuthLogin implements UseCase<AuthLogin, GetAuthLoginParams> {
  final AuthLoginRepository repository;

  GetAuthLogin(this.repository);

  @override
  Future<Either<Failure, AuthLogin>> call(GetAuthLoginParams params) async {
    return await repository.getAuthLogin(params.id);
  }
}
```

### Data Layer

#### 4. Model (`login_model.dart`)
- Extends domain entity
- Includes JSON serialization
- Converts API data to entities

```dart
class AuthLoginModel extends AuthLogin {
  const AuthLoginModel({required super.id});

  factory AuthLoginModel.fromJson(Map<String, dynamic> json) {
    return AuthLoginModel(id: json['id'] as String);
  }

  Map<String, dynamic> toJson() {
    return {'id': id};
  }
}
```

#### 5. DataSource (`login_remote_data_source.dart`)
- Handles API calls
- Returns models
- Throws exceptions on errors

```dart
@LazySingleton(as: AuthLoginRemoteDataSource)
class AuthLoginRemoteDataSourceImpl implements AuthLoginRemoteDataSource {
  @override
  Future<AuthLoginModel> getAuthLogin(String id) async {
    // TODO: Implement API call
    throw UnimplementedError();
  }
}
```

#### 6. Repository Implementation (`login_repository_impl.dart`)
- Implements domain repository interface
- Coordinates data sources
- Converts exceptions to failures

```dart
@LazySingleton(as: AuthLoginRepository)
class AuthLoginRepositoryImpl implements AuthLoginRepository {
  final AuthLoginRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, AuthLogin>> getAuthLogin(String id) async {
    try {
      final result = await remoteDataSource.getAuthLogin(id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
```

### Presentation Layer

#### 7. Events (`login_event.dart`)
- User actions and system events
- Immutable classes extending Equatable

```dart
abstract class AuthLoginEvent extends Equatable {
  const AuthLoginEvent();
}

class GetAuthLoginEvent extends AuthLoginEvent {
  final String id;
  const GetAuthLoginEvent(this.id);
}
```

#### 8. States (`login_state.dart`)
- Represent UI states
- Include data for UI rendering

```dart
abstract class AuthLoginState extends Equatable {
  const AuthLoginState();
}

class AuthLoginLoading extends AuthLoginState {}
class AuthLoginLoaded extends AuthLoginState {
  final AuthLogin data;
  const AuthLoginLoaded(this.data);
}
class AuthLoginError extends AuthLoginState {
  final String message;
  const AuthLoginError(this.message);
}
```

#### 9. BLoC (`login_bloc.dart`)
- Business Logic Component
- Receives events, calls use cases, emits states

```dart
@injectable
class AuthLoginBloc extends Bloc<AuthLoginEvent, AuthLoginState> {
  final GetAuthLogin getAuthLogin;

  AuthLoginBloc({required this.getAuthLogin}) : super(AuthLoginInitial()) {
    on<GetAuthLoginEvent>(_onGetAuthLogin);
  }

  Future<void> _onGetAuthLogin(
    GetAuthLoginEvent event,
    Emitter<AuthLoginState> emit,
  ) async {
    emit(AuthLoginLoading());
    final result = await getAuthLogin(GetAuthLoginParams(id: event.id));
    result.fold(
      (failure) => emit(AuthLoginError(failure.message)),
      (data) => emit(AuthLoginLoaded(data)),
    );
  }
}
```

#### 10. Page (`login_page.dart`)
- UI component
- Provides BLoC and builds UI based on states

```dart
class AuthLoginPage extends StatelessWidget {
  const AuthLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthLoginBloc>(),
      child: Scaffold(
        appBar: AppBar(title: const Text('AuthLogin')),
        body: BlocBuilder<AuthLoginBloc, AuthLoginState>(
          builder: (context, state) {
            if (state is AuthLoginLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            // ... handle other states
          },
        ),
      ),
    );
  }
}
```

### Test Layer

#### 11. UseCase Test (`get_login_test.dart`)
- Tests use case with mocked repository
- Verifies correct calls and error handling

#### 12. BLoC Test (`login_bloc_test.dart`)
- Tests BLoC with mocked use cases
- Uses bloc_test for clean testing
- Verifies state emissions

## Customization Workflow

After generating a feature, follow these steps:

### 1. Define Your Entity

Edit `domain/entities/<sub_feature>_entity.dart`:

```dart
class AuthLogin extends Equatable {
  final String id;
  final String email;
  final String token;
  final DateTime expiresAt;

  const AuthLogin({
    required this.id,
    required this.email,
    required this.token,
    required this.expiresAt,
  });

  @override
  List<Object?> get props => [id, email, token, expiresAt];
}
```

### 2. Update Model

Edit `data/models/<sub_feature>_model.dart`:

```dart
class AuthLoginModel extends AuthLogin {
  const AuthLoginModel({
    required super.id,
    required super.email,
    required super.token,
    required super.expiresAt,
  });

  factory AuthLoginModel.fromJson(Map<String, dynamic> json) {
    return AuthLoginModel(
      id: json['id'] as String,
      email: json['email'] as String,
      token: json['token'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'token': token,
      'expires_at': expiresAt.toIso8601String(),
    };
  }
}
```

### 3. Implement DataSource

Edit `data/datasources/<sub_feature>_remote_data_source.dart`:

```dart
@LazySingleton(as: AuthLoginRemoteDataSource)
class AuthLoginRemoteDataSourceImpl implements AuthLoginRemoteDataSource {
  final Dio dio;

  AuthLoginRemoteDataSourceImpl(this.dio);

  @override
  Future<AuthLoginModel> getAuthLogin(String email, String password) async {
    try {
      final response = await dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return AuthLoginModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Server error');
    }
  }
}
```

### 4. Customize Repository Methods

Edit `domain/repositories/<sub_feature>_repository.dart`:

```dart
abstract class AuthLoginRepository {
  Future<Either<Failure, AuthLogin>> login(String email, String password);
  Future<Either<Failure, void>> logout();
}
```

### 5. Add More UseCases

Create additional use case files as needed:

```dart
// domain/usecases/login.dart
@lazySingleton
class Login implements UseCase<AuthLogin, LoginParams> {
  final AuthLoginRepository repository;

  Login(this.repository);

  @override
  Future<Either<Failure, AuthLogin>> call(LoginParams params) async {
    return await repository.login(params.email, params.password);
  }
}

class LoginParams extends Equatable {
  final String email;
  final String password;

  const LoginParams({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}
```

### 6. Update Events and States

Customize based on your use cases.

### 7. Run Code Generation

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 8. Run Tests

```bash
flutter test test/features/<feature_name>/<sub_feature_name>
```

## Tips

1. **Start Simple**: Generate the basic structure, then add complexity
2. **Follow Patterns**: Look at the counter example for reference
3. **Test First**: Update tests as you modify generated code
4. **Code Generation**: Always run build_runner after significant changes
5. **Naming**: Use descriptive names for features and sub-features
6. **Reuse**: Generate similar features and modify as needed

## Common Patterns

### CRUD Feature

```bash
# Generate base feature
dart run scripts/feature_generator.dart product/crud

# Then add multiple use cases:
# - create_product.dart
# - read_product.dart
# - update_product.dart
# - delete_product.dart
# - list_products.dart
```

### Form with Validation

```bash
dart run scripts/feature_generator.dart auth/register

# Add validation use case:
# - validate_registration.dart
```

### Paginated List

```bash
dart run scripts/feature_generator.dart post/list

# Add pagination parameters to use case
```

## Troubleshooting

### Error: "Feature name must be in format <feature_name>/<sub_feature_name>"

**Solution**: Use the correct format with forward slash:
```bash
dart run scripts/feature_generator.dart auth/login
```

### Code generation errors

**Solution**: Run:
```bash
flutter clean
flutter pub get
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

### Import errors after generation

**Solution**: Restart your IDE and run pub get:
```bash
flutter pub get
```

## Next Steps

After generating and customizing your feature:

1. Implement business logic in use cases
2. Connect to real API in data sources
3. Design UI in pages and widgets
4. Write comprehensive tests
5. Add to main app navigation
