// sales_bill_model.dart — ported from the Denim app.

import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:intl/intl.dart';

class SalesBillModel {
  final String lgrName;
  final String lgrCode;
  final String salesAccount;
  final String transactionDt;
  final String transactionTypeName;
  final String voucherNo;
  final String taxableValue;
  final String netAmt;
  final String rptPath;
  final String transactionId;
  final String documentType;

  SalesBillModel({
    required this.lgrName,
    required this.lgrCode,
    required this.salesAccount,
    required this.transactionDt,
    required this.transactionTypeName,
    required this.voucherNo,
    required this.taxableValue,
    required this.netAmt,
    required this.rptPath,
    this.transactionId = '',
    this.documentType = '',
  });

  factory SalesBillModel.fromJson(Map<String, dynamic> json) {
    return SalesBillModel(
      lgrName: (json['LgrName']?.toString() ?? '').replaceAll("u0026", "&"),
      lgrCode: (json['LgrCode'] ?? json['LgrID'])?.toString() ?? '',
      salesAccount: json['SalesAccount']?.toString() ?? '',
      transactionDt: json['TransactionDt']?.toString() ?? '',
      transactionTypeName: json['TransactionTypeName']?.toString() ?? '',
      voucherNo:
          json['VchrNo']?.toString() ??
          json['VoucherNo']?.toString() ??
          json['TransactionNo']?.toString() ??
          '',
      taxableValue:
          json['TaxableValue']?.toString() ??
          json['Column1']?.toString() ??
          json['Amount']?.toString() ??
          json['AMT']?.toString() ??
          '0.00',
      netAmt: json['NetAmt']?.toString() ?? '0.00',
      rptPath: (json['RptPath']?.toString() ?? '').replaceAll("u0026", "&"),
      transactionId:
          json['TransactionID']?.toString() ??
          json['TransactionId']?.toString() ??
          '',
      documentType: json['DocumentType']?.toString() ?? '',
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

  String get formattedTaxableValue => _formatCurrency(taxableValue);
  String get formattedNetAmt => _formatCurrency(netAmt);

  String _formatCurrency(String value) {
    if (value.isEmpty) return '0.00';
    try {
      double amt = double.parse(value);
      return amt.toFormattedCurrency();
    } catch (e) {
      return value;
    }
  }
}
