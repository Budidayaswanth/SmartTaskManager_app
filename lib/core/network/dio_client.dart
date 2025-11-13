import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:smarttask_app/constants/api.dart';
import 'package:smarttask_app/core/storage/storage_service.dart';

class DioClient {
  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Interceptor to automatically add JWT if exists
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = StorageService.token;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          developer.log('--> ${options.method} ${options.uri}', name: 'HTTP');
          if (options.data != null) {
            developer.log('Request body: ${options.data}', name: 'HTTP');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          developer.log(
            '<-- ${response.statusCode} ${response.requestOptions.method} ${response.realUri}',
            name: 'HTTP',
          );
          developer.log('Response body: ${response.data}', name: 'HTTP');
          return handler.next(response);
        },
        onError: (e, handler) {
          developer.log(
            '❌ ${e.response?.statusCode ?? 'ERR'} ${e.requestOptions.method} ${e.requestOptions.uri}',
            name: 'HTTP',
            error: e.message,
            stackTrace: e.stackTrace,
          );
          if (e.response?.data != null) {
            developer.log('Error body: ${e.response?.data}', name: 'HTTP');
          }
          return handler.next(e);
        },
      ),
    );

    return dio;
  }
}
