// purchase_stock_group_model.dart — ported from the Denim app.

import 'package:erp_app/common/utils/number_extension.dart';

class PurchaseStockGroupModel {
  final String subGroup;
  final String quantity;
  final String taxableValue;
  final String netAmt;
  final String umSymbol;
  final String? lgrId;
  final String? lgrName;

  PurchaseStockGroupModel({
    required this.subGroup,
    required this.quantity,
    required this.taxableValue,
    required this.netAmt,
    required this.umSymbol,
    this.lgrId,
    this.lgrName,
  });

  factory PurchaseStockGroupModel.fromJson(Map<String, dynamic> json) {
    final rawSubGroup = json['SubGroup']?.toString();
    return PurchaseStockGroupModel(
      subGroup: (rawSubGroup == null || rawSubGroup.trim().isEmpty)
          ? 'Not Applicable'
          : rawSubGroup,
      quantity: json['Quantity']?.toString() ?? '0',
      taxableValue: json['TaxableValue']?.toString() ?? '0',
      netAmt: json['NetAmt']?.toString() ?? '0',
      umSymbol: json['UMSymbolPri']?.toString() ?? '',
      lgrId: json['LgrId']?.toString(),
      lgrName: json['LGRName']
          ?.toString()
          .replaceAll('u0026', '&')
          .replaceAll(r'\u0026', '&')
          .replaceAll(r'\\u0026', '&'),
    );
  }

  String get formattedQuantity {
    try {
      double val = double.parse(quantity);
      return val.toStringAsFixed(2);
    } catch (e) {
      return quantity;
    }
  }

  String get formattedTaxableValue {
    if (taxableValue.isEmpty) return '0.00';
    try {
      double amt = double.parse(taxableValue);
      return amt.toFormattedCurrency();
    } catch (e) {
      return taxableValue;
    }
  }

  String get formattedNetAmt {
    if (netAmt.isEmpty) return '0.00';
    try {
      double amt = double.parse(netAmt);
      return amt.toFormattedCurrency();
    } catch (e) {
      return netAmt;
    }
  }
}
