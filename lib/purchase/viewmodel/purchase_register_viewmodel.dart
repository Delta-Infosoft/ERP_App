// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// purchase_register_viewmodel.dart — Denim's PurchaseRegisterController, with live data via the repository.

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/purchase/model/purchase_register_model.dart';
import 'package:erp_app/purchase/model/purchase_bill_model.dart';
import 'package:erp_app/purchase/model/purchase_lgr_model.dart';
import 'package:erp_app/sales/model/sales_lgr_grp_model.dart';
import 'package:erp_app/sales/model/sales_voucher_type_model.dart';
import 'package:erp_app/purchase/model/purchase_stock_item_model.dart';
import 'package:erp_app/purchase/model/purchase_stock_category_model.dart';
import 'package:erp_app/purchase/model/purchase_stock_group_model.dart';
import 'package:erp_app/purchase/repository/purchase_register_repository.dart';
import 'package:erp_app/common/utils/client_pagination_mixin.dart';

class PurchaseRegisterViewModel extends GetxController {
  PurchaseRegisterViewModel({PurchaseRegisterRepository? repository})
    : _repository = repository ?? PurchaseRegisterRepository();

  final PurchaseRegisterRepository _repository;

  void _reportError(Object e, StackTrace s, String reason) {
    if (e is! ApiException) {
      AppErrorReporter.report(e, s, reason: reason);
    }
    AppToast.show(
      e is ApiException ? e.message : 'Could not load purchase data.',
      kind: ToastKind.bad,
    );
  }

  var isLoading = true.obs;
  var hasFetched = false.obs;
  var isBillLoading = true.obs;
  var isLgrLoading = false.obs;
  var isLgrGrpLoading = false.obs;
  var isVTLoading = false.obs;
  var isStockItemLoading = true.obs;
  var isStockCategoryLoading = true.obs;
  var isStockGroupLoading = true.obs;
  var monthData = <PurchaseRegisterModel>[].obs;
  var billData = <PurchaseBillModel>[].obs;
  var lgrData = <PurchaseLgrModel>[].obs;
  var lgrGrpData = <SalesLgrGrpModel>[].obs;
  var vtData = <SalesVoucherTypeModel>[].obs;
  var stockItemData = <PurchaseStockItemModel>[].obs;
  var stockCategoryData = <PurchaseStockCategoryModel>[].obs;
  var stockGroupData = <PurchaseStockGroupModel>[].obs;
  var searchText = ''.obs;
  var selectedVTId = ''.obs;
  var selectedVTName = ''.obs;
  var selectedLgrCodes = <String>[].obs;
  var selectedLgrNames = <String>[].obs;
  var selectedLgrCode = ''.obs;
  var selectedLgrName = ''.obs;
  var selectedLgrGrpID = ''.obs;
  var selectedLgrGrpName = ''.obs;

  // Bill Pagination
  final billPagination = ClientPagination<PurchaseBillModel>();

  RxInt get billCurrentPage => billPagination.currentPage;
  RxInt get billPageSize => billPagination.pageSize;
  RxInt get billTotalPages => billPagination.totalPages;
  RxList<PurchaseBillModel> get billPagedItems {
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
  final ledgerPagination = ClientPagination<PurchaseLgrModel>();

  RxInt get ledgerCurrentPage => ledgerPagination.currentPage;
  RxInt get ledgerPageSize => ledgerPagination.pageSize;
  RxInt get ledgerTotalPages => ledgerPagination.totalPages;
  RxList<PurchaseLgrModel> get ledgerPagedItems {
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

  // StockItem Pagination
  final stockItemPagination = ClientPagination<PurchaseStockItemModel>();

  RxInt get stockItemCurrentPage => stockItemPagination.currentPage;
  RxInt get stockItemPageSize => stockItemPagination.pageSize;
  RxInt get stockItemTotalPages => stockItemPagination.totalPages;
  RxList<PurchaseStockItemModel> get stockItemPagedItems {
    if (stockItemPagination.pagedItems.isEmpty &&
        filteredStockItemData.isNotEmpty) {
      stockItemPagination.updatePagedItems(filteredStockItemData);
    }
    return stockItemPagination.pagedItems;
  }

  void goToStockItemPage(int page) =>
      stockItemPagination.goToPage(page, filteredStockItemData);

  void setStockItemPageSize(int size) =>
      stockItemPagination.setPageSize(size, filteredStockItemData);

  void updateStockItemPagedItems({bool resetPage = false}) {
    if (resetPage) {
      stockItemPagination.currentPage.value = 1;
    }
    stockItemPagination.updatePagedItems(filteredStockItemData);
  }

  // StockGroup Pagination
  final stockGroupPagination = ClientPagination<PurchaseStockGroupModel>();

  RxInt get stockGroupCurrentPage => stockGroupPagination.currentPage;
  RxInt get stockGroupPageSize => stockGroupPagination.pageSize;
  RxInt get stockGroupTotalPages => stockGroupPagination.totalPages;
  RxList<PurchaseStockGroupModel> get stockGroupPagedItems {
    if (stockGroupPagination.pagedItems.isEmpty &&
        filteredStockGroupData.isNotEmpty) {
      stockGroupPagination.updatePagedItems(filteredStockGroupData);
    }
    return stockGroupPagination.pagedItems;
  }

  void goToStockGroupPage(int page) =>
      stockGroupPagination.goToPage(page, filteredStockGroupData);

  void setStockGroupPageSize(int size) =>
      stockGroupPagination.setPageSize(size, filteredStockGroupData);

  void updateStockGroupPagedItems({bool resetPage = false}) {
    if (resetPage) {
      stockGroupPagination.currentPage.value = 1;
    }
    stockGroupPagination.updatePagedItems(filteredStockGroupData);
  }

  late Rx<DateTimeRange> selectedDateRange;

  void updateDateRange(DateTimeRange range) {
    if (selectedDateRange.value != range) {
      isStockCategoryLoading.value = true;
      isVTLoading.value = true;
      isLoading.value = true;
      isStockItemLoading.value = true;
      isLgrGrpLoading.value = true;
      isLgrLoading.value = true;
      isBillLoading.value = true;
      isStockGroupLoading.value = true;
      selectedDateRange.value = range;
      billPagination.currentPage.value = 1;
      billPagination.pagedItems.clear();
      ledgerPagination.currentPage.value = 1;
      ledgerPagination.pagedItems.clear();
      stockItemPagination.currentPage.value = 1;
      stockItemPagination.pagedItems.clear();
      stockGroupPagination.currentPage.value = 1;
      stockGroupPagination.pagedItems.clear();
      billData.clear();
      monthData.clear();
      lgrData.clear();
      lgrGrpData.clear();
      vtData.clear();
      stockItemData.clear();
      stockCategoryData.clear();
      stockGroupData.clear();
    }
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
    ever(stockItemData, (_) {
      updateStockItemPagedItems(resetPage: true);
    });
    ever(stockGroupData, (_) {
      updateStockGroupPagedItems(resetPage: true);
    });
    ever(searchText, (_) {
      updateBillPagedItems(resetPage: true);
      updateLedgerPagedItems(resetPage: true);
      updateStockItemPagedItems(resetPage: true);
      updateStockGroupPagedItems(resetPage: true);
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
    ever(selectedLgrGrpID, (_) {
      updateLedgerPagedItems(resetPage: true);
    });
    ever(selectedVTId, (_) {
      updateLedgerPagedItems(resetPage: true);
    });
  }

  String formatDate(DateTime date) {
    return DateFormat(PrefConfig.dateFormat).format(date);
  }

  String get dateRangeText {
    return '${DateFormat(PrefConfig.dateFormat).format(selectedDateRange.value.start)} - ${DateFormat(PrefConfig.dateFormat).format(selectedDateRange.value.end)}';
  }

  /// Fetch month-wise purchase data
  Future<void> fetchMonthData() async {
    try {
      isLoading.value = true;
      hasFetched.value = false;
      monthData.clear();

      final result = await _repository.fetchPurchaseRegister(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
        type: 'Month',
      );

      // Sort by date (parse "Month-Year" format, handling hyphens)
      result.sort((a, b) {
        try {
          String dateStrA = a.month.replaceAll('-', ' ');
          String dateStrB = b.month.replaceAll('-', ' ');
          final dateA = DateFormat('MMMM yyyy').parse(dateStrA);
          final dateB = DateFormat('MMMM yyyy').parse(dateStrB);
          return dateA.compareTo(dateB);
        } catch (e) {
          return 0;
        }
      });

      monthData.value = result;
      hasFetched.value = true;
    } catch (e, s) {
      _reportError(e, s, 'Error fetching purchase month data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch bill-wise purchase data
  Future<void> fetchBillData() async {
    try {
      isBillLoading.value = true;
      billData.clear();

      final result = await _repository.fetchBillData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
        lgrId: selectedLgrCodes.join(','),
        lgrGrpId: selectedLgrGrpID.value,
        voucherTypeId: selectedVTId.value,
      );

      billData.value = result;
      updateBillPagedItems(resetPage: true);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching purchase bill data: $e');
    } finally {
      isBillLoading.value = false;
    }
  }

  /// Fetch ledger-wise purchase data
  Future<void> fetchLgrData({
    String? voucherTypeId,
    String? voucherTypeName,
    String? lgrGrpId,
    String? lgrGrpName,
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
        if (lgrGrpId != null) selectedLgrGrpID.value = lgrGrpId;
        if (lgrGrpName != null) selectedLgrGrpName.value = lgrGrpName;
      }

      if (voucherTypeId != null || voucherTypeName != null) {
        // Clear Ledger Group filter
        selectedLgrGrpID.value = '';
        selectedLgrGrpName.value = '';
        if (voucherTypeId != null) selectedVTId.value = voucherTypeId;
        if (voucherTypeName != null) selectedVTName.value = voucherTypeName;
      }

      isLgrLoading.value = true;
      lgrData.clear();

      final result = await _repository.fetchLedgerData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
        voucherTypeId: selectedVTId.value.isNotEmpty
            ? selectedVTId.value
            : null,
        lgrGrpId: selectedLgrGrpID.value.isNotEmpty
            ? selectedLgrGrpID.value
            : null,
      );

      lgrData.value = result;
      updateLedgerPagedItems(resetPage: true);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching purchase ledger data: $e');
    } finally {
      isLgrLoading.value = false;
    }
  }

  void clearVTFilter() {
    selectedVTId.value = '';
    selectedVTName.value = '';
    fetchLgrData();
  }

  void clearLgrFilter() {
    selectedLgrGrpID.value = '';
    selectedLgrGrpName.value = '';
    fetchLgrData();
  }

  /// Fetch voucher type-wise purchase data
  Future<void> fetchVTData() async {
    try {
      isVTLoading.value = true;
      vtData.clear();

      final result = await _repository.fetchVoucherTypeData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
      );

      vtData.value = result;
    } catch (e, s) {
      _reportError(e, s, 'Error fetching purchase voucher type data: $e');
    } finally {
      isVTLoading.value = false;
    }
  }

  /// Fetch ledger group-wise purchase data
  Future<void> fetchLgrGrpData() async {
    try {
      isLgrGrpLoading.value = true;
      lgrGrpData.clear();

      final result = await _repository.fetchLedgerGroupData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
      );

      lgrGrpData.value = result;
    } catch (e, s) {
      _reportError(e, s, 'Error fetching purchase ledger group data: $e');
    } finally {
      isLgrGrpLoading.value = false;
    }
  }

  /// Fetch stock item-wise purchase data
  Future<void> fetchStockItemData() async {
    try {
      isStockItemLoading.value = true;
      stockItemData.clear();

      final result = await _repository.fetchStockItemData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
      );

      stockItemData.value = result;
    } catch (e, s) {
      _reportError(e, s, 'Error fetching purchase stock item data: $e');
    } finally {
      isStockItemLoading.value = false;
    }
  }

  void clearAllData() {
    monthData.clear();
    billData.clear();
    lgrData.clear();
    lgrGrpData.clear();
    vtData.clear();
    stockItemData.clear();
    stockCategoryData.clear();
    stockGroupData.clear();
    hasFetched.value = false;
  }

  /// Pre-seed month data from an external source (e.g. dashboard controller)
  /// so the Month tab skips its initial fetch.
  void preSeedMonthData(List<PurchaseRegisterModel> data) {
    monthData.value = data;
    hasFetched.value = true;
  }

  /// Calculate total amount (Gross)
  double get totalAmount {
    double total = 0;
    for (var item in filteredMonthData) {
      total += double.tryParse(item.amount) ?? 0;
    }
    return total;
  }

  /// Formatted total (Gross)
  String get formattedTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: totalAmount.toStringAsFixed(2),
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: '0',
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedAmount;
  }

  /// Calculate total net amount
  double get totalNetAmount {
    double total = 0;
    for (var item in filteredMonthData) {
      total += double.tryParse(item.grandTotalAmt) ?? 0;
    }
    return total;
  }

  /// Formatted net total
  String get formattedNetTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: '0',
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: totalNetAmount.toStringAsFixed(2),
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedGrandTotalAmt;
  }

  /// Calculate total bill amount
  double get totalBillAmount {
    double total = 0;
    for (var item in filteredBillData) {
      total += double.tryParse(item.taxableValue) ?? 0;
    }
    return total;
  }

  /// Formatted bill total
  String get formattedBillTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: totalBillAmount.toStringAsFixed(2),
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: '0',
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedAmount;
  }

  double get totalBillNetAmt {
    double total = 0;
    for (var item in filteredBillData) {
      total += double.tryParse(item.netAmt) ?? 0;
    }
    return total;
  }

  String get formattedBillNetTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: '0',
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: totalBillNetAmt.toStringAsFixed(2),
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedGrandTotalAmt;
  }

  double get totalLgrAmount {
    double total = 0;
    for (var item in filteredLgrData) {
      total += double.tryParse(item.taxableValue) ?? 0;
    }
    return total;
  }

  String get formattedLgrTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: totalLgrAmount.toStringAsFixed(2),
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: '0',
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedAmount;
  }

  double get totalLgrNetAmt {
    double total = 0;
    for (var item in filteredLgrData) {
      total += double.tryParse(item.netAmt) ?? 0;
    }
    return total;
  }

  String get formattedLgrNetTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: '0',
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: totalLgrNetAmt.toStringAsFixed(2),
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedGrandTotalAmt;
  }

  List<PurchaseRegisterModel> get filteredMonthData {
    if (searchText.isEmpty) return monthData;
    return monthData
        .where(
          (item) =>
              item.month.toLowerCase().contains(searchText.value.toLowerCase()),
        )
        .toList();
  }

  List<PurchaseBillModel> get filteredBillData {
    List<PurchaseBillModel> list = billData.toList();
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
                item.voucherNo.toLowerCase().contains(query) ||
                item.lgrCode.toLowerCase().contains(query),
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

  List<PurchaseLgrModel> get filteredLgrData {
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

  double get totalLgrGrpAmount {
    double total = 0;
    for (var item in filteredLgrGrpData) {
      total += double.tryParse(item.taxableValue) ?? 0;
    }
    return total;
  }

  String get formattedLgrGrpTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: totalLgrGrpAmount.toStringAsFixed(2),
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: '0',
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedAmount;
  }

  double get totalLgrGrpNetAmt {
    double total = 0;
    for (var item in filteredLgrGrpData) {
      total += double.tryParse(item.netAmt) ?? 0;
    }
    return total;
  }

  String get formattedLgrGrpNetTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: '0',
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: totalLgrGrpNetAmt.toStringAsFixed(2),
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedGrandTotalAmt;
  }

  List<SalesLgrGrpModel> get filteredLgrGrpData {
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

  double get totalVTAmount {
    double total = 0;
    for (var item in filteredVTData) {
      total += double.tryParse(item.taxableValue) ?? 0;
    }
    return total;
  }

  String get formattedVTTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: totalVTAmount.toStringAsFixed(2),
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: '0',
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedAmount;
  }

  double get totalVTNetAmt {
    double total = 0;
    for (var item in filteredVTData) {
      total += double.tryParse(item.netAmt) ?? 0;
    }
    return total;
  }

  String get formattedVTNetTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: '0',
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: totalVTNetAmt.toStringAsFixed(2),
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedGrandTotalAmt;
  }

  List<SalesVoucherTypeModel> get filteredVTData {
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

  double get totalStockItemAmount {
    double total = 0;
    for (var item in filteredStockItemData) {
      total += double.tryParse(item.taxableValue) ?? 0;
    }
    return total;
  }

  String get formattedStockItemTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: totalStockItemAmount.toStringAsFixed(2),
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: '0',
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedAmount;
  }

  double get totalStockItemNetAmt {
    double total = 0;
    final seenParties = <String>{};
    for (var item in filteredStockItemData) {
      final String partyKey = item.lgrId ?? item.lgrName ?? item.netAmt;
      if (!seenParties.contains(partyKey)) {
        seenParties.add(partyKey);
        total += double.tryParse(item.netAmt) ?? 0;
      }
    }
    return total;
  }

  String get formattedStockItemNetTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: '0',
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: totalStockItemNetAmt.toStringAsFixed(2),
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedGrandTotalAmt;
  }

  List<PurchaseStockItemModel> get filteredStockItemData {
    final list = searchText.isEmpty
        ? stockItemData.toList()
        : stockItemData
              .where(
                (item) => item.itemName.toLowerCase().contains(
                  searchText.value.toLowerCase(),
                ),
              )
              .toList();
    list.sort(
      (a, b) => a.itemName.toLowerCase().compareTo(b.itemName.toLowerCase()),
    );
    return list;
  }

  /// Fetch stock category-wise purchase data
  Future<void> fetchStockCategoryData() async {
    try {
      isStockCategoryLoading.value = true;
      stockCategoryData.clear();

      final result = await _repository.fetchStockCategoryData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
      );

      stockCategoryData.value = result;
    } catch (e, s) {
      _reportError(e, s, 'Error fetching purchase stock category data: $e');
    } finally {
      isStockCategoryLoading.value = false;
    }
  }

  /// Fetch stock group-wise purchase data
  Future<void> fetchStockGroupData() async {
    try {
      isStockGroupLoading.value = true;
      stockGroupData.clear();

      final result = await _repository.fetchStockGroupData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
      );

      stockGroupData.value = result;
    } catch (e, s) {
      _reportError(e, s, 'Error fetching purchase stock group data: $e');
    } finally {
      isStockGroupLoading.value = false;
    }
  }

  double get totalStockCategoryAmount {
    double total = 0;
    for (var item in filteredStockCategoryData) {
      total += double.tryParse(item.taxableValue) ?? 0;
    }
    return total;
  }

  String get formattedStockCategoryTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: totalStockCategoryAmount.toStringAsFixed(2),
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: '0',
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedAmount;
  }

  double get totalStockCategoryNetAmt {
    double total = 0;
    final seenParties = <String>{};
    for (var item in filteredStockCategoryData) {
      final String partyKey = item.lgrId ?? item.lgrName ?? item.netAmt;
      if (!seenParties.contains(partyKey)) {
        seenParties.add(partyKey);
        total += double.tryParse(item.netAmt) ?? 0;
      }
    }
    return total;
  }

  String get formattedStockCategoryNetTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: '0',
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: totalStockCategoryNetAmt.toStringAsFixed(2),
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedGrandTotalAmt;
  }

  List<PurchaseStockCategoryModel> get filteredStockCategoryData {
    final list = searchText.isEmpty
        ? stockCategoryData.toList()
        : stockCategoryData
              .where(
                (item) => item.mainGroup.toLowerCase().contains(
                  searchText.value.toLowerCase(),
                ),
              )
              .toList();
    list.sort(
      (a, b) => a.mainGroup.toLowerCase().compareTo(b.mainGroup.toLowerCase()),
    );
    return list;
  }

  double get totalStockGroupAmount {
    double total = 0;
    for (var item in filteredStockGroupData) {
      total += double.tryParse(item.taxableValue) ?? 0;
    }
    return total;
  }

  String get formattedStockGroupTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: totalStockGroupAmount.toStringAsFixed(2),
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: '0',
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedAmount;
  }

  double get totalStockGroupNetAmt {
    double total = 0;
    final seenParties = <String>{};
    for (var item in filteredStockGroupData) {
      final String partyKey = item.lgrId ?? item.lgrName ?? item.netAmt;
      if (!seenParties.contains(partyKey)) {
        seenParties.add(partyKey);
        total += double.tryParse(item.netAmt) ?? 0;
      }
    }
    return total;
  }

  String get formattedStockGroupNetTotal {
    return PurchaseRegisterModel(
      month: '',
      crAmount: '0',
      drAmount: '0',
      amount: '0',
      cgstAmt: '0',
      sgstAmt: '0',
      igstAmt: '0',
      tcsAmt: '0',
      grandTotalAmt: totalStockGroupNetAmt.toStringAsFixed(2),
      tdsAmt: '0',
      monthNo: '',
      monthFromDt: '',
      monthToDt: '',
    ).formattedGrandTotalAmt;
  }

  List<PurchaseStockGroupModel> get filteredStockGroupData {
    final list = searchText.isEmpty
        ? stockGroupData.toList()
        : stockGroupData
              .where(
                (item) => item.subGroup.toLowerCase().contains(
                  searchText.value.toLowerCase(),
                ),
              )
              .toList();
    list.sort(
      (a, b) => a.subGroup.toLowerCase().compareTo(b.subGroup.toLowerCase()),
    );
    return list;
  }
}
