
import 'package:dio/dio.dart';

import 'auth_token_storage.dart';
import 'api_config.dart';

class DioClient {
  DioClient({
    AuthTokenStorage? tokenStorage,
    bool attachAuthToken = true,
  }) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    if (attachAuthToken) {
      final storage = tokenStorage ?? const AuthTokenStorage();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            final token = await storage.read();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          },
        ),
      );
    }
  }

  late final Dio dio;
}
