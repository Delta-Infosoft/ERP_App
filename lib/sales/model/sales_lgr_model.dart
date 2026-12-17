// sales_lgr_model.dart — ported from the Denim app.

import 'package:erp_app/common/utils/number_extension.dart';
import 'package:intl/intl.dart';

class SalesLgrModel {
  final String lgrName;
  final String lgrCode;
  final String salesAccount;
  final String transactionDt;
  final String transactionTypeName;
  final String taxableValue;
  final String netAmt;

  final String? lgrGrpId;

  SalesLgrModel({
    required this.lgrName,
    required this.lgrCode,
    required this.salesAccount,
    required this.transactionDt,
    required this.transactionTypeName,
    required this.taxableValue,
    required this.netAmt,
    this.lgrGrpId,
  });

  factory SalesLgrModel.fromJson(Map<String, dynamic> json) {
    final rawLgrName = (json['LgrName'] ?? json['lgr_name'] ?? '').toString();
    return SalesLgrModel(
      lgrName: rawLgrName
          .replaceAll('u0026', '&')
          .replaceAll(r'\u0026', '&')
          .replaceAll(r'\\u0026', '&'),
      lgrCode: (json['LgrID'] ?? json['LgrCode'] ?? json['lgr_code'] ?? '')
          .toString(),
      salesAccount: (json['SalesAccount'] ?? '').toString(),
      transactionDt: (json['TransactionDt'] ?? '').toString(),
      transactionTypeName: (json['TransactionTypeName'] ?? '').toString(),
      taxableValue: (json['Column1'] ?? json['TaxableValue']?.toString() ?? '0')
          .toString(),
      netAmt: (json['NetAmt'] ?? json['net_amt'] ?? '0').toString(),
      lgrGrpId: json['LgrGrpID']?.toString(),
    );
  }

  String get formattedAmount {
    try {
      double value = double.tryParse(taxableValue) ?? 0.0;
      return value.toFormattedCurrency();
    } catch (e) {
      return taxableValue;
    }
  }

  String get formattedNetAmt {
    try {
      double value = double.tryParse(netAmt) ?? 0.0;
      return value.toFormattedCurrency();
    } catch (e) {
      return netAmt;
    }
  }

  String get formattedDate {
    try {
      if (transactionDt.isEmpty) return '';
      DateTime dt = DateTime.parse(transactionDt.replaceAll('-', ''));
      return DateFormat('dd MMM yy').format(dt);
    } catch (e) {
      // Try parsing "11-04-2025 00:00:00" format
      try {
        DateTime dt = DateFormat("dd-MM-yyyy HH:mm:ss").parse(transactionDt);
        return DateFormat("dd MMM yy").format(dt);
      } catch (e2) {
        return transactionDt.split(' ')[0];
      }
    }
  }
}
