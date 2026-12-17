// ignore_for_file: empty_catches
// sales_detail_screen.dart — the Denim app's Sales screen (colours follow the theme, static data).

// ignore_for_file: file_names, prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:erp_app/sales/viewmodel/sales_register_viewmodel.dart';
import 'package:erp_app/sales/model/sales_register_model.dart';
import 'package:erp_app/bill_detail/view/bill_detail_screen.dart';
import 'package:erp_app/common/widget/pagination_bar.dart';
import 'package:erp_app/common/widget/skeleton_widget.dart';
import 'package:erp_app/common/utils/date_extension.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/svg.dart';
import 'package:erp_app/common/widget/common_date_filter_sheet.dart';

class SalesDetailScreen extends StatefulWidget {
  final String title;
  final String totalValue;
  final Color themeColor;

  final DateTimeRange? initialDateRange;
  final int initialTabIndex;

  const SalesDetailScreen({
    super.key,
    required this.title,
    required this.totalValue,
    required this.themeColor,
    this.initialDateRange,
    this.initialTabIndex = 0,
  });

  @override
  State<SalesDetailScreen> createState() => _SalesDetailScreenState();
}

class _SalesDetailScreenState extends State<SalesDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late int selectedTab;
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

  // A unique key that is regenerated every time the graph filter changes.
  // This forces Flutter to fully unmount the old SfCartesianChart before
  // mounting a new one, preventing the "disposed RenderObject was mutated"
  // crash from Syncfusion's internal AnimationController.
  Key _mainChartKey = UniqueKey();
  bool _isDeactivated = false;
  bool _canPop = false;
  // When true, the next Ledger-tab selection was triggered programmatically
  // (drill-down from VT or LgrGrp) — skip the auto-reset fetch.
  bool _skipLgrFetch = false;

  final SalesRegisterViewModel salesController = Get.put(
    SalesRegisterViewModel(),
  );

  final List<String> tabs = [
    'Summary',
    'Month',
    'Bill',
    'Ledger',
    'Stock Item',
    'Voucher Type',
    'Ledger Group',
    'Stock Group',
    'Stock Category',
  ];

  // Sample customer data for other tabs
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
    selectedTab = widget.initialTabIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      salesController.searchText.value = '';
      salesController.selectedLgrCode.value = '';
      salesController.selectedLgrName.value = '';
      try {
        (salesController as dynamic).selectedLgrCodes.clear();
      } catch (e) {}
      try {
        (salesController as dynamic).selectedLgrNames.clear();
      } catch (e) {}
      try {
        (salesController as dynamic).selectedLgrGrpID.value = '';
      } catch (e) {}
      try {
        (salesController as dynamic).selectedLgrGrpId.value = '';
      } catch (e) {}
      try {
        (salesController as dynamic).selectedVTId.value = '';
      } catch (e) {}
      try {
        (salesController as dynamic).selectedLgrGrpName.value = '';
      } catch (e) {}
      try {
        (salesController as dynamic).selectedVTName.value = '';
      } catch (e) {}
      if (widget.initialDateRange != null) {
        salesController.updateDateRange(widget.initialDateRange!);
      }
      // Fetch initial data inside post-frame callback after date range is updated
      if (selectedTab == 0 || selectedTab == 1) {
        if (salesController.monthData.isEmpty) {
          salesController.fetchGraphData(type: 'Month');
        }
        if (selectedTab == 0 && salesController.billData.isEmpty) {
          salesController.fetchBillData();
        }
      } else if (selectedTab == 2) {
        if (salesController.billData.isEmpty) {
          salesController.fetchBillData();
        }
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
          // Fetch data when Summary tab is selected
          if (_tabController.index == 0) {
            if (salesController.monthData.isEmpty) {
              salesController.fetchGraphData(type: 'Month');
            }
            if (salesController.billData.isEmpty) {
              salesController.fetchBillData();
            }
          }
          // Fetch data when Month tab is selected
          if (_tabController.index == 1) {
            if (salesController.monthData.isEmpty) {
              salesController.fetchGraphData(type: 'Month');
            }
          }
          if (_tabController.index == 2 && salesController.billData.isEmpty) {
            salesController.fetchBillData();
          }
          if (selectedTab == 3) {
            if (_skipLgrFetch) {
              _skipLgrFetch = false; // consumed — filtered data already loaded
            } else {
              // User tapped Ledger tab directly: reset any drill-down filter
              salesController.selectedVTId.value = '';
              salesController.selectedVTName.value = '';
              salesController.selectedLgrGrpID.value = '';
              salesController.selectedLgrGrpName.value = '';
              salesController.fetchLgrData();
            }
          }
          if (selectedTab == 6 && salesController.lgrGrpData.isEmpty) {
            salesController.fetchLgrGrpData();
          }
          if (selectedTab == 5 && salesController.vtData.isEmpty) {
            salesController.fetchVTData();
          }
          if (selectedTab == 4 && salesController.stockItemData.isEmpty) {
            salesController.fetchStockItemData();
          }
          if (selectedTab == 8 && salesController.stockCategoryData.isEmpty) {
            salesController.fetchStockCategoryData();
          }
          if (selectedTab == 7 && salesController.stockGroupData.isEmpty) {
            salesController.fetchStockGroupData();
          }
          _scrollToTab(selectedTab);
        });
      }
    });

    _billPageWorker = ever(
      salesController.billCurrentPage,
      (_) => _scrollBillToTop(),
    );
    _billPageSizeWorker = ever(
      salesController.billPageSize,
      (_) => _scrollBillToTop(),
    );
    _lgrPageWorker = ever(
      salesController.ledgerCurrentPage,
      (_) => _scrollLedgerToTop(),
    );
    _lgrPageSizeWorker = ever(
      salesController.ledgerPageSize,
      (_) => _scrollLedgerToTop(),
    );
    _stockItemPageWorker = ever(
      salesController.stockItemCurrentPage,
      (_) => _scrollToTop(_stockItemScrollController),
    );
    _stockItemPageSizeWorker = ever(
      salesController.stockItemPageSize,
      (_) => _scrollToTop(_stockItemScrollController),
    );
    _stockGroupPageWorker = ever(
      salesController.stockGroupCurrentPage,
      (_) => _scrollToTop(_stockGroupScrollController),
    );
    _stockGroupPageSizeWorker = ever(
      salesController.stockGroupPageSize,
      (_) => _scrollToTop(_stockGroupScrollController),
    );
  }

  void _scrollToTop(ScrollController controller) {
    if (controller.hasClients) {
      controller.animateTo(
        0.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _scrollBillToTop() {
    if (_billScrollController.hasClients) {
      _billScrollController.animateTo(
        0.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _scrollLedgerToTop() {
    if (_lgrScrollController.hasClients) {
      _lgrScrollController.animateTo(
        0.0,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void deactivate() {
    _isDeactivated = true;
    super.deactivate();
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
    salesController.searchText.value = '';
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return denimTextTheme(
      context,
      PopScope(
        canPop: _canPop,
        onPopInvoked: (bool didPop) async {
          if (didPop) return;
          setState(() {
            _isDeactivated = true;
            _canPop = true;
          });
          await Future.delayed(Duration(milliseconds: 50));
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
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
                padding: EdgeInsets.only(
                  top: 7,
                  bottom: 10,
                  left: 16,
                  right: 16,
                ),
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
                      _buildSummaryTab(), // New Summary Tab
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
            onTap: () => Navigator.maybePop(context),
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
                        salesController.searchText.value = value;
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
                        'Track your business sales',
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
            onTap: _handlePdfExport,
          ),
          SizedBox(width: 12),
          _buildCircularHeaderButton(
            icon: isSearching ? Icons.close_rounded : Icons.search_rounded,
            onTap: () {
              setState(() {
                if (isSearching) {
                  isSearching = false;
                  searchControllerField.clear();
                  salesController.searchText.value = '';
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
                    salesController.dateRangeText,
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

  // Matches the dashboard's _buildDateArrowButton exactly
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

  Widget _buildModernTabs() {
    return Container(
      height: 40, // Slightly thinner tabs like Figma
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
                      _buildMiniToggle('Gross', !isNet, () {
                        setState(() {
                          isNet = false;
                          _mainChartKey = UniqueKey();
                        });
                      }),
                      _buildMiniToggle('Net', isNet, () {
                        setState(() {
                          isNet = true;
                          _mainChartKey = UniqueKey();
                        });
                      }),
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
                        if (selectedTab == 0 || selectedTab == 1) {
                          isTabLoading = salesController.isLoading.value;
                        } else if (selectedTab == 2) {
                          isTabLoading = salesController.isBillLoading.value;
                        } else if (selectedTab == 3) {
                          isTabLoading = salesController.isLgrLoading.value;
                        } else if (selectedTab == 4) {
                          isTabLoading =
                              salesController.isStockItemLoading.value;
                        } else if (selectedTab == 5) {
                          isTabLoading = salesController.isVTLoading.value;
                        } else if (selectedTab == 6) {
                          isTabLoading = salesController.isLgrGrpLoading.value;
                        } else if (selectedTab == 7) {
                          isTabLoading =
                              salesController.isStockGroupLoading.value;
                        } else if (selectedTab == 8) {
                          isTabLoading =
                              salesController.isStockCategoryLoading.value;
                        }

                        String displayTotal = '0.00';
                        // Logic to show total based on current tab
                        if (selectedTab == 1) {
                          displayTotal = isNet
                              ? salesController.formattedNetTotal
                              : salesController.formattedTotal;
                        } else if (selectedTab == 2) {
                          displayTotal = isNet
                              ? salesController.formattedBillNetTotal
                              : salesController.formattedBillTotal;
                        } else if (selectedTab == 3) {
                          displayTotal = isNet
                              ? salesController.formattedLgrNetTotal
                              : salesController.formattedLgrTotal;
                        } else if (selectedTab == 4) {
                          displayTotal = isNet
                              ? salesController.formattedStockItemNetTotal
                              : salesController.formattedStockItemTotal;
                        } else if (selectedTab == 5) {
                          displayTotal = isNet
                              ? salesController.formattedVTNetTotal
                              : salesController.formattedVTTotal;
                        } else if (selectedTab == 6) {
                          displayTotal = isNet
                              ? salesController.formattedLgrGrpNetTotal
                              : salesController.formattedLgrGrpTotal;
                        } else if (selectedTab == 7) {
                          displayTotal = isNet
                              ? salesController.formattedStockGroupNetTotal
                              : salesController.formattedStockGroupTotal;
                        } else if (selectedTab == 8) {
                          displayTotal = isNet
                              ? salesController.formattedStockCategoryNetTotal
                              : salesController.formattedStockCategoryTotal;
                        } else {
                          // Summary or fallback
                          displayTotal = isNet
                              ? salesController.formattedNetTotal
                              : salesController.formattedTotal;
                        }

                        if (isTabLoading || salesController.isLoading.value) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: SkeletonBox(width: 140, height: 24),
                          );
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
          color: isActive ? Color(0xFFD98A54) : Colors.transparent,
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

  Widget _buildSummaryTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sales Analysis Section
          _buildSalesAnalysisSection(),
          SizedBox(height: 16),
          _buildSummaryCardsRow(),
        ],
      ),
    );
  }

  Widget _buildSummaryCardsRow() {
    return Obx(() {
      final months = salesController.monthData;

      // 1. Average Monthly Sales
      double totalSales = 0.0;
      for (var item in months) {
        totalSales +=
            double.tryParse(isNet ? item.grandTotalAmt : item.amount) ?? 0.0;
      }
      double avgSales = months.isNotEmpty ? totalSales / months.length : 0.0;

      double percentageChange = 0.0;
      bool isChangePositive = true;
      if (months.length >= 2) {
        final latestVal =
            double.tryParse(
              isNet ? months.last.grandTotalAmt : months.last.amount,
            ) ??
            0.0;
        final prevVal =
            double.tryParse(
              isNet
                  ? months[months.length - 2].grandTotalAmt
                  : months[months.length - 2].amount,
            ) ??
            0.0;
        if (prevVal > 0) {
          percentageChange = ((latestVal - prevVal) / prevVal) * 100;
          isChangePositive = percentageChange >= 0;
        }
      }

      // 2. Highest Month
      double maxSales = -1.0;
      String maxMonthName = 'N/A';
      for (var item in months) {
        double val =
            double.tryParse(isNet ? item.grandTotalAmt : item.amount) ?? 0.0;
        if (val > maxSales) {
          maxSales = val;
          maxMonthName = _getShortMonth(item.month);
        }
      }
      if (maxSales < 0) maxSales = 0.0;

      // 3. Lowest Month
      double minSales = double.maxFinite;
      String minMonthName = 'N/A';
      for (var item in months) {
        double val =
            double.tryParse(isNet ? item.grandTotalAmt : item.amount) ?? 0.0;
        if (val < minSales) {
          minSales = val;
          minMonthName = _getShortMonth(item.month);
        }
      }
      if (minSales == double.maxFinite) minSales = 0.0;

      // 4. Total Transactions Count
      final int transactionCount = salesController.billData.length;

      return Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Card 1: Average Monthly
              Expanded(
                child: _buildSummaryMetricCard(
                  title: 'Average Monthly',
                  value: _formatCardValue(avgSales),
                  isLoading: salesController.isLoading.value,
                  icon: Icons.bar_chart_rounded,
                  iconColor: kBrandColor,
                  bottomWidget: Container(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color:
                          (isChangePositive
                                  ? Color(0xFF10B981)
                                  : Color(0xFFEF4444))
                              .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isChangePositive
                              ? Icons.trending_up_rounded
                              : Icons.trending_down_rounded,
                          color: isChangePositive
                              ? Color(0xFF10B981)
                              : Color(0xFFEF4444),
                          size: 11,
                        ),
                        SizedBox(width: 2),
                        Text(
                          '${percentageChange.abs().toStringAsFixed(1)}%',
                          style: appTextStyle(
                            color: isChangePositive
                                ? Color(0xFF10B981)
                                : Color(0xFFEF4444),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 6),
              // Card 2: Highest Month
              Expanded(
                child: _buildSummaryMetricCard(
                  title: 'Highest Month',
                  value: _formatCardValue(maxSales),
                  isLoading: salesController.isLoading.value,
                  icon: Icons.trending_up_rounded,
                  iconColor: Color(0xFF10B981),
                  bottomWidget: Padding(
                    padding: EdgeInsets.only(right: 32.0),
                    child: TextScroll(
                      "$maxMonthName    ",
                      style: appTextStyle(
                        color: Color(0xFF10B981),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      mode: TextScrollMode.endless,
                      velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                      delayBefore: Duration(milliseconds: 500),
                      pauseBetween: Duration(milliseconds: 1000),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 6),
              // Card 3: Lowest Month
              Expanded(
                child: _buildSummaryMetricCard(
                  title: 'Lowest Month',
                  value: _formatCardValue(minSales),
                  isLoading: salesController.isLoading.value,
                  icon: Icons.trending_down_rounded,
                  iconColor: Color(0xFFEF4444),
                  bottomWidget: Padding(
                    padding: EdgeInsets.only(right: 32.0),
                    child: TextScroll(
                      "$minMonthName    ",
                      style: appTextStyle(
                        color: Color(0xFFEF4444),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      mode: TextScrollMode.endless,
                      velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                      delayBefore: Duration(milliseconds: 500),
                      pauseBetween: Duration(milliseconds: 1000),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 6),
              // Card 4: Total Transactions
              Expanded(
                child: _buildSummaryMetricCard(
                  title: 'Total Transactions',
                  value: '$transactionCount',
                  isLoading: salesController.isLoading.value,
                  icon: Icons.pie_chart_outline_rounded,
                  iconColor: Color(0xFF06B6D4),
                  bottomWidget: Padding(
                    padding: EdgeInsets.only(right: 32.0),
                    child: Text(
                      'This Period',
                      style: appTextStyle(
                        color: Color(0xFF06B6D4),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSummaryMetricCard({
    required String title,
    required String value,
    bool isLoading = false,
    required IconData icon,
    required Color iconColor,
    required Widget bottomWidget,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.only(right: 32.0),
            child: TextScroll(
              "$title    ",
              style: appTextStyle(
                fontSize: 10,
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
              mode: TextScrollMode.endless,
              velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
              delayBefore: Duration(milliseconds: 500),
              pauseBetween: Duration(milliseconds: 1000),
            ),
          ),
          SizedBox(height: 4),
          isLoading
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.0),
                  child: SkeletonBox(width: 60, height: 16),
                )
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    softWrap: false,
                    style: appTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
          SizedBox(height: 6),
          bottomWidget,
        ],
      ),
    );
  }

  String _formatCardValue(double value) {
    if (value == 0) return '₹ 0.00';
    return '₹ ${value.toFormattedCurrency()}';
  }

  Widget _buildSalesAnalysisSection() {
    return Container(
      padding: EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sales',
                style: appTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Obx(() {
            if (salesController.isLoading.value) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: SkeletonBox(width: 160, height: 28),
              );
            }
            return Text(
              isNet
                  ? '₹ ${salesController.formattedNetTotal}'
                  : '₹ ${salesController.formattedTotal}',
              style: appTextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            );
          }),
          SizedBox(height: 15),
          // Time Pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Obx(
              () => Row(
                children: [
                  _buildPeriodPill('This Year'),
                  _buildPeriodPill('This Month'),
                  _buildPeriodPill('This Week'),
                  _buildPeriodPill('Last Year'),
                  _buildPeriodPill('Last Month'),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _getShortDateRangeLabel(),
                  style: appTextStyle(
                    color: kBrandColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(0xFFD98A54),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      _getDynamicGraphLegend(),
                      style: appTextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 10),
          // Bar Chart
          SizedBox(
            height: 250,
            child: _isDeactivated
                ? SizedBox.shrink()
                : Obx(
                    () => SfCartesianChart(
                      key: _mainChartKey,
                      plotAreaBorderWidth: 0,
                      primaryXAxis: CategoryAxis(
                        majorGridLines: MajorGridLines(width: 0),
                        axisLine: AxisLine(width: 0),
                        labelStyle: appTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      primaryYAxis: NumericAxis(
                        majorGridLines: MajorGridLines(
                          width: 1,
                          color: Colors.grey.withOpacity(0.4),
                          dashArray: [3, 3],
                        ),
                        axisLine: AxisLine(width: 0),
                        axisLabelFormatter: (AxisLabelRenderDetails details) =>
                            ChartAxisLabel(
                              salesController.isLoading.value
                                  ? ''
                                  : _formatYAxisValue(details.value.toDouble()),
                              appTextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey,
                              ),
                            ),
                      ),
                      tooltipBehavior: TooltipBehavior(enable: true),
                      series: <CartesianSeries>[
                        ColumnSeries<SalesRegisterModel, String>(
                          animationDuration: 0,
                          width: 0.4,
                          dataSource: salesController.isLoading.value
                              ? [
                                  SalesRegisterModel(
                                    month: ' ',
                                    amount: '30',
                                    grandTotalAmt: '30',
                                  ),
                                  SalesRegisterModel(
                                    month: '  ',
                                    amount: '60',
                                    grandTotalAmt: '60',
                                  ),
                                  SalesRegisterModel(
                                    month: '   ',
                                    amount: '40',
                                    grandTotalAmt: '40',
                                  ),
                                  SalesRegisterModel(
                                    month: '    ',
                                    amount: '80',
                                    grandTotalAmt: '80',
                                  ),
                                  SalesRegisterModel(
                                    month: '     ',
                                    amount: '50',
                                    grandTotalAmt: '50',
                                  ),
                                  SalesRegisterModel(
                                    month: '      ',
                                    amount: '70',
                                    grandTotalAmt: '70',
                                  ),
                                ]
                              : salesController.monthData.toList(),
                          xValueMapper: (SalesRegisterModel sales, _) =>
                              salesController.isLoading.value
                              ? sales.month
                              : _getShortMonth(sales.month),
                          yValueMapper: (SalesRegisterModel sales, _) =>
                              double.tryParse(
                                isNet ? sales.grandTotalAmt : sales.amount,
                              ) ??
                              0,
                          name: isNet ? 'Net Sales' : 'Gross Sales',
                          color: salesController.isLoading.value
                              ? Colors.grey[200]
                              : Color(0xFFD98A54),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(8),
                            topRight: Radius.circular(8),
                          ),
                          dataLabelSettings: DataLabelSettings(
                            isVisible: !salesController.isLoading.value,
                            labelAlignment: ChartDataLabelAlignment.outer,
                            builder:
                                (
                                  dynamic data,
                                  dynamic point,
                                  dynamic series,
                                  int pointIndex,
                                  int seriesIndex,
                                ) {
                                  final item = data as SalesRegisterModel;
                                  final val =
                                      double.tryParse(
                                        isNet
                                            ? item.grandTotalAmt
                                            : item.amount,
                                      ) ??
                                      0;
                                  return Text(
                                    _formatGraphValue(val),
                                    style: appTextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[500],
                                    ),
                                  );
                                },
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

  Widget _buildPeriodPill(String filter) {
    bool isSelected = _isDateRangeMatch(filter);
    String displayLabel = filter == 'This Month' ? 'Month' : filter;
    return GestureDetector(
      onTap: () => _applyTimeFilter(filter),
      child: Container(
        margin: EdgeInsets.only(right: 8),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF3486D7) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Color(0xFF3486D7) : Colors.grey[400]!,
          ),
        ),
        child: Text(
          displayLabel,
          style: appTextStyle(
            color: isSelected ? Colors.white : Colors.grey[600],
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _handlePdfExport() {
    if (selectedTab == 1) {
      if (salesController.filteredMonthData.length > 500) {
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
      if (salesController.filteredBillData.length > 500) {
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
      if (salesController.filteredLgrData.length > 500) {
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
      if (salesController.filteredStockItemData.length > 500) {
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
      if (salesController.filteredVTData.length > 500) {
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
      if (salesController.filteredLgrGrpData.length > 500) {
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
      if (salesController.filteredStockGroupData.length > 500) {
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
    } else if (selectedTab == 8) {
      if (salesController.filteredStockCategoryData.length > 500) {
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
    } else {
      Get.snackbar(
        "PDF Info",
        "PDF generation not available for this tab.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  // ── Ledger Group Tab ──────────────────────────────────────────────────
  Widget _buildLedgerGroupList() {
    return Obx(() {
      if (salesController.isLgrGrpLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesController.filteredLgrGrpData.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.group_work_rounded, size: 60, color: Colors.grey[300]),
              SizedBox(height: 12),
              Text(
                'No ledger group data found',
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
        itemCount: salesController.filteredLgrGrpData.length,
        itemBuilder: (context, index) {
          final item = salesController.filteredLgrGrpData[index];
          return InkWell(
            onTap: () {
              salesController.fetchLgrData(
                lgrGrpId: item.lgrGrpID.isNotEmpty ? item.lgrGrpID : null,
                lgrGrpName: item.lgrGrpName,
              );
              _skipLgrFetch = true;
              _tabController.animateTo(3);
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
                        "${item.lgrGrpName}    ",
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
                          color: Color(0xffBB0808),
                          height: 1.4,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Dr',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Color(0xffBB0808),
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

  // ── Month Tab (API Data) ───────────────────────────────────────────────
  Widget _buildMonthList() {
    return Obx(() {
      if (salesController.isLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesController.monthData.isEmpty) {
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
        itemCount: salesController.filteredMonthData.length,
        itemBuilder: (context, index) {
          final item = salesController.filteredMonthData[index];
          return GestureDetector(
            onTap: () {
              try {
                DateTime start;
                DateTime end;

                try {
                  final date = DateFormat('dd-MMM-yyyy').parse(item.month);
                  start = date;
                  end = DateTime(date.year, date.month, date.day, 23, 59, 59);
                } catch (_) {
                  final monthDate = DateFormat('MMMM-yyyy').parse(item.month);
                  start = DateTime(monthDate.year, monthDate.month, 1);
                  end = DateTime(
                    monthDate.year,
                    monthDate.month + 1,
                    0,
                    23,
                    59,
                    59,
                  );
                }

                salesController.selectedDateRange.value = DateTimeRange(
                  start: start,
                  end: end,
                );

                _tabController.animateTo(2);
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
                              color: Color(0xffBB0808),
                              height: 1.4,
                            ),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Dr',
                            textAlign: TextAlign.right,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: Color(0xffBB0808),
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

  // Method removed - now handled in controller

  String _getShortMonth(String fullMonth) {
    try {
      if (fullMonth.contains('-')) {
        final parts = fullMonth.split('-');
        if (parts.length >= 2) {
          // If it looks like a day (e.g. 30-Mar-2026)
          if (parts[0].length <= 2 && int.tryParse(parts[0]) != null) {
            return '${parts[0]} ${parts[1]}'; // "30 Mar"
          }
          // If it looks like a month (e.g. November-2025)
          final m = parts[0].length >= 3 ? parts[0].substring(0, 3) : parts[0];
          final y = parts[1].length >= 4 ? parts[1].substring(2, 4) : parts[1];
          return '$m $y'; // "Nov 25"
        }
      }
      return fullMonth;
    } catch (e) {
      return fullMonth;
    }
  }

  String _formatGraphValue(double value) {
    if (value == 0) return '₹ 0';
    return '₹ ${value.toFormattedCurrency()}';
  }

  String _formatYAxisValue(double value) {
    if (value == 0) return '0';
    return value.toFormattedCurrency();
  }

  String _getDynamicGraphLegend() {
    final formatSetting = PrefConfig.amountFormat;
    if (formatSetting == 'Thousands') return 'Amount (in K)';
    if (formatSetting == 'Lakhs') return 'Amount (in Lakh)';
    if (formatSetting == 'Crores') return 'Amount (in Cr)';
    return 'Amount';
  }

  String _getShortDateRangeLabel() {
    final start = salesController.selectedDateRange.value.start;
    final end = salesController.selectedDateRange.value.end;
    int daysDiff = end.difference(start).inDays;

    if (start.month == 4 && start.day == 1 && daysDiff > 300) {
      return 'Apr - Mar';
    }
    if (daysDiff <= 31) {
      return '${DateFormat('dd MMM').format(start)} - ${DateFormat('dd MMM').format(end)}';
    }
    return '${DateFormat('MMM yyyy').format(start)} - ${DateFormat('MMM yyyy').format(end)}';
  }

  bool _isDateRangeMatch(String filter) {
    final now = DateTime.now();
    DateTime start;
    DateTime end = DateTime(now.year, now.month, now.day, 23, 59, 59);

    if (filter == 'This Year') {
      int fyYear = now.month >= 4 ? now.year : now.year - 1;
      start = DateTime(fyYear, 4, 1);
      // Full current FY: Apr 1 fyYear → Mar 31 fyYear+1  (e.g. Apr 26 - Mar 27)
      end = DateTime(fyYear + 1, 3, 31, 23, 59, 59);
    } else if (filter == 'This Month') {
      start = DateTime(now.year, now.month, 1);
    } else if (filter == 'This Week') {
      start = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: now.weekday - 1));
    } else if (filter == 'Last Year') {
      int fyYear = now.month >= 4 ? now.year - 1 : now.year - 2;
      start = DateTime(fyYear, 4, 1);
      end = DateTime(fyYear + 1, 3, 31, 23, 59, 59);
    } else if (filter == 'Last Month') {
      start = DateTime(now.year, now.month - 1, 1);
      end = DateTime(now.year, now.month, 0, 23, 59, 59);
    } else {
      return false;
    }

    return salesController.selectedDateRange.value.start.year == start.year &&
        salesController.selectedDateRange.value.start.month == start.month &&
        salesController.selectedDateRange.value.start.day == start.day &&
        salesController.selectedDateRange.value.end.year == end.year &&
        salesController.selectedDateRange.value.end.month == end.month &&
        salesController.selectedDateRange.value.end.day == end.day;
  }

  void _applyTimeFilter(String filter) {
    final now = DateTime.now();
    DateTime start;
    DateTime end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    // Graph type is always 'Month' for summary graph calculations
    String graphType = 'Month';

    if (filter == 'This Year') {
      int fyYear = now.month >= 4 ? now.year : now.year - 1;
      start = DateTime(fyYear, 4, 1);
      end = DateTime(fyYear + 1, 3, 31, 23, 59, 59);
    } else if (filter == 'This Month') {
      start = DateTime(now.year, now.month, 1);
    } else if (filter == 'This Week') {
      start = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: now.weekday - 1));
    } else if (filter == 'Last Year') {
      int fyYear = now.month >= 4 ? now.year - 1 : now.year - 2;
      start = DateTime(fyYear, 4, 1);
      end = DateTime(fyYear + 1, 3, 31, 23, 59, 59);
    } else if (filter == 'Last Month') {
      start = DateTime(now.year, now.month - 1, 1);
      end = DateTime(now.year, now.month, 0, 23, 59, 59);
    } else {
      // Fallback: current financial year
      int fyYear = now.month >= 4 ? now.year : now.year - 1;
      start = DateTime(fyYear, 4, 1);
      end = DateTime(fyYear + 1, 3, 31, 23, 59, 59);
    }

    if (!mounted) return;

    // 1. Temporarily deactivate/unmount the chart.
    setState(() {
      _isDeactivated = true;
    });

    // 2. Perform updates after the current frame commits the unmount.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      salesController.isLoading.value = true;
      salesController.clearAllData();
      salesController.selectedDateRange.value = DateTimeRange(
        start: start,
        end: end,
      );

      setState(() {
        _mainChartKey = UniqueKey();
        _isDeactivated = false;
      });

      // 3. Fetch new data
      _refreshActiveTabData(graphType);
    });
  }

  void _refreshActiveTabData(String graphType) {
    switch (selectedTab) {
      case 0: // Summary
        salesController.fetchGraphData(type: 'Month');
        salesController.fetchBillData();
        break;
      case 1: // Month
        salesController.fetchGraphData(type: 'Month');
        break;
      case 2: // Bill
        salesController.fetchBillData();
        break;
      case 3: // Ledger
        salesController.fetchGraphData(type: graphType);
        salesController.fetchLgrData();
        break;
      case 4: // Stock Item
        salesController.fetchGraphData(type: graphType);
        salesController.fetchStockItemData();
        break;
      case 5: // Voucher Type
        salesController.fetchGraphData(type: graphType);
        salesController.fetchVTData();
        break;
      case 6: // Ledger Group
        salesController.fetchGraphData(type: graphType);
        salesController.fetchLgrGrpData();
        break;
      case 7: // Stock Group
        salesController.fetchGraphData(type: graphType);
        salesController.fetchStockGroupData();
        break;
      case 8: // Stock Category
        salesController.fetchGraphData(type: graphType);
        salesController.fetchStockCategoryData();
        break;
    }
  }

  Future<void> _showDateFilterSheet() async {
    final picked = await showCommonDatePicker(
      context: context,
      initialDateRange: salesController.selectedDateRange.value,
      themeColor: widget.themeColor,
    );
    if (picked != null) {
      salesController.selectedDateRange.value = picked;
      _refreshData();
    }
  }

  void _refreshData() {
    if (!mounted) return;

    setState(() {
      _isDeactivated = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      salesController.clearAllData();

      setState(() {
        _mainChartKey = UniqueKey();
        _isDeactivated = false;
      });

      _refreshActiveTabData('Month');
    });
  }

  void _previousDateRange() {
    salesController.updateDateRange(
      salesController.selectedDateRange.value.shiftFinancialYear(-1),
    );
    _refreshData();
  }

  void _nextDateRange() {
    salesController.updateDateRange(
      salesController.selectedDateRange.value.shiftFinancialYear(1),
    );
    _refreshData();
  }

  // ── Bill Tab (API Data) ───────────────────────────────────────────────
  Widget _buildBillList() {
    return Obx(() {
      if (salesController.isBillLoading.value) {
        return SkeletonListView(count: 7, itemBuilder: SkeletonBillItem.new);
      }
      if (salesController.billData.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 60,
                color: Colors.grey[300],
              ),
              SizedBox(height: 12),
              Text(
                'No bill data found',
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
          Obx(() {
            if (salesController.selectedLgrCodes.isEmpty) {
              return SizedBox.shrink();
            }
            return Container(
              width: double.infinity,
              margin: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(
                    salesController.selectedLgrNames.length,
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
                                salesController.selectedLgrCodes.removeAt(
                                  index,
                                );
                                salesController.selectedLgrNames.removeAt(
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
                              salesController.selectedLgrNames[index],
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
              itemCount: salesController.billPagedItems.length,
              itemBuilder: (context, index) {
                final bill = salesController.billPagedItems[index];
                return InkWell(
                  onTap: () {
                    Get.to(
                      () => BillDetailScreen(
                        billNo: bill.voucherNo,
                        partyName:
                            "${bill.lgrName.replaceAll("u0026", "&")}    ",
                        date: bill.formattedDate,
                        voucherType: 'Sales',
                        netAmount: bill.formattedNetAmt,
                        themeColor: widget.themeColor,
                        transactionId: bill.transactionId,
                        fromDate: DateFormat(
                          'dd-MMM-yyyy',
                        ).format(salesController.selectedDateRange.value.start),
                        toDate: DateFormat(
                          'dd-MMM-yyyy',
                        ).format(salesController.selectedDateRange.value.end),
                        userId: PrefConfig.userId,
                        regType: 'Sales',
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
                                      '₹ ${isNet ? bill.formattedNetAmt : bill.formattedTaxableValue}',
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
                                      'Dr',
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
                                // View PDF button matching Figma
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
            if (salesController.isBillLoading.value) {
              return SizedBox.shrink();
            }
            return PaginationBar(
              currentPage: salesController.billCurrentPage.value,
              totalPages: salesController.billTotalPages.value,
              pageSize: salesController.billPageSize.value,
              totalRecords: salesController.filteredBillData.length,
              onPageChanged: salesController.goToBillPage,
              onPageSizeChanged: salesController.setBillPageSize,
            );
          }),
        ],
      );
    });
  }

  // ── Ledger Tab (API Data) ──────────────────────────────────────────────
  Widget _buildLedgerList() {
    return Obx(() {
      if (salesController.isLgrLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesController.filteredLgrData.isEmpty) {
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
          Obx(() {
            final hasLgrGrpFilter =
                salesController.selectedLgrGrpName.value.isNotEmpty;
            final hasVTFilter = salesController.selectedVTName.value.isNotEmpty;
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
                            'Ledger Group: ${salesController.selectedLgrGrpName.value}'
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
                          onTap: () => salesController.clearLgrFilter(),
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
                            'Voucher Type: ${salesController.selectedVTName.value}'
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
                          onTap: () => salesController.clearVTFilter(),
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
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: salesController.ledgerPagedItems.length,
              itemBuilder: (context, index) {
                final item = salesController.ledgerPagedItems[index];
                return InkWell(
                  onTap: () {
                    salesController.selectedVTId.value = '';
                    salesController.selectedVTName.value = '';
                    salesController.selectedLgrGrpID.value = '';
                    salesController.selectedLgrGrpName.value = '';
                    if (!salesController.selectedLgrCodes.contains(
                      item.lgrCode,
                    )) {
                      salesController.selectedLgrCodes.add(item.lgrCode);
                      salesController.selectedLgrNames.add(item.lgrName);
                    }
                    _tabController.animateTo(2);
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
                                color: Color(0xffBB0808),
                                height: 1.4,
                              ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Dr',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: Color(0xffBB0808),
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
            if (salesController.isLgrLoading.value) {
              return SizedBox.shrink();
            }
            return PaginationBar(
              currentPage: salesController.ledgerCurrentPage.value,
              totalPages: salesController.ledgerTotalPages.value,
              pageSize: salesController.ledgerPageSize.value,
              totalRecords: salesController.filteredLgrData.length,
              onPageChanged: salesController.goToLedgerPage,
              onPageSizeChanged: salesController.setLedgerPageSize,
            );
          }),
        ],
      );
    });
  }

  Widget _buildVTList() {
    return Obx(() {
      if (salesController.isVTLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesController.filteredVTData.isEmpty) {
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
        itemCount: salesController.filteredVTData.length,
        itemBuilder: (context, index) {
          final item = salesController.filteredVTData[index];
          return InkWell(
            onTap: () {
              salesController.fetchLgrData(
                voucherTypeId: item.voucherTypeId.isNotEmpty
                    ? item.voucherTypeId
                    : null,
                voucherTypeName: item.voucherTypeName,
              );
              _skipLgrFetch = true;
              _tabController.animateTo(3);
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
                          color: Color(0xffBB0808),
                          height: 1.4,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Dr',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Color(0xffBB0808),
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

    // Estimate position based on average tab width
    // Average pill width ~100-120 including margin
    double position =
        (index * 110.0) - (MediaQuery.of(context).size.width / 2) + 60.0;

    // Clamp to valid scroll range
    double maxScroll = _tabScrollController.position.maxScrollExtent;
    position = position.clamp(0.0, maxScroll);

    _tabScrollController.animateTo(
      position,
      duration: Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Widget _buildStockItemList() {
    return Obx(() {
      if (salesController.isStockItemLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesController.filteredStockItemData.isEmpty) {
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
              itemCount: salesController.stockItemPagedItems.length,
              itemBuilder: (context, index) {
                final item = salesController.stockItemPagedItems[index];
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
                                color: Color(0xffBB0808),
                                height: 1.4,
                              ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Dr',
                              style: GoogleFonts.inter(
                                fontSize: 11,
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
            currentPage: salesController.stockItemCurrentPage.value,
            totalPages: salesController.stockItemTotalPages.value,
            pageSize: salesController.stockItemPageSize.value,
            totalRecords: salesController.filteredStockItemData.length,
            onPageChanged: salesController.goToStockItemPage,
            onPageSizeChanged: salesController.setStockItemPageSize,
          ),
        ],
      );
    });
  }

  Widget _buildStockGroupList() {
    return Obx(() {
      if (salesController.isStockGroupLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesController.filteredStockGroupData.isEmpty) {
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
              itemCount: salesController.stockGroupPagedItems.length,
              itemBuilder: (context, index) {
                final item = salesController.stockGroupPagedItems[index];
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
                                  "${item.subGroup}    ",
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
                                color: Color(0xffBB0808),
                                height: 1.4,
                              ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Dr',
                              style: GoogleFonts.inter(
                                fontSize: 11,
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
            currentPage: salesController.stockGroupCurrentPage.value,
            totalPages: salesController.stockGroupTotalPages.value,
            pageSize: salesController.stockGroupPageSize.value,
            totalRecords: salesController.filteredStockGroupData.length,
            onPageChanged: salesController.goToStockGroupPage,
            onPageSizeChanged: salesController.setStockGroupPageSize,
          ),
        ],
      );
    });
  }

  Widget _buildStockCategoryList() {
    return Obx(() {
      if (salesController.isStockCategoryLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (salesController.filteredStockCategoryData.isEmpty) {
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
        itemCount: salesController.filteredStockCategoryData.length,
        itemBuilder: (context, index) {
          final item = salesController.filteredStockCategoryData[index];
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
                            "${item.mainGroup}    ",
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
                          color: Color(0xffBB0808),
                          height: 1.4,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Dr',
                        style: GoogleFonts.inter(
                          fontSize: 11,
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
}
