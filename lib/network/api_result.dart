import 'errors.dart';

sealed class ApiResult<T extends Object?> {
  const ApiResult();
}

class Success<T extends Object?> extends ApiResult<T> {
  final T? data;

  const Success(this.data);
}

class Failure<T extends Object?> extends ApiResult<T> {
  final Errors? exception;
  final String message;

  const Failure({this.exception, required this.message});
}

extension ApiResultX<T extends Object?> on ApiResult<T> {
  ApiResult<T> onSuccess(void Function(T? data) action) {
    if (this case Success<T>(:final data)) {
      action(data);
    }
    return this;
  }

  ApiResult<T> onFailure(
    void Function(Errors? exception, String message) action,
  ) {
    if (this case Failure<T>(:final exception, :final message)) {
      action(exception, message);
    }
    return this;
  }
}
