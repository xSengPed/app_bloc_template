import 'package:app_template_bloc/core/error/failures.dart';
import 'package:app_template_bloc/core/usecases/usecase.dart';
import 'package:app_template_bloc/features/counter/domain/entities/counter.dart';
import 'package:app_template_bloc/features/counter/domain/usecases/decrement_counter.dart';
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

class MockDecrementCounter extends Mock implements DecrementCounter {}

void main() {
  late CounterBloc bloc;
  late MockGetCounter mockGetCounter;
  late MockIncrementCounter mockIncrementCounter;
  late MockDecrementCounter mockDecrementCounter;

  setUp(() {
    mockGetCounter = MockGetCounter();
    mockIncrementCounter = MockIncrementCounter();
    mockDecrementCounter = MockDecrementCounter();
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
      'should emit [CounterLoading, CounterLoaded] when data is gotten successfully',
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
      'should emit [CounterLoading, CounterError] when getting data fails',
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

  group('IncrementCounterEvent', () {
    const tCounter = Counter(value: 1);

    blocTest<CounterBloc, CounterState>(
      'should emit [CounterLoading, CounterLoaded] when increment is successful',
      build: () {
        when(() => mockIncrementCounter(any()))
            .thenAnswer((_) async => const Right(tCounter));
        return bloc;
      },
      act: (bloc) => bloc.add(IncrementCounterEvent()),
      expect: () => [
        CounterLoading(),
        const CounterLoaded(tCounter),
      ],
      verify: (_) {
        verify(() => mockIncrementCounter(NoParams()));
      },
    );
  });

  group('DecrementCounterEvent', () {
    const tCounter = Counter(value: -1);

    blocTest<CounterBloc, CounterState>(
      'should emit [CounterLoading, CounterLoaded] when decrement is successful',
      build: () {
        when(() => mockDecrementCounter(any()))
            .thenAnswer((_) async => const Right(tCounter));
        return bloc;
      },
      act: (bloc) => bloc.add(DecrementCounterEvent()),
      expect: () => [
        CounterLoading(),
        const CounterLoaded(tCounter),
      ],
      verify: (_) {
        verify(() => mockDecrementCounter(NoParams()));
      },
    );
  });
}
