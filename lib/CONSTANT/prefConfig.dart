// ignore_for_file: file_names
// prefConfig.dart
// SharedPreferences helper: session + theme storage. The token is in the phone's secure storage.

import 'dart:math';

import 'package:erp_app/CONSTANT/prefConstant.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefConfig {
  static late SharedPreferences prefs;

  static const FlutterSecureStorage _secure = FlutterSecureStorage();

  /// The token and its end time, read once at start-up so screens need not wait.
  static String _token = '';
  static String _expiresAt = '';

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    // Earlier versions kept the token unprotected here: remove it.
    await prefs.remove(PrefConstant.token);
    try {
      _token = await _secure.read(key: PrefConstant.token) ?? '';
      _expiresAt = await _secure.read(key: PrefConstant.expiresAt) ?? '';
    } catch (e, s) {
      // Secure storage cannot be read: sign in again.
      _token = '';
      _expiresAt = '';
      AppErrorReporter.report(e, s, reason: 'Token read');
    }
  }

  /// Keep a new token (at sign-in and when it is renewed).
  static Future<void> saveToken(String token, String expiresAt) async {
    await _secure.write(key: PrefConstant.token, value: token);
    await _secure.write(key: PrefConstant.expiresAt, value: expiresAt);
    _token = token;
    _expiresAt = expiresAt;
  }

  /// Save the session after sign-in.
  static Future<void> saveLoginSession({
    required String token,
    required String expiresAt,
    required String userId,
    required String userName,
    required String displayName,
    required String role,
    required String mobileNo,
    required String companyName,
    required String finYearName,
  }) async {
    await saveToken(token, expiresAt);
    await prefs.setBool(PrefConstant.isLoggedIn, true);
    await prefs.setString(PrefConstant.userId, userId);
    await prefs.setString(PrefConstant.userName, userName);
    await prefs.setString(PrefConstant.displayName, displayName);
    await prefs.setString(PrefConstant.userRole, role);
    await prefs.setString(PrefConstant.mobileNo, mobileNo);
    await prefs.setString(PrefConstant.companyName, companyName);
    await prefs.setString(PrefConstant.finYearName, finYearName);
    // A new sign-in starts from the user's own default company and year.
    await prefs.remove(PrefConstant.companyId);
    await prefs.remove(PrefConstant.fiscalYearId);
  }

  /// Remember the company and year the user works in.
  static Future<void> saveScope({
    required String companyId,
    required String fiscalYearId,
    required String companyName,
    required String finYearName,
  }) async {
    await prefs.setString(PrefConstant.companyId, companyId);
    await prefs.setString(PrefConstant.fiscalYearId, fiscalYearId);
    await prefs.setString(PrefConstant.companyName, companyName);
    await prefs.setString(PrefConstant.finYearName, finYearName);
  }

  /// Refresh the saved user's details; an empty value keeps what was saved.
  static Future<void> saveUser({
    required String userName,
    required String displayName,
    required String role,
    required String mobileNo,
    required String companyName,
  }) async {
    for (final e in {
      PrefConstant.userName: userName,
      PrefConstant.displayName: displayName,
      PrefConstant.userRole: role,
      PrefConstant.mobileNo: mobileNo,
      PrefConstant.companyName: companyName,
    }.entries) {
      if (e.value.isNotEmpty) await prefs.setString(e.key, e.value);
    }
  }

  static String _s(String key, [String fallback = '']) =>
      prefs.getString(key) ?? fallback;

  static bool get isLoggedIn =>
      (prefs.getBool(PrefConstant.isLoggedIn) ?? false) && _token.isNotEmpty;
  static String get token => _token;

  /// When the token ends; null if not known.
  static DateTime? get tokenExpiresAt => DateTime.tryParse(_expiresAt);
  static String get userId => _s(PrefConstant.userId);
  static String get userName => _s(PrefConstant.userName);
  static String get displayName => _s(PrefConstant.displayName);
  static String get userRole => _s(PrefConstant.userRole);
  static String get mobileNo => _s(PrefConstant.mobileNo);
  static String get companyName => _s(PrefConstant.companyName);
  static String get finYearName => _s(PrefConstant.finYearName);
  static String get companyId => _s(PrefConstant.companyId);
  static String get fiscalYearId => _s(PrefConstant.fiscalYearId);

  /// What `start/bootstrap` is asked: the chosen company and year (none = the defaults).
  static Map<String, dynamic> get scopeBody => {
    if (companyId.isNotEmpty) 'companyId': companyId,
    if (fiscalYearId.isNotEmpty) 'fiscalYearId': fiscalYearId,
  };

  /// A random id made once per install.
  static Future<String> installId() async {
    var id = _s(PrefConstant.installId);
    if (id.isEmpty) {
      final random = Random.secure();
      id = List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      await prefs.setString(PrefConstant.installId, id);
    }
    return id;
  }

  // ── Recently used vendors (names only, per user and company) ──
  static String get _recentVendorsKey => 'recentVendors_${userId}_$companyId';

  static List<String> get recentVendors =>
      prefs.getStringList(_recentVendorsKey) ?? const [];

  /// Newest first; five are kept.
  static Future<void> addRecentVendor(String name) => prefs.setStringList(
    _recentVendorsKey,
    [
      name,
      ...recentVendors.where((n) => n.toLowerCase() != name.toLowerCase()),
    ].take(5).toList(),
  );

  // ── Client's server ──
  static String get baseUrl => _s(PrefConstant.baseUrl);

  static Future<void> saveBaseUrl(String url) async {
    await prefs.setString(PrefConstant.baseUrl, url);
  }

  // ── Theme (kept across sign-out, so sign-in shows the company's colours) ──
  /// Light, dark or follow the phone: 'system' (default), 'light', 'dark'.
  static String get themeMode => _s(PrefConstant.themeMode, 'system');
  static Future<void> saveThemeMode(String v) =>
      prefs.setString(PrefConstant.themeMode, v);

  static String get lastTheme => _s(PrefConstant.lastTheme);

  static Future<void> saveLastTheme(String themeJson) async {
    await prefs.setString(PrefConstant.lastTheme, themeJson);
  }

  // ── Settings ──
  /// Actual / Thousands / Lakhs / Crores
  static String get amountFormat => _s(PrefConstant.amountFormat, 'Actual');
  static Future<void> setAmountFormat(String v) =>
      prefs.setString(PrefConstant.amountFormat, v);

  /// dd-MMM-yyyy / dd/MM/yyyy / dd-MM-yyyy / yyyy-MM-dd
  static String get dateFormat => _s(PrefConstant.dateFormat, 'dd-MMM-yyyy');
  static Future<void> setDateFormat(String v) =>
      prefs.setString(PrefConstant.dateFormat, v);

  /// Clear the session. The last theme is kept for the sign-in screen.
  static Future<void> clearSession() async {
    await prefs.setBool(PrefConstant.isLoggedIn, false);
    _token = '';
    _expiresAt = '';
    await AppErrorReporter.guard(() async {
      await _secure.delete(key: PrefConstant.token);
      await _secure.delete(key: PrefConstant.expiresAt);
    }, reason: 'Token delete');
    for (final key in [
      PrefConstant.userId,
      PrefConstant.userName,
      PrefConstant.displayName,
      PrefConstant.userRole,
      PrefConstant.mobileNo,
      PrefConstant.finYearName,
      PrefConstant.companyId,
      PrefConstant.fiscalYearId,
    ]) {
      await prefs.remove(key);
    }
  }
}
