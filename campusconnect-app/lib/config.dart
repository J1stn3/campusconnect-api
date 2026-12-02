import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

class AppConfig {
  static const String defaultBaseUrl = "http://10.0.2.2:8000/api/v1";

  static String get baseUrl {
    const fromEnv = String.fromEnvironment("BASE_URL");
    if (fromEnv.isNotEmpty) return fromEnv;
    if (kIsWeb) return "http://127.0.0.1:8000/api/v1";
    try {
      if (Platform.isAndroid) {
        return "http://10.0.2.2:8000/api/v1";
      }
    } catch (_) {}
    return "http://127.0.0.1:8000/api/v1";
  }
}
