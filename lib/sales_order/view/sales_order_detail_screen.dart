// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// sales_order_detail_screen.dart — the Denim app's Sales Order screen (colours follow the theme, static data).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/sales_order/viewmodel/sales_order_register_viewmodel.dart';
import 'package:erp_app/bill_detail/view/bill_detail_screen.dart';
import 'package:erp_app/common/widget/skeleton_widget.dart';
import 'package:erp_app/common/utils/date_extension.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/svg.dart';
import 'package:erp_app/common/widget/common_date_filter_sheet.dart';
import 'package:erp_app/common/widget/pagination_bar.dart';

class SalesOrderDetailScreen extends StatefulWidget {
  final String title;
  final String totalValue;
  final Color themeColor;
  final DateTimeRange? initialDateRange;

  const SalesOrderDetailScreen({
    super.key,
    required this.title,
    required this.totalValue,
    required this.themeColor,
    this.initialDateRange,
  });

  @override
  State<SalesOrderDetailScreen> createState() => _SalesOrderDetailScreenState();
}

class _SalesOrderDetailScreenState extends State<SalesOrderDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int selectedTab = 0; // Default to 'Month' tab
  bool isSearching = false;
  bool isNet = true;
  final TextEditingController searchControllerField = TextEditingController();
  final ScrollController _tabScrollController = ScrollController();
  final ScrollController _billScrollController = ScrollController();
  final ScrollController _lgrScrollController = ScrollController();
  final ScrollController _stockItemScrollController = ScrollController();
  final ScrollController _stockGroupScrollController = ScrollController();
  Worker? _billPageWorker;
  Worker? _billPageSizeWorker;
  Worker? _lgrPageWorker;
  Worker? _lgrPageSizeWorker;
  Worker? _stockItemPageWorker;
  Worker? _stockItemPageSizeWorker;
  Worker? _stockGroupPageWorker;
  Worker? _stockGroupPageSizeWorker;

  final SalesOrderRegisterViewModel salesOrderController = Get.put(
    SalesOrderRegisterViewModel(),
  );
  // When true, Ledger tab was opened by a VT/LgrGrp drill-down — skip auto-reset.
  bool _skipLgrFetch = false;

  final List<String> tabs = [
    'Month',
    'Bill',
    'Ledger',
    'Stock Item',
    'Voucher Type',
    'Ledger Group',
    'Stock Group',
    'Stock Category',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      salesOrderController.searchText.value = '';
      salesOrderController.selectedLgrCode.value = '';
      salesOrderController.selectedLgrName.value = '';
      try {
        (salesOrderController as dynamic).selectedLgrCodes.clear();
      } catch (e) {}
      try {
        (salesOrderController as dynamic).selectedLgrNames.clear();
      } catch (e) {}
      try {
        (salesOrderController as dynamic).selectedLgrGrpID.value = '';
      } catch (e) {}
      try {
        (salesOrderController as dynamic).selectedLgrGrpId.value = '';
      } catch (e) {}
      try {
        (salesOrderController as dynamic).selectedVTId.value = '';
      } catch (e) {}
      try {
        (salesOrderController as dynamic).selectedLgrGrpName.value = '';
      } catch (e) {}
      try {
        (salesOrderController as dynamic).selectedVTName.value = '';
      } catch (e) {}
      if (widget.initialDateRange != null) {
        salesOrderController.updateDateRange(widget.initialDateRange!);
      }
      // Fetch initial data inside post-frame callback after date range is updated
      if (salesOrderController.monthData.isEmpty) {
        salesOrderController.fetchMonthData();
      }
    });
    _tabController = TabController(
      initialIndex: selectedTab,
      length: tabs.length,
      vsync: this,
    );
    _tabController.addListener(() {
      if (!mounted) return;
      setState(() => selectedTab = _tabController.index);

      if (!_tabController.indexIsChanging) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          // Dynamic Data Fetching based on Tab Index
          switch (_tabController.index) {
            case 0:
              if (!salesOrderController.hasFetched.value &&
                  salesOrderController.monthData.isEmpty) {
                salesOrderController.fetchMonthData();
              }

              break;
            case 1:
              if (salesOrderController.billData.isEmpty) {
                salesOrderController.fetchBillData();
              }
              break;
            case 2:
              if (_skipLgrFetch) {
                _skipLgrFetch = false;
              } else {
                salesOrderController.selectedVTId.value = '';
                salesOrderController.selectedVTName.value = '';
                salesOrderController.selectedLgrGrpId.value = '';
                salesOrderController.selectedLgrGrpName.value = '';
                salesOrderController.fetchLgrData();
              }
              break;
            case 3:
              if (salesOrderController.stockItemData.isEmpty) {
                salesOrderController.fetchStockItemData();
              }
              break;
            case 4:
              if (salesOrderController.vtData.isEmpty) {
                salesOrderController.fetchVTData();
              }
              break;
            case 5:
              if (salesOrderController.lgrGrpData.isEmpty) {
                salesOrderController.fetchLgrGrpData();
              }
              break;
            case 6:
              if (salesOrderController.stockGrpData.isEmpty) {
                salesOrderController.fetchStockGrpData();
              }
              break;
            case 7:
              if (salesOrderController.stockCatData.isEmpty) {
                salesOrderController.fetchStockCatData();
              }
              break;
          }
          _scrollToTab(selectedTab);
        });
      }
    });
    _billPageWorker = ever(
      salesOrderController.billCurrentPage,
      (_) => _scrollBillToTop(),
    );
    _billPageSizeWorker = ever(
      salesOrderController.billPageSize,
      (_) => _scrollBillToTop(),
    );
    _lgrPageWorker = ever(
      salesOrderController.ledgerCurrentPage,
      (_) => _scrollLedgerToTop(),
    );
    _lgrPageSizeWorker = ever(
      salesOrderController.ledgerPageSize,
      (_) => _scrollLedgerToTop(),
    );
    _stockItemPageWorker = ever(
      salesOrderController.stockItemCurrentPage,
      (_) => _scrollStockListToTop(_stockItemScrollController),
    );
    _stockItemPageSizeWorker = ever(
      salesOrderController.stockItemPageSize,
      (_) => _scrollStockListToTop(_stockItemScrollController),
    );
    _stockGroupPageWorker = ever(
      salesOrderController.stockGroupCurrentPage,
      (_) => _scrollStockListToTop(_stockGroupScrollController),
    );
    _stockGroupPageSizeWorker = ever(
      salesOrderController.stockGroupPageSize,
      (_) => _scrollStockListToTop(_stockGroupScrollController),
    );
  }

  void _scrollBillToTop() {
    if (_billScrollController.hasClients) {
      _billScrollController.animateTo(
        0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _scrollLedgerToTop() {
    if (_lgrScrollController.hasClients) {
      _lgrScrollController.animateTo(
        0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _scrollToTab(int index) {
    if (_tabScrollController.hasClients) {
      _tabScrollController.animateTo(
        index * 100.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _scrollStockListToTop(ScrollController controller) {
    if (controller.hasClients) {
      controller.animateTo(
        0.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _billPageWorker?.dispose();
    _billPageSizeWorker?.dispose();
    _lgrPageWorker?.dispose();
    _lgrPageSizeWorker?.dispose();
    _billScrollController.dispose();
    _lgrScrollController.dispose();
    _stockItemPageWorker?.dispose();
    _stockItemPageSizeWorker?.dispose();
    _stockGroupPageWorker?.dispose();
    _stockGroupPageSizeWorker?.dispose();
    _stockItemScrollController.dispose();
    _stockGroupScrollController.dispose();
    _tabController.dispose();
    _tabScrollController.dispose();
    searchControllerField.dispose();
    salesOrderController.searchText.value = '';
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
            // FIXED HEADER SECTION
            SizedBox(
              height: 158, // Standardized height for the fixed header
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Header Background (10% 7A6BFF) — matches Dashboard
                  Container(
                    height: 133,
                    decoration: BoxDecoration(
                      color: kBrandColor.withOpacity(0.10),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 45,
                    left: 0,
                    right: 0,
                    child: _buildCustomAppBar(),
                  ),
                  Positioned(
                    top: 98, // Shifted down slightly to align the taller field
                    left: 0,
                    right: 0,
                    child: _buildModernDateSelector(),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),

            // Total Amount Card
            Padding(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 5),
              child: _buildTotalAmountCard(),
            ),

            // TABS SECTION (Scrollable pills)
            _buildModernTabs(),

            // SEARCH BAR removed from body

            // CONTENT SECTION
            Expanded(
              child: SafeArea(
                top: false,
                bottom: true,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildMonthList(),
                    _buildBillList(),
                    _buildLedgerList(),
                    _buildStockItemList(),
                    _buildVTList(),
                    _buildLedgerGroupList(),
                    _buildStockGroupList(),
                    _buildStockCategoryList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handlePdfExport() {
    if (selectedTab == 0) {
      if (salesOrderController.filteredMonthData.length > 500) {
        Get.snackbar(
          "Data too large",
          "Cannot generate PDF for more than 500 records. Please apply filters.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;
      }
      AppToast.show('Report PDF opens here');
    } else if (selectedTab == 1) {
      if (salesOrderController.filteredBillData.length > 500) {
        Get.snackbar(
          "Data too large",
          "Cannot generate PDF for more than 500 records. Please apply filters.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;
      }
      AppToast.show('Report PDF opens here');
    } else if (selectedTab == 2) {
      if (salesOrderController.filteredLgrData.length > 500) {
        Get.snackbar(
          "Data too large",
          "Cannot generate PDF for more than 500 records. Please apply filters.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;
      }
      AppToast.show('Report PDF opens here');
    } else if (selectedTab == 3) {
      if (salesOrderController.filteredStockItemData.length > 500) {
        Get.snackbar(
          "Data too large",
          "Cannot generate PDF for more than 500 records. Please apply filters.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;
      }
      AppToast.show('Report PDF opens here');
    } else if (selectedTab == 4) {
      if (salesOrderController.filteredVTData.length > 500) {
        Get.snackbar(
          "Data too large",
          "Cannot generate PDF for more than 500 records. Please apply filters.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;
      }
      AppToast.show('Report PDF opens here');
    } else if (selectedTab == 5) {
      if (salesOrderController.filteredLgrGrpData.length > 500) {
        Get.snackbar(
          "Data too large",
          "Cannot generate PDF for more than 500 records. Please apply filters.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;
      }
      AppToast.show('Report PDF opens here');
    } else if (selectedTab == 6) {
      if (salesOrderController.filteredStockGrpData.length > 500) {
        Get.snackbar(
          "Data too large",
          "Cannot generate PDF for more than 500 records. Please apply filters.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;
      }
      AppToast.show('Report PDF opens here');
    } else if (selectedTab == 7) {
      if (salesOrderController.filteredStockCatData.length > 500) {
        Get.snackbar(
          "Data too large",
          "Cannot generate PDF for more than 500 records. Please apply filters.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
        return;
      }
      AppToast.show('Report PDF opens here');
    }
  }

  Widget _buildCustomAppBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Back button styled as circular button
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
          // Title + subtitle or Search TextField
          Expanded(
            child: isSearching
                ? Container(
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
                      controller: searchControllerField,
                      autofocus: true,
                      style: appTextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        hintStyle: appTextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 15,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      onChanged: (value) {
                        salesOrderController.searchText.value = value;
                      },
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(right: 32.0),
                        child: TextScroll(
                          "${widget.title}    ",
                          style: appTextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Color(0xFF0F172A),
                            letterSpacing: 0.2,
                          ),
                          mode: TextScrollMode.endless,
                          velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                          delayBefore: Duration(milliseconds: 500),
                          pauseBetween: Duration(milliseconds: 1000),
                        ),
                      ),
                      Text(
                        'Track your Sales Orders',
                        style: appTextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
          ),
          // PDF button
          GestureDetector(
            onTap: _handlePdfExport,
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
          SizedBox(width: 12),
          // Search button
          GestureDetector(
            onTap: () {
              setState(() {
                if (isSearching) {
                  isSearching = false;
                  searchControllerField.clear();
                  salesOrderController.searchText.value = '';
                } else {
                  isSearching = true;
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
                isSearching ? Icons.close_rounded : Icons.search_rounded,
                color: kBrandColor,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernDateSelector() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(50),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildDateArrowButton(Icons.chevron_left_rounded, () {
            salesOrderController.updateDateRange(
              salesOrderController.selectedDateRange.value.shiftDynamic(-1),
            );
            _refreshCurrentTabData();
          }),
          GestureDetector(
            onTap: _showDateFilterSheet,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  color: kBrandColor,
                  size: 18,
                ),
                SizedBox(width: 8),
                Obx(
                  () => Text(
                    salesOrderController.dateRangeText,
                    style: appTextStyle(
                      color: Colors.grey[800],
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildDateArrowButton(Icons.chevron_right_rounded, () {
            salesOrderController.updateDateRange(
              salesOrderController.selectedDateRange.value.shiftDynamic(1),
            );
            _refreshCurrentTabData();
          }),
        ],
      ),
    );
  }

  Widget _buildDateArrowButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Color(0xFFF0EFFF),
          shape: BoxShape.circle,
        ),
        child: Center(child: Icon(icon, color: kBrandColor, size: 22)),
      ),
    );
  }

  Future<void> _showDateFilterSheet() async {
    final picked = await showCommonDatePicker(
      context: context,
      initialDateRange: salesOrderController.selectedDateRange.value,
      themeColor: widget.themeColor,
    );
    if (picked != null) {
      salesOrderController.updateDateRange(picked);
      _refreshCurrentTabData();
    }
  }

  Widget _buildTotalAmountCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isNet ? 'Total Net Amount' : 'Total Gross Amount',
                    style: appTextStyle(
                      color: Colors.grey[500],
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                // Toggle
                Container(
                  padding: EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildMiniToggle(
                        'Gross',
                        !isNet,
                        () => setState(() => isNet = false),
                      ),
                      _buildMiniToggle(
                        'Net',
                        isNet,
                        () => setState(() => isNet = true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() {
                        bool isTabLoading = false;
                        switch (selectedTab) {
                          case 0:
                            isTabLoading =
                                salesOrderController.isMonthLoading.value;
                            break;
                          case 1:
                            isTabLoading =
                                salesOrderController.isBillLoading.value;
                            break;
                          case 2:
                            isTabLoading =
                                salesOrderController.isLgrLoading.value;
                            break;
                          case 3:
                            isTabLoading =
                                salesOrderController.isStockItemLoading.value;
                            break;
                          case 4:
                            isTabLoading =
                                salesOrderController.isVTLoading.value;
                            break;
                          case 5:
                            isTabLoading =
                                salesOrderController.isLgrGrpLoading.value;
                            break;
                          case 6:
                            isTabLoading =
                                salesOrderController.isStockGrpLoading.value;
                            break;
                          case 7:
                            isTabLoading =
                                salesOrderController.isStockCatLoading.value;
                            break;
                        }

                        if (isTabLoading) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: SkeletonBox(width: 140, height: 24),
                          );
                        }

                        String displayValue = '₹ 0.00';
                        switch (selectedTab) {
                          case 0:
                            displayValue = isNet
                                ? '₹ ${salesOrderController.formattedNetTotal}'
                                : '₹ ${salesOrderController.formattedTotal}';
                            break;
                          case 1:
                            displayValue = isNet
                                ? '₹ ${salesOrderController.formattedBillNetTotal}'
                                : '₹ ${salesOrderController.formattedBillTotal}';
                            break;
                          case 2:
                            displayValue = isNet
                                ? '₹ ${salesOrderController.formattedLgrNetTotal}'
                                : '₹ ${salesOrderController.formattedLgrTotal}';
                            break;
                          case 3:
                            displayValue = isNet
                                ? '₹ ${salesOrderController.formattedStockItemNetTotal}'
                                : '₹ ${salesOrderController.formattedStockItemTotal}';
                            break;
                          case 4:
                            displayValue = isNet
                                ? '₹ ${salesOrderController.formattedVTNetTotal}'
                                : '₹ ${salesOrderController.formattedVTTotal}';
                            break;
                          case 5:
                            displayValue = isNet
                                ? '₹ ${salesOrderController.formattedLgrGrpNetTotal}'
                                : '₹ ${salesOrderController.formattedLgrGrpTotal}';
                            break;
                          case 6:
                            displayValue = isNet
                                ? '₹ ${salesOrderController.formattedStockGrpNetTotal}'
                                : '₹ ${salesOrderController.formattedStockGrpTotal}';
                            break;
                          case 7:
                            displayValue = isNet
                                ? '₹ ${salesOrderController.formattedStockCatNetTotal}'
                                : '₹ ${salesOrderController.formattedStockCatTotal}';
                            break;
                        }
                        return Text(
                          displayValue,
                          style: appTextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                            letterSpacing: -1,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                // Sparkline graph image
                Image.asset(
                  'assets/images/graph.png',
                  width: 150,
                  height: 50,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniToggle(String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? kBrandColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: appTextStyle(
            color: isActive ? Colors.white : Colors.grey[500],
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildModernTabs() {
    return Container(
      height: 40,
      margin: EdgeInsets.symmetric(vertical: 5),
      child: ListView.builder(
        controller: _tabScrollController,
        padding: EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          bool isSelected = selectedTab == index;
          return GestureDetector(
            onTap: () => _tabController.animateTo(index),
            child: Container(
              margin: EdgeInsets.only(right: 12),
              padding: EdgeInsets.symmetric(horizontal: 24),
              alignment: Alignment.center,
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
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : Colors.grey[300]!.withOpacity(0.8),
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: kBrandColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
              ),
              child: Text(
                tabs[index],
                style: appTextStyle(
                  color: isSelected ? Colors.white : Color(0xFF475569),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMonthList() {
    return Obx(() {
      if (salesOrderController.isMonthLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesOrderController.filteredMonthData.isEmpty) {
        return _buildEmptyState(
          Icons.calendar_month_rounded,
          'No monthly data found',
        );
      }
      final data = salesOrderController.filteredMonthData;
      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: data.length,
        itemBuilder: (context, index) {
          final item = data[index];
          return GestureDetector(
            onTap: () {
              try {
                DateTime? parsedMonthDate;
                final rawMonth = (item.month ?? '').toString();
                final formats = [
                  'MMMM-yyyy',
                  'MMM-yyyy',
                  'MM-yyyy',
                  'M-yyyy',
                  'yyyy-MM',
                  'yyyy-M',
                  'yyyy-MMMM',
                  'yyyy-MMM',
                ];
                for (var format in formats) {
                  try {
                    parsedMonthDate = DateFormat(format).parse(rawMonth);
                    break;
                  } catch (_) {}
                  try {
                    parsedMonthDate = DateFormat(format)
                        .parse(rawMonth.toUpperCase());
                    break;
                  } catch (_) {}
                }

                if (parsedMonthDate == null) {
                  final parts = rawMonth.split('-');
                  if (parts.length == 2) {
                    final part1 = parts[0].trim();
                    final part2 = parts[1].trim();
                    int year;
                    int monthInt;
                    if (part1.length == 4) {
                      year = int.parse(part1);
                      monthInt = int.tryParse(part2) ?? 1;
                    } else {
                      year = int.parse(part2);
                      monthInt = int.tryParse(part1) ?? 1;
                    }
                    parsedMonthDate = DateTime(year, monthInt, 1);
                  }
                }

                if (parsedMonthDate == null) {
                  throw FormatException("Could not parse month: $rawMonth");
                }

                final startOfMonth = DateTime(
                  parsedMonthDate.year,
                  parsedMonthDate.month,
                  1,
                );
                final endOfMonth = DateTime(
                  parsedMonthDate.year,
                  parsedMonthDate.month + 1,
                  0,
                  23,
                  59,
                  59,
                );

                salesOrderController.updateDateRange(
                  DateTimeRange(start: startOfMonth, end: endOfMonth),
                );
                _tabController.animateTo(1);
                salesOrderController.fetchMonthData();
                salesOrderController.fetchBillData();
              } catch (e) {}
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
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Color(0xffEEF2FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          "assets/images/icons/filter_data_icons/uit_calender.svg",
                          width: 22,
                          height: 22,
                        ),
                      ),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        item.month,
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                          height: 1.4,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '₹ ${salesOrderController.formatWithCommas(isNet ? item.grandTotalAmt : item.amount)}',
                          textAlign: TextAlign.right,
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            color: Color(0xffBB0808),
                            height: 1.4,
                          ),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Cr',
                          textAlign: TextAlign.right,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: Color(0xffBB0808),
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
        },
      );
    });
  }

  Widget _buildBillList() {
    return Obx(() {
      if (salesOrderController.isBillLoading.value) {
        return SkeletonListView(count: 7, itemBuilder: SkeletonBillItem.new);
      }
      if (salesOrderController.filteredBillData.isEmpty) {
        return _buildEmptyState(
          Icons.receipt_long_rounded,
          'No bill data found',
        );
      }
      final data = salesOrderController.billPagedItems;
      return Column(
        children: [
          Obx(() {
            if (salesOrderController.selectedLgrCodes.isEmpty) {
              return SizedBox.shrink();
            }
            return Container(
              width: double.infinity,
              margin: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(
                    salesOrderController.selectedLgrNames.length,
                    (index) {
                      return Container(
                        margin: EdgeInsets.only(right: 8),
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () {
                                salesOrderController.selectedLgrCodes.removeAt(
                                  index,
                                );
                                salesOrderController.selectedLgrNames.removeAt(
                                  index,
                                );
                              },
                              child: Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              salesOrderController.selectedLgrNames[index],
                              style: appTextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          }),
          Expanded(
            child: ListView.builder(
              controller: _billScrollController,
              padding: EdgeInsets.all(16),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final bill = data[index];
                return InkWell(
                  onTap: () {
                    Get.to(
                      () => BillDetailScreen(
                        billNo: bill.voucherNo,
                        partyName:
                            "${bill.lgrName.replaceAll("u0026", "&")}    ",
                        date: bill.formattedDate,
                        voucherType: 'Sales Order',
                        netAmount: salesOrderController.formatWithCommas(
                          isNet ? bill.netAmt : bill.taxableValue,
                        ),
                        themeColor: widget.themeColor,
                        transactionId: bill.transactionId,
                        fromDate: DateFormat('dd-MMM-yyyy').format(
                          salesOrderController.selectedDateRange.value.start,
                        ),
                        toDate: DateFormat('dd-MMM-yyyy').format(
                          salesOrderController.selectedDateRange.value.end,
                        ),
                        userId: PrefConfig.userId,
                        regType: 'SalesOrder',
                        rptPath: bill.rptPath,
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    margin: EdgeInsets.only(bottom: 6),
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Color(0xffEEF2FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              "assets/images/icons/filter_data_icons/Bill_icon.svg",
                              width: 22,
                              height: 22,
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
                                  "${bill.lgrName.replaceAll("u0026", "&")}    ",
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black,
                                    height: 1.4,
                                  ),
                                  mode: TextScrollMode.endless,
                                  velocity: Velocity(
                                    pixelsPerSecond: Offset(30, 0),
                                  ),
                                  delayBefore: Duration(milliseconds: 500),
                                  pauseBetween: Duration(milliseconds: 1000),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '${bill.formattedDate} | ${bill.voucherNo}',
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xff9E9E9E),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '₹ ${salesOrderController.formatWithCommas(isNet ? bill.netAmt : bill.taxableValue)}',
                                  textAlign: TextAlign.right,
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                    height: 1.4,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Cr',
                                  textAlign: TextAlign.right,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            // View PDF button matching Figma/SalesDetailScreen style
                            GestureDetector(
                              onTap: () {
                                var url = bill.rptPath
                                    .trim()
                                    .replaceAll('u0026', '&')
                                    .replaceAll(r'\u0026', '&')
                                    .replaceAll(r'\\u0026', '&');
                                if (url.isEmpty) {
                                  Get.snackbar(
                                    'No Report',
                                    'Report not available for this bill.',
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.black87,
                                    colorText: Colors.white,
                                  );
                                  return;
                                }
                                if ((url.toLowerCase().contains(
                                          'crviewer.aspx',
                                        ) ||
                                        url.toLowerCase().contains('prnt') ||
                                        url.toLowerCase().contains('print')) &&
                                    !url.toLowerCase().contains(
                                      'reportprinttype',
                                    )) {
                                  url += '&ReportPrintType=PDF';
                                }
                                AppToast.show('Item PDF opens here');
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "View PDF",
                                    style: GoogleFonts.inter(
                                      color: Color(0xffBB0808),
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.picture_as_pdf_rounded,
                                    color: Color(0xffBB0808),
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Obx(() {
            if (salesOrderController.isBillLoading.value) {
              return SizedBox.shrink();
            }
            return PaginationBar(
              currentPage: salesOrderController.billCurrentPage.value,
              totalPages: salesOrderController.billTotalPages.value,
              pageSize: salesOrderController.billPageSize.value,
              totalRecords: salesOrderController.filteredBillData.length,
              onPageChanged: salesOrderController.goToBillPage,
              onPageSizeChanged: salesOrderController.setBillPageSize,
            );
          }),
        ],
      );
    });
  }

  Widget _buildLedgerList() {
    return Obx(() {
      if (salesOrderController.isLgrLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }

      final hasLgrGrpFilter =
          salesOrderController.selectedLgrGrpName.value.isNotEmpty;
      final hasVTFilter = salesOrderController.selectedVTName.value.isNotEmpty;

      return Column(
        children: [
          if (hasLgrGrpFilter || hasVTFilter)
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  if (hasLgrGrpFilter)
                    Container(
                      margin: EdgeInsets.only(bottom: 8),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: widget.themeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: widget.themeColor.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.filter_list,
                            size: 18,
                            color: widget.themeColor,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: TextScroll(
                              'Ledger Group: ${salesOrderController.selectedLgrGrpName.value}'
                              "    ",
                              style: appTextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: widget.themeColor,
                              ),
                              mode: TextScrollMode.endless,
                              velocity: Velocity(
                                pixelsPerSecond: Offset(30, 0),
                              ),
                              delayBefore: Duration(milliseconds: 500),
                              pauseBetween: Duration(milliseconds: 1000),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => salesOrderController.clearLgrFilter(),
                            child: Icon(
                              Icons.close,
                              size: 18,
                              color: widget.themeColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (hasVTFilter)
                    Container(
                      margin: EdgeInsets.only(bottom: 8),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.deepPurple.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.confirmation_number_outlined,
                            size: 18,
                            color: Colors.deepPurple,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: TextScroll(
                              'Voucher Type: ${salesOrderController.selectedVTName.value}'
                              "    ",
                              style: appTextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepPurple,
                              ),
                              mode: TextScrollMode.endless,
                              velocity: Velocity(
                                pixelsPerSecond: Offset(30, 0),
                              ),
                              delayBefore: Duration(milliseconds: 500),
                              pauseBetween: Duration(milliseconds: 1000),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => salesOrderController.clearVTFilter(),
                            child: Icon(
                              Icons.close,
                              size: 18,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          if (salesOrderController.filteredLgrData.isEmpty)
            Expanded(
              child: _buildEmptyState(
                Icons.person_off_rounded,
                'No ledger data found',
              ),
            ),
          if (salesOrderController.filteredLgrData.isNotEmpty)
            Expanded(
              child: ListView.builder(
                controller: _lgrScrollController,
                padding: EdgeInsets.all(16),
                itemCount: salesOrderController.ledgerPagedItems.length,
                itemBuilder: (context, index) {
                  final item = salesOrderController.ledgerPagedItems[index];
                  return InkWell(
                    onTap: () {
                      salesOrderController.selectedVTId.value = '';
                      salesOrderController.selectedVTName.value = '';
                      salesOrderController.selectedLgrGrpId.value = '';
                      salesOrderController.selectedLgrGrpName.value = '';
                      if (!salesOrderController.selectedLgrCodes.contains(
                        item.lgrCode,
                      )) {
                        salesOrderController.selectedLgrCodes.add(item.lgrCode);
                        salesOrderController.selectedLgrNames.add(item.lgrName);
                      }
                      _tabController.animateTo(1);
                    },
                    child: Container(
                      margin: EdgeInsets.only(bottom: 6),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Color(0xFFF5F5FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: SvgPicture.asset(
                                "assets/images/icons/filter_data_icons/Ledger.svg",
                                width: 22,
                                height: 22,
                              ),
                            ),
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              item.lgrName.replaceAll("u0026", "&"),
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: Colors.black,
                                height: 1.4,
                              ),
                            ),
                          ),
                          _buildAmountColumn(
                            isNet ? item.netAmt : item.taxableValue,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          Obx(() {
            if (salesOrderController.isLgrLoading.value) {
              return SizedBox.shrink();
            }
            return PaginationBar(
              currentPage: salesOrderController.ledgerCurrentPage.value,
              totalPages: salesOrderController.ledgerTotalPages.value,
              pageSize: salesOrderController.ledgerPageSize.value,
              totalRecords: salesOrderController.filteredLgrData.length,
              onPageChanged: salesOrderController.goToLedgerPage,
              onPageSizeChanged: salesOrderController.setLedgerPageSize,
            );
          }),
        ],
      );
    });
  }

  Widget _buildStockItemList() {
    return Obx(() {
      if (salesOrderController.isStockItemLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesOrderController.filteredStockItemData.isEmpty) {
        return _buildEmptyState(
          Icons.inventory_2_rounded,
          'No stock item data found',
        );
      }
      final data = salesOrderController.stockItemPagedItems;
      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _stockItemScrollController,
              padding: EdgeInsets.all(16),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final item = data[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 6),
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            "assets/images/icons/filter_data_icons/stock_item.svg",
                            width: 22,
                            height: 22,
                          ),
                        ),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 24,
                              child: TextScroll(
                                "${item.itemName}    ",
                                mode: TextScrollMode.endless,
                                velocity: Velocity(
                                  pixelsPerSecond: Offset(30, 0),
                                ),
                                delayBefore: Duration(milliseconds: 1000),
                                pauseBetween: Duration(milliseconds: 2000),
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '${item.formattedQuantity} ${item.umSymbol}',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: Color(0xff9E9E9E),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 14),
                      _buildAmountColumn(
                        isNet ? item.netAmt : item.taxableValue,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          PaginationBar(
            currentPage: salesOrderController.stockItemCurrentPage.value,
            totalPages: salesOrderController.stockItemTotalPages.value,
            pageSize: salesOrderController.stockItemPageSize.value,
            totalRecords: salesOrderController.filteredStockItemData.length,
            onPageChanged: salesOrderController.goToStockItemPage,
            onPageSizeChanged: salesOrderController.setStockItemPageSize,
          ),
        ],
      );
    });
  }

  Widget _buildVTList() {
    return Obx(() {
      if (salesOrderController.isVTLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesOrderController.filteredVTData.isEmpty) {
        return _buildEmptyState(
          Icons.confirmation_number_rounded,
          'No voucher type data found',
        );
      }
      final data = salesOrderController.filteredVTData;
      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: data.length,
        itemBuilder: (context, index) {
          final item = data[index];
          return InkWell(
            onTap: () {
              salesOrderController.fetchLgrData(
                voucherTypeId: item.voucherTypeId,
                voucherTypeName: item.voucherTypeName,
              );
              _skipLgrFetch = true;
              _tabController.animateTo(2);
            },
            child: Container(
              margin: EdgeInsets.only(bottom: 6),
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Color(0xFFF5F5FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        "assets/images/icons/filter_data_icons/vouchertype.svg",
                        width: 22,
                        height: 22,
                      ),
                    ),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      item.voucherTypeName,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                        height: 1.4,
                      ),
                    ),
                  ),
                  _buildAmountColumn(isNet ? item.netAmt : item.taxableValue),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildLedgerGroupList() {
    return Obx(() {
      if (salesOrderController.isLgrGrpLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesOrderController.filteredLgrGrpData.isEmpty) {
        return _buildEmptyState(
          Icons.group_work_rounded,
          'No ledger group data found',
        );
      }
      final data = salesOrderController.filteredLgrGrpData;
      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: data.length,
        itemBuilder: (context, index) {
          final item = data[index];
          return InkWell(
            onTap: () {
              salesOrderController.fetchLgrData(
                lgrGrpId: item.lgrGrpID,
                lgrGrpName: item.lgrGrpName,
              );
              _skipLgrFetch = true;
              _tabController.animateTo(2);
            },
            child: Container(
              margin: EdgeInsets.only(bottom: 6),
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Color(0xFFF5F5FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        "assets/images/icons/filter_data_icons/ledgergroup.svg",
                        width: 22,
                        height: 22,
                      ),
                    ),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: SizedBox(
                      height: 24,
                      child: TextScroll(
                        "${item.lgrGrpName}    ",
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                        mode: TextScrollMode.endless,
                        velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                        delayBefore: Duration(milliseconds: 500),
                        pauseBetween: Duration(milliseconds: 1000),
                      ),
                    ),
                  ),
                  SizedBox(width: 14),
                  _buildAmountColumn(isNet ? item.netAmt : item.taxableValue),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildStockGroupList() {
    return Obx(() {
      if (salesOrderController.isStockGrpLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesOrderController.filteredStockGrpData.isEmpty) {
        return _buildEmptyState(
          Icons.category_rounded,
          'No stock group data found',
        );
      }
      final data = salesOrderController.stockGroupPagedItems;
      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _stockGroupScrollController,
              padding: EdgeInsets.all(16),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final item = data[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 6),
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            "assets/images/icons/filter_data_icons/stockgroup.svg",
                            width: 22,
                            height: 22,
                          ),
                        ),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 24,
                              child: TextScroll(
                                "${item.subGroup}    ",
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black,
                                ),
                                mode: TextScrollMode.endless,
                                velocity: Velocity(
                                  pixelsPerSecond: Offset(30, 0),
                                ),
                                delayBefore: Duration(milliseconds: 500),
                                pauseBetween: Duration(milliseconds: 1000),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '${item.formattedQuantity} ${item.umSymbol}',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: Color(0xff9E9E9E),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 14),
                      _buildAmountColumn(
                        isNet ? item.netAmt : item.taxableValue,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          PaginationBar(
            currentPage: salesOrderController.stockGroupCurrentPage.value,
            totalPages: salesOrderController.stockGroupTotalPages.value,
            pageSize: salesOrderController.stockGroupPageSize.value,
            totalRecords: salesOrderController.filteredStockGrpData.length,
            onPageChanged: salesOrderController.goToStockGroupPage,
            onPageSizeChanged: salesOrderController.setStockGroupPageSize,
          ),
        ],
      );
    });
  }

  Widget _buildStockCategoryList() {
    return Obx(() {
      if (salesOrderController.isStockCatLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesOrderController.filteredStockCatData.isEmpty) {
        return _buildEmptyState(
          Icons.style_rounded,
          'No stock category data found',
        );
      }
      final data = salesOrderController.filteredStockCatData;
      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: data.length,
        itemBuilder: (context, index) {
          final item = data[index];
          return Container(
            margin: EdgeInsets.only(bottom: 6),
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Color(0xFFF5F5FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      "assets/images/icons/filter_data_icons/stockcategory.svg",
                      width: 22,
                      height: 22,
                    ),
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 24,
                        child: TextScroll(
                          "${item.mainGroup}    ",
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                          ),
                          mode: TextScrollMode.endless,
                          velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                          delayBefore: Duration(milliseconds: 500),
                          pauseBetween: Duration(milliseconds: 1000),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${item.formattedQuantity} ${item.umSymbol}',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xff9E9E9E),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 14),
                _buildAmountColumn(isNet ? item.netAmt : item.taxableValue),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildAmountColumn(String amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '₹ ${salesOrderController.formatWithCommas(amount)}',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w400,
                fontSize: 17,
                color: Color(0xffBB0808),
                height: 1.4,
              ),
            ),
            SizedBox(width: 4),
            Text(
              'Cr',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Color(0xffBB0808),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState(IconData icon, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[300]),
          SizedBox(height: 16),
          Text(
            message,
            style: appTextStyle(
              color: Colors.grey[400],
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try changing the date range or filters.',
            style: appTextStyle(color: Colors.grey[400], fontSize: 13),
          ),
        ],
      ),
    );
  }

  void _refreshCurrentTabData() {
    switch (selectedTab) {
      case 0:
        salesOrderController.fetchMonthData();
        break;
      case 1:
        salesOrderController.fetchBillData();
        break;
      case 2:
        salesOrderController.fetchLgrData();
        break;
      case 3:
        salesOrderController.fetchStockItemData();
        break;
      case 4:
        salesOrderController.fetchVTData();
        break;
      case 5:
        salesOrderController.fetchLgrGrpData();
        break;
      case 6:
        salesOrderController.fetchStockGrpData();
        break;
      case 7:
        salesOrderController.fetchStockCatData();
        break;
    }
  }
}
