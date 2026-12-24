// payment_receipt_model.dart — ported from the Denim app (used by Receipt and Payment).

import 'package:erp_app/common/utils/number_extension.dart';

class PaymentReceiptModel {
  final String? lgrName;
  final String? voucherNo;
  final String? amount;
  final String? lgrCode;
  final String? date;
  final String? lgrGrpName;
  final String? voucherTypeName;
  final String? lgrGrpId;
  final String? voucherTypeId;
  final String? lgrId;
  final String? month;
  final String? rptPath;

  /// The voucher behind a bill row, when the server names one.
  final String documentType;
  final String documentId;

  PaymentReceiptModel({
    this.lgrName,
    this.voucherNo,
    this.amount,
    this.lgrCode,
    this.date,
    this.lgrGrpName,
    this.voucherTypeName,
    this.lgrGrpId,
    this.voucherTypeId,
    this.lgrId,
    this.month,
    this.rptPath,
    this.documentType = '',
    this.documentId = '',
  });

  factory PaymentReceiptModel.fromJson(Map<String, dynamic> json) {
    // For Bill type: Dr_Amt and Cr_Amt are separate; pick the non-null one.
    // For LGR/VT/LGRGRP types: 'Amount' key is present directly.
    String? resolvedAmount;
    if (json['Amount'] != null) {
      resolvedAmount = json['Amount'].toString();
    } else if (json['amount'] != null) {
      resolvedAmount = json['amount'].toString();
    } else if (json['Dr_Amount'] != null || json['Cr_Amount'] != null) {
      // Monthly summary keys
      final dr = json['Dr_Amount'];
      final cr = json['Cr_Amount'];
      if (cr != null) {
        resolvedAmount = cr.toString();
      } else if (dr != null) {
        resolvedAmount = dr.toString();
      } else {
        resolvedAmount = '0';
      }
    } else {
      // Bill type: prefer Cr_Amt (receipts come in as Cr), else Dr_Amt
      final cr = json['Cr_Amt'];
      final dr = json['Dr_Amt'];
      if (cr != null) {
        resolvedAmount = cr.toString();
      } else if (dr != null) {
        resolvedAmount = dr.toString();
      } else {
        resolvedAmount = '0';
      }
    }

    // VoucherNo: Bill type uses TransactionNo, others use VoucherNo
    final resolvedVoucherNo =
        json['VoucherNo']?.toString() ??
        json['voucherNo']?.toString() ??
        json['TransactionNo']?.toString();

    // Date: Bill type uses TransactionDt, others use Date
    final resolvedDate =
        json['Date']?.toString() ??
        json['date']?.toString() ??
        json['TransactionDt']?.toString();

    // VoucherTypeName: Bill type uses TransactionTypeName
    final resolvedVoucherTypeName =
        json['VoucherTypeName']?.toString() ??
        json['voucherTypeName']?.toString() ??
        json['TransactionTypeName']?.toString();

    final rawLgrName =
        json['LgrName']?.toString() ?? json['lgrName']?.toString();
    final cleanLgrName = rawLgrName
        ?.replaceAll('u0026', '&')
        .replaceAll(r'\u0026', '&')
        .replaceAll(r'\\u0026', '&');

    return PaymentReceiptModel(
      lgrName: cleanLgrName,
      voucherNo: resolvedVoucherNo,
      amount: resolvedAmount,
      lgrCode: json['LgrCode']?.toString() ?? json['lgrCode']?.toString(),
      date: resolvedDate,
      lgrGrpName:
          json['LgrGrpName']?.toString() ?? json['lgrGrpName']?.toString(),
      voucherTypeName: resolvedVoucherTypeName,
      lgrGrpId:
          json['LgrGrpId']?.toString() ??
          json['lgrGrpId']?.toString() ??
          json['LgrGrpID']?.toString() ??
          json['LgrGroupId']?.toString(),
      voucherTypeId:
          json['VoucherTypeId']?.toString() ??
          json['voucherTypeId']?.toString() ??
          json['VoucherTypeID']?.toString(),
      lgrId:
          json['LgrId']?.toString() ??
          json['lgrId']?.toString() ??
          json['LgrID']?.toString(),
      month:
          json['Month']?.toString() ??
          json['month']?.toString() ??
          json['MM']?.toString(),
      rptPath: json['RptPath']?.toString() ?? json['rptPath']?.toString(),
    );
  }

  String get formattedAmount {
    if (amount == null || amount!.isEmpty) return '0.00';
    try {
      double amt = double.parse(amount!);
      return amt.toFormattedCurrency();
    } catch (e) {
      return amount!;
    }
  }
}
