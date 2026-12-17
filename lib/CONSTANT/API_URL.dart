// ignore_for_file: file_names
// API_URL.dart
// All API endpoints.
// The base URL differs per client: the directory returns it at sign-in.
// Sign-in is connected; the other data is still static.

import 'package:erp_app/CONSTANT/prefConfig.dart';

class ApiUrl {
  /// The only address built into the app.
  static const String directoryUrl = 'https://demo.ierp.in';
  static const String clientUrl = '$directoryUrl/api/Auth/client-url';

  /// The signed-in client's server.
  static String get baseUrl => PrefConfig.baseUrl;

  // Auth
  static String get login => '$baseUrl/api/mobile/v1/auth/login';
  static String get mfaSend => '$baseUrl/api/mobile/v1/auth/mfa-send';
  static String get mfaVerify => '$baseUrl/api/mobile/v1/auth/mfa-verify';
  static String get mfaSetup => '$baseUrl/api/mobile/v1/auth/mfa-setup';
  static String get forgotPassword =>
      '$baseUrl/api/mobile/v1/auth/forgot-password';
  static String get resetPassword =>
      '$baseUrl/api/mobile/v1/auth/reset-password';
  static String get refresh => '$baseUrl/api/mobile/v1/auth/refresh';
  static String get logout => '$baseUrl/api/mobile/v1/auth/logout';

  // Company theme
  static String get theme => '$baseUrl/api/mobile/v1/theme';

  // Dashboard
  static String get dashboard => '$baseUrl/api/dashboard/get';
}
