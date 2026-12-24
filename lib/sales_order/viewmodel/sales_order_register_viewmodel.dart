// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// sales_order_register_viewmodel.dart — Denim's SalesOrderRegisterController (live data via the repository).

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:erp_app/sales/model/sales_register_model.dart';
import 'package:erp_app/sales/model/sales_bill_model.dart';
import 'package:erp_app/sales/model/sales_lgr_model.dart';
import 'package:erp_app/sales/model/sales_voucher_type_model.dart';
import 'package:erp_app/sales/model/sales_lgr_grp_model.dart';
import 'package:erp_app/sales/model/sales_stock_item_model.dart';
import 'package:erp_app/sales/model/sales_stock_group_model.dart';
import 'package:erp_app/sales/model/sales_stock_category_model.dart';
import 'package:erp_app/sales_order/repository/sales_order_register_repository.dart';
import 'package:erp_app/common/utils/client_pagination_mixin.dart';

class SalesOrderRegisterViewModel extends GetxController {
  SalesOrderRegisterViewModel({SalesOrderRegisterRepository? repository})
    : _repository = repository ?? SalesOrderRegisterRepository();

  final SalesOrderRegisterRepository _repository;

  void _reportError(Object e, StackTrace s, String reason) {
    if (e is! ApiException) {
      AppErrorReporter.report(e, s, reason: reason);
    }
    AppToast.show(
      e is ApiException ? e.message : 'Could not load the orders.',
      kind: ToastKind.bad,
    );
  }

  var isLoading = true.obs;
  var hasFetched = false.obs;
  var isBillLoading = true.obs;
  var isMonthLoading = true.obs;
  var isLgrLoading = false.obs;
  var isLgrGrpLoading = false.obs;
  var isVTLoading = false.obs;
  var isStockItemLoading = true.obs;
  var isStockGrpLoading = true.obs;
  var isStockCatLoading = true.obs;

  var monthData = <SalesRegisterModel>[].obs;
  var billData = <SalesBillModel>[].obs;
  var lgrData = <SalesLgrModel>[].obs;
  var lgrGrpData = <SalesLgrGrpModel>[].obs;
  var vtData = <SalesVoucherTypeModel>[].obs;
  var stockItemData = <SalesStockItemModel>[].obs;
  var stockGrpData = <SalesStockGroupModel>[].obs;
  var stockCatData = <SalesStockCategoryModel>[].obs;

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

  // StockItem Pagination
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

  // StockGroup Pagination
  final stockGroupPagination = ClientPagination<SalesStockGroupModel>();

  RxInt get stockGroupCurrentPage => stockGroupPagination.currentPage;
  RxInt get stockGroupPageSize => stockGroupPagination.pageSize;
  RxInt get stockGroupTotalPages => stockGroupPagination.totalPages;
  RxList<SalesStockGroupModel> get stockGroupPagedItems {
    if (stockGroupPagination.pagedItems.isEmpty &&
        filteredStockGrpData.isNotEmpty) {
      stockGroupPagination.updatePagedItems(filteredStockGrpData);
    }
    return stockGroupPagination.pagedItems;
  }

  void goToStockGroupPage(int page) =>
      stockGroupPagination.goToPage(page, filteredStockGrpData);

  void setStockGroupPageSize(int size) =>
      stockGroupPagination.setPageSize(size, filteredStockGrpData);

  void updateStockGroupPagedItems({bool resetPage = false}) {
    if (resetPage) {
      stockGroupPagination.currentPage.value = 1;
    }
    stockGroupPagination.updatePagedItems(filteredStockGrpData);
  }

  late Rx<DateTimeRange> selectedDateRange;
  bool _isInitialized = false;

  void updateDateRange(DateTimeRange range) {
    if (!_isInitialized) {
      isMonthLoading.value = true;
      isVTLoading.value = true;
      isLoading.value = true;
      isStockItemLoading.value = true;
      isLgrGrpLoading.value = true;
      isLgrLoading.value = true;
      isBillLoading.value = true;
      isStockGrpLoading.value = true;
      isStockCatLoading.value = true;
      selectedDateRange = range.obs;
      _isInitialized = true;
    } else {
      if (selectedDateRange.value != range) {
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
        stockGrpData.clear();
        stockCatData.clear();
      }
    }
  }

  void preSeedMonthData(List<SalesRegisterModel> data) {
    monthData.value = data;
    hasFetched.value = true;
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
      // Clearing an empty filter must not ask for orders nobody is looking at.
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
    ever(stockGrpData, (_) {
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

  Future<void> fetchMonthData() async {
    try {
      isMonthLoading.value = true;
      monthData.clear();

      final result = await _repository.fetchMonthData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
        userId: PrefConfig.userId,
      );

      // Sorting month data chronologically
      final Map<SalesRegisterModel, DateTime> dateMap = {};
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

      monthData.assignAll(result);
      hasFetched.value = true;
    } catch (e, s) {
      _reportError(e, s, 'Error fetching SO month data: $e');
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
        userId: PrefConfig.userId,
        lgrId: selectedLgrCodes.join('\n'),
        lgrGrpId: selectedLgrGrpId.value,
        voucherTypeId: selectedVTId.value,
      );
      billData.assignAll(result);
      updateBillPagedItems(resetPage: true);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching SO bill data: $e');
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
        userId: PrefConfig.userId,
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
      _reportError(e, s, 'Error fetching SO ledger data: $e');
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
        userId: PrefConfig.userId,
      );
      lgrGrpData.assignAll(result);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching SO ledger group data: $e');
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
        userId: PrefConfig.userId,
      );
      vtData.assignAll(result);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching SO voucher type data: $e');
    } finally {
      isVTLoading.value = false;
    }
  }

  Future<void> fetchStockItemData() async {
    try {
      isStockItemLoading.value = true;
      stockItemData.clear();
      final result = await _repository.fetchStockItemData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
        userId: PrefConfig.userId,
      );
      stockItemData.assignAll(result);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching SO stock item data: $e');
    } finally {
      isStockItemLoading.value = false;
    }
  }

  Future<void> fetchStockGrpData() async {
    try {
      isStockGrpLoading.value = true;
      stockGrpData.clear();
      final result = await _repository.fetchStockGroupData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
        userId: PrefConfig.userId,
      );
      stockGrpData.assignAll(result);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching SO stock group data: $e');
    } finally {
      isStockGrpLoading.value = false;
    }
  }

  Future<void> fetchStockCatData() async {
    try {
      isStockCatLoading.value = true;
      stockCatData.clear();
      final result = await _repository.fetchStockCategoryData(
        fromDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.start),
        toDt: DateFormat('dd-MMM-yyyy').format(selectedDateRange.value.end),
        userId: PrefConfig.userId,
      );
      stockCatData.assignAll(result);
    } catch (e, s) {
      _reportError(e, s, 'Error fetching SO stock category data: $e');
    } finally {
      isStockCatLoading.value = false;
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

  double get totalStockItemAmount =>
      _calculateTotal(filteredStockItemData, false);
  double get totalStockItemNetAmt =>
      _calculateTotal(filteredStockItemData, true);

  String get formattedStockItemTotal =>
      formatWithCommas(totalStockItemAmount.toStringAsFixed(2));
  String get formattedStockItemNetTotal =>
      formatWithCommas(totalStockItemNetAmt.toStringAsFixed(2));

  double get totalStockGrpAmount =>
      _calculateTotal(filteredStockGrpData, false);
  double get totalStockGrpNetAmt => _calculateTotal(filteredStockGrpData, true);

  String get formattedStockGrpTotal =>
      formatWithCommas(totalStockGrpAmount.toStringAsFixed(2));
  String get formattedStockGrpNetTotal =>
      formatWithCommas(totalStockGrpNetAmt.toStringAsFixed(2));

  double get totalStockCatAmount =>
      _calculateTotal(filteredStockCatData, false);
  double get totalStockCatNetAmt => _calculateTotal(filteredStockCatData, true);

  String get formattedStockCatTotal =>
      formatWithCommas(totalStockCatAmount.toStringAsFixed(2));
  String get formattedStockCatNetTotal =>
      formatWithCommas(totalStockCatNetAmt.toStringAsFixed(2));

  double _calculateTotal(List<dynamic> items, bool useNet) {
    double total = 0;
    for (var item in items) {
      if (item is SalesRegisterModel) {
        total +=
            double.tryParse(useNet ? item.grandTotalAmt : item.amount) ?? 0;
      } else if (item is SalesBillModel) {
        total += double.tryParse(useNet ? item.netAmt : item.taxableValue) ?? 0;
      } else if (item is SalesLgrModel) {
        total += double.tryParse(useNet ? item.netAmt : item.taxableValue) ?? 0;
      } else if (item is SalesLgrGrpModel) {
        total += double.tryParse(useNet ? item.netAmt : item.taxableValue) ?? 0;
      } else if (item is SalesVoucherTypeModel) {
        total += double.tryParse(useNet ? item.netAmt : item.taxableValue) ?? 0;
      } else if (item is SalesStockItemModel) {
        total += double.tryParse(useNet ? item.netAmt : item.taxableValue) ?? 0;
      } else if (item is SalesStockGroupModel) {
        total += double.tryParse(useNet ? item.netAmt : item.taxableValue) ?? 0;
      } else if (item is SalesStockCategoryModel) {
        total += double.tryParse(useNet ? item.netAmt : item.taxableValue) ?? 0;
      }
    }
    return total;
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

  List<SalesLgrModel> get filteredLgrData {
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

  List<SalesStockGroupModel> get filteredStockGrpData {
    final list = searchText.isEmpty
        ? stockGrpData.toList()
        : stockGrpData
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

  List<SalesStockCategoryModel> get filteredStockCatData {
    final list = searchText.isEmpty
        ? stockCatData.toList()
        : stockCatData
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
}
