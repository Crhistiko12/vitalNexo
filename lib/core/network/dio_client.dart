import 'package:dio/dio.dart';

import '../constants/app_constants.dart';

/// Cliente HTTP compartido. Queda listo para conectar la API real en la
/// siguiente iteración.
class DioClient {
  DioClient({String baseUrl = AppConstants.apiBaseUrl})
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 20),
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

  final Dio dio;
}
