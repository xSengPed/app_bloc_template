# Quick Command Reference

## Feature Generation

Generate a new feature with clean architecture:

```bash
dart run scripts/feature_generator.dart <feature_name>/<sub_feature_name>
```

Examples:
```bash
# Authentication login feature
dart run scripts/feature_generator.dart auth/login

# User profile feature
dart run scripts/feature_generator.dart user/profile

# Product listing feature
dart run scripts/feature_generator.dart product/list
```

## Code Generation

After creating or modifying features:

```bash
# Run code generation once
dart run build_runner build --delete-conflicting-outputs

# Watch for changes and auto-generate
dart run build_runner watch --delete-conflicting-outputs

# Clean and rebuild
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

## Testing

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/features/counter/presentation/bloc/counter_bloc_test.dart

# Run tests with coverage
flutter test --coverage

# View coverage report (requires lcov)
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

## Running the App

```bash
# Run on connected device
flutter run

# Run on specific device
flutter devices
flutter run -d <device_id>

# Run in profile mode
flutter run --profile

# Run in release mode
flutter run --release
```

## Dependency Management

```bash
# Get dependencies
flutter pub get

# Update dependencies
flutter pub upgrade

# Check for outdated packages
flutter pub outdated

# Clean build cache
flutter clean
flutter pub get
```

## Analysis

```bash
# Analyze code
flutter analyze

# Fix auto-fixable issues
dart fix --apply
```

## Project Structure Commands

```bash
# View project structure
tree -L 3 lib/

# Count lines of code
find lib -name "*.dart" | xargs wc -l

# Find TODOs
grep -r "TODO" lib/
```

## Git Workflow (Recommended)

```bash
# Initialize git (if not already)
git init
git add .
git commit -m "Initial commit: Clean Architecture template with BLoC"

# Before generating a new feature
git checkout -b feature/auth-login
dart run scripts/feature_generator.dart auth/login

# After implementing the feature
git add .
git commit -m "feat: implement auth login feature"
git checkout main
git merge feature/auth-login
```

## Troubleshooting

### Build issues
```bash
flutter clean
flutter pub get
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

### Code generation errors
```bash
# Check for syntax errors first
flutter analyze

# Clean and regenerate
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs --verbose
```

### Dependency conflicts
```bash
flutter pub upgrade --major-versions
flutter pub get
```

### IDE issues
```bash
# Restart IDE and run
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```
