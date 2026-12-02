import '../../config.dart';

class ApiConstants {
  ApiConstants._();

  /// Android emulator, desktop, and web URLs come from AppConfig.
  static String get baseUrl => AppConfig.baseUrl;

  static const String students = '/students';
  static String student(int id) => '/students/$id';

  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  static const int defaultPerPage = 10;
}
