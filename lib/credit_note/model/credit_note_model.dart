// credit_note_model.dart — ported from the Denim app.

import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:intl/intl.dart';

class CreditNoteRegisterModel {
  final String month;
  final String amount;
  final String grandTotalAmt;

  CreditNoteRegisterModel({
    required this.month,
    required this.amount,
    required this.grandTotalAmt,
  });

  factory CreditNoteRegisterModel.fromJson(Map<String, dynamic> json) {
    return CreditNoteRegisterModel(
      month: json['MM'] ?? '',
      amount: (json['AMT'] ?? json['GrossAmt'] ?? '0').toString(),
      grandTotalAmt:
          (json['GrandTotalAmt'] ?? json['NetAmt']?.toString() ?? '0')
              .toString(),
    );
  }

  String get formattedAmount => _formatCurrency(amount);
  String get formattedGrandTotalAmt => _formatCurrency(grandTotalAmt);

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

class CreditNoteBillModel {
  final String lgrName;
  final String lgrCode;
  final String salesAccount;
  final String transactionDt;
  final String transactionTypeName;
  final String voucherNo;
  final String taxableValue;
  final String netAmt;
  final String rptPath;
  final String lgrId;
  final String transactionId;

  CreditNoteBillModel({
    required this.lgrName,
    required this.lgrCode,
    required this.salesAccount,
    required this.transactionDt,
    required this.transactionTypeName,
    required this.voucherNo,
    required this.taxableValue,
    required this.netAmt,
    required this.rptPath,
    required this.lgrId,
    required this.transactionId,
  });

  factory CreditNoteBillModel.fromJson(Map<String, dynamic> json) {
    final rawLgrName = json['LgrName']?.toString() ?? '';
    return CreditNoteBillModel(
      lgrName: rawLgrName
          .replaceAll('u0026', '&')
          .replaceAll(r'\u0026', '&')
          .replaceAll(r'\\u0026', '&'),
      lgrCode:
          (json['LgrCode'] ?? json['LgrID'] ?? json['LgrId'])?.toString() ?? '',
      lgrId: (json['LgrID'] ?? json['LgrId'])?.toString() ?? '',
      salesAccount: json['SalesAccount']?.toString() ?? '',
      transactionDt: json['TransactionDt']?.toString() ?? '',
      transactionTypeName: json['TransactionTypeName']?.toString() ?? '',
      voucherNo:
          json['VchrNo']?.toString() ??
          json['VoucherNo']?.toString() ??
          json['TransactionNo']?.toString() ??
          '',
      taxableValue:
          json['ItmAmt']?.toString() ??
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
    );
  }

  String get formattedDate {
    if (transactionDt.isEmpty) return '';
    try {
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

  String get date => formattedDate;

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

class CreditNoteLgrModel {
  final String lgrName;
  final String lgrCode;
  final String taxableValue;
  final String netAmt;
  final String lgrId;
  final String? lgrGrpId;

  CreditNoteLgrModel({
    required this.lgrName,
    required this.lgrCode,
    required this.taxableValue,
    required this.netAmt,
    required this.lgrId,
    this.lgrGrpId,
  });

  factory CreditNoteLgrModel.fromJson(Map<String, dynamic> json) {
    final rawLgrName = (json['LgrName'] ?? json['lgr_name'] ?? '').toString();
    return CreditNoteLgrModel(
      lgrName: rawLgrName
          .replaceAll('u0026', '&')
          .replaceAll(r'\u0026', '&')
          .replaceAll(r'\\u0026', '&'),
      lgrCode: (json['LgrID'] ?? json['LgrCode'] ?? json['lgr_code'] ?? '')
          .toString(),
      lgrId: (json['LgrID'] ?? json['LgrId'] ?? '').toString(),
      taxableValue:
          (json['ItmAmt'] ??
                  json['Column1'] ??
                  json['TaxableValue']?.toString() ??
                  '0')
              .toString(),
      netAmt: (json['NetAmt'] ?? json['net_amt'] ?? '0').toString(),
      lgrGrpId: json['LgrGrpID']?.toString(),
    );
  }

  String get formattedAmount => _formatCurrency(taxableValue);
  String get formattedNetAmt => _formatCurrency(netAmt);

  String _formatCurrency(String val) {
    try {
      double value = double.tryParse(val) ?? 0.0;
      return value.toFormattedCurrency();
    } catch (e) {
      return val;
    }
  }
}

class CreditNoteLgrGrpModel {
  final String lgrGrpName;
  final String lgrGrpId;
  final String taxableValue;
  final String netAmt;

  CreditNoteLgrGrpModel({
    required this.lgrGrpName,
    required this.lgrGrpId,
    required this.taxableValue,
    required this.netAmt,
  });

  factory CreditNoteLgrGrpModel.fromJson(Map<String, dynamic> json) {
    return CreditNoteLgrGrpModel(
      lgrGrpName: (json['LgrGrpName'] ?? '').toString(),
      lgrGrpId: (json['LgrGrpID'] ?? json['LgrGrpId'] ?? '').toString(),
      taxableValue:
          (json['ItmAmt'] ??
                  json['Column1'] ??
                  json['TaxableValue']?.toString() ??
                  '0')
              .toString(),
      netAmt: (json['NetAmt']?.toString() ?? '0').toString(),
    );
  }

  String get formattedAmount => _formatCurrency(taxableValue);
  String get formattedNetAmt => _formatCurrency(netAmt);

  String _formatCurrency(String val) {
    try {
      double value = double.tryParse(val) ?? 0.0;
      return value.toFormattedCurrency();
    } catch (e) {
      return val;
    }
  }
}

class CreditNoteVoucherTypeModel {
  final String voucherTypeName;
  final String voucherTypeId;
  final String taxableValue;
  final String netAmt;

  CreditNoteVoucherTypeModel({
    required this.voucherTypeName,
    required this.voucherTypeId,
    required this.taxableValue,
    required this.netAmt,
  });

  factory CreditNoteVoucherTypeModel.fromJson(Map<String, dynamic> json) {
    return CreditNoteVoucherTypeModel(
      voucherTypeName: (json['VoucherTypeName'] ?? '').toString(),
      voucherTypeId: (json['VoucherTypeID'] ?? json['VoucherTypeId'] ?? '')
          .toString(),
      taxableValue:
          (json['ItmAmt'] ??
                  json['Column1'] ??
                  json['TaxableValue']?.toString() ??
                  '0')
              .toString(),
      netAmt: (json['NetAmt']?.toString() ?? '0').toString(),
    );
  }

  String get formattedAmount => _formatCurrency(taxableValue);
  String get formattedNetAmt => _formatCurrency(netAmt);

  String _formatCurrency(String val) {
    try {
      double value = double.tryParse(val) ?? 0.0;
      return value.toFormattedCurrency();
    } catch (e) {
      return val;
    }
  }
}

class CreditNoteStockItemModel {
  final String itemName;
  final String itemCode;
  final String quantity;
  final String umSymbol;
  final String taxableValue;
  final String netAmt;

  CreditNoteStockItemModel({
    required this.itemName,
    required this.itemCode,
    required this.quantity,
    required this.umSymbol,
    required this.taxableValue,
    required this.netAmt,
  });

  factory CreditNoteStockItemModel.fromJson(Map<String, dynamic> json) {
    final rawName = (json['ItemName'] ?? '').toString().trim();
    return CreditNoteStockItemModel(
      itemName: rawName.isEmpty ? 'Not Applicable' : rawName,
      itemCode: (json['ItemCode'] ?? '').toString(),
      quantity: (json['Qty'] ?? '0').toString(),
      umSymbol: (json['UMSymbol'] ?? '').toString(),
      taxableValue: (json['Column1'] ?? json['TaxableValue']?.toString() ?? '0')
          .toString(),
      netAmt: (json['NetAmt']?.toString() ?? '0').toString(),
    );
  }

  String get formattedAmount => _formatCurrency(taxableValue);
  String get formattedNetAmt => _formatCurrency(netAmt);
  String get formattedTaxableValue => _formatCurrency(taxableValue);
  String get formattedQuantity {
    try {
      double val = double.tryParse(quantity) ?? 0;
      return NumberFormat("#,##,##0.00", "en_IN").format(val);
    } catch (e) {
      return quantity;
    }
  }

  String _formatCurrency(String val) {
    try {
      double value = double.tryParse(val) ?? 0.0;
      return value.toFormattedCurrency();
    } catch (e) {
      return val;
    }
  }
}

class CreditNoteStockGroupModel {
  final String subGroup;
  final String quantity;
  final String umSymbol;
  final String taxableValue;
  final String netAmt;

  CreditNoteStockGroupModel({
    required this.subGroup,
    required this.quantity,
    required this.umSymbol,
    required this.taxableValue,
    required this.netAmt,
  });

  factory CreditNoteStockGroupModel.fromJson(Map<String, dynamic> json) {
    final rawSubGroup = (json['SubGroup'] ?? '').toString().trim();
    return CreditNoteStockGroupModel(
      subGroup: rawSubGroup.isEmpty ? 'Not Applicable' : rawSubGroup,
      quantity: (json['Qty'] ?? '0').toString(),
      umSymbol: (json['UMSymbol'] ?? '').toString(),
      taxableValue: (json['Column1'] ?? json['TaxableValue']?.toString() ?? '0')
          .toString(),
      netAmt: (json['NetAmt']?.toString() ?? '0').toString(),
    );
  }

  String get formattedAmount => _formatCurrency(taxableValue);
  String get formattedNetAmt => _formatCurrency(netAmt);
  String get formattedTaxableValue => _formatCurrency(taxableValue);
  String get formattedQuantity {
    try {
      double val = double.tryParse(quantity) ?? 0;
      return NumberFormat("#,##,##0.00", "en_IN").format(val);
    } catch (e) {
      return quantity;
    }
  }

  String _formatCurrency(String val) {
    try {
      double value = double.tryParse(val) ?? 0.0;
      return value.toFormattedCurrency();
    } catch (e) {
      return val;
    }
  }
}

class CreditNoteStockCategoryModel {
  final String mainGroup;
  final String quantity;
  final String umSymbol;
  final String taxableValue;
  final String netAmt;

  CreditNoteStockCategoryModel({
    required this.mainGroup,
    required this.quantity,
    required this.umSymbol,
    required this.taxableValue,
    required this.netAmt,
  });

  factory CreditNoteStockCategoryModel.fromJson(Map<String, dynamic> json) {
    final rawMainGroup = (json['MainGroup'] ?? '').toString().trim();
    return CreditNoteStockCategoryModel(
      mainGroup: rawMainGroup.isEmpty ? 'Not Applicable' : rawMainGroup,
      quantity: (json['Qty'] ?? '0').toString(),
      umSymbol: (json['UMSymbol'] ?? '').toString(),
      taxableValue: (json['Column1'] ?? json['TaxableValue']?.toString() ?? '0')
          .toString(),
      netAmt: (json['NetAmt']?.toString() ?? '0').toString(),
    );
  }

  String get formattedAmount => _formatCurrency(taxableValue);
  String get formattedNetAmt => _formatCurrency(netAmt);
  String get formattedTaxableValue => _formatCurrency(taxableValue);
  String get formattedQuantity {
    try {
      double val = double.tryParse(quantity) ?? 0;
      return NumberFormat("#,##,##0.00", "en_IN").format(val);
    } catch (e) {
      return quantity;
    }
  }

  String _formatCurrency(String val) {
    try {
      double value = double.tryParse(val) ?? 0.0;
      return value.toFormattedCurrency();
    } catch (e) {
      return val;
    }
  }
}
