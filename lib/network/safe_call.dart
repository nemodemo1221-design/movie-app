import 'api_result.dart';
import 'error_parser.dart';

Future<ApiResult<T>> safeCall<T extends Object?>(
  Future<T> Function() call,
) async {
  try {
    final data = await call();
    return Success<T>(data);
  } catch (error) {
    final parsed = ErrorParser.parse(error);
    return Failure<T>(
      exception: parsed,
      message: parsed.message ?? 'Unexpected error occurred.',
    );
  }
}
