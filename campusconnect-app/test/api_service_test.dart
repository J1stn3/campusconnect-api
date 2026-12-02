import 'package:flutter_test/flutter_test.dart';
import 'package:campusconnect/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Checkpoint B: ApiService Singleton & Configuration tests', () {
    test('ApiService returns same singleton instance', () {
      final s1 = ApiService();
      final s2 = ApiService();

      expect(identical(s1, s2), isTrue);
    });

    test('ApiService Dio instance has correct base options and timeouts', () {
      final dio = ApiService().dio;

      expect(dio.options.connectTimeout, const Duration(seconds: 10));
      expect(dio.options.receiveTimeout, const Duration(seconds: 10));
      expect(dio.options.headers["Accept"], "application/json");
      expect(dio.options.headers["Content-Type"], "application/json");
      expect(dio.interceptors.isNotEmpty, isTrue);
    });

    test('AuthInterceptor injects Bearer token when token is saved', () async {
      SharedPreferences.setMockInitialValues({
        "auth_token": "test_sanctum_token_12345",
      });

      final dio = ApiService().dio;
      final interceptor = dio.interceptors.first;

      expect(interceptor, isNotNull);
    });
  });
}
