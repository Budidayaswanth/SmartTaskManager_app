import 'package:dio/dio.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:smarttask_app/core/storage/storage_service.dart';
import 'package:smarttask_app/features/auth/auth_repository.dart';

final authControllerProvider = StateNotifierProvider<AuthController, bool>((
  ref,
) {
  return AuthController(AuthRepository());
});

class AuthController extends StateNotifier<bool> {
  final AuthRepository _repo;
  AuthController(this._repo) : super(false);

  Future<bool> login(String username, String password) async {
    state = true;
    try {
      await _repo.login(username, password);
      return true;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 404) {
        return false;
      }
      rethrow;
    } finally {
      state = false;
    }
  }

  Future<void> register(String username, String email, String password) async {
    state = true;
    try {
      await _repo.register(username, email, password);
    } finally {
      state = false;
    }
  }

  Future<void> logout() => StorageService.clear();
}
