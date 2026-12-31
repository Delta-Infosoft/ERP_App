// receivables_screen.dart — the Denim app's Receivables screen (colours follow the theme, static data).

import 'package:erp_app/CONSTANT/app_features.dart';
import 'package:erp_app/common/utils/header_inset.dart';
import 'package:erp_app/common/widget/light_scope.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_loader.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/services.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:erp_app/receivables/viewmodel/receivables_viewmodel.dart';
import 'package:erp_app/receivables/model/receivables_model.dart';
import 'package:erp_app/receivables/view/receivable_detail_screen.dart';
import 'package:erp_app/common/widget/pagination_bar.dart';
import 'package:erp_app/common/widget/skeleton_widget.dart';
import 'package:erp_app/common/utils/number_extension.dart';

class ReceivablesScreen extends StatefulWidget {
  final DateTimeRange? initialDateRange;
  const ReceivablesScreen({super.key, this.initialDateRange});

  @override
  State<ReceivablesScreen> createState() => _ReceivablesScreenState();
}

class _ReceivablesScreenState extends State<ReceivablesScreen> {
  final ReceivablesViewModel controller = Get.put(ReceivablesViewModel());
  final ScrollController _scrollController = ScrollController();
  Worker? _pageWorker;
  Worker? _pageSizeWorker;
  bool isSearching = false;
  final TextEditingController searchController = TextEditingController();
  final TextEditingController customerSearchController =
      TextEditingController();

  final List<String> agingFilters = [
    "All",
    "Due Today",
    "0-30",
    "31-60",
    "61-90",
    "91-120",
    ">120",
  ];

  @override
  void initState() {
    super.initState();
    controller.resetFilters();
    if (widget.initialDateRange != null) {
      controller.updateDateRange(widget.initialDateRange!);
    }
    controller.fetchReceivables();

    _pageWorker = ever(controller.currentPage, (_) => _scrollToTop());
    _pageSizeWorker = ever(controller.pageSize, (_) => _scrollToTop());
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _pageWorker?.dispose();
    _pageSizeWorker?.dispose();
    _scrollController.dispose();
    searchController.dispose();
    customerSearchController.dispose();
    controller.searchQuery.value = '';
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return denimTextTheme(
      context,
      Scaffold(
        backgroundColor: Color(0xFFF9FAFE),
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          toolbarHeight: 0,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
        ),
        body: Column(
          children: [
            _buildHeader(),
            _buildCustomerDropdown(),
            _buildSummaryCard(),
            _buildAgingFilters(),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return SkeletonListView(
                    count: 10,
                    itemBuilder: SkeletonListItem.new,
                  );
                }
                if (controller.filteredList.isEmpty) {
                  return _buildEmptyState();
                }
                return ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: controller.pagedItems.length,
                  itemBuilder: (context, index) =>
                      _buildReceivableCard(controller.pagedItems[index]),
                );
              }),
            ),
            Obx(() {
              if (controller.isLoading.value) {
                return SizedBox.shrink();
              }
              return PaginationBar(
                currentPage: controller.currentPage.value,
                totalPages: controller.totalPages.value,
                pageSize: controller.pageSize.value,
                totalRecords: controller.filteredList.length,
                onPageChanged: controller.goToPage,
                onPageSizeChanged: controller.setPageSize,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 110 + headerInset(context),
      child: Stack(
        children: [
          Container(
            height: 110 + headerInset(context),
            decoration: BoxDecoration(
              color: kBrandColor.withOpacity(0.10),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),
          Positioned(
            top: 45 + headerInset(context),
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: kBrandColor,
                        size: 20,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  if (!isSearching)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Receivables",
                            style: appTextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                          ),
                          Text(
                            "Total Outstanding Summary",
                            style: appTextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Expanded(
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: TextField(
                          controller: searchController,
                          onChanged: (v) => controller.updateSearch(v),
                          style: appTextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: "Search Party Name...",
                            hintStyle: appTextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 15,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                          autofocus: true,
                        ),
                      ),
                    ),
                  SizedBox(width: 8),
                  if (kPdfReady)
                    GestureDetector(
                      onTap: () {
                        if (controller.filteredList.isEmpty) {
                          Get.snackbar(
                            "No Data",
                            "No data available to generate PDF",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                          return;
                        }
                        AppToast.show('Receivables Summary PDF opens here');
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.picture_as_pdf_rounded,
                          color: kBrandColor,
                          size: 20,
                        ),
                      ),
                    ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isSearching = !isSearching;
                        if (!isSearching) {
                          searchController.clear();
                          controller.updateSearch("");
                        }
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        isSearching
                            ? Icons.close_rounded
                            : Icons.search_rounded,
                        color: kBrandColor,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerDropdown() {
    return Container(
      margin: EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.business_rounded, color: kBrandColor, size: 22),
          SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: Obx(() {
                // Generate items with "All" option at the top
                List<DropdownMenuItem<String>> dropdownItems = [
                  DropdownMenuItem<String>(
                    value: "All",
                    child: Text(
                      "All Customers",
                      style: appTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: kBrandColor,
                      ),
                    ),
                  ),
                  ...controller.customerList
                      .where(
                        (item) => item.name != null && item.name!.isNotEmpty,
                      )
                      .map((item) {
                        return DropdownMenuItem<String>(
                          value: item.name,
                          child: Text(
                            item.name!,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: appTextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        );
                      }),
                ];

                return DropdownButton2<String>(
                  key: ValueKey(controller.customerList.length),
                  isExpanded: true,
                  hint: Text(
                    'Select Customer',
                    style: appTextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  items: dropdownItems,
                  value: controller.selectedCustomerName.value,
                  onChanged: (value) {
                    controller.onCustomerSelected(value);
                    customerSearchController.clear();
                  },
                  onMenuStateChange: (isOpen) {
                    if (!isOpen) {
                      customerSearchController.clear();
                    }
                  },
                  buttonStyleData: ButtonStyleData(
                    height: 48,
                    padding: EdgeInsets.zero,
                  ),
                  iconStyleData: controller.isCustomerListLoading.value
                      ? const IconStyleData(icon: AppLoader(size: 16))
                      : const IconStyleData(),
                  dropdownStyleData: DropdownStyleData(
                    maxHeight: 350,
                    width: MediaQuery.of(context).size.width - 32,
                    offset: Offset(-50, -4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 15,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                  ),
                  menuItemStyleData: MenuItemStyleData(height: 44),
                  dropdownSearchData: DropdownSearchData(
                    searchController: customerSearchController,
                    searchInnerWidgetHeight: 50,
                    searchInnerWidget: Padding(
                      padding: EdgeInsets.fromLTRB(8, 8, 8, 4),
                      child: TextField(
                        controller: customerSearchController,
                        style: appTextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search customer...',
                          hintStyle: appTextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: Colors.grey,
                            size: 20,
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: kBrandColor),
                          ),
                        ),
                      ),
                    ),
                    searchMatchFn: (item, searchValue) {
                      if (searchValue.trim().isEmpty) return true;
                      if (item.value == null) return false;
                      return item.value!.toLowerCase().contains(
                        searchValue.trim().toLowerCase(),
                      );
                    },
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: -10,
            child: Icon(
              Icons.account_balance_wallet_rounded,
              size: 80,
              color: kBrandColor.withOpacity(0.05),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Total Outstanding",
                style: appTextStyle(
                  color: Colors.grey[500],
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 8),
              Obx(() {
                if (controller.isLoading.value) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: SkeletonBox(width: 140, height: 28),
                  );
                }
                final totalVal = controller.totalOutstanding.value;
                final isDr = totalVal >= 0;
                final drCr = isDr ? ' Dr' : ' Cr';
                return Text(
                  "₹ ${totalVal.toFormattedCurrency()}$drCr",
                  style: appTextStyle(
                    color: isDr ? Colors.red : Colors.green,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAgingFilters() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          SizedBox(
            height: 55,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: agingFilters.length,
              itemBuilder: (context, index) {
                final filter = agingFilters[index];
                return Obx(() {
                  final isSelected =
                      controller.selectedAgingFilter.value == filter;
                  return GestureDetector(
                    onTap: () => controller.setAgingFilter(filter),
                    child: Container(
                      margin: EdgeInsets.only(right: 12),
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(
                                colors: [kBrandColor, kAccentColor],
                                begin: Alignment(-0.88, -0.47),
                                end: Alignment(0.88, 0.47),
                                stops: [0.1506, 1.0],
                              )
                            : null,
                        color: isSelected ? null : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? kBrandColor.withOpacity(0.3)
                                : Colors.black.withOpacity(0.03),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : Colors.grey[200]!,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            filter,
                            style: appTextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.grey[600],
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                          if (filter != "All")
                            controller.isLoading.value
                                ? Padding(
                                    padding: EdgeInsets.only(top: 4),
                                    child: SkeletonBox(
                                      width: 50,
                                      height: 12,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  )
                                : Text(
                                    _getBucketTotal(filter),
                                    style: appTextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : (_getBucketValue(filter) >= 0
                                                ? Colors.red
                                                : Colors.green),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12,
                                    ),
                                  ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  double _getBucketValue(String filter) {
    switch (filter) {
      case "Due Today":
        return controller.dueTodayTotal.value;
      case "0-30":
        return controller.range0to30Total.value;
      case "31-60":
        return controller.range31to60Total.value;
      case "61-90":
        return controller.range61to90Total.value;
      case "91-120":
        return controller.range91to120Total.value;
      case ">120":
        return controller.over120Total.value;
      default:
        return 0;
    }
  }

  String _getBucketTotal(String filter) {
    final total = _getBucketValue(filter);
    final drCr = total >= 0 ? ' Dr' : ' Cr';
    return "₹ ${total.toFormattedCurrency()}$drCr";
  }

  // ignore: unused_element
  Widget _buildSecondaryFilter(String label, bool isSelected) {
    return Container(
      margin: EdgeInsets.only(right: 8),
      padding: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isSelected ? kBrandColor.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: isSelected ? kBrandColor : Colors.grey[300]!,
          width: 1,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: appTextStyle(
          color: isSelected ? kBrandColor : Colors.grey[600],
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildReceivableCard(ReceivableResult data) {
    return GestureDetector(
      onTap: () async {
        if (controller.isLoading.value) return;
        final partyInvoices = await controller.billsOf(data);
        if (partyInvoices == null) return;

        toLight(
          () => ReceivableDetailScreen(
            partyName: data.partyName ?? 'Unknown Party',
            totalOutstanding: data.outstandingAmt,
            invoices: partyInvoices,
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: kBrandColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: kBrandColor,
                    size: 22,
                  ),
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(right: 32.0),
                      child: TextScroll(
                        data.partyName ??
                            "Unknown Party"
                                "    ",
                        style: appTextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        mode: TextScrollMode.endless,
                        velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                        delayBefore: Duration(milliseconds: 500),
                        pauseBetween: Duration(milliseconds: 1000),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '₹ ${data.outstandingAmt.toFormattedCurrency()} ${data.outstandingAmt >= 0 ? 'Dr' : 'Cr'}',
                    style: appTextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: data.outstandingAmt >= 0
                          ? Colors.red
                          : Colors.green,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Colors.grey[300],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.hourglass_empty_rounded,
            size: 80,
            color: Colors.grey[300],
          ),
          SizedBox(height: 16),
          Text(
            "No Receivables Found",
            style: appTextStyle(
              color: Colors.grey[400],
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
