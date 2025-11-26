#!/usr/bin/env dart

import 'dart:io';

void main(List<String> arguments) {
  if (arguments.isEmpty) {
    print('Usage: dart scripts/feature_generator.dart <feature_name>/<sub_feature_name>');
    print('Example: dart scripts/feature_generator.dart auth/login');
    exit(1);
  }

  final input = arguments[0];
  final parts = input.split('/');

  if (parts.length != 2) {
    print('Error: Feature name must be in format <feature_name>/<sub_feature_name>');
    print('Example: auth/login');
    exit(1);
  }

  final featureName = parts[0];
  final subFeatureName = parts[1];

  print('Generating feature: $featureName/$subFeatureName');

  final generator = FeatureGenerator(featureName, subFeatureName);
  generator.generate();

  print('\n✅ Feature generated successfully!');
  print('\nNext steps:');
  print('1. Run: flutter pub get');
  print('2. Run: dart run build_runner build --delete-conflicting-outputs');
  print('3. Implement your business logic in the generated files');
  print('4. Run tests: flutter test test/features/$featureName/$subFeatureName');
}

class FeatureGenerator {
  final String featureName;
  final String subFeatureName;

  FeatureGenerator(this.featureName, this.subFeatureName);

  String get featureNamePascal => _toPascalCase(featureName);
  String get subFeatureNamePascal => _toPascalCase(subFeatureName);
  String get featureNameCamel => _toCamelCase(featureName);
  String get subFeatureNameCamel => _toCamelCase(subFeatureName);
  String get combinedNamePascal => '$featureNamePascal$subFeatureNamePascal';
  String get combinedNameCamel => '${featureNameCamel}${subFeatureNamePascal}';
  String get combinedNamePascalRepository => '${combinedNamePascal}Repository';

  void generate() {
    _createDirectories();
    _generateDomainLayer();
    _generateDataLayer();
    _generatePresentationLayer();
    _generateTests();
  }

  void _createDirectories() {
    final basePath = 'lib/features/$featureName/$subFeatureName';
    final testPath = 'test/features/$featureName/$subFeatureName';

    final directories = [
      '$basePath/data/datasources',
      '$basePath/data/models',
      '$basePath/data/repositories',
      '$basePath/domain/entities',
      '$basePath/domain/repositories',
      '$basePath/domain/usecases',
      '$basePath/presentation/bloc',
      '$basePath/presentation/pages',
      '$basePath/presentation/widgets',
      '$testPath/data/datasources',
      '$testPath/data/models',
      '$testPath/data/repositories',
      '$testPath/domain/repositories',
      '$testPath/domain/usecases',
      '$testPath/presentation/bloc',
    ];

    for (var dir in directories) {
      Directory(dir).createSync(recursive: true);
    }
  }

  void _generateDomainLayer() {
    _generateEntity();
    _generateRepository();
    _generateUseCase();
  }

  void _generateEntity() {
    final content = '''import 'package:equatable/equatable.dart';

class $combinedNamePascal extends Equatable {
  final String id;
  // Add your entity properties here

  const $combinedNamePascal({
    required this.id,
  });

  @override
  List<Object?> get props => [id];
}
''';
    _writeFile(
      'lib/features/$featureName/$subFeatureName/domain/entities/${subFeatureName}_entity.dart',
      content,
    );
  }

  void _generateRepository() {
    final content = '''import 'package:dartz/dartz.dart';

import '../../../../../core/error/failures.dart';
import '../entities/${subFeatureName}_entity.dart';

abstract class $combinedNamePascalRepository {
  Future<Either<Failure, $combinedNamePascal>> get$combinedNamePascal(String id);
  Future<Either<Failure, List<$combinedNamePascal>>> getAll$combinedNamePascal();
  // Add your repository methods here
}
''';
    _writeFile(
      'lib/features/$featureName/$subFeatureName/domain/repositories/${subFeatureName}_repository.dart',
      content,
    );
  }

  void _generateUseCase() {
    final content = '''import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../entities/${subFeatureName}_entity.dart';
import '../repositories/${subFeatureName}_repository.dart';

@lazySingleton
class Get$combinedNamePascal implements UseCase<$combinedNamePascal, Get${combinedNamePascal}Params> {
  final $combinedNamePascalRepository repository;

  Get$combinedNamePascal(this.repository);

  @override
  Future<Either<Failure, $combinedNamePascal>> call(Get${combinedNamePascal}Params params) async {
    return await repository.get$combinedNamePascal(params.id);
  }
}

class Get${combinedNamePascal}Params extends Equatable {
  final String id;

  const Get${combinedNamePascal}Params({required this.id});

  @override
  List<Object?> get props => [id];
}
''';
    _writeFile(
      'lib/features/$featureName/$subFeatureName/domain/usecases/get_${subFeatureName}.dart',
      content,
    );
  }

  void _generateDataLayer() {
    _generateModel();
    _generateDataSource();
    _generateRepositoryImpl();
  }

  void _generateModel() {
    final content = '''import '../../domain/entities/${subFeatureName}_entity.dart';

class ${combinedNamePascal}Model extends $combinedNamePascal {
  const ${combinedNamePascal}Model({
    required super.id,
  });

  factory ${combinedNamePascal}Model.fromJson(Map<String, dynamic> json) {
    return ${combinedNamePascal}Model(
      id: json['id'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
    };
  }
}
''';
    _writeFile(
      'lib/features/$featureName/$subFeatureName/data/models/${subFeatureName}_model.dart',
      content,
    );
  }

  void _generateDataSource() {
    final content = '''import 'package:injectable/injectable.dart';

import '../models/${subFeatureName}_model.dart';

abstract class ${combinedNamePascal}RemoteDataSource {
  Future<${combinedNamePascal}Model> get$combinedNamePascal(String id);
  Future<List<${combinedNamePascal}Model>> getAll$combinedNamePascal();
  // Add your data source methods here
}

@LazySingleton(as: ${combinedNamePascal}RemoteDataSource)
class ${combinedNamePascal}RemoteDataSourceImpl implements ${combinedNamePascal}RemoteDataSource {
  // final Dio dio; // Inject your HTTP client

  // ${combinedNamePascal}RemoteDataSourceImpl(this.dio);

  @override
  Future<${combinedNamePascal}Model> get$combinedNamePascal(String id) async {
    // TODO: Implement API call
    throw UnimplementedError();
  }

  @override
  Future<List<${combinedNamePascal}Model>> getAll$combinedNamePascal() async {
    // TODO: Implement API call
    throw UnimplementedError();
  }
}
''';
    _writeFile(
      'lib/features/$featureName/$subFeatureName/data/datasources/${subFeatureName}_remote_data_source.dart',
      content,
    );
  }

  void _generateRepositoryImpl() {
    final content = '''import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/error/exceptions.dart';
import '../../../../../core/error/failures.dart';
import '../../domain/entities/${subFeatureName}_entity.dart';
import '../../domain/repositories/${subFeatureName}_repository.dart';
import '../datasources/${subFeatureName}_remote_data_source.dart';

@LazySingleton(as: $combinedNamePascalRepository)
class ${combinedNamePascal}RepositoryImpl implements $combinedNamePascalRepository {
  final ${combinedNamePascal}RemoteDataSource remoteDataSource;

  ${combinedNamePascal}RepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, $combinedNamePascal>> get$combinedNamePascal(String id) async {
    try {
      final result = await remoteDataSource.get$combinedNamePascal(id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<$combinedNamePascal>>> getAll$combinedNamePascal() async {
    try {
      final result = await remoteDataSource.getAll$combinedNamePascal();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    }
  }
}
''';
    _writeFile(
      'lib/features/$featureName/$subFeatureName/data/repositories/${subFeatureName}_repository_impl.dart',
      content,
    );
  }

  void _generatePresentationLayer() {
    _generateEvent();
    _generateState();
    _generateBloc();
    _generatePage();
  }

  void _generateEvent() {
    final content = '''import 'package:equatable/equatable.dart';

abstract class ${combinedNamePascal}Event extends Equatable {
  const ${combinedNamePascal}Event();

  @override
  List<Object?> get props => [];
}

class Get${combinedNamePascal}Event extends ${combinedNamePascal}Event {
  final String id;

  const Get${combinedNamePascal}Event(this.id);

  @override
  List<Object?> get props => [id];
}

class GetAll${combinedNamePascal}Event extends ${combinedNamePascal}Event {}
''';
    _writeFile(
      'lib/features/$featureName/$subFeatureName/presentation/bloc/${subFeatureName}_event.dart',
      content,
    );
  }

  void _generateState() {
    final content = '''import 'package:equatable/equatable.dart';

import '../../domain/entities/${subFeatureName}_entity.dart';

abstract class ${combinedNamePascal}State extends Equatable {
  const ${combinedNamePascal}State();

  @override
  List<Object?> get props => [];
}

class ${combinedNamePascal}Initial extends ${combinedNamePascal}State {}

class ${combinedNamePascal}Loading extends ${combinedNamePascal}State {}

class ${combinedNamePascal}Loaded extends ${combinedNamePascal}State {
  final $combinedNamePascal data;

  const ${combinedNamePascal}Loaded(this.data);

  @override
  List<Object?> get props => [data];
}

class ${combinedNamePascal}ListLoaded extends ${combinedNamePascal}State {
  final List<$combinedNamePascal> items;

  const ${combinedNamePascal}ListLoaded(this.items);

  @override
  List<Object?> get props => [items];
}

class ${combinedNamePascal}Error extends ${combinedNamePascal}State {
  final String message;

  const ${combinedNamePascal}Error(this.message);

  @override
  List<Object?> get props => [message];
}
''';
    _writeFile(
      'lib/features/$featureName/$subFeatureName/presentation/bloc/${subFeatureName}_state.dart',
      content,
    );
  }

  void _generateBloc() {
    final content = '''import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/usecases/get_${subFeatureName}.dart';
import '${subFeatureName}_event.dart';
import '${subFeatureName}_state.dart';

@injectable
class ${combinedNamePascal}Bloc extends Bloc<${combinedNamePascal}Event, ${combinedNamePascal}State> {
  final Get$combinedNamePascal get$combinedNamePascal;

  ${combinedNamePascal}Bloc({
    required this.get$combinedNamePascal,
  }) : super(${combinedNamePascal}Initial()) {
    on<Get${combinedNamePascal}Event>(_onGet$combinedNamePascal);
    on<GetAll${combinedNamePascal}Event>(_onGetAll$combinedNamePascal);
  }

  Future<void> _onGet$combinedNamePascal(
    Get${combinedNamePascal}Event event,
    Emitter<${combinedNamePascal}State> emit,
  ) async {
    emit(${combinedNamePascal}Loading());
    final result = await get$combinedNamePascal(Get${combinedNamePascal}Params(id: event.id));
    result.fold(
      (failure) => emit(${combinedNamePascal}Error(failure.message)),
      (data) => emit(${combinedNamePascal}Loaded(data)),
    );
  }

  Future<void> _onGetAll$combinedNamePascal(
    GetAll${combinedNamePascal}Event event,
    Emitter<${combinedNamePascal}State> emit,
  ) async {
    emit(${combinedNamePascal}Loading());
    // TODO: Implement getAll use case
    // final result = await getAll$combinedNamePascal(NoParams());
    // result.fold(
    //   (failure) => emit(${combinedNamePascal}Error(failure.message)),
    //   (items) => emit(${combinedNamePascal}ListLoaded(items)),
    // );
  }
}
''';
    _writeFile(
      'lib/features/$featureName/$subFeatureName/presentation/bloc/${subFeatureName}_bloc.dart',
      content,
    );
  }

  void _generatePage() {
    final content = '''import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../config/injection.dart';
import '../bloc/${subFeatureName}_bloc.dart';
import '../bloc/${subFeatureName}_event.dart';
import '../bloc/${subFeatureName}_state.dart';

class ${combinedNamePascal}Page extends StatelessWidget {
  const ${combinedNamePascal}Page({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<${combinedNamePascal}Bloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('$combinedNamePascal'),
        ),
        body: BlocBuilder<${combinedNamePascal}Bloc, ${combinedNamePascal}State>(
          builder: (context, state) {
            if (state is ${combinedNamePascal}Loading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ${combinedNamePascal}Error) {
              return Center(child: Text('Error: \${state.message}'));
            } else if (state is ${combinedNamePascal}Loaded) {
              return Center(
                child: Text('Data: \${state.data.id}'),
              );
            } else if (state is ${combinedNamePascal}ListLoaded) {
              return ListView.builder(
                itemCount: state.items.length,
                itemBuilder: (context, index) {
                  final item = state.items[index];
                  return ListTile(
                    title: Text(item.id),
                  );
                },
              );
            }
            return const Center(child: Text('No data'));
          },
        ),
      ),
    );
  }
}
''';
    _writeFile(
      'lib/features/$featureName/$subFeatureName/presentation/pages/${subFeatureName}_page.dart',
      content,
    );
  }

  void _generateTests() {
    _generateUseCaseTest();
    _generateBlocTest();
  }

  void _generateUseCaseTest() {
    final content = '''import 'package:app_template_bloc/core/error/failures.dart';
import 'package:app_template_bloc/features/$featureName/$subFeatureName/domain/entities/${subFeatureName}_entity.dart';
import 'package:app_template_bloc/features/$featureName/$subFeatureName/domain/repositories/${subFeatureName}_repository.dart';
import 'package:app_template_bloc/features/$featureName/$subFeatureName/domain/usecases/get_${subFeatureName}.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class Mock${combinedNamePascal}Repository extends Mock implements $combinedNamePascalRepository {}

void main() {
  late Get$combinedNamePascal usecase;
  late Mock${combinedNamePascal}Repository mockRepository;

  setUp(() {
    mockRepository = Mock${combinedNamePascal}Repository();
    usecase = Get$combinedNamePascal(mockRepository);
  });

  const tId = '1';
  const t$combinedNamePascal = $combinedNamePascal(id: tId);

  test('should get $subFeatureName from the repository', () async {
    // arrange
    when(() => mockRepository.get$combinedNamePascal(any()))
        .thenAnswer((_) async => const Right(t$combinedNamePascal));

    // act
    final result = await usecase(const Get${combinedNamePascal}Params(id: tId));

    // assert
    expect(result, const Right(t$combinedNamePascal));
    verify(() => mockRepository.get$combinedNamePascal(tId));
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return failure when repository fails', () async {
    // arrange
    when(() => mockRepository.get$combinedNamePascal(any()))
        .thenAnswer((_) async => const Left(ServerFailure()));

    // act
    final result = await usecase(const Get${combinedNamePascal}Params(id: tId));

    // assert
    expect(result, const Left(ServerFailure()));
    verify(() => mockRepository.get$combinedNamePascal(tId));
    verifyNoMoreInteractions(mockRepository);
  });
}
''';
    _writeFile(
      'test/features/$featureName/$subFeatureName/domain/usecases/get_${subFeatureName}_test.dart',
      content,
    );
  }

  void _generateBlocTest() {
    final content = '''import 'package:app_template_bloc/core/error/failures.dart';
import 'package:app_template_bloc/features/$featureName/$subFeatureName/domain/entities/${subFeatureName}_entity.dart';
import 'package:app_template_bloc/features/$featureName/$subFeatureName/domain/usecases/get_${subFeatureName}.dart';
import 'package:app_template_bloc/features/$featureName/$subFeatureName/presentation/bloc/${subFeatureName}_bloc.dart';
import 'package:app_template_bloc/features/$featureName/$subFeatureName/presentation/bloc/${subFeatureName}_event.dart';
import 'package:app_template_bloc/features/$featureName/$subFeatureName/presentation/bloc/${subFeatureName}_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGet$combinedNamePascal extends Mock implements Get$combinedNamePascal {}

void main() {
  late ${combinedNamePascal}Bloc bloc;
  late MockGet$combinedNamePascal mockGet$combinedNamePascal;

  setUp(() {
    mockGet$combinedNamePascal = MockGet$combinedNamePascal();
    bloc = ${combinedNamePascal}Bloc(
      get$combinedNamePascal: mockGet$combinedNamePascal,
    );
  });

  setUpAll(() {
    registerFallbackValue(const Get${combinedNamePascal}Params(id: '1'));
  });

  tearDown(() {
    bloc.close();
  });

  test('initial state should be ${combinedNamePascal}Initial', () {
    expect(bloc.state, equals(${combinedNamePascal}Initial()));
  });

  group('Get${combinedNamePascal}Event', () {
    const tId = '1';
    const t$combinedNamePascal = $combinedNamePascal(id: tId);

    blocTest<${combinedNamePascal}Bloc, ${combinedNamePascal}State>(
      'should emit [Loading, Loaded] when data is gotten successfully',
      build: () {
        when(() => mockGet$combinedNamePascal(any()))
            .thenAnswer((_) async => const Right(t$combinedNamePascal));
        return bloc;
      },
      act: (bloc) => bloc.add(const Get${combinedNamePascal}Event(tId)),
      expect: () => [
        ${combinedNamePascal}Loading(),
        const ${combinedNamePascal}Loaded(t$combinedNamePascal),
      ],
      verify: (_) {
        verify(() => mockGet$combinedNamePascal(const Get${combinedNamePascal}Params(id: tId)));
      },
    );

    blocTest<${combinedNamePascal}Bloc, ${combinedNamePascal}State>(
      'should emit [Loading, Error] when getting data fails',
      build: () {
        when(() => mockGet$combinedNamePascal(any()))
            .thenAnswer((_) async => const Left(ServerFailure('Server error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const Get${combinedNamePascal}Event(tId)),
      expect: () => [
        ${combinedNamePascal}Loading(),
        const ${combinedNamePascal}Error('Server error'),
      ],
    );
  });
}
''';
    _writeFile(
      'test/features/$featureName/$subFeatureName/presentation/bloc/${subFeatureName}_bloc_test.dart',
      content,
    );
  }

  void _writeFile(String path, String content) {
    final file = File(path);
    file.writeAsStringSync(content);
    print('Created: $path');
  }

  String _toPascalCase(String input) {
    final words = input.split('_');
    return words.map((word) => word[0].toUpperCase() + word.substring(1)).join();
  }

  String _toCamelCase(String input) {
    final words = input.split('_');
    if (words.isEmpty) return input;
    return words[0] +
        words.skip(1).map((word) => word[0].toUpperCase() + word.substring(1)).join();
  }
}
