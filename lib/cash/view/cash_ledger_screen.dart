// ignore_for_file: empty_catches, dead_code, dead_null_aware_expression, curly_braces_in_flow_control_structures, avoid_print, unnecessary_null_comparison
// cash_ledger_screen.dart — the Denim app's CashLedgerScreen (colours follow the theme, static data).

import 'package:erp_app/CONSTANT/app_features.dart';
import 'package:erp_app/common/utils/header_inset.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:erp_app/common/widget/open_document.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/services.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:erp_app/cash/viewmodel/cash_ledger_viewmodel.dart';
import 'package:erp_app/common/model/lgr_report_model.dart';
import 'package:erp_app/common/widget/skeleton_widget.dart';
import 'package:erp_app/common/utils/date_extension.dart';
import 'package:erp_app/common/utils/number_currency_extension.dart';
import 'package:erp_app/common/widget/common_date_filter_sheet.dart';

class CashLedgerScreen extends StatefulWidget {
  final String title;
  final Color themeColor;
  final String lgrId;
  final DateTimeRange? initialDateRange;

  const CashLedgerScreen({
    super.key,
    required this.title,
    required this.themeColor,
    required this.lgrId,
    this.initialDateRange,
  });

  @override
  State<CashLedgerScreen> createState() => _CashLedgerScreenState();
}

class _CashLedgerScreenState extends State<CashLedgerScreen> {
  late final CashLedgerViewModel controller;
  bool isSearching = false;
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      CashLedgerViewModel(
        lgrId: widget.lgrId,
        lgrName: widget.title,
        initialDateRange: widget.initialDateRange,
      ),
    );
    controller.searchText.value = '';
  }

  @override
  void dispose() {
    searchController.dispose();
    controller.searchText.value = '';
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
              height: 140 + headerInset(context),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Header Background (10% 7A6BFF) — matches Dashboard
                  Container(
                    height: 123 + headerInset(context),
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
                    top: 98 + headerInset(context),
                    left: 0,
                    right: 0,
                    child: _buildModernDateSelector(),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),

            // Opening Balance Text Row
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Opening Balance',
                    style: appTextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                  Obx(() {
                    if (controller.isLoading.value) {
                      return SkeletonBox(width: 90, height: 16);
                    }
                    return Text(
                      '₹ ${controller.openingBalance.value.toCurrency()} ${controller.isOpeningDr.value ? "Dr" : "Cr"}',
                      style: appTextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    );
                  }),
                ],
              ),
            ),

            // List Section
            Expanded(child: _buildTransactionList()),

            // Closing Balance Bar
            SafeArea(
              top: false,
              bottom: true,
              child: _buildClosingBalanceBar(),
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
                      controller: searchController,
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
                          fontSize: 14,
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
                      Obx(
                        () => Text(
                          'Cash Account (${controller.isClosingDr ? "DR" : "CR"})',
                          style: appTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          if (!isSearching) ...[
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
          ],
          GestureDetector(
            onTap: () {
              setState(() {
                if (isSearching) {
                  isSearching = false;
                  searchController.clear();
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

  Widget _buildTransactionList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return SkeletonListView(
          count: 8,
          itemBuilder: () => SkeletonLedgerItem(),
        );
      }
      if (controller.filteredTransactions.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.payments_outlined, size: 60, color: Colors.grey[300]),
              SizedBox(height: 12),
              Text(
                'No transactions found',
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
        itemCount: controller.filteredTransactions.length,
        itemBuilder: (context, index) {
          final tx = controller.filteredTransactions[index];
          return _buildTransactionItem(tx);
        },
      );
    });
  }

  Widget _buildTransactionItem(LgrReportModel tx) {
    bool isDr = false;
    double drValue = double.tryParse(tx.drAmt.replaceAll(',', '')) ?? 0;
    double crValue = double.tryParse(tx.crAmt.replaceAll(',', '')) ?? 0;

    if (drValue > 0) {
      isDr = true;
    }

    final typeLower = tx.transactionTypeName.toLowerCase();
    Color iconBgColor;
    IconData iconData;
    Color iconColor;

    if (typeLower.contains('receipt')) {
      iconBgColor = Color(0xFFDCFCE7);
      iconData = Icons.arrow_downward_rounded;
      iconColor = Color(0xFF16A34A);
    } else if (typeLower.contains('payment')) {
      iconBgColor = Color(0xFFFFF1F2);
      iconData = Icons.arrow_upward_rounded;
      iconColor = Color(0xFFE11D48);
    } else {
      iconBgColor = Colors.grey[100]!;
      iconData = Icons.swap_horiz_rounded;
      iconColor = Colors.grey[600]!;
    }

    return InkWell(
      onTap: () => openDocument(
        documentType: tx.documentType,
        documentId: tx.transactionId,
        number: tx.transactionNo,
        party: tx.lgrName,
        date: tx.transactionDt.split(' ').first,
        type: tx.transactionTypeName,
        amount: (drValue > 0 ? drValue : crValue).toFormattedCurrency(),
      ),
      child: Container(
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
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(iconData, color: iconColor, size: 22),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(right: 32.0),
                      child: TextScroll(
                        "${tx.narration.isNotEmpty ? tx.narration : tx.lgrName}    ",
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
                    Text(
                      'Voucher No. # ${tx.transactionNo}',
                      style: appTextStyle(
                        fontSize: 12,
                        color: Colors.grey[400],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          tx.transactionDt.split(' ')[0],
                          style: appTextStyle(
                            fontSize: 12,
                            color: Colors.grey[400],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 8),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: iconBgColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tx.transactionTypeName,
                            style: appTextStyle(
                              fontSize: 10,
                              color: iconColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹ ${(isDr ? drValue : crValue).toCurrency()} ${isDr ? "Dr" : "Cr"}',
                    style: appTextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: isDr ? Color(0xFFE11D48) : Color(0xFF10B981),
                    ),
                  ),
                  SizedBox(height: 8),
                  if (kPdfReady)
                    GestureDetector(
                      onTap: () {
                        if (tx.rptPath.isNotEmpty) {
                          AppToast.show('Bill PDF opens here');
                        }
                      },
                      child: Icon(
                        Icons.picture_as_pdf_rounded,
                        color: tx.rptPath.isNotEmpty
                            ? Color(0xFF16A34A)
                            : Colors.grey[300],
                        size: 20,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClosingBalanceBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-0.88, -0.47), // 103.82deg
          end: Alignment(0.88, 0.47),
          colors: [kBrandColor, kAccentColor],
          stops: [0.1506, 1.0],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Closing Balance',
              style: appTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Obx(() {
              if (controller.isLoading.value) {
                return SkeletonBox(width: 100, height: 18);
              }
              return Text(
                '₹ ${controller.closingBalanceAmount.toCurrency()} ${controller.isClosingDr ? "Dr" : "Cr"}',
                style: appTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _handlePdfExport() {
    if (controller.combineRptPath.value.isNotEmpty) {
      AppToast.show('Item PDF opens here');
      return;
    }
    if (controller.filteredTransactions.isEmpty) {
      Get.snackbar(
        "No Data",
        "No transactions available to generate PDF.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orangeAccent,
        colorText: Colors.white,
      );
      return;
    }
    if (controller.filteredTransactions.length > 500) {
      Get.snackbar(
        "Limit Exceeded",
        "PDF generation is limited to 500 transactions.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    AppToast.show('Report PDF opens here');
  }

  Future<void> _showDateFilterSheet() async {
    final picked = await showCommonDatePicker(
      context: context,
      initialDateRange: controller.selectedDateRange.value,
      themeColor: widget.themeColor,
    );
    if (picked != null) {
      controller.updateDateRange(picked);
      controller.fetchTransactions();
    }
  }

  void _previousDateRange() {
    controller.updateDateRange(
      controller.selectedDateRange.value.shiftFinancialYear(-1),
    );
    controller.fetchTransactions();
  }

  void _nextDateRange() {
    controller.updateDateRange(
      controller.selectedDateRange.value.shiftFinancialYear(1),
    );
    controller.fetchTransactions();
  }
}
