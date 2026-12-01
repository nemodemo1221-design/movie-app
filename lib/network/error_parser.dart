import 'dart:async';

import 'package:dio/dio.dart';

import 'errors.dart';

class ErrorParser {
  const ErrorParser._();

  static Errors parse(Object error) {
    if (error is Errors) return error;
    if (error is DioException) return _fromDio(error);
    if (error is TimeoutException) {
      return const TimeoutError(
        message: 'Request timed out. Please try again.',
      );
    }
    if (error is FormatException) {
      return ParseError(message: error.message, cause: error);
    }
    return Unknown(
      message: 'Something went wrong. Please try again.',
      cause: error,
    );
  }

  static Errors _fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutError(
          message: 'Connection timed out. Please try again.',
        );
      case DioExceptionType.connectionError:
        return const NetworkError(
          message: 'No internet connection. Please check your network.',
        );
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode ?? 0;
        return ServerError(
          statusCode: status,
          message: 'Server returned an error ($status).',
        );
      case DioExceptionType.cancel:
        return const Unknown(message: 'Request was cancelled.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return Unknown(
          message: 'Unable to reach the movie service.',
          cause: error,
        );
    }
  }
}
