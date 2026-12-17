// purchase_register_model.dart — ported from the Denim app.

import 'package:erp_app/common/utils/number_extension.dart';

class PurchaseRegisterModel {
  final String month;
  final String crAmount;
  final String drAmount;
  final String amount;
  final String cgstAmt;
  final String sgstAmt;
  final String igstAmt;
  final String tcsAmt;
  final String grandTotalAmt;
  final String tdsAmt;
  final String monthNo;
  final String monthFromDt;
  final String monthToDt;

  PurchaseRegisterModel({
    required this.month,
    required this.crAmount,
    required this.drAmount,
    required this.amount,
    required this.cgstAmt,
    required this.sgstAmt,
    required this.igstAmt,
    required this.tcsAmt,
    required this.grandTotalAmt,
    required this.tdsAmt,
    required this.monthNo,
    required this.monthFromDt,
    required this.monthToDt,
  });

  factory PurchaseRegisterModel.fromJson(Map<String, dynamic> json) {
    return PurchaseRegisterModel(
      month: json['MM'] ?? '',
      crAmount: json['Cr_Amount']?.toString() ?? '0',
      drAmount: json['Dr_Amount']?.toString() ?? '0',
      amount: (json['AMT'] ?? json['Amt'] ?? '0').toString(),
      cgstAmt: json['CGSTAmt']?.toString() ?? '0',
      sgstAmt: json['SGSTAmt']?.toString() ?? '0',
      igstAmt: json['IGSTAmt']?.toString() ?? '0',
      tcsAmt: json['TCSAmt']?.toString() ?? '0',
      grandTotalAmt: json['GrandTotalAmt']?.toString() ?? '0',
      tdsAmt: json['TDSAmt']?.toString() ?? '0',
      monthNo: json['MMNo']?.toString() ?? '',
      monthFromDt: json['MMFromDt'] ?? '',
      monthToDt: json['MMToDt'] ?? '',
    );
  }

  /// Returns the formatted amount (Gross)
  String get formattedAmount {
    return formatToIndianCurrency(amount);
  }

  /// Returns the formatted grand total amount (Net)
  String get formattedGrandTotalAmt {
    return formatToIndianCurrency(grandTotalAmt);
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
