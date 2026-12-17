// sales_register_model.dart — ported from the Denim app.

import 'package:erp_app/common/utils/number_extension.dart';

class SalesRegisterModel {
  final String month;
  final String amount;
  final String grandTotalAmt;

  SalesRegisterModel({
    required this.month,
    required this.amount,
    required this.grandTotalAmt,
  });

  factory SalesRegisterModel.fromJson(Map<String, dynamic> json) {
    return SalesRegisterModel(
      month: json['MM'] ?? '',
      amount: (json['AMT'] ?? '0').toString(),
      grandTotalAmt: (json['GrandTotalAmt'] ?? '0').toString(),
    );
  }

  /// Returns the formatted amount with commas (Indian numbering)
  String get formattedAmount {
    return _formatCurrency(amount);
  }

  /// Returns the formatted grand total amount with commas (Indian numbering)
  String get formattedGrandTotalAmt {
    return _formatCurrency(grandTotalAmt);
  }

  String _formatCurrency(String val) {
    if (val.isEmpty) return '0.00';
    try {
      double value = double.tryParse(val) ?? 0.0;
      return value.toFormattedCurrency();
    } catch (e) {
      return val;
    }
  }
}
