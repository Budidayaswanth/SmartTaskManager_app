import 'package:dio/dio.dart';
import 'package:smarttask_app/constants/api.dart';
import 'package:smarttask_app/core/network/dio_client.dart';
import 'package:smarttask_app/core/storage/storage_service.dart';

class AuthRepository {
  final Dio _dio = DioClient.create();

  /// ✅ Login and save both access + refresh tokens
  Future<String> login(String username, String password) async {
    final res = await _dio.post(
      ApiConfig.login,
      data: {'username': username.trim(), 'password': password},
    );

    final body = res.data;
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Login response is not a JSON object');
    }

    final token = _pickFirstString(body, const [
      'accessToken',
      'access_token',
      'token',
      'jwt',
    ]);
    if (token == null || token.isEmpty) {
      throw const FormatException(
        'Login response did not include an access token',
      );
    }

    final refresh = _pickFirstString(body, const [
      'refreshToken',
      'refresh_token',
      'refreshJwt',
    ]);

    await StorageService.saveToken(token);
    if (refresh != null && refresh.isNotEmpty) {
      await StorageService.saveRefreshToken(refresh);
    }

    return token;
  }

  /// Register new user
  Future<void> register(String username, String email, String password) async {
    await _dio.post(
      ApiConfig.register,
      data: {
        'username': username.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );
  }

  String? _pickFirstString(Map<String, dynamic> body, List<String> candidates) {
    for (final key in candidates) {
      final value = body[key];
      if (value is String && value.trim().isNotEmpty) {
        return value;
      }
    }
    return null;
  }
}
