// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// receipt_register_viewmodel.dart — Denim's ReceiptRegisterController (live data via the repository).

import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:erp_app/receipt/model/payment_receipt_model.dart';
import 'package:erp_app/receipt/repository/payment_receipt_repository.dart';
import 'package:erp_app/common/utils/client_pagination_mixin.dart';

class ReceiptRegisterViewModel extends GetxController {
  final PaymentReceiptRepository _repository = PaymentReceiptRepository();

  var isLoading = true.obs;
  var hasFetched = false.obs;
  var isBillLoading = true.obs;

  var monthData = <PaymentReceiptModel>[].obs;
  var billData = <PaymentReceiptModel>[].obs;
  var lgrData = <PaymentReceiptModel>[].obs;
  var lgrGrpData = <PaymentReceiptModel>[].obs;
  var vtData = <PaymentReceiptModel>[].obs;

  var searchText = ''.obs;
  var isLgrLoading = false.obs;
  var isLgrGrpLoading = false.obs;
  var isVTLoading = false.obs;
  var isMonthLoading = true.obs;

  var selectedLgrGrpName = ''.obs;
  var selectedVTName = ''.obs;
  var selectedLgrCodes = <String>[].obs;
  var selectedLgrNames = <String>[].obs;
  var selectedLgrCode = ''.obs;
  var selectedLgrName = ''.obs;
  var selectedLgrGrpId = ''.obs;
  var selectedVTId = ''.obs;

  // Bill Pagination
  final billPagination = ClientPagination<PaymentReceiptModel>();

  RxInt get billCurrentPage => billPagination.currentPage;
  RxInt get billPageSize => billPagination.pageSize;
  RxInt get billTotalPages => billPagination.totalPages;
  RxList<PaymentReceiptModel> get billPagedItems {
    if (billPagination.pagedItems.isEmpty && filteredBillData.isNotEmpty) {
      billPagination.updatePagedItems(filteredBillData);
    }
    return billPagination.pagedItems;
  }

  void goToBillPage(int page) =>
      billPagination.goToPage(page, filteredBillData);

  void setBillPageSize(int size) =>
      billPagination.setPageSize(size, filteredBillData);

  void updateBillPagedItems({bool resetPage = false}) {
    if (resetPage) {
      billPagination.currentPage.value = 1;
    }
    billPagination.updatePagedItems(filteredBillData);
  }

  // Ledger Pagination
  final ledgerPagination = ClientPagination<PaymentReceiptModel>();

  RxInt get ledgerCurrentPage => ledgerPagination.currentPage;
  RxInt get ledgerPageSize => ledgerPagination.pageSize;
  RxInt get ledgerTotalPages => ledgerPagination.totalPages;
  RxList<PaymentReceiptModel> get ledgerPagedItems {
    if (ledgerPagination.pagedItems.isEmpty && filteredLgrData.isNotEmpty) {
      ledgerPagination.updatePagedItems(filteredLgrData);
    }
    return ledgerPagination.pagedItems;
  }

  void goToLedgerPage(int page) =>
      ledgerPagination.goToPage(page, filteredLgrData);

  void setLedgerPageSize(int size) =>
      ledgerPagination.setPageSize(size, filteredLgrData);

  void updateLedgerPagedItems({bool resetPage = false}) {
    if (resetPage) {
      ledgerPagination.currentPage.value = 1;
    }
    ledgerPagination.updatePagedItems(filteredLgrData);
  }

  late Rx<DateTimeRange> selectedDateRange;

  void updateDateRange(DateTimeRange range) {
    if (selectedDateRange.value != range) {
      selectedDateRange.value = range;

      isLoading.value = true;
      isBillLoading.value = true;
      isLgrLoading.value = true;
      isLgrGrpLoading.value = true;
      isVTLoading.value = true;
      isMonthLoading.value = true;

      billData.clear();
      billPagination.currentPage.value = 1;
      billPagination.pagedItems.clear();
      ledgerPagination.currentPage.value = 1;
      ledgerPagination.pagedItems.clear();
      monthData.clear();
      lgrData.clear();
      lgrGrpData.clear();
      vtData.clear();
    }
  }

  /// Pre-seed month data from an external source (e.g. dashboard controller)
  /// so the Month tab skips its initial fetch.
  void preSeedMonthData(List<PaymentReceiptModel> data) {
    monthData.value = data;
    hasFetched.value = true;
    isLoading.value = false;
  }

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    int year = now.month >= 4 ? now.year : now.year - 1;
    selectedDateRange = DateTimeRange(
      start: DateTime(year, 4, 1),
      end: DateTime.now(),
    ).obs;
    ever(selectedLgrCodes, (_) {
      if (selectedLgrCodes.isNotEmpty) {
        fetchBillData();
      }
    });
    ever(billData, (_) {
      updateBillPagedItems(resetPage: true);
    });
    ever(lgrData, (_) {
      updateLedgerPagedItems(resetPage: true);
    });
    ever(searchText, (_) {
      updateBillPagedItems(resetPage: true);
      updateLedgerPagedItems(resetPage: true);
    });
    ever(selectedLgrCode, (_) {
      updateBillPagedItems(resetPage: true);
    });
    ever(selectedLgrName, (_) {
      updateBillPagedItems(resetPage: true);
    });
    ever(selectedDateRange, (_) {
      updateBillPagedItems(resetPage: true);
      updateLedgerPagedItems(resetPage: true);
    });
    ever(selectedLgrGrpId, (_) {
      updateLedgerPagedItems(resetPage: true);
    });
    ever(selectedVTId, (_) {
      updateLedgerPagedItems(resetPage: true);
    });
  }

  String formatWithCommas(String amount) {
    if (amount.isEmpty) return '0.00';
    try {
      double amt = double.parse(amount);
      return amt.toFormattedCurrency();
    } catch (e) {
      return amount;
    }
  }

  String get dateRangeText {
    return '${DateFormat(PrefConfig.dateFormat).format(selectedDateRange.value.start)} - ${DateFormat(PrefConfig.dateFormat).format(selectedDateRange.value.end)}';
  }

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  void _reportError(Object e, StackTrace s) {
    if (e is! ApiException) {
      AppErrorReporter.report(e, s, reason: 'receipts load failed: $e');
    }
    AppToast.show(
      e is ApiException ? e.message : 'Could not load receipts.',
      kind: ToastKind.bad,
    );
  }

  Future<void> fetchBillData() async {
    isBillLoading.value = true;
    try {
      billData.value = await _repository.fetchPaymentReceiptData(
        fromDate: _formatDate(selectedDateRange.value.start),
        toDate: _formatDate(selectedDateRange.value.end),
        screenType: 'Receipt',
        type: 'Bill',
        lgrId: selectedLgrCodes.join('\n'),
        lgrGrpId: selectedLgrGrpId.value,
        voucherTypeId: selectedVTId.value,
      );
      updateBillPagedItems(resetPage: true);
    } catch (e, s) {
      _reportError(e, s);
    } finally {
      isBillLoading.value = false;
      hasFetched.value = true;
      isLoading.value = false;
    }
  }

  Future<void> fetchLgrData({
    String? lgrGrpId,
    String? voucherTypeId,
    String? lgrGrpName,
    String? voucherTypeName,
  }) async {
    if (lgrGrpId != null ||
        lgrGrpName != null ||
        voucherTypeId != null ||
        voucherTypeName != null) {
      // Clear individual ledger filter when a group/type filter is selected
      selectedLgrCodes.clear();
      selectedLgrNames.clear();
    }

    if (lgrGrpId != null || lgrGrpName != null) {
      // Clear Voucher Type filter
      selectedVTId.value = '';
      selectedVTName.value = '';
      if (lgrGrpId != null) selectedLgrGrpId.value = lgrGrpId;
      if (lgrGrpName != null) selectedLgrGrpName.value = lgrGrpName;
    }

    if (voucherTypeId != null || voucherTypeName != null) {
      // Clear Ledger Group filter
      selectedLgrGrpId.value = '';
      selectedLgrGrpName.value = '';
      if (voucherTypeId != null) selectedVTId.value = voucherTypeId;
      if (voucherTypeName != null) selectedVTName.value = voucherTypeName;
    }

    isLgrLoading.value = true;
    lgrData.clear();

    try {
      lgrData.value = await _repository.fetchPaymentReceiptData(
        fromDate: _formatDate(selectedDateRange.value.start),
        toDate: _formatDate(selectedDateRange.value.end),
        screenType: 'Receipt',
        type: 'LGR',
        lgrGrpId: selectedLgrGrpId.value.isNotEmpty
            ? selectedLgrGrpId.value
            : null,
        voucherTypeId: selectedVTId.value.isNotEmpty
            ? selectedVTId.value
            : null,
      );
      updateLedgerPagedItems(resetPage: true);
    } catch (e, s) {
      _reportError(e, s);
    } finally {
      isLgrLoading.value = false;
    }
  }

  void clearLgrFilter() {
    selectedLgrGrpName.value = '';
    fetchLgrData();
  }

  void clearVTFilter() {
    selectedVTName.value = '';
    fetchLgrData();
  }

  Future<void> fetchLgrGrpData() async {
    isLgrGrpLoading.value = true;
    try {
      lgrGrpData.value = await _repository.fetchPaymentReceiptData(
        fromDate: _formatDate(selectedDateRange.value.start),
        toDate: _formatDate(selectedDateRange.value.end),
        screenType: 'Receipt',
        type: 'LGRGRP',
      );
    } catch (e, s) {
      _reportError(e, s);
    } finally {
      isLgrGrpLoading.value = false;
    }
  }

  Future<void> fetchVTData() async {
    isVTLoading.value = true;
    try {
      vtData.value = await _repository.fetchPaymentReceiptData(
        fromDate: _formatDate(selectedDateRange.value.start),
        toDate: _formatDate(selectedDateRange.value.end),
        screenType: 'Receipt',
        type: 'VT',
      );
    } catch (e, s) {
      _reportError(e, s);
    } finally {
      isVTLoading.value = false;
    }
  }

  Future<void> fetchMonthData() async {
    isMonthLoading.value = true;
    try {
      monthData.value = await _repository.fetchPaymentReceiptData(
        fromDate: _formatDate(selectedDateRange.value.start),
        toDate: _formatDate(selectedDateRange.value.end),
        screenType: 'Receipt',
        type: 'Month',
      );
    } catch (e, s) {
      _reportError(e, s);
    } finally {
      isMonthLoading.value = false;
    }
  }

  double _calculateTotal(List<PaymentReceiptModel> items) {
    double total = 0;
    for (var item in items) {
      total += double.tryParse(item.amount?.toString() ?? '0') ?? 0;
    }
    return total;
  }

  String get formattedBillTotal =>
      formatWithCommas(_calculateTotal(filteredBillData).toStringAsFixed(2));
  String get formattedLgrTotal =>
      formatWithCommas(_calculateTotal(filteredLgrData).toStringAsFixed(2));
  String get formattedLgrGrpTotal =>
      formatWithCommas(_calculateTotal(filteredLgrGrpData).toStringAsFixed(2));
  String get formattedVTTotal =>
      formatWithCommas(_calculateTotal(filteredVTData).toStringAsFixed(2));
  String get formattedMonthTotal {
    return formatWithCommas(
      _calculateTotal(filteredMonthData).toStringAsFixed(2),
    );
  }

  /// Returns monthData from API (Type: Month), sorted chronologically.
  List<Map<String, dynamic>> get monthSummary {
    final monthFormat = DateFormat('MMMM-yyyy');
    final List<Map<String, dynamic>> list = filteredMonthData
        .map(
          (e) => {
            'month': e.month ?? '',
            'total': double.tryParse(e.amount ?? '0') ?? 0.0,
          },
        )
        .toList();

    // Sort chronologically
    list.sort((a, b) {
      try {
        final dateA = monthFormat.parse(a['month']);
        final dateB = monthFormat.parse(b['month']);
        return dateA.compareTo(dateB);
      } catch (e) {
        return 0;
      }
    });

    return list;
  }

  List<PaymentReceiptModel> get filteredBillData {
    List<PaymentReceiptModel> list = billData.toList();
    if (selectedLgrCode.value.isNotEmpty) {
      list = list.where((item) {
        final codeMatch = item.lgrCode == selectedLgrCode.value;
        final nameMatch =
            (item.lgrName ?? '').toLowerCase().trim() ==
            selectedLgrName.value.toLowerCase().trim();
        return codeMatch || nameMatch;
      }).toList();
    }
    if (searchText.value.trim().isNotEmpty) {
      final query = searchText.value.toLowerCase().trim();
      list = list
          .where(
            (item) =>
                (item.lgrName ?? '').toLowerCase().contains(query) ||
                (item.voucherNo ?? '').toLowerCase().contains(query),
          )
          .toList();
    }
    list.sort(
      (a, b) => (a.lgrName ?? '').toLowerCase().compareTo(
        (b.lgrName ?? '').toLowerCase(),
      ),
    );
    return list;
  }

  List<PaymentReceiptModel> get filteredLgrData {
    final list = searchText.isEmpty
        ? lgrData.toList()
        : lgrData
              .where(
                (item) =>
                    (item.lgrName ?? '').toLowerCase().contains(
                      searchText.value.toLowerCase(),
                    ) ||
                    (item.lgrCode ?? '').toLowerCase().contains(
                      searchText.value.toLowerCase(),
                    ),
              )
              .toList();
    list.sort(
      (a, b) => (a.lgrName ?? '').toLowerCase().compareTo(
        (b.lgrName ?? '').toLowerCase(),
      ),
    );
    return list;
  }

  List<PaymentReceiptModel> get filteredLgrGrpData {
    final list = searchText.isEmpty
        ? lgrGrpData.toList()
        : lgrGrpData
              .where(
                (item) => (item.lgrGrpName ?? '').toLowerCase().contains(
                  searchText.value.toLowerCase(),
                ),
              )
              .toList();
    list.sort(
      (a, b) => (a.lgrGrpName ?? '').toLowerCase().compareTo(
        (b.lgrGrpName ?? '').toLowerCase(),
      ),
    );
    return list;
  }

  List<PaymentReceiptModel> get filteredVTData {
    final list = searchText.isEmpty
        ? vtData.toList()
        : vtData
              .where(
                (item) => (item.voucherTypeName ?? '').toLowerCase().contains(
                  searchText.value.toLowerCase(),
                ),
              )
              .toList();
    list.sort(
      (a, b) => (a.voucherTypeName ?? '').toLowerCase().compareTo(
        (b.voucherTypeName ?? '').toLowerCase(),
      ),
    );
    return list;
  }

  List<PaymentReceiptModel> get filteredMonthData {
    if (searchText.isEmpty) return monthData;
    return monthData
        .where(
          (item) => (item.month ?? '').toLowerCase().contains(
            searchText.value.toLowerCase(),
          ),
        )
        .toList();
  }
}
