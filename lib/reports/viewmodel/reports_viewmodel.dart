// reports_viewmodel.dart

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/reports/model/analytics_model.dart';
import 'package:erp_app/reports/model/report_group_model.dart';
import 'package:erp_app/reports/repository/reports_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReportsViewModel extends GetxController {
  ReportsViewModel({ReportsRepository? repository})
    : _repository = repository ?? ReportsRepository();

  final ReportsRepository _repository;

  static const List<String> tabs = ['Analytics', 'Reports'];

  final RxInt tab = 0.obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final Rxn<AnalyticsModel> analytics = Rxn<AnalyticsModel>();
  final RxList<ReportGroupModel> groups = <ReportGroupModel>[].obs;
  final String companyName = PrefConfig.companyName;

  final Rx<DateTime> periodStart = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  ).obs;
  final Rx<DateTime> periodEnd = DateTime(
    DateTime.now().year,
    DateTime.now().month + 1,
    0,
  ).obs;

  String get periodText =>
      '${AmountFormat.shortDate(periodStart.value)} - ${AmountFormat.shortDate(periodEnd.value)}';

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final loadedGroups = await _repository.getReportGroups();
      if (isClosed) return;
      groups.assignAll(loadedGroups);
      final loadedAnalytics = await _repository.getAnalytics(
        from: periodStart.value,
        to: periodEnd.value,
        existingGroups: loadedGroups,
      );
      if (isClosed) return;
      analytics.value = loadedAnalytics;
    } catch (e, s) {
      if (isClosed) return;
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Reports load failed: $e');
      }
      errorMessage.value = e is ApiException
          ? e.message
          : 'Could not load reports.';
      AppToast.show(errorMessage.value, kind: ToastKind.bad);
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  void changeTab(int i) => tab.value = i;

  Future<void> pickPeriod(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 2),
      initialDateRange: DateTimeRange(
        start: periodStart.value,
        end: periodEnd.value,
      ),
    );
    if (picked == null) return;
    periodStart.value = picked.start;
    periodEnd.value = picked.end;
    // The old figures are not this period's: show the loader until the new ones come.
    analytics.value = null;
    await load();
  }

  /// Opens a report. Locked reports explain which screen rights are missing.
  void openReport(ReportGroupModel g, ReportItemModel r) {
    if (!r.access || g.locked) {
      final needs = r.needs.isNotEmpty ? ' (needs: ${r.needs.join(', ')})' : '';
      AppToast.show(
        'Your role has no rights for ${r.name}$needs',
        kind: ToastKind.bad,
      );
      return;
    }
    Get.toNamed(
      AppRoutes.reportView,
      arguments: {
        'id': r.id,
        'title': r.name,
        'report': r,
        'companyId': _repository.companyId,
        'fiscalYearId': _repository.fiscalYearId,
      },
    );
  }
}
