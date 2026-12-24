// ignore_for_file: file_names
// prefConstant.dart
class PrefConstant {
  // Session
  static const String isLoggedIn = 'isLoggedIn';
  static const String token = 'token'; // secure storage
  static const String expiresAt = 'expiresAt'; // secure storage
  static const String userId = 'userId';
  static const String userName = 'userName';
  static const String displayName = 'displayName';
  static const String userRole = 'userRole';
  static const String mobileNo = 'mobileNo';
  static const String companyName = 'companyName';
  static const String finYearName = 'finYearName';
  static const String companyId = 'companyId';
  static const String fiscalYearId = 'fiscalYearId';

  // This install's id, sent at sign-in (kept across sign-out)
  static const String installId = 'installId';

  // Client's server, from the directory
  static const String baseUrl = 'baseUrl';

  // Theme (kept across sign-out, so sign-in shows the company's colours)
  static const String lastTheme = 'theme.last';

  // Settings (kept across sign-out)
  static const String amountFormat = 'settings.amountFormat';
  static const String dateFormat = 'settings.dateFormat';
  static const String themeMode = 'settings.themeMode'; // system | light | dark
}
