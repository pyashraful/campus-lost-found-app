import 'package:flutter/foundation.dart';

/// Where the FastAPI backend lives.
///
/// Override at build/run time:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
///
/// Defaults: the Android emulator reaches the host machine at 10.0.2.2; every
/// other platform (iOS simulator, desktop, web) uses localhost.
class ApiConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  static const String apiPrefix = '/api/v1';
}
