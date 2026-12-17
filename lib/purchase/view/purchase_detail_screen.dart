// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// purchase_detail_screen.dart — the Denim app's Purchase screen (colours follow the theme, static data).

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/purchase/viewmodel/purchase_register_viewmodel.dart';
import 'package:erp_app/bill_detail/view/bill_detail_screen.dart';
import 'package:erp_app/common/widget/skeleton_widget.dart';
import 'package:erp_app/common/utils/date_extension.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:erp_app/common/widget/common_date_filter_sheet.dart';
import 'package:erp_app/common/widget/pagination_bar.dart';

class PurchaseDetailScreen extends StatefulWidget {
  final String title;
  final String totalValue;
  final Color themeColor;

  final DateTimeRange? initialDateRange;

  const PurchaseDetailScreen({
    super.key,
    required this.title,
    required this.totalValue,
    required this.themeColor,
    this.initialDateRange,
  });

  @override
  State<PurchaseDetailScreen> createState() => _PurchaseDetailScreenState();
}

class _PurchaseDetailScreenState extends State<PurchaseDetailScreen>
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
  // When true, Ledger tab was opened by a VT/LgrGrp drill-down — skip auto-reset.
  bool _skipLgrFetch = false;

  final PurchaseRegisterViewModel purchaseController = Get.put(
    PurchaseRegisterViewModel(),
  );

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
      purchaseController.searchText.value = '';
      purchaseController.selectedLgrCode.value = '';
      purchaseController.selectedLgrName.value = '';
      try {
        (purchaseController as dynamic).selectedLgrCodes.clear();
      } catch (e) {}
      try {
        (purchaseController as dynamic).selectedLgrNames.clear();
      } catch (e) {}
      try {
        (purchaseController as dynamic).selectedLgrGrpID.value = '';
      } catch (e) {}
      try {
        (purchaseController as dynamic).selectedLgrGrpId.value = '';
      } catch (e) {}
      try {
        (purchaseController as dynamic).selectedVTId.value = '';
      } catch (e) {}
      try {
        (purchaseController as dynamic).selectedLgrGrpName.value = '';
      } catch (e) {}
      try {
        (purchaseController as dynamic).selectedVTName.value = '';
      } catch (e) {}
      if (widget.initialDateRange != null) {
        purchaseController.updateDateRange(widget.initialDateRange!);
      }
      // Fetch initial data inside post-frame callback after date range is updated
      if (purchaseController.monthData.isEmpty) {
        purchaseController.fetchMonthData();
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
          // Fetch data when Month tab is selected
          if (_tabController.index == 0) {
            if (purchaseController.monthData.isEmpty) {
              purchaseController.fetchMonthData();
            }
          }
          if (_tabController.index == 1 &&
              purchaseController.billData.isEmpty) {
            purchaseController.fetchBillData();
          }
          if (_tabController.index == 2) {
            if (_skipLgrFetch) {
              _skipLgrFetch = false;
            } else {
              purchaseController.selectedVTId.value = '';
              purchaseController.selectedVTName.value = '';
              purchaseController.selectedLgrGrpID.value = '';
              purchaseController.selectedLgrGrpName.value = '';
              purchaseController.fetchLgrData();
            }
          }
          if (_tabController.index == 5 &&
              purchaseController.lgrGrpData.isEmpty) {
            purchaseController.fetchLgrGrpData();
          }
          if (_tabController.index == 4 && purchaseController.vtData.isEmpty) {
            purchaseController.fetchVTData();
          }
          if (_tabController.index == 3 &&
              purchaseController.stockItemData.isEmpty) {
            purchaseController.fetchStockItemData();
          }
          if (_tabController.index == 7 &&
              purchaseController.stockCategoryData.isEmpty) {
            purchaseController.fetchStockCategoryData();
          }
          if (_tabController.index == 6 &&
              purchaseController.stockGroupData.isEmpty) {
            purchaseController.fetchStockGroupData();
          }
          _scrollToTab(selectedTab);
        });
      }
    });
    _billPageWorker = ever(
      purchaseController.billCurrentPage,
      (_) => _scrollBillToTop(),
    );
    _billPageSizeWorker = ever(
      purchaseController.billPageSize,
      (_) => _scrollBillToTop(),
    );
    _lgrPageWorker = ever(
      purchaseController.ledgerCurrentPage,
      (_) => _scrollLedgerToTop(),
    );
    _lgrPageSizeWorker = ever(
      purchaseController.ledgerPageSize,
      (_) => _scrollLedgerToTop(),
    );
    _stockItemPageWorker = ever(
      purchaseController.stockItemCurrentPage,
      (_) => _scrollStockListToTop(_stockItemScrollController),
    );
    _stockItemPageSizeWorker = ever(
      purchaseController.stockItemPageSize,
      (_) => _scrollStockListToTop(_stockItemScrollController),
    );
    _stockGroupPageWorker = ever(
      purchaseController.stockGroupCurrentPage,
      (_) => _scrollStockListToTop(_stockGroupScrollController),
    );
    _stockGroupPageSizeWorker = ever(
      purchaseController.stockGroupPageSize,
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
    _billScrollController.dispose();
    _lgrPageWorker?.dispose();
    _lgrPageSizeWorker?.dispose();
    _lgrScrollController.dispose();
    _stockItemPageWorker?.dispose();
    _stockItemPageSizeWorker?.dispose();
    _stockGroupPageWorker?.dispose();
    _stockGroupPageSizeWorker?.dispose();
    _stockItemScrollController.dispose();
    _stockGroupScrollController.dispose();
    _tabController.dispose();
    _tabScrollController.dispose();
    purchaseController.searchText.value = '';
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
            SizedBox(
              height: 158, // Fixed height for header + date selector with clean spacing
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
                    top: 108,
                    left: 0,
                    right: 0,
                    child: _buildModernDateSelector(),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),

            // Total Amount Card — visible for all filters
            Padding(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 5),
              child: _buildTotalAmountCard(),
            ),

            // TABS SECTION (Scrollable pills)
            _buildModernTabs(),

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
                    _buildPurchaseLedgerList(),
                    _buildPurchaseStockItemList(),
                    _buildVTList(),
                    _buildPurchaseLgrGrpList(),
                    _buildPurchaseStockGroupList(),
                    _buildPurchaseStockCategoryList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomAppBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildCircularHeaderButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => Get.back(),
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
                        purchaseController.searchText.value = value;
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
                        'Track your Purchase',
                        style: appTextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
          ),
          _buildCircularHeaderButton(
            icon: Icons.picture_as_pdf_rounded,
            onTap: () => _handlePdfExport(),
          ),
          SizedBox(width: 12),
          _buildCircularHeaderButton(
            icon: isSearching ? Icons.close_rounded : Icons.search_rounded,
            onTap: () {
              setState(() {
                if (isSearching) {
                  isSearching = false;
                  searchControllerField.clear();
                  purchaseController.searchText.value = '';
                } else {
                  isSearching = true;
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCircularHeaderButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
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
        child: Icon(icon, color: kBrandColor, size: 20),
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
          _buildDateArrowButton(Icons.chevron_left_rounded, _previousDateRange),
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
                    purchaseController.dateRangeText,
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
          _buildDateArrowButton(Icons.chevron_right_rounded, _nextDateRange),
        ],
      ),
    );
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
                        if (selectedTab == 0) {
                          isTabLoading = purchaseController.isLoading.value;
                        } else if (selectedTab == 1) {
                          isTabLoading = purchaseController.isBillLoading.value;
                        } else if (selectedTab == 2) {
                          isTabLoading = purchaseController.isLgrLoading.value;
                        } else if (selectedTab == 3) {
                          isTabLoading =
                              purchaseController.isStockItemLoading.value;
                        } else if (selectedTab == 4) {
                          isTabLoading = purchaseController.isVTLoading.value;
                        } else if (selectedTab == 5) {
                          isTabLoading =
                              purchaseController.isLgrGrpLoading.value;
                        } else if (selectedTab == 6) {
                          isTabLoading =
                              purchaseController.isStockGroupLoading.value;
                        } else if (selectedTab == 7) {
                          isTabLoading =
                              purchaseController.isStockCategoryLoading.value;
                        }

                        String displayTotal = '0.00';
                        if (selectedTab == 0) {
                          displayTotal = isNet
                              ? purchaseController.formattedNetTotal
                              : purchaseController.formattedTotal;
                        } else if (selectedTab == 1) {
                          displayTotal = isNet
                              ? purchaseController.formattedBillNetTotal
                              : purchaseController.formattedBillTotal;
                        } else if (selectedTab == 2) {
                          displayTotal = isNet
                              ? purchaseController.formattedLgrNetTotal
                              : purchaseController.formattedLgrTotal;
                        } else if (selectedTab == 3) {
                          displayTotal = isNet
                              ? purchaseController.formattedStockItemNetTotal
                              : purchaseController.formattedStockItemTotal;
                        } else if (selectedTab == 4) {
                          displayTotal = isNet
                              ? purchaseController.formattedVTNetTotal
                              : purchaseController.formattedVTTotal;
                        } else if (selectedTab == 5) {
                          displayTotal = isNet
                              ? purchaseController.formattedLgrGrpNetTotal
                              : purchaseController.formattedLgrGrpTotal;
                        } else if (selectedTab == 6) {
                          displayTotal = isNet
                              ? purchaseController.formattedStockGroupNetTotal
                              : purchaseController.formattedStockGroupTotal;
                        } else if (selectedTab == 7) {
                          displayTotal = isNet
                              ? purchaseController
                                    .formattedStockCategoryNetTotal
                              : purchaseController.formattedStockCategoryTotal;
                        }

                        if (isTabLoading) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: SkeletonBox(width: 140, height: 24),
                          );
                        } else if (selectedTab == 0) {
                          displayTotal = isNet
                              ? purchaseController.formattedNetTotal
                              : purchaseController.formattedTotal;
                        }

                        return Text(
                          '₹ $displayTotal',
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
                  width: 164,
                  height: 55.5,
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
      if (purchaseController.isLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (purchaseController.monthData.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 60,
                color: Colors.grey[300],
              ),
              SizedBox(height: 12),
              Text(
                'No month data found',
                style: appTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: purchaseController.filteredMonthData.length,
        itemBuilder: (context, index) {
          final item = purchaseController.filteredMonthData[index];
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
                  'dd-MMM-yyyy',
                  'dd-MM-yyyy',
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

                // If rawMonth format has 3 parts (day-month-year), it's a specific day range
                DateTime start;
                DateTime end;
                if (rawMonth.split('-').length == 3 ||
                    rawMonth.split('/').length == 3) {
                  start = parsedMonthDate;
                  end = DateTime(
                    parsedMonthDate.year,
                    parsedMonthDate.month,
                    parsedMonthDate.day,
                    23,
                    59,
                    59,
                  );
                } else {
                  start = DateTime(
                    parsedMonthDate.year,
                    parsedMonthDate.month,
                    1,
                  );
                  end = DateTime(
                    parsedMonthDate.year,
                    parsedMonthDate.month + 1,
                    0,
                    23,
                    59,
                    59,
                  );
                }

                purchaseController.selectedDateRange.value = DateTimeRange(
                  start: start,
                  end: end,
                );

                _tabController.animateTo(1);
                _refreshData();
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
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Icon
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
                  // Title
                  Expanded(
                    child: Text(
                      item.month,
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                        height: 1.4,
                      ),
                    ),
                  ),
                  // Amount
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '₹ ${isNet ? item.formattedGrandTotalAmt : item.formattedAmount}',
                            textAlign: TextAlign.right,
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF43A047),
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
                              color: Color(0xFF43A047),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.grey[300],
                    size: 20,
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildBillList() {
    return Obx(() {
      if (purchaseController.isBillLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      return Column(
        children: [
          Obx(() {
            if (purchaseController.selectedLgrCodes.isEmpty) {
              return SizedBox.shrink();
            }
            return Container(
              width: double.infinity,
              margin: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(
                    purchaseController.selectedLgrNames.length,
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
                                purchaseController.selectedLgrCodes.removeAt(
                                  index,
                                );
                                purchaseController.selectedLgrNames.removeAt(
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
                              purchaseController.selectedLgrNames[index],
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
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: purchaseController.billPagedItems.length,
              itemBuilder: (context, index) {
                final bill = purchaseController.billPagedItems[index];
                return InkWell(
                  onTap: () {
                    Get.to(
                      () => BillDetailScreen(
                        billNo: bill.lgrCode,
                        partyName:
                            "${bill.lgrName.replaceAll("u0026", "&")}    ",
                        date: bill.formattedDate,
                        voucherType: 'Purchase',
                        netAmount: bill.formattedNetAmt,
                        themeColor: widget.themeColor,
                        transactionId: bill.transactionId,
                        fromDate: DateFormat(PrefConfig.dateFormat).format(
                          purchaseController.selectedDateRange.value.start,
                        ),
                        toDate: DateFormat(PrefConfig.dateFormat).format(
                          purchaseController.selectedDateRange.value.end,
                        ),
                        userId: PrefConfig.userId,
                        regType: 'Purchase',
                        rptPath: bill.rptPath,
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    margin: EdgeInsets.only(bottom: 6),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Icon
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
                            // Title and Subtitle
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(right: 32.0),
                                    child: TextScroll(
                                      "${bill.lgrName ?? ''}    ",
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
                                      pauseBetween: Duration(
                                        milliseconds: 1000,
                                      ),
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
                            // Amount
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '₹ ${isNet ? bill.formattedNetAmt : bill.formattedAmount}',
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
                                // View PDF button
                                GestureDetector(
                                  onTap: () {
                                    if (bill.rptPath.isNotEmpty) {
                                      AppToast.show('Bill PDF opens here');
                                    } else {
                                      Get.snackbar(
                                        "Info",
                                        "PDF path not available",
                                        snackPosition: SnackPosition.BOTTOM,
                                        backgroundColor: Colors.blue
                                            .withOpacity(0.8),
                                        colorText: Colors.white,
                                      );
                                    }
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
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Obx(() {
            if (purchaseController.isBillLoading.value) {
              return SizedBox.shrink();
            }
            return PaginationBar(
              currentPage: purchaseController.billCurrentPage.value,
              totalPages: purchaseController.billTotalPages.value,
              pageSize: purchaseController.billPageSize.value,
              totalRecords: purchaseController.filteredBillData.length,
              onPageChanged: purchaseController.goToBillPage,
              onPageSizeChanged: purchaseController.setBillPageSize,
            );
          }),
        ],
      );
    });
  }

  Widget _buildVTList() {
    return Obx(() {
      if (purchaseController.isVTLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (purchaseController.filteredVTData.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.confirmation_number_outlined,
                size: 60,
                color: Colors.grey[300],
              ),
              SizedBox(height: 12),
              Text(
                'No voucher type data found',
                style: appTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: purchaseController.filteredVTData.length,
        itemBuilder: (context, index) {
          final item = purchaseController.filteredVTData[index];
          return InkWell(
            onTap: () {
              purchaseController.fetchLgrData(
                voucherTypeId: item.voucherTypeId.isNotEmpty
                    ? item.voucherTypeId
                    : null,
                voucherTypeName: item.voucherTypeName,
              );
              _skipLgrFetch = true;
              _tabController.animateTo(2);
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: EdgeInsets.only(bottom: 6),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Icon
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
                  // Title
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: 32.0),
                      child: TextScroll(
                        "${item.voucherTypeName}    ",
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                          height: 1.4,
                        ),
                        mode: TextScrollMode.endless,
                        velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                        delayBefore: Duration(milliseconds: 500),
                        pauseBetween: Duration(milliseconds: 1000),
                      ),
                    ),
                  ),
                  // Amount
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '₹ ${isNet ? item.formattedNetAmt : item.formattedAmount}',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF43A047),
                          height: 1.4,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Cr',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF43A047),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.grey[300],
                    size: 20,
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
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

  Widget _buildPurchaseLedgerList() {
    return Obx(() {
      if (purchaseController.isLgrLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (purchaseController.lgrData.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 60,
                color: Colors.grey[300],
              ),
              SizedBox(height: 12),
              Text(
                'No ledger data found',
                style: appTextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        );
      }
      return Column(
        children: [
          Obx(() {
            final hasLgrGrpFilter =
                purchaseController.selectedLgrGrpName.value.isNotEmpty;
            final hasVTFilter =
                purchaseController.selectedVTName.value.isNotEmpty;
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
                      color: kBrandColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kBrandColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.filter_list, size: 18, color: kBrandColor),
                        SizedBox(width: 8),
                        Expanded(
                          child: TextScroll(
                            'Ledger Group: ${purchaseController.selectedLgrGrpName.value}'
                            "    ",
                            style: appTextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: kBrandColor,
                            ),
                            mode: TextScrollMode.endless,
                            velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                            delayBefore: Duration(milliseconds: 500),
                            pauseBetween: Duration(milliseconds: 1000),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => purchaseController.clearLgrFilter(),
                          child: Icon(
                            Icons.close,
                            size: 18,
                            color: kBrandColor,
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
                      color: kAccentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kAccentColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.confirmation_number_outlined,
                          size: 18,
                          color: kAccentColor,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: TextScroll(
                            'Voucher Type: ${purchaseController.selectedVTName.value}'
                            "    ",
                            style: appTextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: kAccentColor,
                            ),
                            mode: TextScrollMode.endless,
                            velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                            delayBefore: Duration(milliseconds: 500),
                            pauseBetween: Duration(milliseconds: 1000),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => purchaseController.clearVTFilter(),
                          child: Icon(
                            Icons.close,
                            size: 18,
                            color: kAccentColor,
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
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: purchaseController.ledgerPagedItems.length,
              itemBuilder: (context, index) {
                final item = purchaseController.ledgerPagedItems[index];
                return InkWell(
                  onTap: () {
                    purchaseController.selectedVTId.value = '';
                    purchaseController.selectedVTName.value = '';
                    purchaseController.selectedLgrGrpID.value = '';
                    purchaseController.selectedLgrGrpName.value = '';
                    if (!purchaseController.selectedLgrCodes.contains(
                      item.lgrId,
                    )) {
                      purchaseController.selectedLgrCodes.add(item.lgrId);
                      purchaseController.selectedLgrNames.add(item.lgrName);
                    }
                    _tabController.animateTo(1);
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    margin: EdgeInsets.only(bottom: 6),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                              "${item.lgrName.replaceAll("u0026", "&")}    ",
                              style: GoogleFonts.inter(
                                fontSize: 15,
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
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF43A047),
                                height: 1.4,
                              ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Cr',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF43A047),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.grey[300],
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Obx(() {
            if (purchaseController.isLgrLoading.value) {
              return SizedBox.shrink();
            }
            return PaginationBar(
              currentPage: purchaseController.ledgerCurrentPage.value,
              totalPages: purchaseController.ledgerTotalPages.value,
              pageSize: purchaseController.ledgerPageSize.value,
              totalRecords: purchaseController.filteredLgrData.length,
              onPageChanged: purchaseController.goToLedgerPage,
              onPageSizeChanged: purchaseController.setLedgerPageSize,
            );
          }),
        ],
      );
    });
  }

  Widget _buildPurchaseLgrGrpList() {
    return Obx(() {
      if (purchaseController.isLgrGrpLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (purchaseController.filteredLgrGrpData.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.group_work_outlined,
                size: 60,
                color: Colors.grey[300],
              ),
              SizedBox(height: 12),
              Text(
                'No ledger group data found',
                style: appTextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        );
      }
      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: purchaseController.filteredLgrGrpData.length,
        itemBuilder: (context, index) {
          final item = purchaseController.filteredLgrGrpData[index];
          return InkWell(
            onTap: () {
              purchaseController.fetchLgrData(
                lgrGrpId: item.lgrGrpID.isNotEmpty ? item.lgrGrpID : null,
                lgrGrpName: item.lgrGrpName,
              );
              _skipLgrFetch = true;
              _tabController.animateTo(2);
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: EdgeInsets.only(bottom: 6),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Icon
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
                  // Title
                  Expanded(
                    child: SizedBox(
                      height: 24,
                      child: TextScroll(
                        "${item.lgrGrpName ?? ''}    ",
                        style: GoogleFonts.inter(
                          fontSize: 15,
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
                  // Amount
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '₹ ${isNet ? item.formattedNetAmt : item.formattedAmount}',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF43A047),
                          height: 1.4,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Cr',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF43A047),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.grey[300],
                    size: 20,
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

  Widget _buildPurchaseStockItemList() {
    return Obx(() {
      if (purchaseController.isStockItemLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (purchaseController.filteredStockItemData.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 60,
                color: Colors.grey[300],
              ),
              SizedBox(height: 12),
              Text(
                'No stock item data found',
                style: appTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _stockItemScrollController,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: purchaseController.stockItemPagedItems.length,
              itemBuilder: (context, index) {
                final item = purchaseController.stockItemPagedItems[index];
                return GestureDetector(
                  onTap: null,
                  child: Container(
                    margin: EdgeInsets.only(bottom: 6),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Icon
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
                        // Title and Subtitle
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(right: 32.0),
                                child: TextScroll(
                                  "${item.itemName}    ",
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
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
                              Text(
                                '${item.formattedQuantity} ${item.umSymbol}',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xff9E9E9E),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Amount
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '₹ ${isNet ? item.formattedNetAmt : item.formattedTaxableValue}',
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF43A047),
                                height: 1.4,
                              ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Cr',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF43A047),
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
            currentPage: purchaseController.stockItemCurrentPage.value,
            totalPages: purchaseController.stockItemTotalPages.value,
            pageSize: purchaseController.stockItemPageSize.value,
            totalRecords: purchaseController.filteredStockItemData.length,
            onPageChanged: purchaseController.goToStockItemPage,
            onPageSizeChanged: purchaseController.setStockItemPageSize,
          ),
        ],
      );
    });
  }

  Widget _buildPurchaseStockGroupList() {
    return Obx(() {
      if (purchaseController.isStockGroupLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (purchaseController.filteredStockGroupData.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.layers_outlined, size: 60, color: Colors.grey[300]),
              SizedBox(height: 12),
              Text(
                'No stock group data found',
                style: appTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _stockGroupScrollController,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: purchaseController.stockGroupPagedItems.length,
              itemBuilder: (context, index) {
                final item = purchaseController.stockGroupPagedItems[index];
                return GestureDetector(
                  onTap: null,
                  child: Container(
                    margin: EdgeInsets.only(bottom: 6),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Icon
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
                        // Title and Subtitle
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 24,
                                child: TextScroll(
                                  "${item.subGroup ?? ''}    ",
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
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
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xff9E9E9E),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Amount
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '₹ ${isNet ? item.formattedNetAmt : item.formattedTaxableValue}',
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF43A047),
                                height: 1.4,
                              ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Cr',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF43A047),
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
            currentPage: purchaseController.stockGroupCurrentPage.value,
            totalPages: purchaseController.stockGroupTotalPages.value,
            pageSize: purchaseController.stockGroupPageSize.value,
            totalRecords: purchaseController.filteredStockGroupData.length,
            onPageChanged: purchaseController.goToStockGroupPage,
            onPageSizeChanged: purchaseController.setStockGroupPageSize,
          ),
        ],
      );
    });
  }

  Widget _buildPurchaseStockCategoryList() {
    return Obx(() {
      if (purchaseController.isStockCategoryLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (purchaseController.filteredStockCategoryData.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.category_outlined, size: 60, color: Colors.grey[300]),
              SizedBox(height: 12),
              Text(
                'No stock category data found',
                style: appTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: purchaseController.filteredStockCategoryData.length,
        itemBuilder: (context, index) {
          final item = purchaseController.filteredStockCategoryData[index];
          return GestureDetector(
            onTap: null,
            child: Container(
              margin: EdgeInsets.only(bottom: 6),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Icon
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
                  // Title and Subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 24,
                          child: TextScroll(
                            "${item.mainGroup ?? ''}    ",
                            style: GoogleFonts.inter(
                              fontSize: 15,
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
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Color(0xff9E9E9E),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Amount
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '₹ ${isNet ? item.formattedNetAmt : item.formattedTaxableValue}',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF43A047),
                          height: 1.4,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Cr',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF43A047),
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
      initialDateRange: purchaseController.selectedDateRange.value,
      themeColor: widget.themeColor,
    );
    if (picked != null) {
      setState(() {
        purchaseController.selectedDateRange.value = picked;
      });
      _refreshData();
    }
  }

  void _refreshData() {
    purchaseController.clearAllData();

    switch (selectedTab) {
      case 0: // Month
        purchaseController.fetchMonthData();
        break;
      case 1: // Bill
        purchaseController.fetchBillData();
        break;
      case 2: // Ledger
        purchaseController.fetchLgrData();
        break;
      case 3: // Stock Item
        purchaseController.fetchStockItemData();
        break;
      case 4: // Voucher Type
        purchaseController.fetchVTData();
        break;
      case 5: // Ledger Group
        purchaseController.fetchLgrGrpData();
        break;
      case 6: // Stock Group
        purchaseController.fetchStockGroupData();
        break;
      case 7: // Stock Category
        purchaseController.fetchStockCategoryData();
        break;
    }
  }

  void _previousDateRange() {
    purchaseController.updateDateRange(
      purchaseController.selectedDateRange.value.shiftFinancialYear(-1),
    );
    _refreshData();
  }

  void _nextDateRange() {
    purchaseController.updateDateRange(
      purchaseController.selectedDateRange.value.shiftFinancialYear(1),
    );
    _refreshData();
  }

  void _handlePdfExport() {
    if (selectedTab == 0) {
      if (purchaseController.filteredMonthData.length > 500) {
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
      if (purchaseController.filteredBillData.length > 500) {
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
      if (purchaseController.filteredLgrData.length > 500) {
        Get.snackbar(
          "Too Much Data",
          "Cannot generate PDF for more than 500 records. Please filter your search.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      AppToast.show('Report PDF opens here');
    } else if (selectedTab == 3) {
      if (purchaseController.filteredStockItemData.length > 500) {
        Get.snackbar(
          "Too Much Data",
          "Cannot generate PDF for more than 500 records. Please filter your search.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      AppToast.show('Report PDF opens here');
    } else if (selectedTab == 4) {
      if (purchaseController.filteredVTData.length > 500) {
        Get.snackbar(
          "Too Much Data",
          "Cannot generate PDF for more than 500 records. Please filter your search.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      AppToast.show('Report PDF opens here');
    }
  }
}
