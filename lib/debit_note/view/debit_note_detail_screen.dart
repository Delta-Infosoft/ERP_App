// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// debit_note_detail_screen.dart — the Denim app's DebitNoteDetailScreen (colours follow the theme, static data).

import 'package:erp_app/CONSTANT/app_features.dart';
import 'package:erp_app/common/utils/header_inset.dart';
import 'package:erp_app/common/widget/light_scope.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/services.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/debit_note/viewmodel/debit_note_viewmodel.dart';
import 'package:erp_app/common/widget/skeleton_widget.dart';
import 'package:erp_app/bill_detail/view/bill_detail_screen.dart';
import 'package:erp_app/common/utils/date_extension.dart';
import 'package:flutter_svg/svg.dart';
import 'package:erp_app/common/widget/common_date_filter_sheet.dart';
import 'package:erp_app/common/widget/pagination_bar.dart';
import 'package:erp_app/common/widget/view_pdf_button.dart';

class DebitNoteDetailScreen extends StatefulWidget {
  final String title;
  final String totalValue;
  final Color themeColor;

  final DateTimeRange? initialDateRange;

  const DebitNoteDetailScreen({
    super.key,
    required this.title,
    required this.totalValue,
    required this.themeColor,
    this.initialDateRange,
  });

  @override
  State<DebitNoteDetailScreen> createState() => _DebitNoteDetailScreenState();
}

class _DebitNoteDetailScreenState extends State<DebitNoteDetailScreen>
    with SingleTickerProviderStateMixin {
  Widget _buildToggleButton(String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? widget.themeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: appTextStyle(
            color: isActive ? Colors.white : Colors.grey[600],
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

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
  // When true, Ledger tab was opened by a VT/LgrGrp drill-down — skip auto-reset.
  bool _skipLgrFetch = false;

  final DebitNoteViewModel debitNoteController = Get.put(DebitNoteViewModel());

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

  final List<Map<String, dynamic>> customers = [
    {'name': 'New Mahendra Ele', 'amount': '₹ 12,50,000', 'orders': 15},
    {'name': 'Surana Sub Pump', 'amount': '₹ 8,30,000', 'orders': 12},
    {'name': 'Raj Electricals', 'amount': '₹ 6,75,000', 'orders': 9},
    {'name': 'Shree Krishna Traders', 'amount': '₹ 4,20,000', 'orders': 7},
    {'name': 'Patel Industries', 'amount': '₹ 3,90,000', 'orders': 5},
  ];

  final List<Map<String, dynamic>> recentItems = [
    {'name': 'Submersible Pump 5HP', 'qty': '25 Pcs', 'amount': '₹ 3,75,000'},
    {'name': 'Copper Wire 2.5mm', 'qty': '500 Mtr', 'amount': '₹ 1,25,000'},
    {'name': 'MCB Switch 32A', 'qty': '100 Pcs', 'amount': '₹ 45,000'},
    {'name': 'LED Panel Light 18W', 'qty': '200 Pcs', 'amount': '₹ 1,60,000'},
    {'name': 'PVC Pipe 4 inch', 'qty': '150 Mtr', 'amount': '₹ 67,500'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      debitNoteController.searchText.value = '';
      debitNoteController.selectedLgrCode.value = '';
      debitNoteController.selectedLgrName.value = '';
      try {
        (debitNoteController as dynamic).selectedLgrCodes.clear();
      } catch (e) {}
      try {
        (debitNoteController as dynamic).selectedLgrNames.clear();
      } catch (e) {}
      try {
        (debitNoteController as dynamic).selectedLgrGrpID.value = '';
      } catch (e) {}
      try {
        (debitNoteController as dynamic).selectedLgrGrpId.value = '';
      } catch (e) {}
      try {
        (debitNoteController as dynamic).selectedVTId.value = '';
      } catch (e) {}
      try {
        (debitNoteController as dynamic).selectedLgrGrpName.value = '';
      } catch (e) {}
      try {
        (debitNoteController as dynamic).selectedVTName.value = '';
      } catch (e) {}
      if (widget.initialDateRange != null) {
        debitNoteController.updateDateRange(widget.initialDateRange!);
      }
      // Fetch initial data inside post-frame callback after date range is updated
      if (debitNoteController.monthData.isEmpty) {
        debitNoteController.fetchMonthData();
      }
    });
    _tabController = TabController(
      initialIndex: selectedTab,
      length: tabs.length,
      vsync: this,
    );
    _tabController.addListener(() {
      if (!mounted) return;
      if (!_tabController.indexIsChanging) {
        setState(() => selectedTab = _tabController.index);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          // Fetch data based on the selected tab
          switch (_tabController.index) {
            case 0: // Month
              if (!debitNoteController.hasFetched.value &&
                  debitNoteController.monthData.isEmpty) {
                debitNoteController.fetchMonthData();
              }

              break;
            case 1: // Bill
              debitNoteController.fetchBillData();
              break;
            case 2: // Ledger
              if (_skipLgrFetch) {
                _skipLgrFetch = false;
              } else {
                debitNoteController.selectedVTId.value = '';
                debitNoteController.selectedVTName.value = '';
                debitNoteController.selectedLgrGrpID.value = '';
                debitNoteController.selectedLgrGrpName.value = '';
                debitNoteController.fetchLgrData();
              }
              break;
            case 3: // Stock Item
              debitNoteController.fetchStockItemData();
              break;
            case 4: // Voucher Type
              debitNoteController.fetchVTData();
              break;
            case 5: // Ledger Group
              debitNoteController.fetchLgrGrpData();
              break;
            case 6: // Stock Group
              debitNoteController.fetchStockGroupData();
              break;
            case 7: // Stock Category
              debitNoteController.fetchStockCategoryData();
              break;
          }
          _scrollToTab(selectedTab);
        });
      }
    });
    _billPageWorker = ever(
      debitNoteController.billCurrentPage,
      (_) => _scrollBillToTop(),
    );
    _billPageSizeWorker = ever(
      debitNoteController.billPageSize,
      (_) => _scrollBillToTop(),
    );
    _lgrPageWorker = ever(
      debitNoteController.ledgerCurrentPage,
      (_) => _scrollLedgerToTop(),
    );
    _lgrPageSizeWorker = ever(
      debitNoteController.ledgerPageSize,
      (_) => _scrollLedgerToTop(),
    );
    _stockItemPageWorker = ever(
      debitNoteController.stockItemCurrentPage,
      (_) => _scrollStockListToTop(_stockItemScrollController),
    );
    _stockItemPageSizeWorker = ever(
      debitNoteController.stockItemPageSize,
      (_) => _scrollStockListToTop(_stockItemScrollController),
    );
    _stockGroupPageWorker = ever(
      debitNoteController.stockGroupCurrentPage,
      (_) => _scrollStockListToTop(_stockGroupScrollController),
    );
    _stockGroupPageSizeWorker = ever(
      debitNoteController.stockGroupPageSize,
      (_) => _scrollStockListToTop(_stockGroupScrollController),
    );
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
    debitNoteController.searchText.value = '';
    super.dispose();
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
              height: 158 + headerInset(context), // Fixed height for header + date selector with clean spacing
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Header Background (10% 7A6BFF) — matches Dashboard
                  Container(
                    height: 133 + headerInset(context),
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
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Back Button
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
                          // Title + subtitle OR search text field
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
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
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
                                        debitNoteController.searchText.value =
                                            value;
                                      },
                                    ),
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        widget.title,
                                        style: appTextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: Color(0xFF0F172A),
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                      Text(
                                        'Debit voucher register',
                                        style: appTextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                          SizedBox(width: 8),
                          // PDF Trigger Button
                          if (kPdfReady)
                            GestureDetector(
                              onTap: () {
                                if (selectedTab == 0) {
                                  if (debitNoteController
                                          .filteredMonthData
                                          .length >
                                      500) {
                                    Get.snackbar(
                                      "Too Much Data",
                                      "Cannot generate PDF for more than 500 months. Please filter your search.",
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white,
                                    );
                                    return;
                                  }
                                  AppToast.show('Report PDF opens here');
                                } else if (selectedTab == 1) {
                                  if (debitNoteController
                                          .filteredBillData
                                          .length >
                                      500) {
                                    Get.snackbar(
                                      "Too Much Data",
                                      "Cannot generate PDF for more than 500 bills. Please filter your search.",
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white,
                                    );
                                    return;
                                  }
                                  AppToast.show('Report PDF opens here');
                                } else if (selectedTab == 2) {
                                  if (debitNoteController
                                          .filteredLgrData
                                          .length >
                                      500) {
                                    Get.snackbar(
                                      "Too Much Data",
                                      "Cannot generate PDF for more than 500 ledgers. Please filter your search.",
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white,
                                    );
                                    return;
                                  }
                                  AppToast.show('Report PDF opens here');
                                } else if (selectedTab == 3) {
                                  if (debitNoteController
                                          .filteredStockItemData
                                          .length >
                                      500) {
                                    Get.snackbar(
                                      "Too Much Data",
                                      "Cannot generate PDF for more than 500 items. Please filter your search.",
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white,
                                    );
                                    return;
                                  }
                                  AppToast.show('Report PDF opens here');
                                } else if (selectedTab == 4) {
                                  if (debitNoteController
                                          .filteredVTData
                                          .length >
                                      500) {
                                    Get.snackbar(
                                      "Too Much Data",
                                      "Cannot generate PDF for more than 500 types. Please filter your search.",
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white,
                                    );
                                    return;
                                  }
                                  AppToast.show('Report PDF opens here');
                                } else if (selectedTab == 5) {
                                  if (debitNoteController
                                          .filteredLgrGrpData
                                          .length >
                                      500) {
                                    Get.snackbar(
                                      "Too Much Data",
                                      "Cannot generate PDF for more than 500 groups. Please filter your search.",
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white,
                                    );
                                    return;
                                  }
                                  AppToast.show('Report PDF opens here');
                                } else if (selectedTab == 6) {
                                  if (debitNoteController
                                          .filteredStockGroupData
                                          .length >
                                      500) {
                                    Get.snackbar(
                                      "Too Much Data",
                                      "Cannot generate PDF for more than 500 groups. Please filter your search.",
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white,
                                    );
                                    return;
                                  }
                                  AppToast.show('Report PDF opens here');
                                } else if (selectedTab == 7) {
                                  if (debitNoteController
                                          .filteredStockCategoryData
                                          .length >
                                      500) {
                                    Get.snackbar(
                                      "Too Much Data",
                                      "Cannot generate PDF for more than 500 categories. Please filter your search.",
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white,
                                    );
                                    return;
                                  }
                                  AppToast.show('Report PDF opens here');
                                }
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
                          // Search Button
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (isSearching) {
                                  isSearching = false;
                                  searchControllerField.clear();
                                  debitNoteController.searchText.value = '';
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
                  // Floating Date Selector Centered
                  Positioned(
                    top: 108 + headerInset(context),
                    left: 0,
                    right: 0,
                    child: Container(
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
                          _buildArrowButton(
                            Icons.chevron_left_rounded,
                            _previousDateRange,
                          ),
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
                                    debitNoteController.dateRangeText,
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
                          _buildArrowButton(
                            Icons.chevron_right_rounded,
                            _nextDateRange,
                          ),
                        ],
                      ),
                    ),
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
            _buildTabs(),

            // CONTENT SECTION
            Expanded(
              child: SafeArea(
                top: false,
                bottom: true,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildMonthList(), // Month — API data
                    _buildBillList(), // Bill — API data
                    _buildDebitNoteLedgerList(), // Ledger — API data
                    _buildDebitNoteStockItemList(), // Stock Item
                    _buildVTList(), // Voucher Type — API data
                    _buildDebitNoteLgrGrpList(), // Ledger Group — API data
                    _buildDebitNoteStockGroupList(), // Stock Group
                    _buildDebitNoteStockCategoryList(), // Stock Category
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalAmountCard() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.zero,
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
                Text(
                  isNet ? 'Total Net Amount' : 'Total Gross Amount',
                  style: appTextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      _buildToggleButton(
                        'Gross',
                        !isNet,
                        () => setState(() => isNet = false),
                      ),
                      _buildToggleButton(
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
                        if (selectedTab == 1) {
                          isTabLoading =
                              debitNoteController.isBillLoading.value;
                        } else if (selectedTab == 2) {
                          isTabLoading = debitNoteController.isLgrLoading.value;
                        } else if (selectedTab == 5) {
                          isTabLoading =
                              debitNoteController.isLgrGrpLoading.value;
                        } else if (selectedTab == 4) {
                          isTabLoading = debitNoteController.isVTLoading.value;
                        } else if (selectedTab == 3) {
                          isTabLoading =
                              debitNoteController.isStockItemLoading.value;
                        } else if (selectedTab == 7) {
                          isTabLoading =
                              debitNoteController.isStockCategoryLoading.value;
                        } else if (selectedTab == 6) {
                          isTabLoading =
                              debitNoteController.isStockGroupLoading.value;
                        } else if (selectedTab == 0) {
                          isTabLoading = debitNoteController.isLoading.value;
                        }

                        if (isTabLoading) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: SkeletonBox(width: 140, height: 24),
                          );
                        }

                        String displayValue = widget.totalValue;
                        if (selectedTab == 1) {
                          displayValue = isNet
                              ? '₹ ${debitNoteController.formattedBillNetTotal}'
                              : '₹ ${debitNoteController.formattedBillTotal}';
                        } else if (selectedTab == 2) {
                          displayValue = isNet
                              ? '₹ ${debitNoteController.formattedLgrNetTotal}'
                              : '₹ ${debitNoteController.formattedLgrTotal}';
                        } else if (selectedTab == 5) {
                          displayValue = isNet
                              ? '₹ ${debitNoteController.formattedLgrGrpNetTotal}'
                              : '₹ ${debitNoteController.formattedLgrGrpTotal}';
                        } else if (selectedTab == 4) {
                          displayValue = isNet
                              ? '₹ ${debitNoteController.formattedVTNetTotal}'
                              : '₹ ${debitNoteController.formattedVTTotal}';
                        } else if (selectedTab == 3) {
                          displayValue = isNet
                              ? '₹ ${debitNoteController.formattedStockItemNetTotal}'
                              : '₹ ${debitNoteController.formattedStockItemTotal}';
                        } else if (selectedTab == 7) {
                          displayValue = isNet
                              ? '₹ ${debitNoteController.formattedStockCategoryNetTotal}'
                              : '₹ ${debitNoteController.formattedStockCategoryTotal}';
                        } else if (selectedTab == 6) {
                          displayValue = isNet
                              ? '₹ ${debitNoteController.formattedStockGroupNetTotal}'
                              : '₹ ${debitNoteController.formattedStockGroupTotal}';
                        } else if (selectedTab == 0) {
                          displayValue = isNet
                              ? '₹ ${debitNoteController.formattedNetTotal}'
                              : '₹ ${debitNoteController.formattedTotal}';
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
                      SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.trending_up,
                            color: Colors.green,
                            size: 16,
                          ),
                          SizedBox(width: 4),
                          Text(
                            isNet ? 'Net sum total' : 'Gross sum total',
                            style: appTextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: widget.themeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.trending_up,
                    color: widget.themeColor,
                    size: 24,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      height: 40,
      margin: EdgeInsets.only(top: 8, bottom: 12),
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16),
        controller: _tabScrollController,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          bool isSelected = selectedTab == index;
          return GestureDetector(
            onTap: () {
              _tabController.animateTo(index);
            },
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
      if (debitNoteController.isLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (debitNoteController.monthData.isEmpty) {
        return _buildEmptyState(
          Icons.calendar_month_rounded,
          'No monthly data found',
        );
      }

      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: debitNoteController.filteredMonthData.length,
        itemBuilder: (context, index) {
          final item = debitNoteController.filteredMonthData[index];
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

                debitNoteController.selectedDateRange.value = DateTimeRange(
                  start: startOfMonth,
                  end: endOfMonth,
                );

                _tabController.animateTo(1);
                debitNoteController.fetchMonthData();
                debitNoteController.fetchBillData();
              } catch (e, s) {
                AppErrorReporter.report(
                  e,
                  s,
                  reason: "Error navigating to month: $e",
                );
              }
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
                        style: appTextStyle(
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
                          '₹ ${isNet ? item.formattedGrandTotalAmt : item.formattedAmount}',
                          textAlign: TextAlign.right,
                          style: appTextStyle(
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
                          style: appTextStyle(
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

  Widget _buildVTList() {
    return Obx(() {
      if (debitNoteController.isVTLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (debitNoteController.filteredVTData.isEmpty) {
        return _buildEmptyState(
          Icons.confirmation_number_rounded,
          'No voucher type data found',
        );
      }

      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: debitNoteController.filteredVTData.length,
        itemBuilder: (context, index) {
          final item = debitNoteController.filteredVTData[index];
          return InkWell(
            onTap: () {
              debitNoteController.fetchLgrData(
                voucherTypeId: item.voucherTypeId.isNotEmpty
                    ? item.voucherTypeId
                    : null,
                voucherTypeName: item.voucherTypeName,
              );
              _skipLgrFetch = true;
              _tabController.animateTo(2);
            },
            borderRadius: BorderRadius.circular(18),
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
                        style: appTextStyle(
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
                          '₹ ${isNet ? item.formattedNetAmt : item.formattedAmount}',
                          style: appTextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            color: Color(0xffBB0808),
                            height: 1.4,
                          ),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Cr',
                          style: appTextStyle(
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

  Widget _buildArrowButton(IconData icon, VoidCallback onTap) {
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

  Widget _buildBillList() {
    return Obx(() {
      if (debitNoteController.isBillLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonBillItem.new);
      }
      if (debitNoteController.billData.isEmpty) {
        return _buildEmptyState(
          Icons.receipt_long_rounded,
          'No bill data found',
        );
      }
      return Column(
        children: [
          Obx(() {
            if (debitNoteController.selectedLgrCodes.isEmpty) {
              return SizedBox.shrink();
            }
            return Container(
              width: double.infinity,
              margin: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: List.generate(
                    debitNoteController.selectedLgrNames.length,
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
                                debitNoteController.selectedLgrCodes.removeAt(
                                  index,
                                );
                                debitNoteController.selectedLgrNames.removeAt(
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
                              debitNoteController.selectedLgrNames[index],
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
              itemCount: debitNoteController.billPagedItems.length,
              itemBuilder: (context, index) {
                final bill = debitNoteController.billPagedItems[index];
                return InkWell(
                  onTap: () {
                    toLight(
                      () => BillDetailScreen(
                        billNo: bill.voucherNo,
                        partyName:
                            "${bill.lgrName.replaceAll("u0026", "&")}    ",
                        date: bill.formattedDate,
                        voucherType: 'Debit Note',
                        netAmount: isNet
                            ? bill.formattedNetAmt
                            : bill.formattedAmount,
                        themeColor: widget.themeColor,
                        transactionId: bill.transactionId,
                        fromDate: DateFormat(PrefConfig.dateFormat).format(
                          debitNoteController.selectedDateRange.value.start,
                        ),
                        toDate: DateFormat(PrefConfig.dateFormat).format(
                          debitNoteController.selectedDateRange.value.end,
                        ),
                        regType: 'DebitNote',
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
                                  style: appTextStyle(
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
                                style: appTextStyle(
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
                          children: [
                            Text(
                              '₹ ${isNet ? bill.formattedNetAmt : bill.formattedAmount}',
                              textAlign: TextAlign.right,
                              style: appTextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                                height: 1.4,
                              ),
                            ),
                            SizedBox(height: 8),
                            if (kPdfReady)
                              ViewPdfButton(
                                rptPath: bill.rptPath,
                                title: "Debit Note: ${bill.voucherNo}",
                                dateRange: bill.formattedDate,
                                themeColor: widget.themeColor,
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
            if (debitNoteController.isBillLoading.value) {
              return SizedBox.shrink();
            }
            return PaginationBar(
              currentPage: debitNoteController.billCurrentPage.value,
              totalPages: debitNoteController.billTotalPages.value,
              pageSize: debitNoteController.billPageSize.value,
              totalRecords: debitNoteController.filteredBillData.length,
              onPageChanged: debitNoteController.goToBillPage,
              onPageSizeChanged: debitNoteController.setBillPageSize,
            );
          }),
        ],
      );
    });
  }

  Widget _buildDebitNoteLedgerList() {
    return Obx(() {
      if (debitNoteController.isLgrLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (debitNoteController.lgrData.isEmpty) {
        return _buildEmptyState(
          Icons.person_outline_rounded,
          'No ledger data found',
        );
      }
      return Column(
        children: [
          Obx(() {
            final hasLgrGrpFilter =
                debitNoteController.selectedLgrGrpName.value.isNotEmpty;
            final hasVTFilter =
                debitNoteController.selectedVTName.value.isNotEmpty;
            if (!hasLgrGrpFilter && !hasVTFilter) {
              return SizedBox.shrink();
            }
            return Column(
              children: [
                if (hasLgrGrpFilter)
                  Container(
                    margin: EdgeInsets.fromLTRB(16, 8, 16, 0),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                            'Ledger Group: ${debitNoteController.selectedLgrGrpName.value}'
                            "    ",
                            style: appTextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: widget.themeColor,
                            ),
                            mode: TextScrollMode.endless,
                            velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                            delayBefore: Duration(milliseconds: 500),
                            pauseBetween: Duration(milliseconds: 1000),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => debitNoteController.clearLgrFilter(),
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
                    margin: EdgeInsets.fromLTRB(16, 8, 16, 0),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                            'Voucher Type: ${debitNoteController.selectedVTName.value}'
                            "    ",
                            style: appTextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                            mode: TextScrollMode.endless,
                            velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                            delayBefore: Duration(milliseconds: 500),
                            pauseBetween: Duration(milliseconds: 1000),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => debitNoteController.clearVTFilter(),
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
            );
          }),
          Expanded(
            child: ListView.builder(
              controller: _lgrScrollController,
              padding: EdgeInsets.all(16),
              itemCount: debitNoteController.ledgerPagedItems.length,
              itemBuilder: (context, index) {
                final item = debitNoteController.ledgerPagedItems[index];
                return InkWell(
                  onTap: () {
                    debitNoteController.selectedVTId.value = '';
                    debitNoteController.selectedVTName.value = '';
                    debitNoteController.selectedLgrGrpID.value = '';
                    debitNoteController.selectedLgrGrpName.value = '';
                    if (!debitNoteController.selectedLgrCodes.contains(
                      item.lgrId,
                    )) {
                      debitNoteController.selectedLgrCodes.add(item.lgrId);
                      debitNoteController.selectedLgrNames.add(item.lgrName);
                    }
                    _tabController.animateTo(1);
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
                              "assets/images/icons/filter_data_icons/Ledger.svg",
                              width: 22,
                              height: 22,
                            ),
                          ),
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: 32.0),
                            child: TextScroll(
                              "${item.lgrName ?? ''}    ",
                              style: appTextStyle(
                                fontSize: 17,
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
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '₹ ${isNet ? item.formattedNetAmt : item.formattedAmount}',
                              style: appTextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w400,
                                color: Color(0xffBB0808),
                                height: 1.4,
                              ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Cr',
                              style: appTextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Color(0xffBB0808),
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
            if (debitNoteController.isLgrLoading.value) {
              return SizedBox.shrink();
            }
            return PaginationBar(
              currentPage: debitNoteController.ledgerCurrentPage.value,
              totalPages: debitNoteController.ledgerTotalPages.value,
              pageSize: debitNoteController.ledgerPageSize.value,
              totalRecords: debitNoteController.filteredLgrData.length,
              onPageChanged: debitNoteController.goToLedgerPage,
              onPageSizeChanged: debitNoteController.setLedgerPageSize,
            );
          }),
        ],
      );
    });
  }

  Widget _buildDebitNoteLgrGrpList() {
    return Obx(() {
      if (debitNoteController.isLgrGrpLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (debitNoteController.filteredLgrGrpData.isEmpty) {
        return _buildEmptyState(
          Icons.group_work_rounded,
          'No ledger group data found',
        );
      }
      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: debitNoteController.filteredLgrGrpData.length,
        itemBuilder: (context, index) {
          final item = debitNoteController.filteredLgrGrpData[index];
          return InkWell(
            onTap: () {
              debitNoteController.fetchLgrData(
                lgrGrpId: item.lgrGrpID.isNotEmpty ? item.lgrGrpID : null,
                lgrGrpName: item.lgrGrpName,
              );
              _skipLgrFetch = true;
              _tabController.animateTo(2); // Navigate to Ledger tab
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
                        "${item.lgrGrpName ?? ''}    ",
                        style: appTextStyle(
                          fontSize: 17,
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '₹ ${isNet ? item.formattedNetAmt : item.formattedAmount}',
                        style: appTextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w400,
                          color: Color(0xffBB0808),
                          height: 1.4,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Cr',
                        style: appTextStyle(
                          fontSize: 12,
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
          );
        },
      );
    });
  }

  void _scrollToTab(int index) {
    if (!_tabScrollController.hasClients) return;

    double position =
        (index * 110.0) - (MediaQuery.of(context).size.width / 2) + 60.0;
    double maxScroll = _tabScrollController.position.maxScrollExtent;
    position = position.clamp(0.0, maxScroll);

    _tabScrollController.animateTo(
      position,
      duration: Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Widget _buildDebitNoteStockItemList() {
    return Obx(() {
      if (debitNoteController.isStockItemLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (debitNoteController.filteredStockItemData.isEmpty) {
        return _buildEmptyState(
          Icons.inventory_2_rounded,
          'No stock item data found',
        );
      }

      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _stockItemScrollController,
              padding: EdgeInsets.all(16),
              itemCount: debitNoteController.stockItemPagedItems.length,
              itemBuilder: (context, index) {
                final item = debitNoteController.stockItemPagedItems[index];
                return Container(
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
                              Padding(
                                padding: EdgeInsets.only(right: 32.0),
                                child: TextScroll(
                                  "${item.itemName}    ",
                                  style: appTextStyle(
                                    fontSize: 17,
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
                                ),
                              ),
                              SizedBox(height: 4),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${item.formattedQuantity} ${item.umSymbol}',
                                  style: appTextStyle(
                                    fontSize: 15,
                                    color: Color(0xff9E9E9E),
                                    fontWeight: FontWeight.w400,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹ ${isNet ? item.formattedNetAmt : item.formattedTaxableValue}',
                          style: appTextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w400,
                            color: Color(0xffBB0808),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          PaginationBar(
            currentPage: debitNoteController.stockItemCurrentPage.value,
            totalPages: debitNoteController.stockItemTotalPages.value,
            pageSize: debitNoteController.stockItemPageSize.value,
            totalRecords: debitNoteController.filteredStockItemData.length,
            onPageChanged: debitNoteController.goToStockItemPage,
            onPageSizeChanged: debitNoteController.setStockItemPageSize,
          ),
        ],
      );
    });
  }

  Widget _buildDebitNoteStockGroupList() {
    return Obx(() {
      if (debitNoteController.isStockGroupLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (debitNoteController.filteredStockGroupData.isEmpty) {
        return _buildEmptyState(
          Icons.category_rounded,
          'No stock group data found',
        );
      }

      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _stockGroupScrollController,
              padding: EdgeInsets.all(16),
              itemCount: debitNoteController.stockGroupPagedItems.length,
              itemBuilder: (context, index) {
                final item = debitNoteController.stockGroupPagedItems[index];
                return Container(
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
                                  "${item.subGroup ?? ''}    ",
                                  style: appTextStyle(
                                    fontSize: 17,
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
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${item.formattedQuantity} ${item.umSymbol}',
                                  style: appTextStyle(
                                    fontSize: 15,
                                    color: Color(0xff9E9E9E),
                                    fontWeight: FontWeight.w400,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 14),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '₹ ${isNet ? item.formattedNetAmt : item.formattedTaxableValue}',
                              style: appTextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w400,
                                color: Color(0xffBB0808),
                                height: 1.4,
                              ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Cr',
                              style: appTextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Color(0xffBB0808),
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
          PaginationBar(
            currentPage: debitNoteController.stockGroupCurrentPage.value,
            totalPages: debitNoteController.stockGroupTotalPages.value,
            pageSize: debitNoteController.stockGroupPageSize.value,
            totalRecords: debitNoteController.filteredStockGroupData.length,
            onPageChanged: debitNoteController.goToStockGroupPage,
            onPageSizeChanged: debitNoteController.setStockGroupPageSize,
          ),
        ],
      );
    });
  }

  Widget _buildDebitNoteStockCategoryList() {
    return Obx(() {
      if (debitNoteController.isStockCategoryLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (debitNoteController.filteredStockCategoryData.isEmpty) {
        return _buildEmptyState(
          Icons.style_rounded,
          'No stock category data found',
        );
      }

      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: debitNoteController.filteredStockCategoryData.length,
        itemBuilder: (context, index) {
          final item = debitNoteController.filteredStockCategoryData[index];
          return Container(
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
                            "${item.mainGroup ?? ''}    ",
                            style: appTextStyle(
                              fontSize: 17,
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
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${item.formattedQuantity} ${item.umSymbol}',
                            style: appTextStyle(
                              fontSize: 15,
                              color: Color(0xff9E9E9E),
                              fontWeight: FontWeight.w400,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 14),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '₹ ${isNet ? item.formattedNetAmt : item.formattedTaxableValue}',
                        style: appTextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w400,
                          color: Color(0xffBB0808),
                          height: 1.4,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Cr',
                        style: appTextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Color(0xffBB0808),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Future<void> _showDateFilterSheet() async {
    final picked = await showCommonDatePicker(
      context: context,
      initialDateRange: debitNoteController.selectedDateRange.value,
      themeColor: widget.themeColor,
    );
    if (picked != null) {
      setState(() {
        debitNoteController.selectedDateRange.value = picked;
      });
      _refreshData();
    }
  }

  void _refreshData() {
    switch (selectedTab) {
      case 0:
        debitNoteController.fetchMonthData();
        break;
      case 1:
        debitNoteController.fetchBillData();
        break;
      case 2:
        debitNoteController.fetchLgrData();
        break;
      case 3:
        debitNoteController.fetchStockItemData();
        break;
      case 4:
        debitNoteController.fetchVTData();
        break;
      case 5:
        debitNoteController.fetchLgrGrpData();
        break;
      case 6:
        debitNoteController.fetchStockGroupData();
        break;
      case 7:
        debitNoteController.fetchStockCategoryData();
        break;
    }
  }

  void _previousDateRange() {
    setState(() {
      debitNoteController.selectedDateRange.value = debitNoteController
          .selectedDateRange
          .value
          .shiftFinancialYear(-1);
    });
    _refreshData();
  }

  void _nextDateRange() {
    setState(() {
      debitNoteController.selectedDateRange.value = debitNoteController
          .selectedDateRange
          .value
          .shiftFinancialYear(1);
    });
    _refreshData();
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
}
