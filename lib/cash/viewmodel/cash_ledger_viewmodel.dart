// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// cash_ledger_viewmodel.dart — Denim's CashLedgerController (live data via the repository).

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/common/model/lgr_report_model.dart';
import 'package:erp_app/common/repository/ledger_repository.dart';

class CashLedgerViewModel extends GetxController {
  final String lgrId;
  final String lgrName;
  final LedgerRepository repository = LedgerRepository();

  var transactions = <LgrReportModel>[].obs;
  var isLoading = true.obs;
  var searchText = ''.obs;
  var openingBalance = "0.00".obs;
  var isOpeningDr = true.obs;
  var combineRptPath = ''.obs;

  late Rx<DateTimeRange> selectedDateRange;
  final DateTimeRange? initialDateRange;
  bool _isInitialized = false;

  CashLedgerViewModel({
    required this.lgrId,
    required this.lgrName,
    this.initialDateRange,
  });

  @override
  void onInit() {
    super.onInit();
    if (!_isInitialized) {
      if (initialDateRange != null) {
        selectedDateRange = initialDateRange!.obs;
      } else {
        final now = DateTime.now();
        final int year = now.month >= 4 ? now.year : now.year - 1;
        selectedDateRange = DateTimeRange(
          start: DateTime(year, 4, 1),
          end: DateTime.now(),
        ).obs;
      }
      _isInitialized = true;
    }
    ever(transactions, (_) => _updateClosingBalance());
    ever(openingBalance, (_) => _updateClosingBalance());
    ever(isOpeningDr, (_) => _updateClosingBalance());
    fetchTransactions();
  }

  void updateDateRange(DateTimeRange range) {
    isLoading.value = true;
    selectedDateRange.value = range;
  }

  String get dateRangeText {
    return '${DateFormat(PrefConfig.dateFormat).format(selectedDateRange.value.start)} - ${DateFormat(PrefConfig.dateFormat).format(selectedDateRange.value.end)}';
  }

  Future<void> fetchTransactions() async {
    try {
      isLoading.value = true;
      String fromDate = DateFormat('dd-MMM-yyyy')
          .format(selectedDateRange.value.start)
          .toUpperCase();
      String toDate = DateFormat('dd-MMM-yyyy')
          .format(selectedDateRange.value.end)
          .toUpperCase();

      var data = await repository.fetchLgrReport(
        fromDt: fromDate,
        toDt: toDate,
        lgrId: lgrId,
        lgrName: lgrName,
        onCombineRptPath: (path) {
          combineRptPath.value = path ?? '';
        },
      );

      final openingBalEntry = data.firstWhereOrNull(
        (e) => e.transactionTypeName.trim() == "Opening Balance",
      );

      if (openingBalEntry != null) {
        double dr =
            double.tryParse(openingBalEntry.drAmt.replaceAll(',', '')) ?? 0;
        double cr =
            double.tryParse(openingBalEntry.crAmt.replaceAll(',', '')) ?? 0;
        if (dr > 0) {
          openingBalance.value = dr.toStringAsFixed(2);
          isOpeningDr.value = true;
        } else {
          openingBalance.value = cr.toStringAsFixed(2);
          isOpeningDr.value = false;
        }
        data.removeWhere(
          (e) => e.transactionTypeName.trim() == "Opening Balance",
        );
      } else {
        openingBalance.value = "0.00";
        isOpeningDr.value = true;
      }

      transactions.value = data;
      _updateClosingBalance();
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(
          e,
          s,
          reason: 'Error fetching transactions: $e',
        );
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not load the statement.',
        kind: ToastKind.bad,
      );
      transactions.clear();
    } finally {
      isLoading.value = false;
    }
  }

  List<LgrReportModel> get filteredTransactions {
    if (searchText.isEmpty) return transactions;
    return transactions
        .where(
          (item) =>
              item.lgrName.toLowerCase().contains(
                searchText.value.toLowerCase(),
              ) ||
              item.transactionNo.contains(searchText.value),
        )
        .toList();
  }

  double get totalDr => transactions.fold(
    0,
    (sum, item) => sum + (double.tryParse(item.drAmt.replaceAll(',', '')) ?? 0),
  );
  double get totalCr => transactions.fold(
    0,
    (sum, item) => sum + (double.tryParse(item.crAmt.replaceAll(',', '')) ?? 0),
  );

  final RxDouble _closingBalanceValue = 0.0.obs;

  double get closingBalanceValue => _closingBalanceValue.value;

  void _updateClosingBalance() {
    double openingDr = isOpeningDr.value
        ? (double.tryParse(openingBalance.value) ?? 0)
        : 0;
    double openingCr = !isOpeningDr.value
        ? (double.tryParse(openingBalance.value) ?? 0)
        : 0;
    _closingBalanceValue.value = (totalDr + openingDr) - (totalCr + openingCr);
  }

  String get closingBalanceAmount =>
      _closingBalanceValue.value.abs().toStringAsFixed(2);
  bool get isClosingDr => _closingBalanceValue.value >= 0;
}
