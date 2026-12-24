// theme_viewmodel.dart
// The company theme, app-wide (a permanent GetX service).
//
// - First frame: the theme last fetched on this phone (kept across sign-out), or the app's own theme on first install.
// - Launch (when signed in) and every sign-in: fetch the theme from the API and apply it, so a change made on the website shows up.

import 'dart:convert';

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/theme/model/company_theme_model.dart';
import 'package:erp_app/theme/repository/theme_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ThemeViewModel extends GetxService with WidgetsBindingObserver {
  static ThemeViewModel get to => Get.find<ThemeViewModel>();

  final ThemeRepository _repository = ThemeRepository();

  final Rx<CompanyTheme> theme = CompanyTheme.app.obs;
  final RxnString logoUrl = RxnString();

  /// What the user chose: system (follow the phone), light or dark.
  final Rx<ThemeMode> mode = ThemeMode.system.obs;

  ThemeData get themeData => AppTheme.build(theme.value);
  ThemeData get darkThemeData => AppTheme.build(theme.value, dark: true);

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  /// The phone switched between light and dark: redraw every screen.
  @override
  void didChangePlatformBrightness() {
    if (mode.value == ThemeMode.system) Get.forceAppUpdate();
  }

  /// Is the app drawn dark right now?
  bool get isDark =>
      mode.value == ThemeMode.dark ||
      (mode.value == ThemeMode.system &&
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.dark);

  Future<void> setMode(ThemeMode m) async {
    mode.value = m;
    await PrefConfig.saveThemeMode(m.name);
    Get.forceAppUpdate();
  }

  /// Call before runApp (PrefConfig ready) so the very first frame has the right colours.
  void loadInitial() {
    mode.value = ThemeMode.values.firstWhere(
      (m) => m.name == PrefConfig.themeMode,
      orElse: () => ThemeMode.system,
    );
    final saved = PrefConfig.lastTheme;
    if (saved.isEmpty) return;
    try {
      theme.value = CompanyTheme.fromJson(jsonDecode(saved));
    } catch (_) {}
  }

  /// Fetch the theme and apply it. Errors keep the current theme.
  Future<void> refresh() async {
    try {
      // The theme needs a signed-in user.
      if (PrefConfig.token.isEmpty) return;
      final res = await _repository.getTheme(PrefConfig.companyName);
      final json = jsonEncode(res.theme.toJson());
      // Same theme as on screen → change nothing (no app-wide rebuild, no flicker).
      if (json != jsonEncode(theme.value.toJson())) {
        theme.value = res.theme;
        await PrefConfig.saveLastTheme(json);
      }
      if (logoUrl.value != res.logoUrl) logoUrl.value = res.logoUrl;
    } on ApiException catch (_) {
      // Offline or refused: the colours on screen stay.
    } catch (e, s) {
      AppErrorReporter.report(e, s, reason: 'Theme refresh failed');
    }
  }
}
