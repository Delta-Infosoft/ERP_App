// lgr_report_model.dart — ported from the Denim app (ledger statement rows).

// Removed duplicate LedgerTransactionModel class to avoid naming conflict.

import 'package:intl/intl.dart';

class CustomerVendorModel {
  final String id;
  final String lgrName;
  final String alias;

  CustomerVendorModel({
    required this.id,
    required this.lgrName,
    required this.alias,
  });

  factory CustomerVendorModel.fromJson(Map<String, dynamic> json) {
    final rawName = json['Name']?.toString() ?? '';
    return CustomerVendorModel(
      id: json['LgrId']?.toString() ?? '',
      lgrName: rawName
          .replaceAll('u0026', '&')
          .replaceAll(r'\u0026', '&')
          .replaceAll(r'\\u0026', '&'),
      alias: json['Alias']?.toString() ?? '',
    );
  }

  String get name => lgrName;

  Null get ledgerId => null;
}

class LgrReportModel {
  final String transactionDt;
  final String transactionTypeName;
  final String transactionNo;
  final String refNo;
  final String drAmt;
  final String crAmt;
  final String lgrName;
  final String crLgrGUID;
  final String refdt;
  final String narration;
  final String narration1;
  final String transactionRowNo;
  final String transactionId;
  final String documentType;
  final String transactionLnId;
  final String insertedOn;
  final String srNo;
  final String lastUpdateOn;
  final String userName;
  final String ot;
  final String streetAddress;
  final String othNarratoin;
  final String formType;
  final String lastUpdatedByUser;
  final String refTransactionDt;
  final String srNoForDayBook;
  final String lgrCode;
  final String gstNo;
  final String itmNarration;
  final String lrNo;
  final String transporterName;
  final String rptPath;

  LgrReportModel({
    this.transactionDt = '',
    this.transactionTypeName = '',
    this.transactionNo = '',
    this.refNo = '',
    this.drAmt = '',
    this.crAmt = '',
    this.lgrName = '',
    this.crLgrGUID = '',
    this.refdt = '',
    this.narration = '',
    this.narration1 = '',
    this.transactionRowNo = '',
    this.transactionId = '',
    this.documentType = '',
    this.transactionLnId = '',
    this.insertedOn = '',
    this.srNo = '',
    this.lastUpdateOn = '',
    this.userName = '',
    this.ot = '',
    this.streetAddress = '',
    this.othNarratoin = '',
    this.formType = '',
    this.lastUpdatedByUser = '',
    this.refTransactionDt = '',
    this.srNoForDayBook = '',
    this.lgrCode = '',
    this.gstNo = '',
    this.itmNarration = '',
    this.lrNo = '',
    this.transporterName = '',
    this.rptPath = '',
  });

  factory LgrReportModel.fromJson(Map<String, dynamic> json) {
    String clean(String? val) {
      if (val == null) return '';
      return val
          .replaceAll('u0026', '&')
          .replaceAll(r'\u0026', '&')
          .replaceAll(r'\\u0026', '&');
    }

    return LgrReportModel(
      transactionDt: json['TransactionDt'] ?? '',
      transactionTypeName: json['TransactionTypeName'] ?? '',
      transactionNo: json['TransactionNo'] ?? '',
      refNo: json['RefNo'] ?? '',
      drAmt: json['Dr_Amt'] ?? '',
      crAmt: json['Cr_Amt'] ?? '',
      lgrName: clean(json['LgrName']?.toString()),
      crLgrGUID: json['CrLgrGUID'] ?? '',
      refdt: json['Refdt'] ?? '',
      narration: clean(json['Narration']?.toString()),
      narration1: clean(json['Narration1']?.toString()),
      transactionRowNo: json['TransactionRowNo'] ?? '',
      transactionId: json['TransactionId'] ?? '',
      transactionLnId: json['TransactionLnId'] ?? '',
      insertedOn: json['InsertedOn'] ?? '',
      srNo: json['SrNo'] ?? '',
      lastUpdateOn: json['LastUpdateOn'] ?? '',
      userName: json['UserName'] ?? '',
      ot: json['OT'] ?? '',
      streetAddress: json['StreetAddress'] ?? '',
      othNarratoin: json['OthNarratoin'] ?? '',
      formType: json['FormType'] ?? '',
      lastUpdatedByUser: json['LastUpdatedByUser'] ?? '',
      refTransactionDt: json['RefTransactionDt'] ?? '',
      srNoForDayBook: json['SrNoForDayBook'] ?? '',
      lgrCode: json['LgrCode'] ?? '',
      gstNo: json['GSTNo'] ?? '',
      itmNarration: json['ItmNarration'] ?? '',
      lrNo: json['LRNo'] ?? '',
      transporterName: json['TransporterName'] ?? '',
      rptPath: json['RptPath'] ?? '',
    );
  }

  String get reference => 'null';

  String get description => 'null';

  Null get type => null;

  Null get amount => null;

  Map<String, dynamic> toJson() {
    return {
      'TransactionDt': transactionDt,
      'TransactionTypeName': transactionTypeName,
      'TransactionNo': transactionNo,
      'RefNo': refNo,
      'Dr_Amt': drAmt,
      'Cr_Amt': crAmt,
      'LgrName': lgrName,
      'CrLgrGUID': crLgrGUID,
      'Refdt': refdt,
      'Narration': narration,
      'Narration1': narration1,
      'TransactionRowNo': transactionRowNo,
      'TransactionId': transactionId,
      'TransactionLnId': transactionLnId,
      'InsertedOn': insertedOn,
      'SrNo': srNo,
      'LastUpdateOn': lastUpdateOn,
      'UserName': userName,
      'OT': ot,
      'StreetAddress': streetAddress,
      'OthNarratoin': othNarratoin,
      'FormType': formType,
      'LastUpdatedByUser': lastUpdatedByUser,
      'RefTransactionDt': refTransactionDt,
      'SrNoForDayBook': srNoForDayBook,
      'LgrCode': lgrCode,
      'GSTNo': gstNo,
      'ItmNarration': itmNarration,
      'LRNo': lrNo,
      'TransporterName': transporterName,
      'RptPath': rptPath,
    };
  }

  String get formattedTransactionDate {
    if (transactionDt.isEmpty) return '';
    try {
      final inputFormat = DateFormat("dd-MM-yyyy HH:mm:ss");
      final outputFormat = DateFormat("d MMMM yyyy");
      final parsedDate = inputFormat.parse(transactionDt);
      return outputFormat.format(parsedDate); // → 1 August 2025
    } catch (e) {
      return transactionDt; // fallback if parsing fails
    }
  }
}
