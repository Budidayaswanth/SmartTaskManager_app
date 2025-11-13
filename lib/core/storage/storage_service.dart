import 'package:hive_flutter/hive_flutter.dart';

/// WHY:
/// - Handles persistent JWT storage.
/// - Used by Dio interceptors to automatically attach tokens.
/// - Keeps login sessions between app restarts.
class StorageService {
  /// Initialize Hive before use.
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox('authBox');
  }

  /// Save access token securely.
  static Future<void> saveToken(String token) async {
    final box = Hive.box('authBox');
    await box.put('accessToken', token);
  }

  /// ✅ NEW: Save refresh token securely.
  static Future<void> saveRefreshToken(String token) async {
    final box = Hive.box('authBox');
    await box.put('refreshToken', token);
  }

  /// Get token (sync) — used for Dio headers.
  static String? get token {
    final box = Hive.box('authBox');
    final val = box.get('accessToken');
    return val is String ? val : null;
  }

  /// Get refresh token (sync)
  static String? get refreshToken {
    final box = Hive.box('authBox');
    final val = box.get('refreshToken');
    return val is String ? val : null;
  }

  /// Get token (async)
  static Future<String?> getToken() async {
    final box = Hive.box('authBox');
    final val = box.get('accessToken');
    return val is String ? val : null;
  }

  /// Clear all tokens (logout)
  static Future<void> clear() async {
    final box = Hive.box('authBox');
    await box.clear();
  }
}
