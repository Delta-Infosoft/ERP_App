// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// credit_note_register_viewmodel.dart — Denim's CreditNoteRegisterController (live data via the repository).

import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:erp_app/credit_note/model/credit_note_model.dart';
import 'package:erp_app/credit_note/repository/credit_note_register_repository.dart';
import 'package:erp_app/common/utils/client_pagination_mixin.dart';

class CreditNoteRegisterViewModel extends GetxController {
  final CreditNoteRegisterRepository _repository =
      CreditNoteRegisterRepository();

  var isLoading = true.obs;
  var hasFetched = false.obs;
  var isBillLoading = true.obs;
  var isMonthLoading = true.obs;
  var isLgrLoading = false.obs;
  var isLgrGrpLoading = false.obs;
  var isVTLoading = false.obs;

  var monthData = <CreditNoteRegisterModel>[].obs;
  var billData = <CreditNoteBillModel>[].obs;
  var lgrData = <CreditNoteLgrModel>[].obs;
  var lgrGrpData = <CreditNoteLgrGrpModel>[].obs;
  var vtData = <CreditNoteVoucherTypeModel>[].obs;

  var selectedVTId = ''.obs;
  var searchText = ''.obs;
  var selectedLgrGrpName = ''.obs;
  var selectedVTName = ''.obs;
  var selectedLgrCodes = <String>[].obs;
  var selectedLgrNames = <String>[].obs;
  var selectedLgrCode = ''.obs;
  var selectedLgrName = ''.obs;
  var selectedLgrGrpId = ''.obs;

  // Bill Pagination
  final billPagination = ClientPagination<CreditNoteBillModel>();

  RxInt get billCurrentPage => billPagination.currentPage;
  RxInt get billPageSize => billPagination.pageSize;
  RxInt get billTotalPages => billPagination.totalPages;
  RxList<CreditNoteBillModel> get billPagedItems {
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
  final ledgerPagination = ClientPagination<CreditNoteLgrModel>();

  RxInt get ledgerCurrentPage => ledgerPagination.currentPage;
  RxInt get ledgerPageSize => ledgerPagination.pageSize;
  RxInt get ledgerTotalPages => ledgerPagination.totalPages;
  RxList<CreditNoteLgrModel> get ledgerPagedItems {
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
  bool _isInitialized = false;

  void updateDateRange(DateTimeRange range) {
    if (selectedDateRange.value != range) {
      isMonthLoading.value = true;
      isVTLoading.value = true;
      isLoading.value = true;
      isLgrGrpLoading.value = true;
      isLgrLoading.value = true;
      isBillLoading.value = true;
      selectedDateRange.value = range;
      billPagination.currentPage.value = 1;
      billPagination.pagedItems.clear();
      ledgerPagination.currentPage.value = 1;
      ledgerPagination.pagedItems.clear();
      billData.clear();
      monthData.clear();
      lgrData.clear();
      lgrGrpData.clear();
      vtData.clear();
    }
    _isInitialized = true;
  }

  /// Pre-seed month data from an external source (e.g. dashboard controller)
  /// so the Month tab skips its initial fetch.
  void preSeedMonthData(List<CreditNoteRegisterModel> data) {
    monthData.value = data;
    hasFetched.value = true;
  }

  void _reportError(Object e, StackTrace s, String reason) {
    if (e is! ApiException) {
      AppErrorReporter.report(e, s, reason: reason);
    }
    AppToast.show(
      e is ApiException ? e.message : 'Could not load credit notes.',
      kind: ToastKind.bad,
    );
  }

  @override
  void onInit() {
    super.onInit();
    if (!_isInitialized) {
      final now = DateTime.now();
      int year = now.month >= 4 ? now.year : now.year - 1;
      selectedDateRange = DateTimeRange(
        start: DateTime(year, 4, 1),
        end: DateTime.now(),
      ).obs;
      _isInitialized = true;
    }
    ever(selectedLgrCodes, (_) {
      // Clearing an empty filter must not ask for bills nobody is looking at.
      if (selectedLgrCodes.isNotEmpty || billData.isNotEmpty) {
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

  Future<void> fetchGraphData({String type = 'Month'}) async {
    try {
      isMonthLoading.value = true;
      monthData.clear();

      final result = await _repository.fetchCreditNoteRegister(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
        type: type,
      );

      if (type == 'Month') {
        final Map<CreditNoteRegisterModel, DateTime> dateMap = {};
        for (var item in result) {
          try {
            DateTime? parsedDate;
            try {
              parsedDate = DateFormat('MMMM-yyyy').parse(item.month);
            } catch (e) {
              try {
                parsedDate = DateFormat('MMM-yyyy').parse(item.month);
              } catch (e) {
                parsedDate = DateTime(1900);
              }
            }
            dateMap[item] = parsedDate;
          } catch (e) {
            dateMap[item] = DateTime(1900);
          }
        }
        result.sort(
          (a, b) => (dateMap[a] ?? DateTime(1900)).compareTo(
            dateMap[b] ?? DateTime(1900),
          ),
        );
      }

      monthData.assignAll(result);
      hasFetched.value = true;
    } catch (e, s) {
      _reportError(e, s, 'Error fetching graph data: $e');
    } finally {
      isMonthLoading.value = false;
    }
  }

  Future<void> fetchBillData() async {
    try {
      isBillLoading.value = true;
      billData.clear();
      final result = await _repository.fetchBillData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
        lgrId: selectedLgrCodes.join(','),
        lgrGrpId: selectedLgrGrpId.value,
        voucherTypeId: selectedVTId.value,
      );
      billData.assignAll(result);
      updateBillPagedItems(resetPage: true);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching bill data: $e');
    } finally {
      isBillLoading.value = false;
    }
  }

  Future<void> fetchLgrData({
    String? lgrGrpId,
    String? voucherTypeId,
    String? lgrGrpName,
    String? voucherTypeName,
  }) async {
    try {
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

      final result = await _repository.fetchLedgerData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
        lgrGrpId: selectedLgrGrpId.value.isNotEmpty
            ? selectedLgrGrpId.value
            : null,
        voucherTypeId: selectedVTId.value.isNotEmpty
            ? selectedVTId.value
            : null,
      );
      lgrData.assignAll(result);
      updateLedgerPagedItems(resetPage: true);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching ledger data: $e');
    } finally {
      isLgrLoading.value = false;
    }
  }

  void clearLgrFilter() {
    selectedLgrGrpName.value = '';
    selectedLgrGrpId.value = '';
    fetchLgrData();
  }

  void clearVTFilter() {
    selectedVTName.value = '';
    selectedVTId.value = '';
    fetchLgrData();
  }

  Future<void> fetchLgrGrpData() async {
    try {
      isLgrGrpLoading.value = true;
      lgrGrpData.clear();
      final result = await _repository.fetchLedgerGroupData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
      );
      lgrGrpData.assignAll(result);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching ledger group data: $e');
    } finally {
      isLgrGrpLoading.value = false;
    }
  }

  Future<void> fetchVTData() async {
    try {
      isVTLoading.value = true;
      vtData.clear();
      final result = await _repository.fetchVoucherTypeData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
      );
      vtData.assignAll(result);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching voucher type data: $e');
    } finally {
      isVTLoading.value = false;
    }
  }

  double get totalAmount => _calculateTotal(filteredMonthData, false);
  double get totalNetAmount => _calculateTotal(filteredMonthData, true);

  String get formattedTotal => formatWithCommas(totalAmount.toStringAsFixed(2));
  String get formattedNetTotal =>
      formatWithCommas(totalNetAmount.toStringAsFixed(2));

  double get totalBillAmount => _calculateTotal(filteredBillData, false);
  double get totalBillNetAmt => _calculateTotal(filteredBillData, true);

  String get formattedBillTotal =>
      formatWithCommas(totalBillAmount.toStringAsFixed(2));
  String get formattedBillNetTotal =>
      formatWithCommas(totalBillNetAmt.toStringAsFixed(2));

  double get totalLgrAmount => _calculateTotal(filteredLgrData, false);
  double get totalLgrNetAmt => _calculateTotal(filteredLgrData, true);

  String get formattedLgrTotal =>
      formatWithCommas(totalLgrAmount.toStringAsFixed(2));
  String get formattedLgrNetTotal =>
      formatWithCommas(totalLgrNetAmt.toStringAsFixed(2));

  double get totalLgrGrpAmount => _calculateTotal(filteredLgrGrpData, false);
  double get totalLgrGrpNetAmt => _calculateTotal(filteredLgrGrpData, true);

  String get formattedLgrGrpTotal =>
      formatWithCommas(totalLgrGrpAmount.toStringAsFixed(2));
  String get formattedLgrGrpNetTotal =>
      formatWithCommas(totalLgrGrpNetAmt.toStringAsFixed(2));

  double get totalVTAmount => _calculateTotal(filteredVTData, false);
  double get totalVTNetAmt => _calculateTotal(filteredVTData, true);

  String get formattedVTTotal =>
      formatWithCommas(totalVTAmount.toStringAsFixed(2));
  String get formattedVTNetTotal =>
      formatWithCommas(totalVTNetAmt.toStringAsFixed(2));

  double _calculateTotal(List<dynamic> items, bool useNet) {
    double total = 0;
    for (var item in items) {
      if (item is CreditNoteRegisterModel) {
        total +=
            double.tryParse(useNet ? item.grandTotalAmt : item.amount) ?? 0;
      } else if (item is CreditNoteBillModel) {
        total += double.tryParse(useNet ? item.netAmt : item.taxableValue) ?? 0;
      } else if (item is CreditNoteLgrModel) {
        total += double.tryParse(useNet ? item.netAmt : item.taxableValue) ?? 0;
      } else if (item is CreditNoteLgrGrpModel) {
        total += double.tryParse(useNet ? item.netAmt : item.taxableValue) ?? 0;
      } else if (item is CreditNoteVoucherTypeModel) {
        total += double.tryParse(useNet ? item.netAmt : item.taxableValue) ?? 0;
      }
    }
    return total;
  }

  List<CreditNoteRegisterModel> get filteredMonthData {
    if (searchText.isEmpty) return monthData;
    return monthData
        .where(
          (item) =>
              item.month.toLowerCase().contains(searchText.value.toLowerCase()),
        )
        .toList();
  }

  List<CreditNoteBillModel> get filteredBillData {
    List<CreditNoteBillModel> list = billData.toList();
    if (selectedLgrCode.value.isNotEmpty) {
      list = list.where((item) {
        final codeMatch = item.lgrCode == selectedLgrCode.value;
        final nameMatch =
            item.lgrName.toLowerCase().trim() ==
            selectedLgrName.value.toLowerCase().trim();
        return codeMatch || nameMatch;
      }).toList();
    }
    if (searchText.value.trim().isNotEmpty) {
      final query = searchText.value.toLowerCase().trim();
      list = list
          .where(
            (item) =>
                item.lgrName.toLowerCase().contains(query) ||
                item.voucherNo.toLowerCase().contains(query),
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

  List<CreditNoteLgrModel> get filteredLgrData {
    final list = searchText.isEmpty
        ? lgrData.toList()
        : lgrData
              .where(
                (item) => item.lgrName.toLowerCase().contains(
                  searchText.value.toLowerCase(),
                ),
              )
              .toList();
    list.sort(
      (a, b) => a.lgrName.toLowerCase().compareTo(b.lgrName.toLowerCase()),
    );
    return list;
  }

  List<CreditNoteLgrGrpModel> get filteredLgrGrpData {
    final list = searchText.isEmpty
        ? lgrGrpData.toList()
        : lgrGrpData
              .where(
                (item) => item.lgrGrpName.toLowerCase().contains(
                  searchText.value.toLowerCase(),
                ),
              )
              .toList();
    list.sort(
      (a, b) =>
          a.lgrGrpName.toLowerCase().compareTo(b.lgrGrpName.toLowerCase()),
    );
    return list;
  }

  List<CreditNoteVoucherTypeModel> get filteredVTData {
    final list = searchText.isEmpty
        ? vtData.toList()
        : vtData
              .where(
                (item) => item.voucherTypeName.toLowerCase().contains(
                  searchText.value.toLowerCase(),
                ),
              )
              .toList();
    list.sort(
      (a, b) => a.voucherTypeName.toLowerCase().compareTo(
        b.voucherTypeName.toLowerCase(),
      ),
    );
    return list;
  }
}
