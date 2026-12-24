// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// cash_viewmodel.dart — Denim's CashController, with live data via the repository.

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/bank/model/bank_cash_model.dart';
import 'package:erp_app/bank/repository/bank_cash_repository.dart';

class CashViewModel extends GetxController {
  final BankCashRepository repository = BankCashRepository();
  var vtData = <BankCashModel>[].obs;
  var searchText = ''.obs;
  var isVTLoading = false.obs;
  var hasFetched = false.obs;

  late Rx<DateTimeRange> selectedDateRange;
  bool _isInitialized = false;

  void updateDateRange(DateTimeRange range) {
    if (!_isInitialized) {
      isVTLoading.value = true;
      selectedDateRange = range.obs;
      _isInitialized = true;
    } else {
      if (selectedDateRange.value != range) {
        selectedDateRange.value = range;
        vtData.clear();
      }
    }
  }

  void preSeedMonthData(List<BankCashModel> data) {
    vtData.value = data;
    hasFetched.value = true;
  }

  @override
  void onInit() {
    super.onInit();
    if (!_isInitialized) {
      final now = DateTime.now();
      final int year = now.month >= 4 ? now.year : now.year - 1;
      selectedDateRange = DateTimeRange(
        start: DateTime(year, 4, 1),
        end: DateTime.now(),
      ).obs;
      _isInitialized = true;
    }
  }

  String get dateRangeText {
    return '${DateFormat(PrefConfig.dateFormat).format(selectedDateRange.value.start)} - ${DateFormat(PrefConfig.dateFormat).format(selectedDateRange.value.end)}';
  }

  Future<void> fetchVTData() async {
    try {
      isVTLoading.value = true;
      String fromDate = DateFormat('dd-MMM-yyyy')
          .format(selectedDateRange.value.start)
          .toUpperCase();
      String toDate = DateFormat('dd-MMM-yyyy')
          .format(selectedDateRange.value.end)
          .toUpperCase();

      var data = await repository.fetchBankCashData(
        type: 'Cash',
        fromDate: fromDate,
        toDate: toDate,
      );

      if (data.isNotEmpty) {
        vtData.value = data;
      } else {
        vtData.clear();
      }
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Error fetching cash data: $e');
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not load cash accounts.',
        kind: ToastKind.bad,
      );
      vtData.clear();
    } finally {
      isVTLoading.value = false;
    }
  }

  String get totalAmount {
    double total = 0;
    for (var item in vtData) {
      total += double.tryParse(item.amount) ?? 0;
    }
    return total.toString();
  }

  List<BankCashModel> get filteredVTData {
    final list = searchText.isEmpty
        ? vtData.toList()
        : vtData
              .where(
                (item) => item.name.toLowerCase().contains(
                  searchText.value.toLowerCase(),
                ),
              )
              .toList();
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }
}
