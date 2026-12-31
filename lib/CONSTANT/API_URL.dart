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
  static String get forgotPassword => '$baseUrl/api/mobile/v1/auth/forgot-password';
  static String get resetPassword => '$baseUrl/api/mobile/v1/auth/reset-password';
  static String get refresh => '$baseUrl/api/mobile/v1/auth/refresh';
  static String get logout => '$baseUrl/api/mobile/v1/auth/logout';
  static String get me => '$baseUrl/api/mobile/v1/auth/me';
  static String get changePassword => '$baseUrl/api/mobile/v1/auth/change-password';

  // Company theme
  static String get theme => '$baseUrl/api/mobile/v1/theme';

  // Start: company, year, rights and menu; then the Home figures
  static String get bootstrap => '$baseUrl/api/mobile/v1/start/bootstrap';
  static String get home => '$baseUrl/api/mobile/v1/start/home';

  // Approvals
  static String get approvalsDashboard => '$baseUrl/api/mobile/v1/approvals/dashboard';
  static String get approvalsList => '$baseUrl/api/mobile/v1/approvals/list';
  static String get approvalsGet => '$baseUrl/api/mobile/v1/approvals/get';
  static String get approvalsDecide => '$baseUrl/api/mobile/v1/approvals/decide';
  static String get approvalsDecideBatch => '$baseUrl/api/mobile/v1/approvals/decide-batch';
  static String get approvalsPrint => '$baseUrl/api/mobile/v1/approvals/print';

  // Documents
  static String get documentsList => '$baseUrl/api/mobile/v1/documents/list';
  static String get documentsGet => '$baseUrl/api/mobile/v1/documents/get';
  static String get documentsPrint => '$baseUrl/api/mobile/v1/documents/print';
  static String get documentsAttachment => '$baseUrl/api/mobile/v1/documents/attachment';

  // Pickers & Entry
  static String get recordsFind => '$baseUrl/api/mobile/v1/records/find';
  static String get entryForm => '$baseUrl/api/mobile/v1/entry/form';
  static String get entrySave => '$baseUrl/api/mobile/v1/entry/save';

  // Reports
  static String get reportsList => '$baseUrl/api/mobile/v1/reports/list';
  static String get reportsRun => '$baseUrl/api/mobile/v1/reports/run';
}
