import 'package:blocx_core/blocx_core.dart';

class UseCaseResult<T> extends BlocxUseCaseResult<T> {
  final T? _data;
  final Object? _error;
  final StackTrace? _stackTrace;

  UseCaseResult({this._data, this._error, this._stackTrace});

  @override
  T? get data => _data;

  @override
  get error => _error;

  @override
  StackTrace? get stackTrace => _stackTrace;

  factory UseCaseResult.failure(Object error, {StackTrace? stackTrace}) {
    return UseCaseResult<T>(error: error, stackTrace: stackTrace);
  }

  factory UseCaseResult.success(T data) {
    return UseCaseResult<T>(data: data);
  }
}
