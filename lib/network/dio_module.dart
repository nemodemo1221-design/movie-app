import 'package:dio/dio.dart';

class DioModule {
  const DioModule._();

  static const String baseUrl = 'https://yts.pw/api/v2/';

  static Dio createClient({String? overrideBaseUrl}) {
    return Dio(
      BaseOptions(
        baseUrl: overrideBaseUrl ?? baseUrl,
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 12),
        headers: const <String, Object?>{'Accept': 'application/json'},
      ),
    );
  }
}
