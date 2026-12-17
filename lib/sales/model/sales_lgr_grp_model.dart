// sales_lgr_grp_model.dart — ported from the Denim app.

import 'package:erp_app/common/utils/number_extension.dart';

class SalesLgrGrpModel {
  final String lgrGrpName;
  final String lgrGrpID;
  final String taxableValue;
  final String netAmt;

  SalesLgrGrpModel({
    required this.lgrGrpName,
    required this.lgrGrpID,
    required this.taxableValue,
    required this.netAmt,
  });

  factory SalesLgrGrpModel.fromJson(Map<String, dynamic> json) {
    final rawLgrGrpName = json['LgrGrpName']?.toString() ?? '';
    return SalesLgrGrpModel(
      lgrGrpName: rawLgrGrpName
          .replaceAll('u0026', '&')
          .replaceAll(r'\u0026', '&')
          .replaceAll(r'\\u0026', '&'),
      lgrGrpID: json['LgrGrpID']?.toString() ?? '',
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
