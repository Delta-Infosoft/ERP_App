// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// cash_detail_screen.dart — the Denim app's CashDetailScreen (colours follow the theme, static data).

import 'package:erp_app/CONSTANT/app_features.dart';
import 'package:erp_app/common/utils/header_inset.dart';
import 'package:erp_app/common/widget/light_scope.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/services.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:erp_app/cash/viewmodel/cash_viewmodel.dart';
import 'package:erp_app/common/widget/skeleton_widget.dart';
import 'package:erp_app/common/utils/date_extension.dart';
import 'package:erp_app/common/utils/number_currency_extension.dart';
import 'package:erp_app/cash/view/cash_ledger_screen.dart';
import 'package:erp_app/common/widget/common_date_filter_sheet.dart';

class CashDetailScreen extends StatefulWidget {
  final String title;
  final String totalValue;
  final Color themeColor;

  final DateTimeRange? initialDateRange;

  const CashDetailScreen({
    super.key,
    required this.title,
    required this.totalValue,
    required this.themeColor,
    this.initialDateRange,
  });

  @override
  State<CashDetailScreen> createState() => _CashDetailScreenState();
}

class _CashDetailScreenState extends State<CashDetailScreen> {
  bool isSearching = false;
  final TextEditingController searchControllerField = TextEditingController();
  final CashViewModel controller = Get.put(CashViewModel());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.searchText.value = '';
      if (widget.initialDateRange != null) {
        controller.updateDateRange(widget.initialDateRange!);
      }
      if (!controller.hasFetched.value && controller.vtData.isEmpty) {
        controller.fetchVTData();
      }
    });
  }

  @override
  void dispose() {
    searchControllerField.dispose();
    controller.searchText.value = '';
    super.dispose();
  }

  void _handlePdfExport() {
    if (controller.filteredVTData.isEmpty) {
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
              height: 158 + headerInset(context),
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

            // Total Amount Card (Cash Balance)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _buildTotalAmountCard(),
            ),

            SizedBox(height: 15),

            Expanded(
              child: SafeArea(top: false, bottom: true, child: _buildList()),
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
                        controller.searchText.value = value;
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
                        'Track your all cash',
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
          GestureDetector(
            onTap: () {
              setState(() {
                if (isSearching) {
                  isSearching = false;
                  searchControllerField.clear();
                  controller.searchText.value = '';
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
          _buildDateArrowButton(
            Icons.chevron_left_rounded,
            () => _previousDateRange(),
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
                    controller.dateRangeText,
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
          _buildDateArrowButton(
            Icons.chevron_right_rounded,
            () => _nextDateRange(),
          ),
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
                color: Color(0xFF10B981), // Bold green line
              ),
            ),
            Positioned(
              right: 15,
              bottom: 15,
              child: Icon(
                Icons.payments_rounded,
                size: 70,
                color: Color(0xFF10B981).withOpacity(0.1),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cash Balance',
                    style: appTextStyle(
                      color: Colors.grey[500],
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12),
                  Obx(() {
                    if (controller.isVTLoading.value) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: SkeletonBox(width: 140, height: 26),
                      );
                    }
                    final double totalVal =
                        double.tryParse(controller.totalAmount) ?? 0.0;
                    return Text(
                      '₹ ${totalVal.abs().toCurrency()} ${totalVal < 0 ? 'Cr' : 'Dr'}',
                      style: appTextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                        letterSpacing: -1,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    return Obx(() {
      if (controller.isVTLoading.value) {
        return SkeletonListView(
          count: 8,
          itemBuilder: () => SkeletonListItem(),
        );
      }
      if (controller.filteredVTData.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.payments_outlined, size: 60, color: Colors.grey[300]),
              SizedBox(height: 12),
              Text(
                'No cash data found',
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
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: controller.filteredVTData.length,
        itemBuilder: (context, index) {
          final item = controller.filteredVTData[index];
          return Container(
            margin: EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  toLight(
                    () => CashLedgerScreen(
                      title: item.name,
                      themeColor: widget.themeColor,
                      lgrId: item.lgrId,
                      initialDateRange: controller.selectedDateRange.value,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.payments_rounded,
                          color: Color(0xFF16A34A),
                          size: 22,
                        ),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: appTextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Cash Account',
                              style: appTextStyle(
                                fontSize: 12,
                                color: Colors.grey[400],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            () {
                              final double val =
                                  double.tryParse(item.amount) ?? 0.0;
                              final bool isNeg = val < 0;
                              return '₹ ${val.abs().toCurrency()} ${isNeg ? 'Cr' : 'Dr'}';
                            }(),
                            style: appTextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: (double.tryParse(item.amount) ?? 0.0) < 0
                                  ? Colors.red
                                  : Colors.green,
                            ),
                          ),
                          SizedBox(height: 4),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.grey[300],
                            size: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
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
      initialDateRange: controller.selectedDateRange.value,
      themeColor: widget.themeColor,
    );
    if (picked != null) {
      controller.updateDateRange(picked);
      controller.fetchVTData();
    }
  }

  void _previousDateRange() {
    controller.updateDateRange(
      controller.selectedDateRange.value.shiftFinancialYear(-1),
    );
    controller.fetchVTData();
  }

  void _nextDateRange() {
    controller.updateDateRange(
      controller.selectedDateRange.value.shiftFinancialYear(1),
    );
    controller.fetchVTData();
  }
}
