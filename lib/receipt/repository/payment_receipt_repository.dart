// payment_receipt_repository.dart
// Live Receipt and Payment tabs from `reports/run` (`receipt_analysis`,
// `payment_analysis`). The Sales reader does the work and this maps the rows.

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/receipt/model/payment_receipt_model.dart';
import 'package:erp_app/sales/repository/sales_register_repository.dart';
import 'package:intl/intl.dart';

class PaymentReceiptRepository {
  PaymentReceiptRepository({ApiClient? api})
    : _receipts = SalesRegisterRepository(
        api: api,
        report: 'receipt_analysis',
        billType: 'CashReceipt',
        partyFilter: false,
      ),
      _payments = SalesRegisterRepository(
        api: api,
        report: 'payment_analysis',
        billType: 'CashPayment',
        partyFilter: false,
      );

  final SalesRegisterRepository _receipts;
  final SalesRegisterRepository _payments;

  /// [type] is Bill, LGR, LGRGRP, VT or Month. [lgrId] is the chosen parties'
  /// names, one a line.
  Future<List<PaymentReceiptModel>> fetchPaymentReceiptData({
    required String fromDate,
    required String toDate,
    required String screenType,
    required String type,
    String? lgrGrpId,
    String? voucherTypeId,
    String? lgrId,
  }) async {
    final reader = screenType == 'Payment' ? _payments : _receipts;
    switch (type) {
      case 'Month':
        return [
          for (final r in await reader.fetchSalesRegister(
            fromDt: fromDate,
            toDt: toDate,
            type: 'Month',
          ))
            PaymentReceiptModel(month: r.month, amount: r.grandTotalAmt),
        ];
      case 'LGR':
        return [
          for (final l in await reader.fetchLedgerData(
            fromDt: fromDate,
            toDt: toDate,
            lgrGrpId: lgrGrpId,
            voucherTypeId: voucherTypeId,
          ))
            PaymentReceiptModel(
              lgrName: l.lgrName,
              lgrCode: l.lgrCode,
              lgrId: l.lgrCode,
              amount: l.netAmt,
            ),
        ];
      case 'LGRGRP':
        return [
          for (final g in await reader.fetchLedgerGroupData(
            fromDt: fromDate,
            toDt: toDate,
          ))
            PaymentReceiptModel(
              lgrGrpName: g.lgrGrpName,
              lgrGrpId: g.lgrGrpID,
              amount: g.netAmt,
            ),
        ];
      case 'VT':
        return [
          for (final v in await reader.fetchVoucherTypeData(
            fromDt: fromDate,
            toDt: toDate,
          ))
            PaymentReceiptModel(
              voucherTypeName: v.voucherTypeName,
              voucherTypeId: v.voucherTypeId,
              amount: v.netAmt,
            ),
        ];
      default:
        return [
          for (final b in await reader.fetchBillData(
            fromDt: fromDate,
            toDt: toDate,
            lgrId: lgrId,
            lgrGrpId: lgrGrpId,
            voucherTypeId: voucherTypeId,
          ))
            PaymentReceiptModel(
              lgrName: b.lgrName,
              lgrCode: b.lgrName,
              lgrId: b.lgrName,
              voucherNo: b.voucherNo,
              date: _date(b.transactionDt),
              amount: b.netAmt,
              voucherTypeName: b.transactionTypeName,
              rptPath: '',
              documentType: b.documentType,
              documentId: b.transactionId,
            ),
        ];
    }
  }

  static String _date(String text) {
    final d = DateTime.tryParse(text);
    return d == null ? text : DateFormat('dd-MM-yyyy').format(d);
  }
}
