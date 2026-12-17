// purchase_stock_category_model.dart — ported from the Denim app.

import 'package:erp_app/common/utils/number_extension.dart';

class PurchaseStockCategoryModel {
  final String mainGroup;
  final String quantity;
  final String taxableValue;
  final String netAmt;
  final String umSymbol;
  final String? lgrId;
  final String? lgrName;

  PurchaseStockCategoryModel({
    required this.mainGroup,
    required this.quantity,
    required this.taxableValue,
    required this.netAmt,
    required this.umSymbol,
    this.lgrId,
    this.lgrName,
  });

  factory PurchaseStockCategoryModel.fromJson(Map<String, dynamic> json) {
    final rawMainGroup = json['Maingroup']?.toString();
    return PurchaseStockCategoryModel(
      mainGroup: (rawMainGroup == null || rawMainGroup.trim().isEmpty)
          ? 'Not Applicable'
          : rawMainGroup,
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
