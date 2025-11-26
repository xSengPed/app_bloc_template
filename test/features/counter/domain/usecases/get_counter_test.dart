import 'package:app_template_bloc/core/error/failures.dart';
import 'package:app_template_bloc/core/usecases/usecase.dart';
import 'package:app_template_bloc/features/counter/domain/entities/counter.dart';
import 'package:app_template_bloc/features/counter/domain/repositories/counter_repository.dart';
import 'package:app_template_bloc/features/counter/domain/usecases/get_counter.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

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
