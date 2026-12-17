// purchase_lgr_model.dart — ported from the Denim app.

import 'package:erp_app/common/utils/number_extension.dart';

class PurchaseLgrModel {
  final String lgrName;
  final String lgrId;
  final String taxableValue;
  final String netAmt;

  PurchaseLgrModel({
    required this.lgrName,
    required this.lgrId,
    required this.taxableValue,
    required this.netAmt,
  });

  factory PurchaseLgrModel.fromJson(Map<String, dynamic> json) {
    final rawLgrName = json['LgrName']?.toString() ?? '';
    return PurchaseLgrModel(
      lgrName: rawLgrName
          .replaceAll('u0026', '&')
          .replaceAll(r'\u0026', '&')
          .replaceAll(r'\\u0026', '&'),
      lgrId: json['LgrID']?.toString() ?? '',
      taxableValue: json['TaxableValue']?.toString() ?? '0',
      netAmt: json['NetAmt']?.toString() ?? '0',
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
}
