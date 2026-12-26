// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// payment_detail_screen.dart — the Denim app's Payment screen (colours follow the theme, static data).

import 'package:erp_app/CONSTANT/app_features.dart';
import 'package:erp_app/common/utils/header_inset.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:erp_app/common/widget/open_document.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/payment/viewmodel/payment_register_viewmodel.dart';
import 'package:erp_app/receipt/model/payment_receipt_model.dart';

import 'package:erp_app/common/widget/skeleton_widget.dart';
import 'package:erp_app/common/utils/date_extension.dart';
import 'package:flutter_svg/svg.dart';
import 'package:erp_app/common/widget/common_date_filter_sheet.dart';
import 'package:erp_app/common/widget/pagination_bar.dart';

class PaymentDetailScreen extends StatefulWidget {
  final String title;
  final String totalValue;
  final Color themeColor;

  final DateTimeRange? initialDateRange;

  const PaymentDetailScreen({
    super.key,
    required this.title,
    required this.totalValue,
    required this.themeColor,
    this.initialDateRange,
  });

  @override
  State<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends State<PaymentDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int selectedTab = 0; // Default to 'Bill' tab
  bool isSearching = false;
  final TextEditingController searchControllerField = TextEditingController();
  final ScrollController _tabScrollController = ScrollController();
  final ScrollController _billScrollController = ScrollController();
  final ScrollController _lgrScrollController = ScrollController();
  Worker? _billPageWorker;
  Worker? _billPageSizeWorker;
  Worker? _lgrPageWorker;
  Worker? _lgrPageSizeWorker;
  // When true, Ledger tab was opened by a VT/LgrGrp drill-down — skip auto-reset.
  bool _skipLgrFetch = false;

  late final PaymentRegisterViewModel paymentController;

  final List<String> tabs = [
    'Month',
    'Bill',
    'Ledger',
    'Voucher Type',
    'Ledger Group',
  ];

  @override
  void initState() {
    super.initState();
    paymentController = Get.put(PaymentRegisterViewModel());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      paymentController.searchText.value = '';
      paymentController.selectedLgrCode.value = '';
      paymentController.selectedLgrName.value = '';
      try {
        (paymentController as dynamic).selectedLgrCodes.clear();
      } catch (e) {}
      try {
        (paymentController as dynamic).selectedLgrNames.clear();
      } catch (e) {}
      try {
        (paymentController as dynamic).selectedLgrGrpID.value = '';
      } catch (e) {}
      try {
        (paymentController as dynamic).selectedLgrGrpId.value = '';
      } catch (e) {}
      try {
        (paymentController as dynamic).selectedVTId.value = '';
      } catch (e) {}
      try {
        (paymentController as dynamic).selectedLgrGrpName.value = '';
      } catch (e) {}
      try {
        (paymentController as dynamic).selectedVTName.value = '';
      } catch (e) {}
      if (widget.initialDateRange != null) {
        paymentController.updateDateRange(widget.initialDateRange!);
      }
      // Fetch initial data based on selected tab
      if (selectedTab == 0) {
        paymentController.fetchMonthData();
      } else if (selectedTab == 1) {
        paymentController.fetchBillData();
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
          // Fetch data when tabs are selected
          if (_tabController.index == 0) {
            paymentController.fetchMonthData();
          }
          if (_tabController.index == 1) {
            paymentController.fetchBillData();
          }
          if (_tabController.index == 2) {
            if (_skipLgrFetch) {
              _skipLgrFetch = false;
            } else {
              paymentController.selectedVTId.value = '';
              paymentController.selectedVTName.value = '';
              paymentController.selectedLgrGrpId.value = '';
              paymentController.selectedLgrGrpName.value = '';
              paymentController.fetchLgrData();
            }
          }
          if (_tabController.index == 4 &&
              paymentController.lgrGrpData.isEmpty) {
            paymentController.fetchLgrGrpData();
          }
          if (_tabController.index == 3 && paymentController.vtData.isEmpty) {
            paymentController.fetchVTData();
          }
          _scrollToTab(selectedTab);
        });
      }
    });
    _billPageWorker = ever(
      paymentController.billCurrentPage,
      (_) => _scrollBillToTop(),
    );
    _billPageSizeWorker = ever(
      paymentController.billPageSize,
      (_) => _scrollBillToTop(),
    );
    _lgrPageWorker = ever(
      paymentController.ledgerCurrentPage,
      (_) => _scrollLedgerToTop(),
    );
    _lgrPageSizeWorker = ever(
      paymentController.ledgerPageSize,
      (_) => _scrollLedgerToTop(),
    );
  }

  @override
  void dispose() {
    _billPageWorker?.dispose();
    _billPageSizeWorker?.dispose();
    _billScrollController.dispose();
    _lgrPageWorker?.dispose();
    _lgrPageSizeWorker?.dispose();
    _lgrScrollController.dispose();
    _tabController.dispose();
    _tabScrollController.dispose();
    paymentController.searchText.value = '';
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

  void _scrollToTab(int index) {
    if (!_tabScrollController.hasClients) return;
    double offset = index * 100.0;
    _tabScrollController.animateTo(
      offset,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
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
                    child: _buildCustomAppBar(),
                  ),
                  Positioned(
                    top: 108 + headerInset(context),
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
                    _buildVTList(),
                    _buildLedgerGroupList(),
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
          // Title + subtitle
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
                        paymentController.searchText.value = value;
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
                        'Track your Payments',
                        style: appTextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
          ),
          if (kPdfReady)
            _buildCircularHeaderButton(
              icon: Icons.picture_as_pdf_rounded,
              onTap: () => _handlePdfExport(),
            ),
          SizedBox(width: 12),
          // Search button
          _buildCircularHeaderButton(
            icon: isSearching ? Icons.close_rounded : Icons.search_rounded,
            onTap: () {
              setState(() {
                if (isSearching) {
                  isSearching = false;
                  searchControllerField.clear();
                  paymentController.searchText.value = '';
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

  void _handlePdfExport() {
    List<PaymentReceiptModel> dataToPrint = [];

    if (selectedTab == 0) {
      dataToPrint = paymentController.monthData;
    } else if (selectedTab == 1) {
      dataToPrint = paymentController.filteredBillData;
    } else if (selectedTab == 2) {
      dataToPrint = paymentController.filteredLgrData;
    } else if (selectedTab == 3) {
      dataToPrint = paymentController.filteredVTData;
    } else if (selectedTab == 4) {
      dataToPrint = paymentController.filteredLgrGrpData;
    }

    if (dataToPrint.isEmpty) {
      Get.snackbar(
        "No Data",
        "No data available to generate PDF",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    AppToast.show('Report PDF opens here');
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
                    paymentController.dateRangeText,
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Left edge line
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 4,
                color: Color(0xFFE11D48), // Red line for Payments
              ),
            ),
            Positioned(
              right: 15,
              bottom: 15,
              child: Icon(
                Icons.upload_file_rounded,
                size: 70,
                color: widget.themeColor.withOpacity(0.1),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Amount',
                    style: appTextStyle(
                      color: Colors.grey[500],
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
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
                                isTabLoading =
                                    paymentController.isMonthLoading.value;
                              } else if (selectedTab == 1) {
                                isTabLoading =
                                    paymentController.isBillLoading.value;
                              } else if (selectedTab == 2) {
                                isTabLoading =
                                    paymentController.isLgrLoading.value;
                              } else if (selectedTab == 4) {
                                isTabLoading =
                                    paymentController.isLgrGrpLoading.value;
                              } else if (selectedTab == 3) {
                                isTabLoading =
                                    paymentController.isVTLoading.value;
                              }

                              String displayValue = '₹ 0.00';
                              if (selectedTab == 0) {
                                displayValue =
                                    '₹ ${paymentController.formattedMonthTotal}';
                              } else if (selectedTab == 1) {
                                displayValue =
                                    '₹ ${paymentController.formattedBillTotal}';
                              } else if (selectedTab == 2) {
                                displayValue =
                                    '₹ ${paymentController.formattedLgrTotal}';
                              } else if (selectedTab == 4) {
                                displayValue =
                                    '₹ ${paymentController.formattedLgrGrpTotal}';
                              } else if (selectedTab == 3) {
                                displayValue =
                                    '₹ ${paymentController.formattedVTTotal}';
                              }

                              if (isTabLoading) {
                                return Padding(
                                  padding: EdgeInsets.symmetric(vertical: 4),
                                  child: SkeletonBox(width: 140, height: 24),
                                );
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
                                  Icons.trending_down,
                                  color: Colors.red,
                                  size: 16,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Net Outflow',
                                  style: appTextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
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
        clipBehavior: Clip.none,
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
                  color: isSelected ? Colors.transparent : Colors.grey[300]!,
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

  // ── Bill Tab (API Data) ───────────────────────────────────────────────
  Widget _buildBillList() {
    return Obx(() {
      if (paymentController.isBillLoading.value) {
        return SkeletonListView(count: 7, itemBuilder: SkeletonBillItem.new);
      }
      if (paymentController.billData.isEmpty) {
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
            final hasLgrCodesFilter =
                paymentController.selectedLgrCodes.isNotEmpty;
            final hasLgrGrpFilter =
                paymentController.selectedLgrGrpName.value.isNotEmpty;
            final hasVTFilter =
                paymentController.selectedVTName.value.isNotEmpty;
            if (!hasLgrCodesFilter && !hasLgrGrpFilter && !hasVTFilter) {
              return SizedBox.shrink();
            }
            return Column(
              children: [
                if (hasLgrCodesFilter)
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      child: Row(
                        children: List.generate(
                          paymentController.selectedLgrNames.length,
                          (index) {
                            if (index >=
                                paymentController.selectedLgrNames.length) {
                              return SizedBox.shrink();
                            }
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
                                      if (index <
                                          paymentController
                                              .selectedLgrCodes
                                              .length) {
                                        paymentController.selectedLgrCodes
                                            .removeAt(index);
                                      }
                                      if (index <
                                          paymentController
                                              .selectedLgrNames
                                              .length) {
                                        paymentController.selectedLgrNames
                                            .removeAt(index);
                                      }
                                    },
                                    child: Icon(
                                      Icons.close,
                                      size: 16,
                                      color: Colors.black,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: 200),
                                    child: Text(
                                      paymentController.selectedLgrNames[index],
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      style: appTextStyle(
                                        fontSize: 14,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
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
                            'Ledger Group: ${paymentController.selectedLgrGrpName.value}    ',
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
                          onTap: () => paymentController.clearLgrFilter(),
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
                            'Voucher Type: ${paymentController.selectedVTName.value}    ',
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
                          onTap: () => paymentController.clearVTFilter(),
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
              controller: _billScrollController,
              padding: EdgeInsets.all(16),
              itemCount: paymentController.billPagedItems.length,
              itemBuilder: (context, index) {
                final bill = paymentController.billPagedItems[index];
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => openDocument(
                    documentType: bill.documentType,
                    documentId: bill.documentId,
                    number: bill.voucherNo ?? '',
                    party: bill.lgrName ?? '',
                    date: bill.date ?? '',
                    type: bill.voucherTypeName ?? '',
                    amount: (double.tryParse(bill.amount ?? '') ?? 0)
                        .toFormattedCurrency(),
                  ),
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
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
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
                                    "${bill.lgrName ?? ''}    ".replaceAll(
                                      "u0026",
                                      "&",
                                    ),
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
                                SizedBox(height: 6),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${bill.date ?? ''} | ${bill.voucherNo ?? ''}',
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                        style: appTextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w400,
                                          color: Color(0xff9E9E9E),
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '₹ ${paymentController.formatWithCommas(bill.amount.toString())}',
                                      textAlign: TextAlign.right,
                                      style: appTextStyle(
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
                                      style: appTextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 10),
                              if (kPdfReady)
                                InkWell(
                                  onTap: () {
                                    if (bill.rptPath != null &&
                                        bill.rptPath!.isNotEmpty) {
                                      AppToast.show('Bill PDF opens here');
                                    } else {
                                      Get.snackbar(
                                        "Error",
                                        "PDF path not available",
                                      );
                                    }
                                  },
                                  child: Row(
                                    children: [
                                      Text(
                                        "View PDF",
                                        style: appTextStyle(
                                          color: Color(0xffBB0808),
                                          fontWeight: FontWeight.w400,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.picture_as_pdf,
                                        color: Color(0xffBB0808),
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Obx(() {
            if (paymentController.isBillLoading.value) {
              return SizedBox.shrink();
            }
            return PaginationBar(
              currentPage: paymentController.billCurrentPage.value,
              totalPages: paymentController.billTotalPages.value,
              pageSize: paymentController.billPageSize.value,
              totalRecords: paymentController.filteredBillData.length,
              onPageChanged: paymentController.goToBillPage,
              onPageSizeChanged: paymentController.setBillPageSize,
            );
          }),
        ],
      );
    });
  }

  // ── Ledger Tab (API Data) ──────────────────────────────────────────────
  Widget _buildLedgerList() {
    return Obx(() {
      if (paymentController.isLgrLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }

      return Column(
        children: [
          Obx(() {
            final hasLgrGrpFilter =
                paymentController.selectedLgrGrpName.value.isNotEmpty;
            final hasVTFilter =
                paymentController.selectedVTName.value.isNotEmpty;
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
                            'Ledger Group: ${paymentController.selectedLgrGrpName.value}'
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
                          onTap: () => paymentController.clearLgrFilter(),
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
                            'Voucher Type: ${paymentController.selectedVTName.value}'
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
                          onTap: () => paymentController.clearVTFilter(),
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
          if (paymentController.filteredLgrData.isEmpty)
            Expanded(
              child: Center(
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
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                controller: _lgrScrollController,
                padding: EdgeInsets.all(16),
                itemCount: paymentController.ledgerPagedItems.length,
                itemBuilder: (context, index) {
                  final item = paymentController.ledgerPagedItems[index];
                  return GestureDetector(
                    onTap: () {
                      paymentController.selectedVTId.value = '';
                      paymentController.selectedVTName.value = '';
                      paymentController.selectedLgrGrpId.value = '';
                      paymentController.selectedLgrGrpName.value = '';
                      paymentController.selectedLgrCode.value =
                          item.lgrId ?? '';
                      if (!paymentController.selectedLgrCodes.contains(
                        item.lgrId ?? '',
                      )) {
                        paymentController.selectedLgrCodes.add(
                          item.lgrId ?? '',
                        );
                        paymentController.selectedLgrNames.add(
                          item.lgrName ?? '',
                        );
                      }
                      paymentController.selectedLgrName.value =
                          item.lgrName ?? '';
                      _tabController.animateTo(1);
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
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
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
                                  "${item.lgrName}    ",
                                  style: appTextStyle(
                                    fontSize: 16,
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
                                  '₹ ${paymentController.formatWithCommas(item.amount.toString())}',
                                  style: appTextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w400,
                                    color: Color(0xffBB0808),
                                    height: 1.4,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Dr',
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
                    ),
                  );
                },
              ),
            ),
          Obx(() {
            if (paymentController.isLgrLoading.value) {
              return SizedBox.shrink();
            }
            return PaginationBar(
              currentPage: paymentController.ledgerCurrentPage.value,
              totalPages: paymentController.ledgerTotalPages.value,
              pageSize: paymentController.ledgerPageSize.value,
              totalRecords: paymentController.filteredLgrData.length,
              onPageChanged: paymentController.goToLedgerPage,
              onPageSizeChanged: paymentController.setLedgerPageSize,
            );
          }),
        ],
      );
    });
  }

  Widget _buildVTList() {
    return Obx(() {
      if (paymentController.isVTLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (paymentController.filteredVTData.isEmpty) {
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
        padding: EdgeInsets.all(16),
        itemCount: paymentController.filteredVTData.length,
        itemBuilder: (context, index) {
          final item = paymentController.filteredVTData[index];
          return GestureDetector(
            onTap: () {
              paymentController.fetchLgrData(
                voucherTypeId: item.voucherTypeId,
                voucherTypeName: item.voucherTypeName,
              );
              _skipLgrFetch = true;
              _tabController.animateTo(2);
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
                        item.voucherTypeName.toString(),
                        style: appTextStyle(
                          fontSize: 16,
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
                          '₹ ${paymentController.formatWithCommas(item.amount.toString())}',
                          style: appTextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w400,
                            color: Color(0xffBB0808),
                            height: 1.4,
                          ),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Dr',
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
            ),
          );
        },
      );
    });
  }

  Widget _buildLedgerGroupList() {
    return Obx(() {
      if (paymentController.isLgrGrpLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (paymentController.filteredLgrGrpData.isEmpty) {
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
        padding: EdgeInsets.all(16),
        itemCount: paymentController.filteredLgrGrpData.length,
        itemBuilder: (context, index) {
          final item = paymentController.filteredLgrGrpData[index];
          return GestureDetector(
            onTap: () {
              paymentController.fetchLgrData(
                lgrGrpId: item.lgrGrpId,
                lgrGrpName: item.lgrGrpName,
              );
              _skipLgrFetch = true;
              _tabController.animateTo(2); // Ledger tab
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
                      child: Text(
                        item.lgrGrpName.toString(),
                        style: appTextStyle(
                          fontSize: 16,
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
                          '₹ ${paymentController.formatWithCommas(item.amount.toString())}',
                          style: appTextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w400,
                            color: Color(0xffBB0808),
                            height: 1.4,
                          ),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Dr',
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
            ),
          );
        },
      );
    });
  }

  Widget _buildMonthList() {
    return Obx(() {
      if (paymentController.isMonthLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }

      final months = paymentController.monthSummary;

      if (months.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 64,
                color: Colors.grey[300],
              ),
              SizedBox(height: 16),
              Text(
                'No month data found',
                style: appTextStyle(
                  fontSize: 18,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: months.length,
        itemBuilder: (context, index) {
          final item = months[index];
          return GestureDetector(
            onTap: () {
              try {
                DateTime? parsedMonthDate;
                final rawMonth = (item['month'] ?? '').toString();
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

                paymentController.selectedDateRange.value = DateTimeRange(
                  start: startOfMonth,
                  end: endOfMonth,
                );

                _tabController.animateTo(1); // Redirect to Bill tab
                paymentController.fetchBillData();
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
                        item['month'],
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
                          '₹ ${paymentController.formatWithCommas(item['total'].toStringAsFixed(2))}',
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
                          'Dr',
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

  Future<void> _showDateFilterSheet() async {
    final picked = await showCommonDatePicker(
      context: context,
      initialDateRange: paymentController.selectedDateRange.value,
      themeColor: widget.themeColor,
    );
    if (picked != null) {
      setState(() {
        paymentController.selectedDateRange.value = picked;
        // Clear data to force refresh
        paymentController.monthData.clear();
        paymentController.billData.clear();
        paymentController.lgrData.clear();
        paymentController.vtData.clear();
        paymentController.lgrGrpData.clear();
      });
      _refreshData();
    }
  }

  void _refreshData() {
    switch (selectedTab) {
      case 0:
        paymentController.fetchMonthData();
        break;
      case 1:
        paymentController.fetchBillData();
        break;
      case 2:
        paymentController.fetchLgrData();
        break;
      case 3:
        paymentController.fetchVTData();
        break;
      case 4:
        paymentController.fetchLgrGrpData();
        break;
    }
  }

  void _previousDateRange() {
    final current = paymentController.selectedDateRange.value;
    paymentController.updateDateRange(current.shiftFinancialYear(-1));
    _refreshData();
  }

  void _nextDateRange() {
    final current = paymentController.selectedDateRange.value;
    paymentController.updateDateRange(current.shiftFinancialYear(1));
    _refreshData();
  }
}
