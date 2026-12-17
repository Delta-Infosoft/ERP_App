// reports_viewmodel.dart

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/reports/model/analytics_model.dart';
import 'package:erp_app/reports/model/report_group_model.dart';
import 'package:erp_app/reports/repository/reports_repository.dart';
import 'package:get/get.dart';

class ReportsViewModel extends GetxController {
  final ReportsRepository _repository = ReportsRepository();

  static const List<String> tabs = ['Analytics', 'Reports'];

  final RxInt tab = 0.obs;
  final RxBool isLoading = true.obs;
  final Rxn<AnalyticsModel> analytics = Rxn<AnalyticsModel>();
  final RxList<ReportGroupModel> groups = <ReportGroupModel>[].obs;
  final String companyName = PrefConfig.companyName;

  /// Selected period: this month.
  final DateTime periodStart = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );
  DateTime get periodEnd =>
      DateTime(periodStart.year, periodStart.month + 1, 0);
  String get periodText =>
      '${AmountFormat.shortDate(periodStart)} - ${AmountFormat.shortDate(periodEnd)}';

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      final results = await Future.wait([
        _repository.getAnalytics(from: periodStart, to: periodEnd),
        _repository.getReportGroups(),
      ]);
      analytics.value = results[0] as AnalyticsModel;
      groups.assignAll(results[1] as List<ReportGroupModel>);
    } catch (e, s) {
      AppErrorReporter.report(e, s, reason: 'Reports load failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void changeTab(int i) => tab.value = i;

  void pickPeriod() => AppToast.show('Date range picker opens here');

  /// Opens a report. Locked groups say why.
  void openReport(ReportGroupModel g, ReportItemModel r) {
    if (g.locked) {
      AppToast.show(
        'Your role has no rights for ${r.name}',
        kind: ToastKind.bad,
      );
      return;
    }
    Get.toNamed(AppRoutes.reportView, arguments: {'id': r.id, 'title': r.name});
  }
}
