// purchase_bill_model.dart — ported from the Denim app.

import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:intl/intl.dart';

class PurchaseBillModel {
  final String lgrName;
  final String lgrCode;
  final String salesAccount;
  final String transactionDt;
  final String transactionTypeName;
  final String taxableValue;
  final String netAmt;
  final String rptPath;
  final String voucherNo;
  final String transactionId;

  /// The server's document type: PurchaseBill, Expense or Journal.
  final String documentType;

  PurchaseBillModel({
    required this.lgrName,
    required this.lgrCode,
    required this.salesAccount,
    required this.transactionDt,
    required this.transactionTypeName,
    required this.taxableValue,
    required this.netAmt,
    required this.rptPath,
    required this.voucherNo,
    this.transactionId = '',
    this.documentType = 'PurchaseBill',
  });

  factory PurchaseBillModel.fromJson(Map<String, dynamic> json) {
    final rawLgrName = json['LgrName']?.toString() ?? '';
    return PurchaseBillModel(
      lgrName: rawLgrName
          .replaceAll('u0026', '&')
          .replaceAll(r'\u0026', '&')
          .replaceAll(r'\\u0026', '&'),
      lgrCode: json['LgrCode']?.toString() ?? '',
      salesAccount: json['SalesAccount']?.toString() ?? '',
      transactionDt: json['TransactionDt']?.toString() ?? '',
      transactionTypeName: json['TransactionTypeName']?.toString() ?? '',
      taxableValue: json['TaxableValue']?.toString() ?? '0.00',
      netAmt: json['NetAmt']?.toString() ?? '0.00',
      rptPath: json['RptPath']?.toString() ?? '',
      voucherNo:
          json['VchrNo']?.toString() ??
          json['VoucherNo']?.toString() ??
          json['TransactionNo']?.toString() ??
          json['LgrCode']?.toString() ??
          '',
      transactionId:
          json['TransactionID']?.toString() ??
          json['TransactionId']?.toString() ??
          '',
    );
  }

  String get formattedDate {
    if (transactionDt.isEmpty) return '';
    try {
      // Try MM/dd/yyyy (your current case)
      DateTime dt = DateFormat('M/d/yyyy').parse(transactionDt);
      return DateFormat(PrefConfig.dateFormat).format(dt);
    } catch (e) {
      try {
        DateTime dt = DateFormat('dd-MM-yyyy HH:mm:ss').parse(transactionDt);
        return DateFormat(PrefConfig.dateFormat).format(dt);
      } catch (e) {
        try {
          DateTime dt = DateTime.parse(transactionDt);
          return DateFormat(PrefConfig.dateFormat).format(dt);
        } catch (e) {
          return transactionDt;
        }
      }
    }
  }

  String get formattedAmount {
    return formatToIndianCurrency(taxableValue);
  }

  String get formattedNetAmt {
    return formatToIndianCurrency(netAmt);
  }

  String formatToIndianCurrency(String value) {
    if (value.isEmpty) return '0.00';
    try {
      double amt = double.parse(value);
      return amt.toFormattedCurrency();
    } catch (e) {
      return value;
    }
  }
}
