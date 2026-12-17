// bank_cash_model.dart — ported from the Denim app (used by Bank and Cash).

import 'package:erp_app/common/utils/number_extension.dart';

class BankCashModel {
  final String name;
  final String lgrId;
  final String amount;

  BankCashModel({
    required this.name,
    required this.lgrId,
    required this.amount,
  });

  factory BankCashModel.fromJson(Map<String, dynamic> json, String type) {
    double parsedAmt =
        double.tryParse(json['Amount']?.toString() ?? '0') ?? 0.0;
    return BankCashModel(
      name: type == 'Bank'
          ? (json['BankName'] ?? '')
          : (json['CashName'] ?? ''),
      lgrId: json['LgrId']?.toString() ?? '',
      amount: parsedAmt.toString(),
    );
  }

  String get formattedAmount {
    try {
      double value = double.tryParse(amount) ?? 0.0;
      return value.toFormattedCurrency();
    } catch (e) {
      return amount;
    }
  }
}
