// ignore_for_file: dead_code, dead_null_aware_expression
// sales_register_viewmodel.dart — Denim's SalesRegisterController (static data via the repository).

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/common/utils/client_pagination_mixin.dart';
import 'package:erp_app/sales/model/sales_register_model.dart';
import 'package:erp_app/sales/model/sales_bill_model.dart';
import 'package:erp_app/sales/model/sales_lgr_model.dart';
import 'package:erp_app/sales/model/sales_lgr_grp_model.dart';
import 'package:erp_app/sales/model/sales_voucher_type_model.dart';
import 'package:erp_app/sales/model/sales_stock_item_model.dart';
import 'package:erp_app/sales/model/sales_stock_category_model.dart';
import 'package:erp_app/sales/model/sales_stock_group_model.dart';
import 'package:erp_app/sales/repository/sales_register_repository.dart';

class SalesRegisterViewModel extends GetxController {
  SalesRegisterViewModel({SalesRegisterRepository? repository})
    : _repository = repository ?? SalesRegisterRepository();

  final SalesRegisterRepository _repository;

  void _reportError(Object e, StackTrace s, String reason) {
    if (e is! ApiException) {
      AppErrorReporter.report(e, s, reason: reason);
    }
    AppToast.show(
      e is ApiException ? e.message : 'Could not load sales data.',
      kind: ToastKind.bad,
    );
  }

  var isLoading = true.obs;
  var hasFetched = false.obs;
  var isBillLoading = true.obs;
  var monthData = <SalesRegisterModel>[].obs;
  var billData = <SalesBillModel>[].obs;
  var lgrData = <SalesLgrModel>[].obs;
  var lgrGrpData = <SalesLgrGrpModel>[].obs;
  var vtData = <SalesVoucherTypeModel>[].obs;
  var stockItemData = <SalesStockItemModel>[].obs;
  var stockCategoryData = <SalesStockCategoryModel>[].obs;
  var stockGroupData = <SalesStockGroupModel>[].obs;
  var searchText = ''.obs;
  var isLgrLoading = false.obs;
  var isLgrGrpLoading = false.obs;
  var isVTLoading = false.obs;
  var isStockItemLoading = true.obs;
  var isStockCategoryLoading = true.obs;
  var isStockGroupLoading = true.obs;
  var selectedLgrGrpID = ''.obs;
  var selectedLgrGrpName = ''.obs;
  var selectedVTId = ''.obs;
  var selectedVTName = ''.obs;
  var selectedLgrCodes = <String>[].obs;
  var selectedLgrNames = <String>[].obs;
  var selectedLgrCode = ''.obs;
  var selectedLgrName = ''.obs;
  var maxGraphValue = 0.0.obs;

  // Bill Pagination
  final billPagination = ClientPagination<SalesBillModel>();

  RxInt get billCurrentPage => billPagination.currentPage;
  RxInt get billPageSize => billPagination.pageSize;
  RxInt get billTotalPages => billPagination.totalPages;
  RxList<SalesBillModel> get billPagedItems {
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
  final ledgerPagination = ClientPagination<SalesLgrModel>();

  RxInt get ledgerCurrentPage => ledgerPagination.currentPage;
  RxInt get ledgerPageSize => ledgerPagination.pageSize;
  RxInt get ledgerTotalPages => ledgerPagination.totalPages;
  RxList<SalesLgrModel> get ledgerPagedItems {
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

  // Stock Item Pagination
  final stockItemPagination = ClientPagination<SalesStockItemModel>();

  RxInt get stockItemCurrentPage => stockItemPagination.currentPage;
  RxInt get stockItemPageSize => stockItemPagination.pageSize;
  RxInt get stockItemTotalPages => stockItemPagination.totalPages;
  RxList<SalesStockItemModel> get stockItemPagedItems {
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

  // Stock Group Pagination
  final stockGroupPagination = ClientPagination<SalesStockGroupModel>();

  RxInt get stockGroupCurrentPage => stockGroupPagination.currentPage;
  RxInt get stockGroupPageSize => stockGroupPagination.pageSize;
  RxInt get stockGroupTotalPages => stockGroupPagination.totalPages;
  RxList<SalesStockGroupModel> get stockGroupPagedItems {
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

  // Default date range: current financial year (reactive so graph rebuilds on filter change)
  late Rx<DateTimeRange> selectedDateRange;

  void updateDateRange(DateTimeRange range) {
    if (selectedDateRange.value != range) {
      selectedDateRange.value = range;
      billPagination.currentPage.value = 1;

      isLoading.value = true;
      isBillLoading.value = true;
      isLgrLoading.value = true;
      isLgrGrpLoading.value = true;
      isVTLoading.value = true;
      isStockItemLoading.value = true;
      isStockCategoryLoading.value = true;
      isStockGroupLoading.value = true;

      billData.clear();
      billPagination.pagedItems.clear();
      ledgerPagination.currentPage.value = 1;
      ledgerPagination.pagedItems.clear();
      stockItemPagination.currentPage.value = 1;
      stockItemPagination.pagedItems.clear();
      stockGroupPagination.currentPage.value = 1;
      stockGroupPagination.pagedItems.clear();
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
    // Current financial year: Apr 1 of fyYear → Mar 31 of fyYear+1
    // e.g. May 2026 → fyYear=2026 → Apr 1 2026 to Mar 31 2027
    int fyYear = now.month >= 4 ? now.year : now.year - 1;
    selectedDateRange = DateTimeRange(
      start: DateTime(fyYear, 4, 1),
      end: DateTime.now(),
    ).obs;
    ever(selectedLgrCodes, (_) {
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

  /// Fetch graph data (month-wise, day-wise, etc.)
  Future<void> fetchGraphData({String type = 'Month'}) async {
    try {
      isLoading.value = true;
      hasFetched.value = false;
      monthData.clear();

      final result = await _repository.fetchSalesRegister(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
        type: type,
      );

      // Optimized Sort logic: Parse once, then sort
      if (type == 'Month') {
        final Map<SalesRegisterModel, DateTime> dateMap = {};
        for (var item in result) {
          try {
            dateMap[item] = DateFormat('MMMM-yyyy').parse(item.month);
          } catch (e) {
            dateMap[item] = DateTime(1900); // Fallback
          }
        }
        result.sort((a, b) => dateMap[a]!.compareTo(dateMap[b]!));
      } else if (type == 'Day') {
        final Map<SalesRegisterModel, DateTime> dateMap = {};
        for (var item in result) {
          try {
            // "30-Mar-2026"
            dateMap[item] = DateFormat('dd-MMM-yyyy').parse(item.month);
          } catch (e) {
            dateMap[item] = DateTime(1900); // Fallback
          }
        }
        result.sort((a, b) => dateMap[a]!.compareTo(dateMap[b]!));
      }

      // Calculate max value for graph scaling once
      double max = 0;
      for (var item in result) {
        double val = double.tryParse(item.amount) ?? 0;
        double netVal = double.tryParse(item.grandTotalAmt) ?? 0;
        if (val > max) max = val;
        if (netVal > max) max = netVal;
      }
      maxGraphValue.value = max;

      monthData.value = result;
      hasFetched.value = true;
      isLoading.value = false;
    } catch (e, s) {
      _reportError(e, s, 'Error fetching graph data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch bill-wise sales data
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
      _reportError(e, s, 'Error fetching bill data: $e');
    } finally {
      isBillLoading.value = false;
    }
  }

  /// Fetch ledger-wise sales data
  Future<void> fetchLgrData({
    String? lgrGrpId,
    String? lgrGrpName,
    String? voucherTypeId,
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
        lgrGrpId: selectedLgrGrpID.value.isNotEmpty
            ? selectedLgrGrpID.value
            : null,
        voucherTypeId: selectedVTId.value.isNotEmpty
            ? selectedVTId.value
            : null,
      );

      lgrData.value = result;
      updateLedgerPagedItems(resetPage: true);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching ledger data: $e');
    } finally {
      isLgrLoading.value = false;
    }
  }

  void clearLgrFilter() {
    selectedLgrGrpID.value = '';
    selectedLgrGrpName.value = '';
    fetchLgrData();
  }

  void clearVTFilter() {
    selectedVTId.value = '';
    selectedVTName.value = '';
    fetchLgrData();
  }

  /// Fetch ledger group-wise sales data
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
      _reportError(e, s, 'Error fetching ledger group data: $e');
    } finally {
      isLgrGrpLoading.value = false;
    }
  }

  /// Fetch voucher type-wise sales data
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
      _reportError(e, s, 'Error fetching voucher type data: $e');
    } finally {
      isVTLoading.value = false;
    }
  }

  /// Fetch stock item-wise sales data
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
      _reportError(e, s, 'Error fetching stock item data: $e');
    } finally {
      isStockItemLoading.value = false;
    }
  }

  /// Fetch stock category-wise sales data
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
      _reportError(e, s, 'Error fetching stock category data: $e');
    } finally {
      isStockCategoryLoading.value = false;
    }
  }

  /// Fetch stock group-wise sales data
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
      _reportError(e, s, 'Error fetching stock group data: $e');
    } finally {
      isStockGroupLoading.value = false;
    }
  }

  /// Pre-seed month data from an external source (e.g. dashboard controller)
  /// so the Month / Summary tabs skip their initial fetch.
  void preSeedMonthData(List<SalesRegisterModel> data) {
    monthData.value = data;
    hasFetched.value = true;
    isLoading.value = false;

    // Recalculate max graph value
    double max = 0;
    for (var item in data) {
      double val = double.tryParse(item.amount) ?? 0;
      double netVal = double.tryParse(item.grandTotalAmt) ?? 0;
      if (val > max) max = val;
      if (netVal > max) max = netVal;
    }
    maxGraphValue.value = max;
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
    return SalesRegisterModel(
      month: '',
      amount: totalAmount.toStringAsFixed(2),
      grandTotalAmt: '0',
    ).formattedAmount;
  }

  /// Calculate total net amount for month
  double get totalNetAmount {
    double total = 0;
    for (var item in filteredMonthData) {
      total += double.tryParse(item.grandTotalAmt) ?? 0;
    }
    return total;
  }

  /// Formatted net total for month
  String get formattedNetTotal {
    return SalesRegisterModel(
      month: '',
      amount: '0',
      grandTotalAmt: totalNetAmount.toStringAsFixed(2),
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
    return SalesRegisterModel(
      month: '',
      amount: totalBillAmount.toStringAsFixed(2),
      grandTotalAmt: '0',
    ).formattedAmount;
  }

  /// Calculate total bill net amount
  double get totalBillNetAmt {
    double total = 0;
    for (var item in filteredBillData) {
      total += double.tryParse(item.netAmt) ?? 0;
    }
    return total;
  }

  /// Formatted bill net total
  String get formattedBillNetTotal {
    return SalesRegisterModel(
      month: '',
      amount: '0',
      grandTotalAmt: totalBillNetAmt.toStringAsFixed(2),
    ).formattedGrandTotalAmt;
  }

  List<SalesRegisterModel> get filteredMonthData {
    if (searchText.isEmpty) return monthData;
    return monthData
        .where(
          (item) =>
              item.month.toLowerCase().contains(searchText.value.toLowerCase()),
        )
        .toList();
  }

  List<SalesBillModel> get filteredBillData {
    List<SalesBillModel> list = billData.toList();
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

  double get totalLgrAmount {
    double total = 0;
    for (var item in filteredLgrData) {
      total += double.tryParse(item.taxableValue) ?? 0;
    }
    return total;
  }

  String get formattedLgrTotal {
    return SalesRegisterModel(
      month: '',
      amount: totalLgrAmount.toStringAsFixed(2),
      grandTotalAmt: '0',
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
    return SalesRegisterModel(
      month: '',
      amount: '0',
      grandTotalAmt: totalLgrNetAmt.toStringAsFixed(2),
    ).formattedGrandTotalAmt;
  }

  List<SalesLgrModel> get filteredLgrData {
    final list = searchText.isEmpty
        ? lgrData.toList()
        : lgrData
              .where(
                (item) =>
                    item.lgrName.toLowerCase().contains(
                      searchText.value.toLowerCase(),
                    ) ||
                    item.lgrCode.toLowerCase().contains(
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
    return SalesRegisterModel(
      month: '',
      amount: totalLgrGrpAmount.toStringAsFixed(2),
      grandTotalAmt: '0',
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
    return SalesRegisterModel(
      month: '',
      amount: '0',
      grandTotalAmt: totalLgrGrpNetAmt.toStringAsFixed(2),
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
    return SalesRegisterModel(
      month: '',
      amount: totalVTAmount.toStringAsFixed(2),
      grandTotalAmt: '0',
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
    return SalesRegisterModel(
      month: '',
      amount: '0',
      grandTotalAmt: totalVTNetAmt.toStringAsFixed(2),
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
    return SalesRegisterModel(
      month: '',
      amount: totalStockItemAmount.toStringAsFixed(2),
      grandTotalAmt: '0',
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
    return SalesRegisterModel(
      month: '',
      amount: '0',
      grandTotalAmt: totalStockItemNetAmt.toStringAsFixed(2),
    ).formattedGrandTotalAmt;
  }

  List<SalesStockItemModel> get filteredStockItemData {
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

  double get totalStockCategoryAmount {
    double total = 0;
    for (var item in filteredStockCategoryData) {
      total += double.tryParse(item.taxableValue) ?? 0;
    }
    return total;
  }

  String get formattedStockCategoryTotal {
    return SalesRegisterModel(
      month: '',
      amount: totalStockCategoryAmount.toStringAsFixed(2),
      grandTotalAmt: '0',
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
    return SalesRegisterModel(
      month: '',
      amount: '0',
      grandTotalAmt: totalStockCategoryNetAmt.toStringAsFixed(2),
    ).formattedGrandTotalAmt;
  }

  List<SalesStockCategoryModel> get filteredStockCategoryData {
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
    return SalesRegisterModel(
      month: '',
      amount: totalStockGroupAmount.toStringAsFixed(2),
      grandTotalAmt: '0',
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
    return SalesRegisterModel(
      month: '',
      amount: '0',
      grandTotalAmt: totalStockGroupNetAmt.toStringAsFixed(2),
    ).formattedGrandTotalAmt;
  }

  List<SalesStockGroupModel> get filteredStockGroupData {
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
