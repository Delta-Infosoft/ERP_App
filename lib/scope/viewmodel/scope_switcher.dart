// scope_switcher.dart
// Changing company or year: remember the choice, take the new company's colours, and
// rebuild what is under Home, so every screen and cached answer of the old choice
// is dropped. Home itself is not reopened: GetX then disposed the new screen's
// viewmodel along with the old screen, and its loader never stopped.

import 'dart:async';

import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/approvals/viewmodel/approvals_viewmodel.dart';
import 'package:erp_app/dashboard/viewmodel/dashboard_viewmodel.dart';
import 'package:erp_app/entry/viewmodel/entry_viewmodel.dart';
import 'package:erp_app/home/viewmodel/home_viewmodel.dart';
import 'package:erp_app/items/viewmodel/items_viewmodel.dart';
import 'package:erp_app/reports/viewmodel/reports_viewmodel.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class ScopeSwitcher {
  static bool _saving = false;
  static int _switchVersion = 0;

  /// Home is keyed by this: a new number builds its tabs again.
  static final RxInt generation = 0.obs;

  /// [fiscalYearId] empty = the company's running year.
  static Future<void> switchTo({
    required String companyId,
    required String companyName,
    required String fiscalYearId,
    required String yearName,
    required String message,
  }) async {
    if (_saving) {
      if (kDebugMode) {
        debugPrint(
          '[ScopeSwitch] blocked duplicate switch to $companyId while saving',
        );
      }
      return;
    }
    final version = ++_switchVersion;
    final sw = Stopwatch()..start();
    _saving = true;
    try {
      if (kDebugMode) {
        debugPrint(
          '[ScopeSwitch #$version] start saving companyId=$companyId yearId=$fiscalYearId',
        );
      }
      await PrefConfig.saveScope(
        companyId: companyId,
        fiscalYearId: fiscalYearId,
        companyName: companyName,
        finYearName: yearName,
      );
      if (kDebugMode) {
        debugPrint(
          '[ScopeSwitch #$version] saved companyId=$companyId in ${sw.elapsedMilliseconds}ms',
        );
      }
    } finally {
      _saving = false;
    }
    // The colours of the company chosen (the saved colours stay if this fails or times out).
    // Do not block navigation; show the toast once the theme refresh finishes.
    final themeRefresh = ThemeViewModel.to
        .refresh()
        .timeout(const Duration(seconds: 3))
        .catchError((_) {});
    // Nothing of the old choice may stay: every tab asks again for the new one.
    Get.delete<DashboardViewModel>(force: true);
    Get.delete<ApprovalsViewModel>(force: true);
    Get.delete<EntryViewModel>(force: true);
    Get.delete<ItemsViewModel>(force: true);
    Get.delete<ReportsViewModel>(force: true);
    Get.delete<HomeViewModel>(force: true);
    generation.value++;
    unawaited(
      themeRefresh.whenComplete(() {
        if (version != _switchVersion) return;
        AppToast.show(message, kind: ToastKind.ok);
      }),
    );
  }
}
