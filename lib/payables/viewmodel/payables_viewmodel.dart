// payables_viewmodel.dart — Denim's PayablesController (static data via the repository).

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/payables/repository/payables_repository.dart';

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:erp_app/receivables/model/receivables_model.dart';
import 'package:erp_app/receivables/model/customer_model.dart';

class PayablesViewModel extends GetxController {
  PayablesViewModel({PayablesRepository? repository})
    : _repository = repository ?? PayablesRepository();

  final PayablesRepository _repository;
  var isLoading = true.obs;
  var payablesList = <ReceivableResult>[].obs;
  var filteredList = <ReceivableResult>[].obs;
  var totalOutstanding = 0.0.obs;

  // Pagination
  var currentPage = 1.obs;
  var pageSize = 10.obs;
  var totalPages = 1.obs;
  var pagedItems = <ReceivableResult>[].obs;

  var selectedAgingFilter = "All".obs;
  var searchQuery = "".obs;

  var vendorList = <CustomerResult>[].obs;
  var isVendorListLoading = true.obs;
  var selectedVendorName = "All".obs;
  var selectedVendorId = "All".obs;

  // Selected API parameters
  var selectedFromNo = RxnString();
  var selectedToNo = RxnString();
  var selectedFromDate = RxnString();
  var selectedToDate = RxnString();

  // Dynamic totals for aging buckets
  var dueTodayTotal = 0.0.obs;
  var range0to30Total = 0.0.obs;
  var range31to60Total = 0.0.obs;
  var range61to90Total = 0.0.obs;
  var range91to120Total = 0.0.obs;
  var over120Total = 0.0.obs;

  var isPreSeeded = false;

  @override
  void onInit() {
    super.onInit();
    fetchVendors();
  }

  void updateDateRange(DateTimeRange range) {
    isLoading.value = true;
    selectedFromDate.value = range.start.toIso8601String();
    selectedToDate.value = range.end.toIso8601String();
  }

  void preSeedData(List<ReceivableResult> data) {
    isPreSeeded = true;
    payablesList.value = data;
    applyFilters();
    calculateTotals();
  }

  /// The open bills of the party on a card. Null when they could not be loaded.
  Future<List<ReceivableResult>?> billsOf(ReceivableResult party) async {
    final shown = [
      for (final item in payablesList)
        if (item.partyName == party.partyName) item,
    ];
    final id = party.partyId ?? '';
    // Already bills (a party is chosen, or the data was handed to the screen).
    if (id.isEmpty || selectedVendorId.value != "All" || isPreSeeded) {
      return shown;
    }
    try {
      isLoading.value = true;
      final model = await _repository.getPayables(
        partyId: id,
        partyName: party.partyName ?? '',
      );
      final bills = model.result ?? [];
      return bills.isEmpty ? shown : bills;
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Party bills: $e');
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not load the bills.',
        kind: ToastKind.bad,
      );
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchPayables() async {
    try {
      isLoading.value = true;
      ReceivablesModel model = await _repository.getPayables(
        partyId: selectedVendorId.value != "All"
            ? selectedVendorId.value
            : null,
        partyName: selectedVendorName.value != "All"
            ? selectedVendorName.value
            : '',
      );
      payablesList.value = model.result ?? [];
      applyFilters();
      calculateTotals();
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: "Fetch error: $e");
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not load payables.',
        kind: ToastKind.bad,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchVendors() async {
    try {
      final response = await _repository.getParties();
      if (response.status == "200") {
        vendorList.value = response.result ?? [];
      }
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: "Error fetching vendors: $e");
      }
    } finally {
      isVendorListLoading.value = false;
    }
  }

  void onVendorSelected(String? value) {
    if (value == null) return;
    selectedVendorName.value = value;
    if (value == "All") {
      selectedVendorId.value = "All";
    } else {
      final vendor = vendorList.firstWhereOrNull((c) => c.name == value);
      selectedVendorId.value = vendor?.lgrId ?? "";
    }
    fetchPayables();
  }

  void calculateTotals() {
    if (payablesList.isEmpty) {
      dueTodayTotal.value = 0;
      range0to30Total.value = 0;
      range31to60Total.value = 0;
      range61to90Total.value = 0;
      range91to120Total.value = 0;
      over120Total.value = 0;
      return;
    }

    // Always calculate all bucket totals locally from the full list!
    dueTodayTotal.value = _calculateBucketTotalLocal("Due Today");
    range0to30Total.value = _calculateBucketTotalLocal("0-30");
    range31to60Total.value = _calculateBucketTotalLocal("31-60");
    range61to90Total.value = _calculateBucketTotalLocal("61-90");
    range91to120Total.value = _calculateBucketTotalLocal("91-120");
    over120Total.value = _calculateBucketTotalLocal(">120");
  }

  /// "Due Today" counts only what falls due today.
  Iterable<ReceivableResult> _itemsFor(String filter) => filter == "Due Today"
      ? [
          for (final item in payablesList)
            if (item.dueTodayAmt != 0) item.asDueToday(),
        ]
      : payablesList;

  double _calculateBucketTotalLocal(String filter) {
    final List<ReceivableResult> bucketItems = _itemsFor(filter).where((item) {
      if (filter == "Due Today") return true;
      final d = int.tryParse(item.ageDays ?? item.dueDays ?? '');
      if (d == null) return false;
      if (filter == "0-30") {
        return d <= 30;
      } else if (filter == "31-60") {
        return d >= 31 && d <= 60;
      } else if (filter == "61-90") {
        return d >= 61 && d <= 90;
      } else if (filter == "91-120") {
        return d >= 91 && d <= 120;
      } else if (filter == ">120") {
        return d > 120;
      }
      return false;
    }).toList();

    double total = 0;
    final Map<String, ReceivableResult> uniqueParties = {};
    // Track which parties we have already recorded an unapplied amount for.
    // We take only the FIRST unapplied amount per party (same as MAX(UnAppLiedAmt) GROUP BY party in SQL).
    final Set<String> seenPartyUnapplied = {};
    for (var item in bucketItems) {
      final name = item.partyName ?? "Unknown Party";
      // Signed: an advance counts against the total, as the server has it.
      final double pendingVal = item.pendingAmt ?? 0.0;

      if (uniqueParties.containsKey(name)) {
        var existing = uniqueParties[name]!;
        existing.pendingAmt = (existing.pendingAmt ?? 0) + pendingVal;
        // Only add the unapplied amount once per party (use the first occurrence).
        if (!seenPartyUnapplied.contains(name)) {
          seenPartyUnapplied.add(name);
          existing.unAppliedAmt =
              (existing.unAppliedAmt ?? 0.0) + (item.unAppliedAmt ?? 0.0);
        }
      } else {
        uniqueParties[name] = ReceivableResult(
          partyName: item.partyName,
          pendingAmt: pendingVal,
          unAppliedAmt: item.unAppliedAmt,
        );
        seenPartyUnapplied.add(name);
      }
    }

    double totalRawPending = 0.0;
    double totalRawUnapplied = 0.0;
    for (var item in bucketItems) {
      totalRawPending += (item.pendingAmt ?? 0.0);
      totalRawUnapplied += (item.unAppliedAmt ?? 0.0);
    }

    double totalGroupedPending = 0.0;
    double totalGroupedUnapplied = 0.0;
    for (var party in uniqueParties.values) {
      total += party.outstandingAmt;
      totalGroupedPending += (party.pendingAmt ?? 0.0);
      totalGroupedUnapplied += (party.unAppliedAmt ?? 0.0);
    }

    debugPrint("--- Bucket Total ($filter) Calculation Debug ---");
    debugPrint("Bucket items count: ${bucketItems.length}");
    debugPrint("Raw Pending Sum: $totalRawPending");
    debugPrint("Raw Unapplied Sum: $totalRawUnapplied");
    debugPrint("Grouped Pending Sum: $totalGroupedPending");
    debugPrint("Grouped Unapplied Sum: $totalGroupedUnapplied");
    debugPrint("Final calculated total outstanding: $total");
    debugPrint("-----------------------------------------------");
    return total;
  }

  void applyFilters() {
    var list = _itemsFor(selectedAgingFilter.value).where((item) {
      final name = item.partyName ?? "";
      bool matchesSearch = name.toLowerCase().contains(
        searchQuery.value.toLowerCase(),
      );
      if (!matchesSearch) return false;

      // Filter locally by aging bucket!
      final filter = selectedAgingFilter.value;
      if (filter == "All" || filter == "Due Today") return true;

      final d = int.tryParse(item.ageDays ?? item.dueDays ?? '');
      if (d == null) return false;

      if (filter == "0-30") {
        return d <= 30;
      } else if (filter == "31-60") {
        return d >= 31 && d <= 60;
      } else if (filter == "61-90") {
        return d >= 61 && d <= 90;
      } else if (filter == "91-120") {
        return d >= 91 && d <= 120;
      } else if (filter == ">120") {
        return d > 120;
      }
      return false;
    }).toList();

    // Group by Party Name and sum totals.
    // For UnApplied Amount: take only the FIRST occurrence per party
    // (matches the web report's "Party Wise Total" logic: MAX(UnAppLiedAmt) GROUP BY party).
    Map<String, ReceivableResult> grouped = {};
    final Set<String> seenPartyUnapplied = {};
    for (var item in list) {
      final name = item.partyName ?? "Unknown Party";
      // Signed: an advance counts against the total, as the server has it.
      final double pendingVal = item.pendingAmt ?? 0.0;

      if (grouped.containsKey(name)) {
        var existing = grouped[name]!;
        existing.pendingAmt = (existing.pendingAmt ?? 0) + pendingVal;
        existing.billAmount =
            (existing.billAmount ?? 0) + (item.billAmount ?? 0);
        existing.invoiceNo = "";
        // Only add the unapplied amount once per party (use the first occurrence).
        if (!seenPartyUnapplied.contains(name)) {
          seenPartyUnapplied.add(name);
          existing.unAppliedAmt =
              (existing.unAppliedAmt ?? 0.0) + (item.unAppliedAmt ?? 0.0);
        }
      } else {
        grouped[name] = ReceivableResult(
          partyId: item.partyId,
          partyName: item.partyName,
          type: item.type,
          invoiceNo: item.invoiceNo,
          invoiceDate: item.invoiceDate,
          billAmount: item.billAmount,
          pendingAmt: pendingVal,
          unAppliedAmt: item.unAppliedAmt,
          dueOn: item.dueOn,
          dueDays: item.dueDays,
        );
        seenPartyUnapplied.add(name);
      }
    }

    var finalList = grouped.values.toList();
    finalList.sort(
      (a, b) => (a.partyName ?? '').toLowerCase().compareTo(
        (b.partyName ?? '').toLowerCase(),
      ),
    );

    filteredList.value = finalList;

    // Dynamically calculate total outstanding of the filtered items
    double filteredTotal = 0.0;
    double totalRawPending = 0.0;
    double totalRawUnapplied = 0.0;
    for (var item in list) {
      totalRawPending += (item.pendingAmt ?? 0.0);
      totalRawUnapplied += (item.unAppliedAmt ?? 0.0);
    }

    double totalGroupedPending = 0.0;
    double totalGroupedUnapplied = 0.0;
    for (var item in finalList) {
      filteredTotal += item.outstandingAmt;
      totalGroupedPending += (item.pendingAmt ?? 0.0);
      totalGroupedUnapplied += (item.unAppliedAmt ?? 0.0);
    }
    totalOutstanding.value = filteredTotal;

    // Reset pagination to page 1 and update paged items
    currentPage.value = 1;
    _updatePagedItems();

    debugPrint("--- Payables applyFilters() Totals Debug ---");
    debugPrint("Filtered list count: ${finalList.length}");
    debugPrint("Raw Pending Sum: $totalRawPending");
    debugPrint("Raw Unapplied Sum: $totalRawUnapplied");
    debugPrint("Grouped Pending Sum: $totalGroupedPending");
    debugPrint("Grouped Unapplied Sum: $totalGroupedUnapplied");
    debugPrint("Final totalOutstanding: $filteredTotal");
    debugPrint("-----------------------------------------------");
  }

  void _updatePagedItems() {
    // Client-side pagination applied to "All" tab per Requirement 5
    if (selectedAgingFilter.value != "All") {
      pagedItems.assignAll(filteredList);
      totalPages.value = 1;
      return;
    }

    final total = filteredList.length;
    final pages = (total / pageSize.value).ceil();
    totalPages.value = pages < 1 ? 1 : pages;

    if (total == 0) {
      currentPage.value = 1;
      pagedItems.clear();
      return;
    }

    if (currentPage.value > totalPages.value) {
      currentPage.value = 1;
    }

    final startIndex = (currentPage.value - 1) * pageSize.value;
    final endIndex = min(startIndex + pageSize.value, total);
    pagedItems.assignAll(filteredList.sublist(startIndex, endIndex));
  }

  void goToPage(int page) {
    if (page < 1 || page > totalPages.value || page == currentPage.value) {
      return;
    }
    currentPage.value = page;
    _updatePagedItems();
  }

  void setPageSize(int size) {
    if (pageSize.value != size) {
      pageSize.value = size;
      currentPage.value = 1;
      _updatePagedItems();
    }
  }

  void setAgingFilter(String filter) {
    selectedAgingFilter.value = filter;
    applyFilters();
  }

  void resetFilters() {
    selectedAgingFilter.value = "All";
    searchQuery.value = "";
    selectedVendorName.value = "All";
    selectedVendorId.value = "All";
    selectedFromDate.value = null;
    selectedToDate.value = null;
    selectedFromNo.value = null;
    selectedToNo.value = null;
    currentPage.value = 1;
    pageSize.value = 10;
  }

  void updateSearch(String query) {
    searchQuery.value = query;
    applyFilters();
  }
}
