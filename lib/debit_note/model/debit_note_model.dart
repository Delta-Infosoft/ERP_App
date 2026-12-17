// debit_note_model.dart — ported from the Denim app.

import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:intl/intl.dart';

class DebitNoteRegisterModel {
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

  DebitNoteRegisterModel({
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

  factory DebitNoteRegisterModel.fromJson(Map<String, dynamic> json) {
    return DebitNoteRegisterModel(
      month: json['MM'] ?? '',
      crAmount: json['Cr_Amount']?.toString() ?? '0',
      drAmount: json['Dr_Amount']?.toString() ?? '0',
      amount: (json['AMT'] ?? json['Amt'] ?? json['GrossAmt'] ?? '0')
          .toString(),
      cgstAmt: json['CGSTAmt']?.toString() ?? '0',
      sgstAmt: json['SGSTAmt']?.toString() ?? '0',
      igstAmt: json['IGSTAmt']?.toString() ?? '0',
      tcsAmt: json['TCSAmt']?.toString() ?? '0',
      grandTotalAmt:
          (json['GrandTotalAmt'] ?? json['NetAmt']?.toString() ?? '0')
              .toString(),
      tdsAmt: json['TDSAmt']?.toString() ?? '0',
      monthNo: json['MMNo']?.toString() ?? '',
      monthFromDt: json['MMFromDt'] ?? '',
      monthToDt: json['MMToDt'] ?? '',
    );
  }

  String get formattedAmount => formatToIndianCurrency(amount);
  String get formattedGrandTotalAmt => formatToIndianCurrency(grandTotalAmt);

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

class DebitNoteBillModel {
  final String lgrName;
  final String lgrCode;
  final String salesAccount;
  final String transactionDt;
  final String transactionTypeName;
  final String taxableValue;
  final String netAmt;
  final String rptPath;
  final String voucherNo;
  final String transactionId;

  DebitNoteBillModel({
    required this.lgrName,
    required this.lgrCode,
    required this.salesAccount,
    required this.transactionDt,
    required this.transactionTypeName,
    required this.taxableValue,
    required this.netAmt,
    required this.rptPath,
    required this.voucherNo,
    required this.transactionId,
  });

  factory DebitNoteBillModel.fromJson(Map<String, dynamic> json) {
    final rawLgrName = json['LgrName']?.toString() ?? '';
    return DebitNoteBillModel(
      lgrName: rawLgrName
          .replaceAll('u0026', '&')
          .replaceAll(r'\u0026', '&')
          .replaceAll(r'\\u0026', '&'),
      lgrCode: json['LgrCode']?.toString() ?? '',
      salesAccount: json['SalesAccount']?.toString() ?? '',
      transactionDt: json['TransactionDt']?.toString() ?? '',
      transactionTypeName: json['TransactionTypeName']?.toString() ?? '',
      taxableValue: json['TaxableValue']?.toString() ?? '0.00',
      netAmt: json['NetAmt']?.toString() ?? '0.00',
      rptPath: (json['RptPath']?.toString() ?? '').replaceAll("u0026", "&"),
      voucherNo:
          json['VchrNo']?.toString() ??
          json['VoucherNo']?.toString() ??
          json['TransactionNo']?.toString() ??
          json['LgrCode']?.toString() ??
          '',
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

  String get formattedAmount => formatToIndianCurrency(taxableValue);
  String get formattedNetAmt => formatToIndianCurrency(netAmt);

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

class DebitNoteLgrModel {
  final String lgrName;
  final String lgrId;
  final String taxableValue;
  final String netAmt;

  DebitNoteLgrModel({
    required this.lgrName,
    required this.lgrId,
    required this.taxableValue,
    required this.netAmt,
  });

  factory DebitNoteLgrModel.fromJson(Map<String, dynamic> json) {
    final rawLgrName = json['LgrName']?.toString() ?? '';
    return DebitNoteLgrModel(
      lgrName: rawLgrName
          .replaceAll('u0026', '&')
          .replaceAll(r'\u0026', '&')
          .replaceAll(r'\\u0026', '&'),
      lgrId: json['LgrID']?.toString() ?? '',
      taxableValue: json['TaxableValue']?.toString() ?? '0',
      netAmt: json['NetAmt']?.toString() ?? '0',
    );
  }

  String get formattedAmount => _format(taxableValue);
  String get formattedNetAmt => _format(netAmt);

  String _format(String value) {
    try {
      double val = double.tryParse(value) ?? 0.0;
      return val.toFormattedCurrency();
    } catch (e) {
      return value;
    }
  }
}

class DebitNoteLgrGrpModel {
  final String lgrGrpName;
  final String lgrGrpID;
  final String taxableValue;
  final String netAmt;

  DebitNoteLgrGrpModel({
    required this.lgrGrpName,
    required this.lgrGrpID,
    required this.taxableValue,
    required this.netAmt,
  });

  factory DebitNoteLgrGrpModel.fromJson(Map<String, dynamic> json) {
    return DebitNoteLgrGrpModel(
      lgrGrpName: json['LgrGrpName']?.toString() ?? '',
      lgrGrpID: json['LgrGrpID']?.toString() ?? '',
      taxableValue: json['TaxableValue']?.toString() ?? '0',
      netAmt: json['NetAmt']?.toString() ?? '0',
    );
  }

  String get formattedAmount => _format(taxableValue);
  String get formattedNetAmt => _format(netAmt);

  String _format(String value) {
    try {
      double val = double.tryParse(value) ?? 0.0;
      return val.toFormattedCurrency();
    } catch (e) {
      return value;
    }
  }
}

class DebitNoteVoucherTypeModel {
  final String voucherTypeName;
  final String voucherTypeId;
  final String taxableValue;
  final String netAmt;

  DebitNoteVoucherTypeModel({
    required this.voucherTypeName,
    required this.voucherTypeId,
    required this.taxableValue,
    required this.netAmt,
  });

  factory DebitNoteVoucherTypeModel.fromJson(Map<String, dynamic> json) {
    return DebitNoteVoucherTypeModel(
      voucherTypeName: json['VoucherTypeName']?.toString() ?? '',
      voucherTypeId: json['VoucherTypeId']?.toString() ?? '',
      taxableValue: json['TaxableValue']?.toString() ?? '0',
      netAmt: json['NetAmt']?.toString() ?? '0',
    );
  }

  String get formattedAmount => _format(taxableValue);
  String get formattedNetAmt => _format(netAmt);

  String _format(String value) {
    try {
      double val = double.tryParse(value) ?? 0.0;
      return val.toFormattedCurrency();
    } catch (e) {
      return value;
    }
  }
}

class DebitNoteStockItemModel {
  final String itemName;
  final String quantity;
  final String taxableValue;
  final String netAmt;
  final String umSymbol;
  final String? lgrId;
  final String? lgrName;

  DebitNoteStockItemModel({
    required this.itemName,
    required this.quantity,
    required this.taxableValue,
    required this.netAmt,
    required this.umSymbol,
    this.lgrId,
    this.lgrName,
  });

  factory DebitNoteStockItemModel.fromJson(Map<String, dynamic> json) {
    final rawName = json['ItemName']?.toString().trim() ?? '';
    return DebitNoteStockItemModel(
      itemName: rawName.isEmpty ? 'Not Applicable' : rawName,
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

  String get formattedTaxableValue => _format(taxableValue);
  String get formattedNetAmt => _format(netAmt);

  String _format(String value) {
    if (value.isEmpty) return '0.00';
    try {
      double amt = double.parse(value);
      return amt.toFormattedCurrency();
    } catch (e) {
      return value;
    }
  }
}

class DebitNoteStockCategoryModel {
  final String mainGroup;
  final String quantity;
  final String taxableValue;
  final String netAmt;
  final String umSymbol;
  final String? lgrId;
  final String? lgrName;

  DebitNoteStockCategoryModel({
    required this.mainGroup,
    required this.quantity,
    required this.taxableValue,
    required this.netAmt,
    required this.umSymbol,
    this.lgrId,
    this.lgrName,
  });

  factory DebitNoteStockCategoryModel.fromJson(Map<String, dynamic> json) {
    final raw = json['Maingroup']?.toString().trim() ?? '';
    return DebitNoteStockCategoryModel(
      mainGroup: raw.isEmpty ? 'Not Applicable' : raw,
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

  String get formattedTaxableValue => _format(taxableValue);
  String get formattedNetAmt => _format(netAmt);

  String _format(String value) {
    if (value.isEmpty) return '0.00';
    try {
      double amt = double.parse(value);
      return amt.toFormattedCurrency();
    } catch (e) {
      return value;
    }
  }
}

class DebitNoteStockGroupModel {
  final String subGroup;
  final String quantity;
  final String taxableValue;
  final String netAmt;
  final String umSymbol;
  final String? lgrId;
  final String? lgrName;

  DebitNoteStockGroupModel({
    required this.subGroup,
    required this.quantity,
    required this.taxableValue,
    required this.netAmt,
    required this.umSymbol,
    this.lgrId,
    this.lgrName,
  });

  factory DebitNoteStockGroupModel.fromJson(Map<String, dynamic> json) {
    final raw = json['SubGroup']?.toString().trim() ?? '';
    return DebitNoteStockGroupModel(
      subGroup: raw.isEmpty ? 'Not Applicable' : raw,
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

  String get formattedTaxableValue => _format(taxableValue);
  String get formattedNetAmt => _format(netAmt);

  String _format(String value) {
    if (value.isEmpty) return '0.00';
    try {
      double amt = double.parse(value);
      return amt.toFormattedCurrency();
    } catch (e) {
      return value;
    }
  }
}
