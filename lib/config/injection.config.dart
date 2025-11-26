// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../features/counter/data/datasources/counter_local_data_source.dart'
    as _i38;
import '../features/counter/data/repositories/counter_repository_impl.dart'
    as _i362;
import '../features/counter/domain/repositories/counter_repository.dart'
    as _i315;
import '../features/counter/domain/usecases/decrement_counter.dart' as _i916;
import '../features/counter/domain/usecases/get_counter.dart' as _i142;
import '../features/counter/domain/usecases/increment_counter.dart' as _i754;
import '../features/counter/presentation/bloc/counter_bloc.dart' as _i785;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i38.CounterLocalDataSource>(
      () => _i38.CounterLocalDataSourceImpl(),
    );
    gh.lazySingleton<_i315.CounterRepository>(
      () => _i362.CounterRepositoryImpl(gh<_i38.CounterLocalDataSource>()),
    );
    gh.lazySingleton<_i754.IncrementCounter>(
      () => _i754.IncrementCounter(gh<_i315.CounterRepository>()),
    );
    gh.lazySingleton<_i142.GetCounter>(
      () => _i142.GetCounter(gh<_i315.CounterRepository>()),
    );
    gh.lazySingleton<_i916.DecrementCounter>(
      () => _i916.DecrementCounter(gh<_i315.CounterRepository>()),
    );
    gh.factory<_i785.CounterBloc>(
      () => _i785.CounterBloc(
        getCounter: gh<_i142.GetCounter>(),
        incrementCounter: gh<_i754.IncrementCounter>(),
        decrementCounter: gh<_i916.DecrementCounter>(),
      ),
    );
    return this;
  }
}
