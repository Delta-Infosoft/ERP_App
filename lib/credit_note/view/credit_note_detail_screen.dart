// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// credit_note_detail_screen.dart — the Denim app's CreditNoteDetailScreen (colours follow the theme, static data).

import 'package:erp_app/CONSTANT/app_features.dart';
import 'package:erp_app/common/utils/header_inset.dart';
import 'package:erp_app/common/widget/light_scope.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/services.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:erp_app/credit_note/viewmodel/credit_note_register_viewmodel.dart';
import 'package:erp_app/bill_detail/view/bill_detail_screen.dart';
import 'package:erp_app/common/widget/skeleton_widget.dart';
import 'package:erp_app/common/utils/date_extension.dart';
import 'package:flutter_svg/svg.dart';
import 'package:erp_app/common/widget/common_date_filter_sheet.dart';
import 'package:erp_app/common/widget/pagination_bar.dart';
import 'package:erp_app/common/widget/view_pdf_button.dart';

class CreditNoteDetailScreen extends StatefulWidget {
  final String title;
  final String totalValue;
  final Color themeColor;

  final DateTimeRange? initialDateRange;

  const CreditNoteDetailScreen({
    super.key,
    required this.title,
    required this.totalValue,
    required this.themeColor,
    this.initialDateRange,
  });

  @override
  State<CreditNoteDetailScreen> createState() => _CreditNoteDetailScreenState();
}

class _CreditNoteDetailScreenState extends State<CreditNoteDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int selectedTab = 0; // Default to 'Month' tab
  bool isSearching = false;
  bool isNet = true;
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

  final CreditNoteRegisterViewModel creditNoteController = Get.put(
    CreditNoteRegisterViewModel(),
  );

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      creditNoteController.searchText.value = '';
      creditNoteController.selectedLgrCode.value = '';
      creditNoteController.selectedLgrName.value = '';
      try {
        (creditNoteController as dynamic).selectedLgrCodes.clear();
      } catch (e) {}
      try {
        (creditNoteController as dynamic).selectedLgrNames.clear();
      } catch (e) {}
      try {
        (creditNoteController as dynamic).selectedLgrGrpID.value = '';
      } catch (e) {}
      try {
        (creditNoteController as dynamic).selectedLgrGrpId.value = '';
      } catch (e) {}
      try {
        (creditNoteController as dynamic).selectedVTId.value = '';
      } catch (e) {}
      try {
        (creditNoteController as dynamic).selectedLgrGrpName.value = '';
      } catch (e) {}
      try {
        (creditNoteController as dynamic).selectedVTName.value = '';
      } catch (e) {}
      if (widget.initialDateRange != null) {
        creditNoteController.updateDateRange(widget.initialDateRange!);
      }
      // Fetch initial data inside post-frame callback after date range is updated
      if (creditNoteController.monthData.isEmpty) {
        creditNoteController.fetchGraphData();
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
        // Fetch data when tabs are selected
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (_tabController.index == 0) {
            if (!creditNoteController.hasFetched.value &&
                creditNoteController.monthData.isEmpty) {
              creditNoteController.fetchGraphData();
            }
          }
          if (_tabController.index == 1 &&
              creditNoteController.billData.isEmpty) {
            creditNoteController.fetchBillData();
          }
          if (selectedTab == 2) {
            if (_skipLgrFetch) {
              _skipLgrFetch = false;
            } else {
              creditNoteController.selectedVTId.value = '';
              creditNoteController.selectedVTName.value = '';
              creditNoteController.selectedLgrGrpId.value = '';
              creditNoteController.selectedLgrGrpName.value = '';
              creditNoteController.fetchLgrData();
            }
          }
          if (selectedTab == 4 && creditNoteController.lgrGrpData.isEmpty) {
            creditNoteController.fetchLgrGrpData();
          }
          if (selectedTab == 3 && creditNoteController.vtData.isEmpty) {
            creditNoteController.fetchVTData();
          }
        });
      }
    });
    _billPageWorker = ever(
      creditNoteController.billCurrentPage,
      (_) => _scrollBillToTop(),
    );
    _billPageSizeWorker = ever(
      creditNoteController.billPageSize,
      (_) => _scrollBillToTop(),
    );
    _lgrPageWorker = ever(
      creditNoteController.ledgerCurrentPage,
      (_) => _scrollLedgerToTop(),
    );
    _lgrPageSizeWorker = ever(
      creditNoteController.ledgerPageSize,
      (_) => _scrollLedgerToTop(),
    );
  }

  @override
  void dispose() {
    _billPageWorker?.dispose();
    _billPageSizeWorker?.dispose();
    _lgrPageWorker?.dispose();
    _lgrPageSizeWorker?.dispose();
    _billScrollController.dispose();
    _lgrScrollController.dispose();
    _tabController.dispose();
    _tabScrollController.dispose();
    searchControllerField.dispose();
    creditNoteController.searchText.value = '';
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
                                        creditNoteController.searchText.value =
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
                                        'Credit voucher register',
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
                              onTap: () => AppToast.show(
                                'Credit Note Report PDF opens here',
                              ),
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
                                  creditNoteController.searchText.value = '';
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
                                    creditNoteController.dateRangeText,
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

  void _refreshCurrentTabData() {
    switch (selectedTab) {
      case 0:
        creditNoteController.fetchGraphData();
        break;
      case 1:
        creditNoteController.fetchBillData();
        break;
      case 2:
        creditNoteController.fetchLgrData();
        break;
      case 3:
        creditNoteController.fetchVTData();
        break;
      case 4:
        creditNoteController.fetchLgrGrpData();
        break;
    }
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
                        if (selectedTab == 0) {
                          isTabLoading =
                              creditNoteController.isMonthLoading.value;
                        } else if (selectedTab == 1) {
                          isTabLoading =
                              creditNoteController.isBillLoading.value;
                        } else if (selectedTab == 2) {
                          isTabLoading =
                              creditNoteController.isLgrLoading.value;
                        } else if (selectedTab == 4) {
                          isTabLoading =
                              creditNoteController.isLgrGrpLoading.value;
                        } else if (selectedTab == 3) {
                          isTabLoading = creditNoteController.isVTLoading.value;
                        }

                        if (isTabLoading) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: SkeletonBox(width: 140, height: 24),
                          );
                        }

                        String displayValue = '₹ 0.00';
                        if (selectedTab == 0) {
                          displayValue = isNet
                              ? '₹ ${creditNoteController.formattedNetTotal}'
                              : '₹ ${creditNoteController.formattedTotal}';
                        } else if (selectedTab == 1) {
                          displayValue = isNet
                              ? '₹ ${creditNoteController.formattedBillNetTotal}'
                              : '₹ ${creditNoteController.formattedBillTotal}';
                        } else if (selectedTab == 2) {
                          displayValue = isNet
                              ? '₹ ${creditNoteController.formattedLgrNetTotal}'
                              : '₹ ${creditNoteController.formattedLgrTotal}';
                        } else if (selectedTab == 4) {
                          displayValue = isNet
                              ? '₹ ${creditNoteController.formattedLgrGrpNetTotal}'
                              : '₹ ${creditNoteController.formattedLgrGrpTotal}';
                        } else if (selectedTab == 3) {
                          displayValue = isNet
                              ? '₹ ${creditNoteController.formattedVTNetTotal}'
                              : '₹ ${creditNoteController.formattedVTTotal}';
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
                    Icons.assignment_return_rounded,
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

  Widget _buildToggleButton(String text, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? widget.themeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: appTextStyle(
            color: isSelected ? Colors.white : Colors.grey[600],
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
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
      if (creditNoteController.isMonthLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (creditNoteController.filteredMonthData.isEmpty) {
        return _buildEmptyState(
          Icons.calendar_month_rounded,
          'No monthly data found',
        );
      }
      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: creditNoteController.filteredMonthData.length,
        itemBuilder: (context, index) {
          final item = creditNoteController.filteredMonthData[index];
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

                creditNoteController.selectedDateRange.value = DateTimeRange(
                  start: startOfMonth,
                  end: endOfMonth,
                );
                _tabController.animateTo(1);
                creditNoteController.fetchGraphData();
                creditNoteController.fetchBillData();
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
                          '₹ ${creditNoteController.formatWithCommas(isNet ? item.grandTotalAmt : item.amount)}',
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

  Widget _buildBillList() {
    return Obx(() {
      if (creditNoteController.isBillLoading.value) {
        return SkeletonListView(count: 7, itemBuilder: SkeletonBillItem.new);
      }
      if (creditNoteController.filteredBillData.isEmpty) {
        return _buildEmptyState(
          Icons.receipt_long_rounded,
          'No bill data found',
        );
      }
      return Column(
        children: [
          Obx(() {
            if (creditNoteController.selectedLgrCodes.isEmpty) {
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
                    creditNoteController.selectedLgrNames.length,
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
                                creditNoteController.selectedLgrCodes.removeAt(
                                  index,
                                );
                                creditNoteController.selectedLgrNames.removeAt(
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
                              creditNoteController.selectedLgrNames[index],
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
              itemCount: creditNoteController.billPagedItems.length,
              itemBuilder: (context, index) {
                final bill = creditNoteController.billPagedItems[index];
                return InkWell(
                  onTap: () {
                    toLight(
                      () => BillDetailScreen(
                        billNo: bill.voucherNo,
                        partyName:
                            "${bill.lgrName.replaceAll("u0026", "&")}    ",
                        date: bill.formattedDate,
                        voucherType: 'Credit Note',
                        netAmount: creditNoteController.formatWithCommas(
                          isNet ? bill.netAmt : bill.taxableValue,
                        ),
                        themeColor: widget.themeColor,
                        transactionId: bill.transactionId,
                        fromDate: DateFormat(PrefConfig.dateFormat).format(
                          creditNoteController.selectedDateRange.value.start,
                        ),
                        toDate: DateFormat(PrefConfig.dateFormat).format(
                          creditNoteController.selectedDateRange.value.end,
                        ),
                        regType: 'CreditNote',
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
                              '₹ ${creditNoteController.formatWithCommas(isNet ? bill.netAmt : bill.taxableValue)}',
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
                                title: "Credit Note: ${bill.voucherNo}",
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
            if (creditNoteController.isBillLoading.value) {
              return SizedBox.shrink();
            }
            return PaginationBar(
              currentPage: creditNoteController.billCurrentPage.value,
              totalPages: creditNoteController.billTotalPages.value,
              pageSize: creditNoteController.billPageSize.value,
              totalRecords: creditNoteController.filteredBillData.length,
              onPageChanged: creditNoteController.goToBillPage,
              onPageSizeChanged: creditNoteController.setBillPageSize,
            );
          }),
        ],
      );
    });
  }

  Widget _buildLedgerList() {
    return Obx(() {
      if (creditNoteController.isLgrLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      return Column(
        children: [
          Obx(() {
            final hasLgrGrpFilter =
                creditNoteController.selectedLgrGrpName.value.isNotEmpty;
            final hasVTFilter =
                creditNoteController.selectedVTName.value.isNotEmpty;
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
                            'Ledger Group: ${creditNoteController.selectedLgrGrpName.value}'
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
                          onTap: () => creditNoteController.clearLgrFilter(),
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
                            'Voucher Type: ${creditNoteController.selectedVTName.value}'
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
                          onTap: () => creditNoteController.clearVTFilter(),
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
          if (creditNoteController.filteredLgrData.isEmpty)
            Expanded(
              child: _buildEmptyState(
                Icons.person_off_rounded,
                'No ledger data found',
              ),
            ),
          if (creditNoteController.filteredLgrData.isNotEmpty)
            Expanded(
              child: ListView.builder(
                controller: _lgrScrollController,
                padding: EdgeInsets.all(16),
                itemCount: creditNoteController.ledgerPagedItems.length,
                itemBuilder: (context, index) {
                  final item = creditNoteController.ledgerPagedItems[index];
                  return InkWell(
                    onTap: () {
                      creditNoteController.selectedVTId.value = '';
                      creditNoteController.selectedVTName.value = '';
                      creditNoteController.selectedLgrGrpId.value = '';
                      creditNoteController.selectedLgrGrpName.value = '';
                      if (!creditNoteController.selectedLgrCodes.contains(
                        item.lgrId,
                      )) {
                        creditNoteController.selectedLgrCodes.add(item.lgrId);
                        creditNoteController.selectedLgrNames.add(item.lgrName);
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
                                '₹ ${creditNoteController.formatWithCommas(isNet ? item.netAmt : item.taxableValue)}',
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
            if (creditNoteController.isLgrLoading.value) {
              return SizedBox.shrink();
            }
            return PaginationBar(
              currentPage: creditNoteController.ledgerCurrentPage.value,
              totalPages: creditNoteController.ledgerTotalPages.value,
              pageSize: creditNoteController.ledgerPageSize.value,
              totalRecords: creditNoteController.filteredLgrData.length,
              onPageChanged: creditNoteController.goToLedgerPage,
              onPageSizeChanged: creditNoteController.setLedgerPageSize,
            );
          }),
        ],
      );
    });
  }

  Widget _buildVTList() {
    return Obx(() {
      if (creditNoteController.isVTLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (creditNoteController.filteredVTData.isEmpty) {
        return _buildEmptyState(
          Icons.vignette_rounded,
          'No voucher type data found',
        );
      }
      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: creditNoteController.filteredVTData.length,
        itemBuilder: (context, index) {
          final item = creditNoteController.filteredVTData[index];
          return InkWell(
            onTap: () {
              creditNoteController.fetchLgrData(
                voucherTypeId: item.voucherTypeId,
                voucherTypeName: item.voucherTypeName,
              );
              _skipLgrFetch = true;
              _tabController.animateTo(2);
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
                        fontSize: 17,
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
                        '₹ ${creditNoteController.formatWithCommas(isNet ? item.netAmt : item.taxableValue)}',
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

  Widget _buildLedgerGroupList() {
    return Obx(() {
      if (creditNoteController.isLgrGrpLoading.value) {
        return SkeletonListView(count: 8, itemBuilder: SkeletonListItem.new);
      }
      if (creditNoteController.filteredLgrGrpData.isEmpty) {
        return _buildEmptyState(
          Icons.group_work_rounded,
          'No ledger group data found',
        );
      }
      return ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: creditNoteController.filteredLgrGrpData.length,
        itemBuilder: (context, index) {
          final item = creditNoteController.filteredLgrGrpData[index];
          return InkWell(
            onTap: () {
              creditNoteController.fetchLgrData(
                lgrGrpId: item.lgrGrpId,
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
                    child: Text(
                      item.lgrGrpName,
                      style: appTextStyle(
                        fontSize: 17,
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
                        '₹ ${creditNoteController.formatWithCommas(isNet ? item.netAmt : item.taxableValue)}',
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

  void _previousDateRange() {
    setState(() {
      creditNoteController.selectedDateRange.value = creditNoteController
          .selectedDateRange
          .value
          .shiftFinancialYear(-1);
    });
    _refreshCurrentTabData();
  }

  void _nextDateRange() {
    setState(() {
      creditNoteController.selectedDateRange.value = creditNoteController
          .selectedDateRange
          .value
          .shiftFinancialYear(1);
    });
    _refreshCurrentTabData();
  }

  Future<void> _showDateFilterSheet() async {
    final picked = await showCommonDatePicker(
      context: context,
      initialDateRange: creditNoteController.selectedDateRange.value,
      themeColor: widget.themeColor,
    );
    if (picked != null) {
      setState(() {
        creditNoteController.selectedDateRange.value = picked;
      });
      _refreshCurrentTabData();
    }
  }
}
