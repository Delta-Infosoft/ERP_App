// report_view_viewmodel.dart
// One open report: its period (month, ‹ ›), sections, export.

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/report_view/model/report_view_model.dart';
import 'package:erp_app/report_view/repository/report_view_repository.dart';
import 'package:get/get.dart';

class ReportViewViewModel extends GetxController {
  ReportViewViewModel({required this.id, required this.title});

  final String id;
  final String title;
  final ReportViewRepository _repository = ReportViewRepository();

  final RxBool isLoading = true.obs;
  final RxList<ReportSectionModel> sections = <ReportSectionModel>[].obs;

  /// Selected period: this month.
  final Rx<DateTime> periodStart = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  ).obs;
  DateTime get periodEnd =>
      DateTime(periodStart.value.year, periodStart.value.month + 1, 0);
  String get periodText =>
      '${AmountFormat.shortDate(periodStart.value)} - ${AmountFormat.shortDate(periodEnd)}';

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      sections.assignAll(
        await _repository.getReport(
          id: id,
          title: title,
          from: periodStart.value,
          to: periodEnd,
        ),
      );
    } catch (e, s) {
      AppErrorReporter.report(e, s, reason: 'Report load failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _shift(int months) {
    periodStart.value = DateTime(
      periodStart.value.year,
      periodStart.value.month + months,
    );
    load();
  }

  void previousPeriod() => _shift(-1);
  void nextPeriod() => _shift(1);
  void pickPeriod() => AppToast.show('Date range picker opens here');
  void exportPdf() => AppToast.show('PDF is being prepared');
}
