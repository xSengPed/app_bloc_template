import 'package:injectable/injectable.dart';

import '../models/counter_model.dart';

abstract class CounterLocalDataSource {
  Future<CounterModel> getCounter();
  Future<CounterModel> cacheCounter(CounterModel counter);
}

@LazySingleton(as: CounterLocalDataSource)
class CounterLocalDataSourceImpl implements CounterLocalDataSource {
  int _currentValue = 0;

  @override
  Future<CounterModel> getCounter() async {
    return CounterModel(value: _currentValue);
  }

  @override
  Future<CounterModel> cacheCounter(CounterModel counter) async {
    _currentValue = counter.value;
    return counter;
  }
}
