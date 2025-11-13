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
        onError: (e, handler) async {
          developer.log(
            '❌ ${e.response?.statusCode ?? 'ERR'} ${e.requestOptions.method} ${e.requestOptions.uri}',
            name: 'HTTP',
            error: e.message,
            stackTrace: e.stackTrace,
          );
          if (e.response?.data != null) {
            developer.log('Error body: ${e.response?.data}', name: 'HTTP');
          }
          final status = e.response?.statusCode;
          final path = e.requestOptions.path;
          final isAuthPath =
              path.contains('/auth/login') ||
              path.contains('/auth/register') ||
              path.contains('/auth/refresh');
          final alreadyRetried = e.requestOptions.extra['__retried'] == true;

          if (!alreadyRetried &&
              !isAuthPath &&
              (status == 401 || status == 403)) {
            final refreshed = await _attemptTokenRefresh();
            if (refreshed) {
              e.requestOptions.extra['__retried'] = true;
              final token = StorageService.token;
              if (token != null && token.isNotEmpty) {
                e.requestOptions.headers['Authorization'] = 'Bearer $token';
              }
              try {
                final response = await dio.fetch(e.requestOptions);
                return handler.resolve(response);
              } on DioException catch (retryError) {
                return handler.next(retryError);
              }
            }
          }

          return handler.next(e);
        },
      ),
    );

    return dio;
  }

  static Future<bool> _attemptTokenRefresh() async {
    final refreshToken = StorageService.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }

    try {
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: ApiConfig.baseUrl,
          headers: {'Content-Type': 'application/json'},
        ),
      );

      final res = await refreshDio.post(
        ApiConfig.refresh,
        queryParameters: {'refreshToken': refreshToken},
      );

      final data = res.data;
      if (data is! Map<String, dynamic>) return false;

      final newAccess = data['accessToken'] as String?;
      final newRefresh = data['refreshToken'] as String?;

      if (newAccess == null || newAccess.isEmpty) return false;

      await StorageService.saveToken(newAccess);
      if (newRefresh != null && newRefresh.isNotEmpty) {
        await StorageService.saveRefreshToken(newRefresh);
      }
      return true;
    } catch (err, stack) {
      developer.log(
        '🔄 Refresh token failed',
        name: 'HTTP',
        error: err,
        stackTrace: stack,
      );
      await StorageService.clear();
      return false;
    }
  }
}
