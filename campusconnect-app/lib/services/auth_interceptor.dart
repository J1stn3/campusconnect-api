import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_navigator.dart';

class AuthInterceptor extends QueuedInterceptor {
  bool _isPublicAuthPath(String path) {
    return path.contains('/auth/login') || path.contains('/auth/register');
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 &&
        !_isPublicAuthPath(err.requestOptions.path)) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user_data');
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
      );
    }
    handler.next(err);
  }
}
