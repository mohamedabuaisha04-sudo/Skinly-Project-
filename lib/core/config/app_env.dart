import 'dart:io';

import 'package:flutter/foundation.dart';

enum AppEnvironment { dev, staging, prod }

class AppEnv {
  AppEnv._();

  static const String _rawEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static const String _rawApiOverride = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static AppEnvironment get environment {
    switch (_rawEnv.toLowerCase()) {
      case 'staging':
        return AppEnvironment.staging;
      case 'prod':
      case 'production':
        return AppEnvironment.prod;
      case 'dev':
      default:
        return AppEnvironment.dev;
    }
  }

  static String get envName {
    switch (environment) {
      case AppEnvironment.staging:
        return 'staging';
      case AppEnvironment.prod:
        return 'prod';
      case AppEnvironment.dev:
        return 'dev';
    }
  }

  static String get baseUrl {
    if (_rawApiOverride.trim().isNotEmpty) {
      return _rawApiOverride.trim();
    }

    switch (environment) {
      case AppEnvironment.dev:
        return _devBaseUrl;
      case AppEnvironment.staging:
        return 'https://staging-api.skinly.app';
      case AppEnvironment.prod:
        return 'https://api.skinly.app';
    }
  }

  static String get _devBaseUrl {
    if (kIsWeb) return 'http://localhost:4000';
    if (Platform.isAndroid) return 'http://10.0.2.2:4000';
    return 'http://localhost:4000';
  }
}
