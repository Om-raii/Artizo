import 'package:flutter/foundation.dart';

class ApiConfig {
  // Dynamically returns the appropriate base URL depending on the platform.
  static String get baseUrl {
    // Web and desktop platforms can use localhost directly.
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      return "http://localhost:5000/api";
    }

    // Android emulator uses special alias.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return "http://10.0.2.2:5000/api";
    }

    // iOS simulator can use localhost.
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return "http://localhost:5000/api";
    }

    // Fallback – assume localhost.
    return "http://localhost:5000/api";
  }
}
