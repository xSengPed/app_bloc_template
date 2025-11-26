import 'package:app_template_bloc/features/counter/data/models/counter_model.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/counter.dart';
import '../../domain/repositories/counter_repository.dart';
import '../datasources/counter_local_data_source.dart';

@LazySingleton(as: CounterRepository)
class CounterRepositoryImpl implements CounterRepository {
  final CounterLocalDataSource localDataSource;

  CounterRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, Counter>> getCounter() async {
    try {
      final counter = await localDataSource.getCounter();
      return Right(counter);
    } on CacheException {
      return const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Counter>> increment() async {
    try {
      final currentCounter = await localDataSource.getCounter();
      final newCounter = await localDataSource.cacheCounter(
        currentCounter.copyWith(value: currentCounter.value + 1),
      );
      return Right(newCounter);
    } on CacheException {
      return const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Counter>> decrement() async {
    try {
      final currentCounter = await localDataSource.getCounter();
      final newCounter = await localDataSource.cacheCounter(
        currentCounter.copyWith(value: currentCounter.value - 1),
      );
      return Right(newCounter);
    } on CacheException {
      return const Left(CacheFailure());
    }
  }
}

extension on Counter {
  CounterModel copyWith({int? value}) {
    return CounterModel(value: value ?? this.value);
  }
}
