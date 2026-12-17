// dashboard_viewmodel.dart

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/approvals/viewmodel/approvals_viewmodel.dart';
import 'package:erp_app/entry/viewmodel/entry_viewmodel.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:erp_app/sales/view/sales_detail_screen.dart';
import 'package:erp_app/sales/viewmodel/sales_register_viewmodel.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/model/module_type_model.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/dashboard/model/dashboard_model.dart';
import 'package:erp_app/dashboard/repository/dashboard_repository.dart';
import 'package:erp_app/home/viewmodel/home_viewmodel.dart';
import 'package:erp_app/reports/viewmodel/reports_viewmodel.dart';
import 'package:erp_app/purchase/viewmodel/purchase_register_viewmodel.dart';
import 'package:erp_app/purchase/view/purchase_detail_screen.dart';
import 'package:erp_app/sales_order/viewmodel/sales_order_register_viewmodel.dart';
import 'package:erp_app/sales_order/view/sales_order_detail_screen.dart';
import 'package:erp_app/receipt/viewmodel/receipt_register_viewmodel.dart';
import 'package:erp_app/receipt/view/receipt_detail_screen.dart';
import 'package:erp_app/payment/viewmodel/payment_register_viewmodel.dart';
import 'package:erp_app/payment/view/payment_detail_screen.dart';
import 'package:erp_app/bank/viewmodel/bank_viewmodel.dart';
import 'package:erp_app/bank/view/bank_detail_screen.dart';
import 'package:erp_app/cash/viewmodel/cash_viewmodel.dart';
import 'package:erp_app/cash/view/cash_detail_screen.dart';
import 'package:erp_app/credit_note/viewmodel/credit_note_register_viewmodel.dart';
import 'package:erp_app/credit_note/view/credit_note_detail_screen.dart';
import 'package:erp_app/debit_note/viewmodel/debit_note_viewmodel.dart';
import 'package:erp_app/debit_note/view/debit_note_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:erp_app/reports/repository/reports_repository.dart';
import 'package:get/get.dart';

class DashboardViewModel extends GetxController {
  final DashboardRepository _repository = DashboardRepository();

  final RxBool isLoading = true.obs;
  final Rxn<DashboardModel> data = Rxn<DashboardModel>();

  final String userName = PrefConfig.displayName.isNotEmpty
      ? PrefConfig.displayName
      : 'User';
  final String role = PrefConfig.userRole;
  final String companyName = PrefConfig.companyName;
  final String finYear = PrefConfig.finYearName;

  /// Selected period (a calendar month; arrows move by a month).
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

  void openSettings() => Get.toNamed(AppRoutes.settings);

  Future<void> load() async {
    isLoading.value = true;
    try {
      final res = await _repository.getDashboard(
        from: periodStart.value,
        to: periodEnd,
      );
      data.value = res;
      if (Get.isRegistered<HomeViewModel>()) {
        HomeViewModel.to.approvalBadge.value = res.pendingApprovals;
      }
    } catch (e, s) {
      AppErrorReporter.report(e, s, reason: 'Dashboard load failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sync() async {
    await load();
    AppToast.show('Synced just now · rights refreshed', kind: ToastKind.ok);
  }

  void previousPeriod() {
    periodStart.value = DateTime(
      periodStart.value.year,
      periodStart.value.month - 1,
    );
    load();
  }

  void nextPeriod() {
    periodStart.value = DateTime(
      periodStart.value.year,
      periodStart.value.month + 1,
    );
    load();
  }

  void pickPeriod() => AppToast.show('Date range picker opens here');

  // ── Navigation (next screens come later) ──

  void openRights() => Get.toNamed(AppRoutes.rights);

  void openProfile() => Get.toNamed(AppRoutes.profile);

  void openModule(String key) {
    switch (key) {
      case 'receivables':
        Get.toNamed(AppRoutes.receivables);
      case 'payables':
        Get.toNamed(AppRoutes.payables);
      case 'sales':
        // As Denim's dashboard: a fresh Sales viewmodel for the selected period, then the Sales screen.
        final range = DateTimeRange(start: periodStart.value, end: periodEnd);
        Get.delete<SalesRegisterViewModel>();
        final sales = Get.put(SalesRegisterViewModel());
        sales.selectedDateRange.value = range;
        final amount =
            data.value?.overview
                .firstWhereOrNull((o) => o.key == 'sales')
                ?.amount ??
            0;
        Get.to(
          () => SalesDetailScreen(
            title: ModuleTypeModel.of('sales').title,
            totalValue: amount.toFormattedCurrency(),
            themeColor: kBrandColor,
            initialDateRange: range,
          ),
        );
      case 'purchase':
        final range = DateTimeRange(start: periodStart.value, end: periodEnd);
        Get.delete<PurchaseRegisterViewModel>();
        Get.put(PurchaseRegisterViewModel()).selectedDateRange.value = range;
        final amount =
            data.value?.overview
                .firstWhereOrNull((o) => o.key == 'purchase')
                ?.amount ??
            0;
        Get.to(
          () => PurchaseDetailScreen(
            title: ModuleTypeModel.of('purchase').title,
            totalValue: amount.toFormattedCurrency(),
            themeColor: kBrandColor,
            initialDateRange: range,
          ),
        );
      case 'so':
        final range = DateTimeRange(start: periodStart.value, end: periodEnd);
        Get.delete<SalesOrderRegisterViewModel>();
        Get.put(SalesOrderRegisterViewModel()).selectedDateRange.value = range;
        final amount =
            data.value?.overview
                .firstWhereOrNull((o) => o.key == 'so')
                ?.amount ??
            0;
        Get.to(
          () => SalesOrderDetailScreen(
            title: ModuleTypeModel.of('so').title,
            totalValue: amount.toFormattedCurrency(),
            themeColor: kBrandColor,
            initialDateRange: range,
          ),
        );
      case 'receipt':
        final range = DateTimeRange(start: periodStart.value, end: periodEnd);
        Get.delete<ReceiptRegisterViewModel>();
        Get.put(ReceiptRegisterViewModel()).selectedDateRange.value = range;
        final amount =
            data.value?.overview
                .firstWhereOrNull((o) => o.key == 'receipt')
                ?.amount ??
            0;
        Get.to(
          () => ReceiptDetailScreen(
            title: ModuleTypeModel.of('receipt').title,
            totalValue: amount.toFormattedCurrency(),
            themeColor: kBrandColor,
            initialDateRange: range,
          ),
        );
      case 'payment':
        final range = DateTimeRange(start: periodStart.value, end: periodEnd);
        Get.delete<PaymentRegisterViewModel>();
        Get.put(PaymentRegisterViewModel()).selectedDateRange.value = range;
        final amount =
            data.value?.overview
                .firstWhereOrNull((o) => o.key == 'payment')
                ?.amount ??
            0;
        Get.to(
          () => PaymentDetailScreen(
            title: ModuleTypeModel.of('payment').title,
            totalValue: amount.toFormattedCurrency(),
            themeColor: kBrandColor,
            initialDateRange: range,
          ),
        );
      case 'bank':
        final range = DateTimeRange(start: periodStart.value, end: periodEnd);
        Get.delete<BankViewModel>();
        Get.put(BankViewModel()).selectedDateRange.value = range;
        final amount =
            data.value?.overview
                .firstWhereOrNull((o) => o.key == 'bank')
                ?.amount ??
            0;
        Get.to(
          () => BankDetailScreen(
            title: ModuleTypeModel.of('bank').title,
            totalValue: amount.toFormattedCurrency(),
            themeColor: kBrandColor,
            initialDateRange: range,
          ),
        );
      case 'cash':
        final range = DateTimeRange(start: periodStart.value, end: periodEnd);
        Get.delete<CashViewModel>();
        Get.put(CashViewModel()).selectedDateRange.value = range;
        final amount =
            data.value?.overview
                .firstWhereOrNull((o) => o.key == 'cash')
                ?.amount ??
            0;
        Get.to(
          () => CashDetailScreen(
            title: ModuleTypeModel.of('cash').title,
            totalValue: amount.toFormattedCurrency(),
            themeColor: kBrandColor,
            initialDateRange: range,
          ),
        );
      case 'credit':
        final range = DateTimeRange(start: periodStart.value, end: periodEnd);
        Get.delete<CreditNoteRegisterViewModel>();
        Get.put(CreditNoteRegisterViewModel()).selectedDateRange.value = range;
        final amount =
            data.value?.overview
                .firstWhereOrNull((o) => o.key == 'credit')
                ?.amount ??
            0;
        Get.to(
          () => CreditNoteDetailScreen(
            title: ModuleTypeModel.of('credit').title,
            totalValue: amount.toFormattedCurrency(),
            themeColor: kBrandColor,
            initialDateRange: range,
          ),
        );
      case 'debit':
        final range = DateTimeRange(start: periodStart.value, end: periodEnd);
        Get.delete<DebitNoteViewModel>();
        Get.put(DebitNoteViewModel()).selectedDateRange.value = range;
        final amount =
            data.value?.overview
                .firstWhereOrNull((o) => o.key == 'debit')
                ?.amount ??
            0;
        Get.to(
          () => DebitNoteDetailScreen(
            title: ModuleTypeModel.of('debit').title,
            totalValue: amount.toFormattedCurrency(),
            themeColor: kBrandColor,
            initialDateRange: range,
          ),
        );
      default:
        AppToast.show('${ModuleTypeModel.of(key).title} opens here');
    }
  }

  void openApproval(HomeApprovalModel a) =>
      Get.find<ApprovalsViewModel>().openCode(a.code);

  void openEntry(HomeEntryModel e) =>
      Get.find<EntryViewModel>().openCode(e.code);

  void goApprovals() => HomeViewModel.to.changeTab(1);
  void goEntry() => HomeViewModel.to.changeTab(2);
  void goItems() => HomeViewModel.to.changeTab(3);

  void goReports({bool analytics = false}) {
    if (analytics && Get.isRegistered<ReportsViewModel>()) {
      Get.find<ReportsViewModel>().changeTab(0);
    }
    HomeViewModel.to.changeTab(4);
  }

  /// Day Book needs Financial report rights (as the prototype).
  Future<void> openDayBook() async {
    final groups = await AppErrorReporter.guard(
      ReportsRepository().getReportGroups,
      reason: 'Day Book rights',
      toast: 'Could not open Day Book',
    );
    if (groups == null) return;
    final fin = groups.firstWhereOrNull(
      (g) => g.items.any((r) => r.id == 'daybook'),
    );
    if (fin == null || fin.locked) {
      AppToast.show(
        'Day Book needs Financial report rights',
        kind: ToastKind.bad,
      );
      return;
    }
    Get.toNamed(
      AppRoutes.reportView,
      arguments: {'id': 'daybook', 'title': 'Day Book'},
    );
  }

  /// Ledger opens the receivables party ledger.
  void openLedger() => Get.toNamed(AppRoutes.receivables);
}
