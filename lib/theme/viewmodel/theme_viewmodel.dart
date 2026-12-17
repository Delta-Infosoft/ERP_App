// theme_viewmodel.dart
// The company theme, app-wide (a permanent GetX service).
//
// - First frame: the theme last fetched on this phone (kept across sign-out), or the app's own theme on first install.
// - Launch and every sign-in: fetch the theme from the API and apply it, so a change made on the website shows up.

import 'package:erp_app/common/utils/error_reporter.dart';

import 'dart:convert';

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/theme/model/company_theme_model.dart';
import 'package:erp_app/theme/repository/theme_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ThemeViewModel extends GetxService {
  static ThemeViewModel get to => Get.find<ThemeViewModel>();

  final ThemeRepository _repository = ThemeRepository();

  final Rx<CompanyTheme> theme = CompanyTheme.app.obs;
  final RxnString logoUrl = RxnString();

  ThemeData get themeData => AppTheme.build(theme.value);

  /// Call before runApp (PrefConfig ready) so the very first frame has the right colours.
  void loadInitial() {
    final saved = PrefConfig.lastTheme;
    if (saved.isEmpty) return;
    try {
      theme.value = CompanyTheme.fromJson(jsonDecode(saved));
    } catch (_) {}
  }

  /// Fetch the theme and apply it. Errors keep the current theme.
  Future<void> refresh() async {
    try {
      final res = await _repository.getTheme();
      final json = jsonEncode(res.theme.toJson());
      // Same theme as on screen → change nothing (no app-wide rebuild, no flicker).
      if (json != jsonEncode(theme.value.toJson())) {
        theme.value = res.theme;
        await PrefConfig.saveLastTheme(json);
      }
      if (logoUrl.value != res.logoUrl) logoUrl.value = res.logoUrl;
    } catch (e, s) {
      AppErrorReporter.report(e, s, reason: 'Theme refresh failed: $e');
    }
  }
}
