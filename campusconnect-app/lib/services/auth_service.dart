import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';

class AuthService {
  static const String tokenKey = "auth_token";
  static const String userKey = "auth_user";

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
  }

  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userKey, jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString(userKey);
    if (userStr == null) return null;
    try {
      return jsonDecode(userStr) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<String> getUserRole() async {
    final user = await getCurrentUser();
    return user?['role']?.toString().toLowerCase() ?? 'student';
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(userKey);
  }

  static Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final dio = Dio(BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
    ));

    final response = await dio.post("/auth/login", data: {
      "email": email.trim(),
      "password": password,
    });

    final data = response.data["data"] ?? response.data;
    final token = data["token"] as String?;
    final user = data["user"] as Map<String, dynamic>?;

    if (token != null) {
      await saveToken(token);
    }
    if (user != null) {
      await saveUser(user);
    }

    return data as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String role = 'student',
    String? studentId,
  }) async {
    final dio = Dio(BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
    ));

    final payload = <String, dynamic>{
      "name": name.trim(),
      "email": email.trim(),
      "password": password,
      "password_confirmation": passwordConfirmation,
      "role": role.toLowerCase(),
    };
    if (studentId != null && studentId.trim().isNotEmpty) {
      payload["student_id"] = studentId.trim();
    }

    final response = await dio.post("/auth/register", data: payload);
    final data = response.data["data"] ?? response.data;
    final token = data["token"] as String?;
    final user = data["user"] as Map<String, dynamic>?;

    if (token != null) {
      await saveToken(token);
    }
    if (user != null) {
      await saveUser(user);
    }

    return data as Map<String, dynamic>;
  }

  static Future<void> logout() async {
    try {
      final token = await getToken();
      if (token != null) {
        final dio = Dio(BaseOptions(
          baseUrl: AppConfig.baseUrl,
          headers: {
            "Accept": "application/json",
            "Authorization": "Bearer $token",
          },
        ));
        await dio.post("/auth/logout");
      }
    } catch (_) {
      // Ignore network failure on logout
    } finally {
      await clearSession();
    }
  }
}
