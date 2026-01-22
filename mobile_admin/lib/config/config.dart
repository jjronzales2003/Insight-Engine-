import 'dart:io' show Platform;

class Config {
  static String get apiUrl {
    // For web, use localhost
    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      return 'http://localhost:5000/api';
    }
    // For Android emulator, use special IP
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:5000/api';
    }
    // For iOS simulator, use localhost
    return 'http://localhost:5000/api';
  }

  static String get aiEngineUrl {
    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      return 'http://localhost:5001';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:5001';
    }
    return 'http://localhost:5001';
  }

  static const String appName = 'Insight Engine';
  static const String appVersion = '1.0.0';
}
