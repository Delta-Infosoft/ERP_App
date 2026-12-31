// payable_detail_screen.dart — the Denim app's Payable detail screen (colours follow the theme).

import 'package:erp_app/CONSTANT/app_features.dart';
import 'package:erp_app/common/utils/header_inset.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:flutter/services.dart';
import 'package:text_scroll/text_scroll.dart';
import 'package:flutter/material.dart';
import 'package:erp_app/receivables/model/receivables_model.dart';
import 'package:erp_app/receivables/view/widget/open_bill.dart';
import 'package:erp_app/receivables/view/widget/party_tabs.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:get/get.dart';

class PayableDetailScreen extends StatelessWidget {
  final String partyName;
  final double totalOutstanding;
  final List<ReceivableResult> invoices;

  const PayableDetailScreen({
    super.key,
    required this.partyName,
    required this.totalOutstanding,
    required this.invoices,
  });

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
            _buildHeader(context),
            _buildTotalCard(),
            Expanded(
              child: PartyTabs(
                partyId: invoices.isEmpty ? '' : invoices.first.partyId ?? '',
                bills: invoices.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: EdgeInsets.fromLTRB(16, 12, 16, 100),
                        itemCount: invoices.length,
                        itemBuilder: (context, index) => GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => openBill(invoices[index]),
                          child: _buildInvoiceCard(invoices[index], index),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: 32.0),
                          child: TextScroll(
                            "$partyName    ",
                            style: appTextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                            mode: TextScrollMode.endless,
                            velocity: Velocity(pixelsPerSecond: Offset(30, 0)),
                            delayBefore: Duration(milliseconds: 500),
                            pauseBetween: Duration(milliseconds: 1000),
                          ),
                        ),
                        Text(
                          '${invoices.length} invoice${invoices.length == 1 ? '' : 's'} outstanding',
                          style: appTextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (kPdfReady)
                    GestureDetector(
                      onTap: () {
                        if (invoices.isEmpty) {
                          Get.snackbar(
                            "No Data",
                            "No data available to generate PDF",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Color(0xFFB91C1C),
                            colorText: Colors.white,
                          );
                          return;
                        }
                        AppToast.show('Payable Details PDF opens here');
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(16, 16, 16, 8),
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
              Icons.receipt_long_rounded,
              size: 80,
              color: kBrandColor.withOpacity(0.05),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Outstanding',
                style: appTextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 6),
              Text(
                '₹ ${totalOutstanding.toFormattedCurrency()} ${totalOutstanding >= 0 ? 'Cr' : 'Dr'}',
                style: appTextStyle(
                  color: totalOutstanding >= 0 ? Colors.green : Colors.red,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceCard(ReceivableResult invoice, int index) {
    final int? dueDaysInt = int.tryParse(invoice.dueDays ?? '');
    final bool isOverdue = dueDaysInt != null && dueDaysInt > 0;
    final bool isDueToday = dueDaysInt == 0;

    Color dueBadgeColor;
    String dueLabel;

    if (isDueToday) {
      dueBadgeColor = Colors.orange;
      dueLabel = 'Due Today';
    } else if (isOverdue) {
      dueBadgeColor = Colors.red;
      dueLabel = 'Overdue by ${dueDaysInt.abs()} days';
    } else if (dueDaysInt != null) {
      dueBadgeColor = Colors.teal;
      dueLabel = 'Due in ${dueDaysInt.abs()} days';
    } else {
      dueBadgeColor = Colors.grey;
      dueLabel = 'No due info';
    }

    final String invoiceDateStr = invoice.invoiceDate?.split(' ').first ?? '—';
    final String dueDateStr = invoice.dueOn?.split(' ').first ?? '—';

    return Container(
      margin: EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        invoice.invoiceNo ?? '—',
                        style: appTextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      SizedBox(height: 3),
                      if (invoice.type != null)
                        Text(
                          invoice.type!,
                          style: appTextStyle(
                            fontSize: 13,
                            color: Colors.blueGrey[500],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  '₹ ${invoice.outstandingAmt.toFormattedCurrency()} ${invoice.outstandingAmt >= 0 ? 'Cr' : 'Dr'}',
                  style: appTextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: invoice.outstandingAmt >= 0
                        ? Colors.green
                        : Colors.red,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey[100]),
            SizedBox(height: 12),
            Row(
              children: [
                _buildDateChip(
                  icon: Icons.receipt_rounded,
                  label: 'Inv',
                  value: invoiceDateStr,
                ),
                SizedBox(width: 20),
                _buildDateChip(
                  icon: Icons.event_rounded,
                  label: 'Due',
                  value: dueDateStr,
                ),
                SizedBox(width: 8),
                // Badge shrinks a little instead of overflowing on narrow phones.
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: dueBadgeColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: dueBadgeColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          dueLabel,
                          style: appTextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: dueBadgeColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 15, color: Colors.grey[400]),
        SizedBox(width: 5),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: appTextStyle(
                fontSize: 11,
                color: Colors.grey[400],
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              value,
              style: appTextStyle(
                fontSize: 14,
                color: Color(0xFF455A64),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            size: 80,
            color: Colors.green[200],
          ),
          SizedBox(height: 16),
          Text(
            'No Outstanding Invoices',
            style: appTextStyle(
              color: Colors.grey[400],
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'This party has no pending dues.',
            style: appTextStyle(color: Colors.grey[400], fontSize: 13),
          ),
        ],
      ),
    );
  }
}
