// dashboard_viewmodel.dart

import 'dart:async';

import 'package:erp_app/common/widget/light_scope.dart';
import 'package:erp_app/scope/model/scope_model.dart';
import 'package:erp_app/scope/viewmodel/scope_switcher.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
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
import 'package:erp_app/common/widget/app_loader.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/dashboard/model/dashboard_model.dart';
import 'package:erp_app/dashboard/repository/dashboard_repository.dart';
import 'package:erp_app/home/viewmodel/home_viewmodel.dart';
import 'package:erp_app/reports/viewmodel/reports_viewmodel.dart';
import 'package:erp_app/purchase/viewmodel/purchase_register_viewmodel.dart';
import 'package:erp_app/purchase/view/purchase_detail_screen.dart';
import 'package:erp_app/sales_order/repository/sales_order_register_repository.dart';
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
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:erp_app/reports/repository/reports_repository.dart';
import 'package:get/get.dart';

class DashboardViewModel extends GetxController {
  final DashboardRepository _repository = DashboardRepository();

  final RxBool isLoading = true.obs;
  final Rxn<DashboardModel> data = Rxn<DashboardModel>();
  final RxnString error = RxnString();

  final String userName = PrefConfig.displayName.isNotEmpty
      ? PrefConfig.displayName
      : 'User';
  final String role = PrefConfig.userRole;
  final String companyName = PrefConfig.companyName;
  final String finYear = PrefConfig.finYearName;

  // Company and year selectors in the header (lists come from `start/bootstrap`).
  final RxList<ScopeCompany> companies = <ScopeCompany>[].obs;
  final RxList<ScopeYear> years = <ScopeYear>[].obs;
  final RxString selectedCompany =
      (PrefConfig.companyName.isEmpty ? 'Company' : PrefConfig.companyName).obs;
  final RxString selectedYear =
      (PrefConfig.finYearName.isEmpty ? 'Year' : PrefConfig.finYearName).obs;

  void _showScope() {
    final start = _repository.start;
    if (start == null) return;
    companies.assignAll(start.companies);
    years.assignAll(start.years);
    if (start.companyName.isNotEmpty) selectedCompany.value = start.companyName;
    if (start.yearName.isNotEmpty) selectedYear.value = start.yearName;
  }

  /// The company list handed to the Home built after a switch, so it can be
  /// changed again while that one is still loading.
  static List<ScopeCompany> _carried = const [];

  Future<void> selectCompany(int index) async {
    if (index < 0 || index >= companies.length) return;
    final c = companies[index];
    if (c.id == PrefConfig.companyId) return;
    _carried = companies.toList();
    // A new company opens on its own running year.
    await ScopeSwitcher.switchTo(
      companyId: c.id,
      companyName: c.name,
      fiscalYearId: '',
      yearName: '',
      message: 'Switched to ${c.name}',
    );
  }

  Future<void> selectYear(int index) async {
    final start = _repository.start;
    if (start == null || index < 0 || index >= years.length) return;
    final y = years[index];
    if (y.id == start.fiscalYearId) return;
    _carried = companies.toList();
    await ScopeSwitcher.switchTo(
      companyId: start.companyId,
      companyName: start.companyName,
      fiscalYearId: y.id,
      yearName: y.name,
      message: 'Showing ${y.name}',
    );
  }

  /// Selected period: a calendar month, or any range picked from the dates.
  /// The arrows always move by a whole month.
  final Rx<DateTime> periodStart = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  ).obs;
  final Rxn<DateTime> pickedEnd = Rxn<DateTime>();
  DateTime get periodEnd =>
      pickedEnd.value ??
      DateTime(periodStart.value.year, periodStart.value.month + 1, 0);
  String get periodText =>
      '${AmountFormat.shortDate(periodStart.value)} - ${AmountFormat.shortDate(periodEnd)}';

  @override
  void onInit() {
    super.onInit();
    companies.assignAll(_carried);
    _carried = const [];
    load();
  }

  void openSettings() => Get.toNamed(AppRoutes.settings);

  /// Each load has a number, so a slow older answer never replaces a newer one.
  int _loads = 0;

  /// Waits for the arrows to stop before asking the server.
  Timer? _periodTimer;

  /// What was on screen before a reload emptied it; shown again if the reload fails.
  DashboardModel? _shown;

  @override
  void onClose() {
    _periodTimer?.cancel();
    super.onClose();
  }

  /// Empty the figures so the loading circle shows while new ones are fetched.
  void _showLoading() {
    _shown = data.value ?? _shown;
    error.value = null;
    data.value = null;
  }

  /// [reload] asks again for company, year and rights, not only the figures.
  /// Returns false when something could not be loaded (already told on screen).
  Future<bool> load({bool reload = true}) async {
    final number = ++_loads;
    final requestedCompanyId = PrefConfig.companyId;
    final sw = Stopwatch()..start();
    isLoading.value = true;
    error.value = null;
    if (kDebugMode) {
      debugPrint(
        '[Dashboard #$number] start companyId=$requestedCompanyId reload=$reload',
      );
    }
    try {
      final res = await _repository.getDashboard(
        from: periodStart.value,
        to: periodEnd,
        reload: reload,
      );
      // Not compared by company: the first load after sign-in has none saved until
      // bootstrap picks it. A company switch closes this viewmodel.
      if (number != _loads || isClosed) {
        if (kDebugMode) {
          debugPrint(
            '[Dashboard #$number] stale ignored requested=$requestedCompanyId '
            'current=${PrefConfig.companyId} closed=$isClosed '
            'in ${sw.elapsedMilliseconds}ms',
          );
        }
        return false;
      }
      data.value = res.data;
      _shown = null;
      _showScope();
      if (kDebugMode) {
        debugPrint(
          '[Dashboard #$number] end ok companyId=$requestedCompanyId '
          'in ${sw.elapsedMilliseconds}ms problem="${res.problem}"',
        );
      }
      if (res.problem.isNotEmpty) {
        AppToast.show(res.problem, kind: ToastKind.bad);
      }
      return res.problem.isEmpty;
    } catch (e, s) {
      if (number != _loads || isClosed) {
        if (kDebugMode) {
          debugPrint(
            '[Dashboard #$number] stale error ignored requested=$requestedCompanyId '
            'current=${PrefConfig.companyId} closed=$isClosed '
            'in ${sw.elapsedMilliseconds}ms',
          );
        }
        return false;
      }
      final status = e is ApiException ? e.status : null;
      final message = e is ApiException ? e.message : 'Could not load Home.';
      if (kDebugMode) {
        debugPrint(
          '[Dashboard #$number] end error status=$status '
          'companyId=$requestedCompanyId in ${sw.elapsedMilliseconds}ms '
          'error=$message',
        );
      }
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Dashboard load failed');
      }
      // Never leave the spinner turning: keep previous data if available,
      // otherwise expose the error so the screen shows a Retry button.
      if (_shown != null) {
        data.value ??= _shown;
      } else if (data.value == null) {
        error.value = message;
      }
      AppToast.show(message, kind: ToastKind.bad);
      return false;
    } finally {
      if (number == _loads) isLoading.value = false;
    }
  }

  Future<void> sync() async {
    _periodTimer?.cancel();
    _showLoading();
    if (!await load()) return;
    AppToast.show('Synced just now · rights refreshed', kind: ToastKind.ok);
  }

  void previousPeriod() {
    pickedEnd.value = null;
    periodStart.value = DateTime(
      periodStart.value.year,
      periodStart.value.month - 1,
    );
    _periodChanged();
  }

  void nextPeriod() {
    pickedEnd.value = null;
    periodStart.value = DateTime(
      periodStart.value.year,
      periodStart.value.month + 1,
    );
    _periodChanged();
  }

  void _periodChanged() {
    _loads++; // an answer still on its way belongs to the old month
    _showLoading();
    _periodTimer?.cancel();
    _periodTimer = Timer(
      const Duration(milliseconds: 400),
      () => load(reload: false),
    );
  }

  Future<void> pickPeriod(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(periodStart.value.year + 3),
      initialDateRange: DateTimeRange(start: periodStart.value, end: periodEnd),
    );
    if (picked == null || isClosed) return;
    periodStart.value = picked.start;
    pickedEnd.value = picked.end;
    _periodChanged();
  }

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
        toLight(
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
        toLight(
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
        toLight(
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
        toLight(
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
        toLight(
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
        toLight(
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
        toLight(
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
        toLight(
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
        toLight(
          () => DebitNoteDetailScreen(
            title: ModuleTypeModel.of('debit').title,
            totalValue: amount.toFormattedCurrency(),
            themeColor: kBrandColor,
            initialDateRange: range,
          ),
        );
      default:
        // Home keeps the server's label for this tile ("Purchase orders").
        if (key
            .toLowerCase()
            .replaceAll(RegExp('[^a-z]'), '')
            .contains('purchaseorder')) {
          _openPurchaseOrders(key);
          return;
        }
        AppToast.show('${ModuleTypeModel.of(key).title} opens here');
    }
  }

  void _openPurchaseOrders(String key) {
    final range = DateTimeRange(start: periodStart.value, end: periodEnd);
    const tag = SalesOrderDetailScreen.purchaseTag;
    Get.delete<SalesOrderRegisterViewModel>(tag: tag);
    Get.put(
      SalesOrderRegisterViewModel(
        repository: SalesOrderRegisterRepository.purchase(),
      ),
      tag: tag,
    ).selectedDateRange.value = range;
    final amount =
        data.value?.overview.firstWhereOrNull((o) => o.key == key)?.amount ?? 0;
    toLight(
      () => SalesOrderDetailScreen(
        title: 'Purchase Order',
        totalValue: amount.toFormattedCurrency(),
        themeColor: kBrandColor,
        initialDateRange: range,
        purchase: true,
      ),
    );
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
  Future<void> openDayBook() => _openReport('day_book', 'Day Book');

  /// Ledger opens the ledger statement, which asks for the ledger first.
  Future<void> openLedger() =>
      _openReport('ledger_statement', 'Ledger statement');

  /// Opens a report from a shortcut, when this person has the right to it.
  Future<void> _openReport(String id, String name) async {
    final groups = await withLoader(
      () => AppErrorReporter.guard(
        ReportsRepository().getReportGroups,
        reason: '$name rights',
        toast: 'Could not open $name',
      ),
      text: 'Opening $name…',
    );
    if (groups == null) return;
    final allowed = groups.any(
      (g) => !g.locked && g.items.any((r) => r.id == id && r.access),
    );
    if (!allowed) {
      AppToast.show('$name needs Financial report rights', kind: ToastKind.bad);
      return;
    }
    Get.toNamed(AppRoutes.reportView, arguments: {'id': id, 'title': name});
  }
}
