// credit_note_register_repository.dart
// Same methods as the Denim app's CreditNoteRegisterRepository; STATIC for now: returns the rows the
// Denim credit-note API sends (same keys), so the ported Credit Note screen works unchanged.

import 'package:erp_app/credit_note/model/credit_note_model.dart';

class CreditNoteRegisterRepository {
  Future<List<CreditNoteRegisterModel>> fetchCreditNoteRegister({
    required String fromDt,
    required String toDt,
    required String type,
  }) async {
    return _months.map((e) => CreditNoteRegisterModel.fromJson(e)).toList();
  }

  Future<List<CreditNoteBillModel>> fetchBillData({
    required String fromDt,
    required String toDt,
    String? lgrId,
    String? lgrGrpId,
    String? voucherTypeId,
  }) async {
    final ids = (lgrId ?? '').split(',').where((s) => s.isNotEmpty).toSet();
    return _bills
        .where((b) => ids.isEmpty || ids.contains(b['LgrID']))
        .where(
          (b) => lgrGrpId == null || lgrGrpId.isEmpty || b['_grp'] == lgrGrpId,
        )
        .where(
          (b) =>
              voucherTypeId == null ||
              voucherTypeId.isEmpty ||
              b['_vt'] == voucherTypeId,
        )
        .map((e) => CreditNoteBillModel.fromJson(e))
        .toList();
  }

  Future<List<CreditNoteLgrModel>> fetchLedgerData({
    required String fromDt,
    required String toDt,
    String? lgrGrpId,
    String? voucherTypeId,
  }) async {
    return _ledgers
        .where(
          (l) =>
              lgrGrpId == null || lgrGrpId.isEmpty || l['LgrGrpID'] == lgrGrpId,
        )
        .map((e) => CreditNoteLgrModel.fromJson(e))
        .toList();
  }

  Future<List<CreditNoteLgrGrpModel>> fetchLedgerGroupData({
    required String fromDt,
    required String toDt,
  }) async {
    return _groups.map((e) => CreditNoteLgrGrpModel.fromJson(e)).toList();
  }

  Future<List<CreditNoteVoucherTypeModel>> fetchVoucherTypeData({
    required String fromDt,
    required String toDt,
  }) async {
    return _vtypes.map((e) => CreditNoteVoucherTypeModel.fromJson(e)).toList();
  }

  Future<List<CreditNoteStockItemModel>> fetchStockItemData({
    required String fromDt,
    required String toDt,
  }) async {
    return _items.map((e) => CreditNoteStockItemModel.fromJson(e)).toList();
  }

  Future<List<CreditNoteStockCategoryModel>> fetchStockCategoryData({
    required String fromDt,
    required String toDt,
  }) async {
    return _scats.map((e) => CreditNoteStockCategoryModel.fromJson(e)).toList();
  }

  Future<List<CreditNoteStockGroupModel>> fetchStockGroupData({
    required String fromDt,
    required String toDt,
  }) async {
    return _sgroups.map((e) => CreditNoteStockGroupModel.fromJson(e)).toList();
  }

  static const List<Map<String, dynamic>> _months = [
    {
      "MM": "April-2026",
      "AMT": "11133.06",
      "GrossAmt": "11133.06",
      "GrandTotalAmt": "13137.02",
      "NetAmt": "13137.02",
    },
    {
      "MM": "May-2026",
      "AMT": "30903.12",
      "GrossAmt": "30903.12",
      "GrandTotalAmt": "36465.68",
      "NetAmt": "36465.68",
    },
    {
      "MM": "June-2026",
      "AMT": "10996.12",
      "GrossAmt": "10996.12",
      "GrandTotalAmt": "12975.42",
      "NetAmt": "12975.42",
    },
    {
      "MM": "July-2026",
      "AMT": "95789.04",
      "GrossAmt": "95789.04",
      "GrandTotalAmt": "113031.08",
      "NetAmt": "113031.08",
    },
    {
      "MM": "August-2026",
      "AMT": "16173.12",
      "GrossAmt": "16173.12",
      "GrandTotalAmt": "19084.28",
      "NetAmt": "19084.28",
    },
    {
      "MM": "September-2026",
      "AMT": "5789.77",
      "GrossAmt": "5789.77",
      "GrandTotalAmt": "6831.93",
      "NetAmt": "6831.93",
    },
    {
      "MM": "October-2026",
      "AMT": "55411.19",
      "GrossAmt": "55411.19",
      "GrandTotalAmt": "65385.25",
      "NetAmt": "65385.25",
    },
    {
      "MM": "November-2026",
      "AMT": "25246.01",
      "GrossAmt": "25246.01",
      "GrandTotalAmt": "29790.31",
      "NetAmt": "29790.31",
    },
  ];
  static const List<Map<String, dynamic>> _bills = [
    {
      "LgrName": "Rimco Thermopack",
      "LgrID": "107",
      "SalesAccount": "Sales Return",
      "TransactionDt": "8/8/2026",
      "TransactionTypeName": "Credit Note - Sales Return",
      "VchrNo": "CN/26-27/1000",
      "TaxableValue": "16173.12",
      "NetAmt": "19084.28",
      "RptPath": "",
      "TransactionID": "8000",
      "_grp": "2",
      "_vt": "61",
    },
    {
      "LgrName": "AB Esmer & Co.",
      "LgrID": "103",
      "SalesAccount": "Sales Return",
      "TransactionDt": "7/1/2026",
      "TransactionTypeName": "Credit Note - Sales Return",
      "VchrNo": "CN/26-27/1001",
      "TaxableValue": "32389.33",
      "NetAmt": "38219.41",
      "RptPath": "",
      "TransactionID": "8001",
      "_grp": "1",
      "_vt": "61",
    },
    {
      "LgrName": "AB Esmer & Co.",
      "LgrID": "103",
      "SalesAccount": "Sales Return",
      "TransactionDt": "11/14/2026",
      "TransactionTypeName": "Credit Note - Sales Return",
      "VchrNo": "CN/26-27/1002",
      "TaxableValue": "179.41",
      "NetAmt": "211.71",
      "RptPath": "",
      "TransactionID": "8002",
      "_grp": "1",
      "_vt": "61",
    },
    {
      "LgrName": "Om Sai Irrigation",
      "LgrID": "111",
      "SalesAccount": "Sales Return",
      "TransactionDt": "10/1/2026",
      "TransactionTypeName": "Credit Note - Sales Return",
      "VchrNo": "CN/26-27/1003",
      "TaxableValue": "6233.61",
      "NetAmt": "7355.67",
      "RptPath": "",
      "TransactionID": "8003",
      "_grp": "3",
      "_vt": "61",
    },
    {
      "LgrName": "Aaditya Poly Pipes",
      "LgrID": "101",
      "SalesAccount": "Sales Return",
      "TransactionDt": "10/17/2026",
      "TransactionTypeName": "Credit Note - Rate Difference",
      "VchrNo": "CN/26-27/1004",
      "TaxableValue": "22868.13",
      "NetAmt": "26984.41",
      "RptPath": "",
      "TransactionID": "8004",
      "_grp": "2",
      "_vt": "62",
    },
    {
      "LgrName": "Om Sai Irrigation",
      "LgrID": "111",
      "SalesAccount": "Sales Return",
      "TransactionDt": "9/7/2026",
      "TransactionTypeName": "Credit Note - Sales Return",
      "VchrNo": "CN/26-27/1005",
      "TaxableValue": "5789.77",
      "NetAmt": "6831.93",
      "RptPath": "",
      "TransactionID": "8005",
      "_grp": "3",
      "_vt": "61",
    },
    {
      "LgrName": "Gurukrupa Pump",
      "LgrID": "106",
      "SalesAccount": "Sales Return",
      "TransactionDt": "5/2/2026",
      "TransactionTypeName": "Credit Note - Sales Return",
      "VchrNo": "CN/26-27/1006",
      "TaxableValue": "26141.74",
      "NetAmt": "30847.26",
      "RptPath": "",
      "TransactionID": "8006",
      "_grp": "1",
      "_vt": "61",
    },
    {
      "LgrName": "Aadarsh Exotica",
      "LgrID": "100",
      "SalesAccount": "Sales Return",
      "TransactionDt": "11/29/2026",
      "TransactionTypeName": "Credit Note - Sales Return",
      "VchrNo": "CN/26-27/1007",
      "TaxableValue": "21057.43",
      "NetAmt": "24847.77",
      "RptPath": "",
      "TransactionID": "8007",
      "_grp": "1",
      "_vt": "61",
    },
    {
      "LgrName": "Om Sai Irrigation",
      "LgrID": "111",
      "SalesAccount": "Sales Return",
      "TransactionDt": "10/15/2026",
      "TransactionTypeName": "Credit Note - Sales Return",
      "VchrNo": "CN/26-27/1008",
      "TaxableValue": "20908.72",
      "NetAmt": "24672.3",
      "RptPath": "",
      "TransactionID": "8008",
      "_grp": "3",
      "_vt": "61",
    },
    {
      "LgrName": "Gurukrupa Pump",
      "LgrID": "106",
      "SalesAccount": "Sales Return",
      "TransactionDt": "11/19/2026",
      "TransactionTypeName": "Credit Note - Sales Return",
      "VchrNo": "CN/26-27/1009",
      "TaxableValue": "3230.41",
      "NetAmt": "3811.89",
      "RptPath": "",
      "TransactionID": "8009",
      "_grp": "1",
      "_vt": "61",
    },
    {
      "LgrName": "Shreeji Agro Centre",
      "LgrID": "110",
      "SalesAccount": "Sales Return",
      "TransactionDt": "7/20/2026",
      "TransactionTypeName": "Credit Note - Sales Return",
      "VchrNo": "CN/26-27/1010",
      "TaxableValue": "31485.12",
      "NetAmt": "37152.46",
      "RptPath": "",
      "TransactionID": "8010",
      "_grp": "2",
      "_vt": "61",
    },
    {
      "LgrName": "Ranchodbhai Karchhadiya",
      "LgrID": "108",
      "SalesAccount": "Sales Return",
      "TransactionDt": "6/17/2026",
      "TransactionTypeName": "Credit Note - Rate Difference",
      "VchrNo": "CN/26-27/1011",
      "TaxableValue": "10996.12",
      "NetAmt": "12975.42",
      "RptPath": "",
      "TransactionID": "8011",
      "_grp": "3",
      "_vt": "62",
    },
    {
      "LgrName": "Rajubhai Gamda",
      "LgrID": "104",
      "SalesAccount": "Sales Return",
      "TransactionDt": "7/12/2026",
      "TransactionTypeName": "Credit Note - Sales Return",
      "VchrNo": "CN/26-27/1012",
      "TaxableValue": "14281.69",
      "NetAmt": "16852.39",
      "RptPath": "",
      "TransactionID": "8012",
      "_grp": "2",
      "_vt": "61",
    },
    {
      "LgrName": "Ranchodbhai Karchhadiya",
      "LgrID": "108",
      "SalesAccount": "Sales Return",
      "TransactionDt": "10/10/2026",
      "TransactionTypeName": "Credit Note - Rate Difference",
      "VchrNo": "CN/26-27/1013",
      "TaxableValue": "5400.73",
      "NetAmt": "6372.87",
      "RptPath": "",
      "TransactionID": "8013",
      "_grp": "3",
      "_vt": "62",
    },
    {
      "LgrName": "Rajubhai Gamda",
      "LgrID": "104",
      "SalesAccount": "Sales Return",
      "TransactionDt": "5/25/2026",
      "TransactionTypeName": "Credit Note - Sales Return",
      "VchrNo": "CN/26-27/1014",
      "TaxableValue": "4761.38",
      "NetAmt": "5618.42",
      "RptPath": "",
      "TransactionID": "8014",
      "_grp": "2",
      "_vt": "61",
    },
    {
      "LgrName": "Gurukrupa Pump",
      "LgrID": "106",
      "SalesAccount": "Sales Return",
      "TransactionDt": "11/6/2026",
      "TransactionTypeName": "Credit Note - Rate Difference",
      "VchrNo": "CN/26-27/1015",
      "TaxableValue": "778.76",
      "NetAmt": "918.94",
      "RptPath": "",
      "TransactionID": "8015",
      "_grp": "1",
      "_vt": "62",
    },
    {
      "LgrName": "AB Esmer & Co.",
      "LgrID": "103",
      "SalesAccount": "Sales Return",
      "TransactionDt": "4/12/2026",
      "TransactionTypeName": "Credit Note - Rate Difference",
      "VchrNo": "CN/26-27/1016",
      "TaxableValue": "11133.06",
      "NetAmt": "13137.02",
      "RptPath": "",
      "TransactionID": "8016",
      "_grp": "1",
      "_vt": "62",
    },
    {
      "LgrName": "Rimco Thermopack",
      "LgrID": "107",
      "SalesAccount": "Sales Return",
      "TransactionDt": "7/26/2026",
      "TransactionTypeName": "Credit Note - Rate Difference",
      "VchrNo": "CN/26-27/1017",
      "TaxableValue": "17632.9",
      "NetAmt": "20806.82",
      "RptPath": "",
      "TransactionID": "8017",
      "_grp": "2",
      "_vt": "62",
    },
  ];
  static const List<Map<String, dynamic>> _ledgers = [
    {
      "LgrName": "AB Esmer & Co.",
      "LgrID": "103",
      "TaxableValue": "43701.8",
      "NetAmt": "51568.14",
      "LgrGrpID": "1",
    },
    {
      "LgrName": "Aadarsh Exotica",
      "LgrID": "100",
      "TaxableValue": "21057.43",
      "NetAmt": "24847.77",
      "LgrGrpID": "1",
    },
    {
      "LgrName": "Aaditya Poly Pipes",
      "LgrID": "101",
      "TaxableValue": "22868.13",
      "NetAmt": "26984.41",
      "LgrGrpID": "2",
    },
    {
      "LgrName": "Gurukrupa Pump",
      "LgrID": "106",
      "TaxableValue": "30150.91",
      "NetAmt": "35578.09",
      "LgrGrpID": "1",
    },
    {
      "LgrName": "Om Sai Irrigation",
      "LgrID": "111",
      "TaxableValue": "32932.1",
      "NetAmt": "38859.9",
      "LgrGrpID": "3",
    },
    {
      "LgrName": "Rajubhai Gamda",
      "LgrID": "104",
      "TaxableValue": "19043.07",
      "NetAmt": "22470.81",
      "LgrGrpID": "2",
    },
    {
      "LgrName": "Ranchodbhai Karchhadiya",
      "LgrID": "108",
      "TaxableValue": "16396.85",
      "NetAmt": "19348.29",
      "LgrGrpID": "3",
    },
    {
      "LgrName": "Rimco Thermopack",
      "LgrID": "107",
      "TaxableValue": "33806.02",
      "NetAmt": "39891.1",
      "LgrGrpID": "2",
    },
    {
      "LgrName": "Shreeji Agro Centre",
      "LgrID": "110",
      "TaxableValue": "31485.12",
      "NetAmt": "37152.46",
      "LgrGrpID": "2",
    },
  ];
  static const List<Map<String, dynamic>> _groups = [
    {
      "LgrGrpName": "Sundry Debtors - Gujarat",
      "LgrGrpID": "1",
      "TaxableValue": "94910.14",
      "NetAmt": "111994.0",
    },
    {
      "LgrGrpName": "Sundry Debtors - Maharashtra",
      "LgrGrpID": "2",
      "TaxableValue": "107202.34",
      "NetAmt": "126498.78",
    },
    {
      "LgrGrpName": "Sundry Debtors - Rajasthan",
      "LgrGrpID": "3",
      "TaxableValue": "49328.95",
      "NetAmt": "58208.19",
    },
  ];
  static const List<Map<String, dynamic>> _vtypes = [
    {
      "VoucherTypeName": "Credit Note - Sales Return",
      "VoucherTypeID": "61",
      "TaxableValue": "182631.73",
      "NetAmt": "215505.49",
    },
    {
      "VoucherTypeName": "Credit Note - Rate Difference",
      "VoucherTypeID": "62",
      "TaxableValue": "68809.7",
      "NetAmt": "81195.48",
    },
  ];
  static const List<Map<String, dynamic>> _items = [
    {
      "ItemName": "0.50 HP SP 1440 RPM foot mounted motor",
      "Qty": "14",
      "UMSymbol": "PCS",
      "TaxableValue": "74695.19",
      "NetAmt": "88140.33",
    },
    {
      "ItemName": "0.50X10 V4 SP AR sub pump set silver",
      "Qty": "6",
      "UMSymbol": "PCS",
      "TaxableValue": "36372.26",
      "NetAmt": "42919.28",
    },
    {
      "ItemName": "0.50X9 V3 SP CR sub pump set regular",
      "Qty": "6",
      "UMSymbol": "PCS",
      "TaxableValue": "28087.35",
      "NetAmt": "33143.07",
    },
    {
      "ItemName": "0.6 mm golden wire",
      "Qty": "27",
      "UMSymbol": "KG",
      "TaxableValue": "21238.77",
      "NetAmt": "25061.79",
    },
    {
      "ItemName": "Cast iron impeller 4\"",
      "Qty": "9",
      "UMSymbol": "PCS",
      "TaxableValue": "10667.85",
      "NetAmt": "12588.07",
    },
    {
      "ItemName": "Copper winding wire 22 SWG",
      "Qty": "7",
      "UMSymbol": "KG",
      "TaxableValue": "5951.58",
      "NetAmt": "7022.86",
    },
    {
      "ItemName": "PVC column pipe 1.5\"",
      "Qty": "2",
      "UMSymbol": "MTR",
      "TaxableValue": "356.96",
      "NetAmt": "421.22",
    },
    {
      "ItemName": "Self priming FH-520 0.5 HP",
      "Qty": "18",
      "UMSymbol": "PCS",
      "TaxableValue": "74071.47",
      "NetAmt": "87404.35",
    },
  ];
  static const List<Map<String, dynamic>> _sgroups = [
    {
      "SubGroup": "Castings",
      "Qty": "9",
      "UMSymbol": "PCS",
      "TaxableValue": "10667.85",
      "NetAmt": "12588.07",
    },
    {
      "SubGroup": "Monoblock pumps",
      "Qty": "18",
      "UMSymbol": "PCS",
      "TaxableValue": "74071.47",
      "NetAmt": "87404.35",
    },
    {
      "SubGroup": "Motors",
      "Qty": "14",
      "UMSymbol": "PCS",
      "TaxableValue": "74695.19",
      "NetAmt": "88140.33",
    },
    {
      "SubGroup": "Pipes & fittings",
      "Qty": "2",
      "UMSymbol": "MTR",
      "TaxableValue": "356.96",
      "NetAmt": "421.22",
    },
    {
      "SubGroup": "Submersible pump sets",
      "Qty": "12",
      "UMSymbol": "PCS",
      "TaxableValue": "64459.61",
      "NetAmt": "76062.35",
    },
    {
      "SubGroup": "Winding wire",
      "Qty": "34",
      "UMSymbol": "KG",
      "TaxableValue": "27190.35",
      "NetAmt": "32084.65",
    },
  ];
  static const List<Map<String, dynamic>> _scats = [
    {
      "MainGroup": "Finished goods",
      "Qty": "44",
      "UMSymbol": "PCS",
      "TaxableValue": "213226.27",
      "NetAmt": "251607.03",
    },
    {
      "MainGroup": "Raw material",
      "Qty": "34",
      "UMSymbol": "KG",
      "TaxableValue": "27190.35",
      "NetAmt": "32084.65",
    },
    {
      "MainGroup": "Spares",
      "Qty": "11",
      "UMSymbol": "MTR",
      "TaxableValue": "11024.81",
      "NetAmt": "13009.29",
    },
  ];
}
