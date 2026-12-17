// sales_voucher_type_model.dart — ported from the Denim app.

import 'package:erp_app/common/utils/number_extension.dart';

class SalesVoucherTypeModel {
  final String voucherTypeName;
  final String voucherTypeId;
  final String taxableValue;
  final String netAmt;

  SalesVoucherTypeModel({
    required this.voucherTypeName,
    required this.voucherTypeId,
    required this.taxableValue,
    required this.netAmt,
  });

  factory SalesVoucherTypeModel.fromJson(Map<String, dynamic> json) {
    return SalesVoucherTypeModel(
      voucherTypeName: json['VoucherTypeName']?.toString() ?? '',
      voucherTypeId: json['VoucherTypeId']?.toString() ?? '',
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
