import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'api_config.dart';
import 'dio_client.dart';

Future<void> testApiConnection() async {
  final client = DioClient();

  try {
    final response = await client.dio.get(ApiConfig.productsEndpoint);

    developer.log('API Status Code: ${response.statusCode}', name: 'api_test');
    developer.log('API Response: ${response.data}', name: 'api_test');
  } on DioException catch (e) {
    developer.log('API Error: ${e.message}', name: 'api_test');
    developer.log('API Response: ${e.response?.data}', name: 'api_test');
  }
}
