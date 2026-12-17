// debit_note_repository.dart
// Same methods as the Denim app's DebitNoteRepository; STATIC for now: returns the rows the
// Denim debit-note API sends (same keys), so the ported Debit Note screen works unchanged.

import 'package:erp_app/debit_note/model/debit_note_model.dart';

class DebitNoteRepository {
  Future<List<DebitNoteRegisterModel>> fetchDebitNoteRegister({
    required String fromDt,
    required String toDt,
    required String type,
    bool withTaxable = false,
  }) async {
    return _months.map((e) => DebitNoteRegisterModel.fromJson(e)).toList();
  }

  Future<List<DebitNoteBillModel>> fetchBillData({
    required String fromDt,
    required String toDt,
    String? lgrId,
    String? lgrGrpId,
    String? voucherTypeId,
  }) async {
    final ids = (lgrId ?? '').split(',').where((s) => s.isNotEmpty).toSet();
    return _bills
        .where((b) => ids.isEmpty || ids.contains(b['LgrCode']))
        .where(
          (b) => lgrGrpId == null || lgrGrpId.isEmpty || b['_grp'] == lgrGrpId,
        )
        .where(
          (b) =>
              voucherTypeId == null ||
              voucherTypeId.isEmpty ||
              b['_vt'] == voucherTypeId,
        )
        .map((e) => DebitNoteBillModel.fromJson(e))
        .toList();
  }

  Future<List<DebitNoteLgrModel>> fetchLedgerData({
    required String fromDt,
    required String toDt,
    String? voucherTypeId,
    String? lgrGrpId,
    String? lgrId,
  }) async {
    return _ledgers
        .where(
          (l) => lgrGrpId == null || lgrGrpId.isEmpty || l['_grp'] == lgrGrpId,
        )
        .where((l) => lgrId == null || lgrId.isEmpty || l['LgrID'] == lgrId)
        .map((e) => DebitNoteLgrModel.fromJson(e))
        .toList();
  }

  Future<List<DebitNoteLgrGrpModel>> fetchLedgerGroupData({
    required String fromDt,
    required String toDt,
  }) async {
    return _groups.map((e) => DebitNoteLgrGrpModel.fromJson(e)).toList();
  }

  Future<List<DebitNoteVoucherTypeModel>> fetchVoucherTypeData({
    required String fromDt,
    required String toDt,
  }) async {
    return _vtypes.map((e) => DebitNoteVoucherTypeModel.fromJson(e)).toList();
  }

  Future<List<DebitNoteStockItemModel>> fetchStockItemData({
    required String fromDt,
    required String toDt,
  }) async {
    return _items.map((e) => DebitNoteStockItemModel.fromJson(e)).toList();
  }

  Future<List<DebitNoteStockCategoryModel>> fetchStockCategoryData({
    required String fromDt,
    required String toDt,
  }) async {
    return _scats.map((e) => DebitNoteStockCategoryModel.fromJson(e)).toList();
  }

  Future<List<DebitNoteStockGroupModel>> fetchStockGroupData({
    required String fromDt,
    required String toDt,
  }) async {
    return _sgroups.map((e) => DebitNoteStockGroupModel.fromJson(e)).toList();
  }

  static const List<Map<String, dynamic>> _months = [
    {
      "MM": "April 2026",
      "Cr_Amount": "4757.47",
      "Dr_Amount": "0",
      "AMT": "4031.75",
      "Amt": "4031.75",
      "GrossAmt": "4031.75",
      "CGSTAmt": "362.86",
      "SGSTAmt": "362.86",
      "IGSTAmt": "0",
      "TCSAmt": "0",
      "TDSAmt": "0",
      "GrandTotalAmt": "4757.47",
      "NetAmt": "4757.47",
      "MMNo": "4",
      "MMFromDt": "01-Apr-2026",
      "MMToDt": "30-Apr-2026",
    },
    {
      "MM": "May 2026",
      "Cr_Amount": "34872.2",
      "Dr_Amount": "0",
      "AMT": "29552.72",
      "Amt": "29552.72",
      "GrossAmt": "29552.72",
      "CGSTAmt": "2659.74",
      "SGSTAmt": "2659.74",
      "IGSTAmt": "0",
      "TCSAmt": "0",
      "TDSAmt": "0",
      "GrandTotalAmt": "34872.2",
      "NetAmt": "34872.2",
      "MMNo": "5",
      "MMFromDt": "01-May-2026",
      "MMToDt": "31-May-2026",
    },
    {
      "MM": "June 2026",
      "Cr_Amount": "0",
      "Dr_Amount": "0",
      "AMT": "0",
      "Amt": "0",
      "GrossAmt": "0",
      "CGSTAmt": "0.0",
      "SGSTAmt": "0.0",
      "IGSTAmt": "0",
      "TCSAmt": "0",
      "TDSAmt": "0",
      "GrandTotalAmt": "0",
      "NetAmt": "0",
      "MMNo": "6",
      "MMFromDt": "01-Jun-2026",
      "MMToDt": "30-Jun-2026",
    },
    {
      "MM": "July 2026",
      "Cr_Amount": "22562.74",
      "Dr_Amount": "0",
      "AMT": "19120.98",
      "Amt": "19120.98",
      "GrossAmt": "19120.98",
      "CGSTAmt": "1720.89",
      "SGSTAmt": "1720.89",
      "IGSTAmt": "0",
      "TCSAmt": "0",
      "TDSAmt": "0",
      "GrandTotalAmt": "22562.74",
      "NetAmt": "22562.74",
      "MMNo": "7",
      "MMFromDt": "01-Jul-2026",
      "MMToDt": "31-Jul-2026",
    },
    {
      "MM": "August 2026",
      "Cr_Amount": "9412.54",
      "Dr_Amount": "0",
      "AMT": "7976.74",
      "Amt": "7976.74",
      "GrossAmt": "7976.74",
      "CGSTAmt": "717.91",
      "SGSTAmt": "717.91",
      "IGSTAmt": "0",
      "TCSAmt": "0",
      "TDSAmt": "0",
      "GrandTotalAmt": "9412.54",
      "NetAmt": "9412.54",
      "MMNo": "8",
      "MMFromDt": "01-Aug-2026",
      "MMToDt": "31-Aug-2026",
    },
    {
      "MM": "September 2026",
      "Cr_Amount": "12369.34",
      "Dr_Amount": "0",
      "AMT": "10482.5",
      "Amt": "10482.5",
      "GrossAmt": "10482.5",
      "CGSTAmt": "943.42",
      "SGSTAmt": "943.42",
      "IGSTAmt": "0",
      "TCSAmt": "0",
      "TDSAmt": "0",
      "GrandTotalAmt": "12369.34",
      "NetAmt": "12369.34",
      "MMNo": "9",
      "MMFromDt": "01-Sep-2026",
      "MMToDt": "30-Sep-2026",
    },
    {
      "MM": "October 2026",
      "Cr_Amount": "22336.67",
      "Dr_Amount": "0",
      "AMT": "18929.37",
      "Amt": "18929.37",
      "GrossAmt": "18929.37",
      "CGSTAmt": "1703.64",
      "SGSTAmt": "1703.64",
      "IGSTAmt": "0",
      "TCSAmt": "0",
      "TDSAmt": "0",
      "GrandTotalAmt": "22336.67",
      "NetAmt": "22336.67",
      "MMNo": "10",
      "MMFromDt": "01-Oct-2026",
      "MMToDt": "31-Oct-2026",
    },
    {
      "MM": "November 2026",
      "Cr_Amount": "22465.66",
      "Dr_Amount": "0",
      "AMT": "19038.7",
      "Amt": "19038.7",
      "GrossAmt": "19038.7",
      "CGSTAmt": "1713.48",
      "SGSTAmt": "1713.48",
      "IGSTAmt": "0",
      "TCSAmt": "0",
      "TDSAmt": "0",
      "GrandTotalAmt": "22465.66",
      "NetAmt": "22465.66",
      "MMNo": "11",
      "MMFromDt": "01-Nov-2026",
      "MMToDt": "30-Nov-2026",
    },
  ];
  static const List<Map<String, dynamic>> _bills = [
    {
      "LgrName": "Arihant Fasteners",
      "LgrCode": "109",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "4/22/2026",
      "TransactionTypeName": "Debit Note - Purchase Return",
      "VchrNo": "DN/26-27/1000",
      "TaxableValue": "1115.34",
      "NetAmt": "1316.1",
      "RptPath": "",
      "TransactionID": "9000",
      "_grp": "12",
      "_vt": "71",
    },
    {
      "LgrName": "Shakti Castings",
      "LgrCode": "105",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "11/2/2026",
      "TransactionTypeName": "Debit Note - Purchase Return",
      "VchrNo": "DN/26-27/1001",
      "TaxableValue": "1216.82",
      "NetAmt": "1435.84",
      "RptPath": "",
      "TransactionID": "9001",
      "_grp": "12",
      "_vt": "71",
    },
    {
      "LgrName": "Bharat Bearings",
      "LgrCode": "107",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "4/23/2026",
      "TransactionTypeName": "Debit Note - Purchase Return",
      "VchrNo": "DN/26-27/1002",
      "TaxableValue": "2916.41",
      "NetAmt": "3441.37",
      "RptPath": "",
      "TransactionID": "9002",
      "_grp": "12",
      "_vt": "71",
    },
    {
      "LgrName": "Shakti Castings",
      "LgrCode": "105",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "7/8/2026",
      "TransactionTypeName": "Debit Note - Purchase Return",
      "VchrNo": "DN/26-27/1003",
      "TaxableValue": "16758.61",
      "NetAmt": "19775.15",
      "RptPath": "",
      "TransactionID": "9003",
      "_grp": "12",
      "_vt": "71",
    },
    {
      "LgrName": "Mahavir Packaging",
      "LgrCode": "103",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "8/16/2026",
      "TransactionTypeName": "Debit Note - Rate Difference",
      "VchrNo": "DN/26-27/1004",
      "TaxableValue": "2462.8",
      "NetAmt": "2906.1",
      "RptPath": "",
      "TransactionID": "9004",
      "_grp": "12",
      "_vt": "72",
    },
    {
      "LgrName": "Bharat Bearings",
      "LgrCode": "107",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "8/23/2026",
      "TransactionTypeName": "Debit Note - Purchase Return",
      "VchrNo": "DN/26-27/1005",
      "TaxableValue": "5513.94",
      "NetAmt": "6506.44",
      "RptPath": "",
      "TransactionID": "9005",
      "_grp": "12",
      "_vt": "71",
    },
    {
      "LgrName": "Navkar Paints",
      "LgrCode": "108",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "5/16/2026",
      "TransactionTypeName": "Debit Note - Purchase Return",
      "VchrNo": "DN/26-27/1006",
      "TaxableValue": "23672.39",
      "NetAmt": "27933.41",
      "RptPath": "",
      "TransactionID": "9006",
      "_grp": "11",
      "_vt": "71",
    },
    {
      "LgrName": "Arihant Fasteners",
      "LgrCode": "109",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "11/20/2026",
      "TransactionTypeName": "Debit Note - Purchase Return",
      "VchrNo": "DN/26-27/1007",
      "TaxableValue": "1652.67",
      "NetAmt": "1950.15",
      "RptPath": "",
      "TransactionID": "9007",
      "_grp": "12",
      "_vt": "71",
    },
    {
      "LgrName": "Mahavir Packaging",
      "LgrCode": "103",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "10/31/2026",
      "TransactionTypeName": "Debit Note - Rate Difference",
      "VchrNo": "DN/26-27/1008",
      "TaxableValue": "16235.63",
      "NetAmt": "19158.05",
      "RptPath": "",
      "TransactionID": "9008",
      "_grp": "12",
      "_vt": "72",
    },
    {
      "LgrName": "Arihant Fasteners",
      "LgrCode": "109",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "9/6/2026",
      "TransactionTypeName": "Debit Note - Purchase Return",
      "VchrNo": "DN/26-27/1009",
      "TaxableValue": "10482.5",
      "NetAmt": "12369.34",
      "RptPath": "",
      "TransactionID": "9009",
      "_grp": "12",
      "_vt": "71",
    },
    {
      "LgrName": "Bharat Bearings",
      "LgrCode": "107",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "11/9/2026",
      "TransactionTypeName": "Debit Note - Purchase Return",
      "VchrNo": "DN/26-27/1010",
      "TaxableValue": "16169.21",
      "NetAmt": "19079.67",
      "RptPath": "",
      "TransactionID": "9010",
      "_grp": "12",
      "_vt": "71",
    },
    {
      "LgrName": "Gujarat Polymers",
      "LgrCode": "101",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "7/10/2026",
      "TransactionTypeName": "Debit Note - Purchase Return",
      "VchrNo": "DN/26-27/1011",
      "TaxableValue": "2362.37",
      "NetAmt": "2787.59",
      "RptPath": "",
      "TransactionID": "9011",
      "_grp": "12",
      "_vt": "71",
    },
    {
      "LgrName": "Gujarat Polymers",
      "LgrCode": "101",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "5/28/2026",
      "TransactionTypeName": "Debit Note - Rate Difference",
      "VchrNo": "DN/26-27/1012",
      "TaxableValue": "5880.33",
      "NetAmt": "6938.79",
      "RptPath": "",
      "TransactionID": "9012",
      "_grp": "12",
      "_vt": "72",
    },
    {
      "LgrName": "Navkar Paints",
      "LgrCode": "108",
      "SalesAccount": "Purchase Return",
      "TransactionDt": "10/19/2026",
      "TransactionTypeName": "Debit Note - Purchase Return",
      "VchrNo": "DN/26-27/1013",
      "TaxableValue": "2693.74",
      "NetAmt": "3178.62",
      "RptPath": "",
      "TransactionID": "9013",
      "_grp": "11",
      "_vt": "71",
    },
  ];
  static const List<Map<String, dynamic>> _ledgers = [
    {
      "LgrName": "Arihant Fasteners",
      "LgrID": "109",
      "TaxableValue": "13250.51",
      "NetAmt": "15635.59",
      "_grp": "12",
    },
    {
      "LgrName": "Bharat Bearings",
      "LgrID": "107",
      "TaxableValue": "24599.56",
      "NetAmt": "29027.48",
      "_grp": "12",
    },
    {
      "LgrName": "Gujarat Polymers",
      "LgrID": "101",
      "TaxableValue": "8242.7",
      "NetAmt": "9726.38",
      "_grp": "12",
    },
    {
      "LgrName": "Mahavir Packaging",
      "LgrID": "103",
      "TaxableValue": "18698.43",
      "NetAmt": "22064.15",
      "_grp": "12",
    },
    {
      "LgrName": "Navkar Paints",
      "LgrID": "108",
      "TaxableValue": "26366.13",
      "NetAmt": "31112.03",
      "_grp": "11",
    },
    {
      "LgrName": "Shakti Castings",
      "LgrID": "105",
      "TaxableValue": "17975.43",
      "NetAmt": "21210.99",
      "_grp": "12",
    },
  ];
  static const List<Map<String, dynamic>> _groups = [
    {
      "LgrGrpName": "Sundry Creditors - Gujarat",
      "LgrGrpID": "11",
      "TaxableValue": "26366.13",
      "NetAmt": "31112.03",
    },
    {
      "LgrGrpName": "Sundry Creditors - Maharashtra",
      "LgrGrpID": "12",
      "TaxableValue": "82766.63",
      "NetAmt": "97664.59",
    },
  ];
  static const List<Map<String, dynamic>> _vtypes = [
    {
      "VoucherTypeName": "Debit Note - Purchase Return",
      "VoucherTypeId": "71",
      "TaxableValue": "84554.0",
      "NetAmt": "99773.68",
    },
    {
      "VoucherTypeName": "Debit Note - Rate Difference",
      "VoucherTypeId": "72",
      "TaxableValue": "24578.76",
      "NetAmt": "29002.94",
    },
  ];
  static const List<Map<String, dynamic>> _items = [
    {
      "ItemName": "0.50 HP SP 1440 RPM foot mounted motor",
      "Quantity": "2",
      "TaxableValue": "10482.5",
      "NetAmt": "12369.34",
      "UMSymbolPri": "PCS",
    },
    {
      "ItemName": "0.50X10 V4 SP AR sub pump set silver",
      "Quantity": "5",
      "TaxableValue": "29601.45",
      "NetAmt": "34929.71",
      "UMSymbolPri": "PCS",
    },
    {
      "ItemName": "0.50X9 V3 SP CR sub pump set regular",
      "Quantity": "3",
      "TaxableValue": "14138.76",
      "NetAmt": "16683.72",
      "UMSymbolPri": "PCS",
    },
    {
      "ItemName": "0.6 mm golden wire",
      "Quantity": "8",
      "TaxableValue": "6309.93",
      "NetAmt": "7445.73",
      "UMSymbolPri": "KG",
    },
    {
      "ItemName": "Cast iron impeller 4\"",
      "Quantity": "4",
      "TaxableValue": "4850.98",
      "NetAmt": "5724.14",
      "UMSymbolPri": "PCS",
    },
    {
      "ItemName": "Copper winding wire 22 SWG",
      "Quantity": "11",
      "TaxableValue": "9298.77",
      "NetAmt": "10972.55",
      "UMSymbolPri": "KG",
    },
    {
      "ItemName": "PVC column pipe 1.5\"",
      "Quantity": "5",
      "TaxableValue": "902.79",
      "NetAmt": "1065.29",
      "UMSymbolPri": "MTR",
    },
    {
      "ItemName": "Self priming FH-520 0.5 HP",
      "Quantity": "8",
      "TaxableValue": "33547.58",
      "NetAmt": "39586.14",
      "UMSymbolPri": "PCS",
    },
  ];
  static const List<Map<String, dynamic>> _sgroups = [
    {
      "SubGroup": "Castings",
      "Quantity": "4",
      "TaxableValue": "4850.98",
      "NetAmt": "5724.14",
      "UMSymbolPri": "PCS",
    },
    {
      "SubGroup": "Monoblock pumps",
      "Quantity": "8",
      "TaxableValue": "33547.58",
      "NetAmt": "39586.14",
      "UMSymbolPri": "PCS",
    },
    {
      "SubGroup": "Motors",
      "Quantity": "2",
      "TaxableValue": "10482.5",
      "NetAmt": "12369.34",
      "UMSymbolPri": "PCS",
    },
    {
      "SubGroup": "Pipes & fittings",
      "Quantity": "5",
      "TaxableValue": "902.79",
      "NetAmt": "1065.29",
      "UMSymbolPri": "MTR",
    },
    {
      "SubGroup": "Submersible pump sets",
      "Quantity": "8",
      "TaxableValue": "43740.21",
      "NetAmt": "51613.43",
      "UMSymbolPri": "PCS",
    },
    {
      "SubGroup": "Winding wire",
      "Quantity": "19",
      "TaxableValue": "15608.7",
      "NetAmt": "18418.28",
      "UMSymbolPri": "KG",
    },
  ];
  static const List<Map<String, dynamic>> _scats = [
    {
      "Maingroup": "Finished goods",
      "Quantity": "18",
      "TaxableValue": "87770.29",
      "NetAmt": "103568.91",
      "UMSymbolPri": "PCS",
    },
    {
      "Maingroup": "Raw material",
      "Quantity": "19",
      "TaxableValue": "15608.7",
      "NetAmt": "18418.28",
      "UMSymbolPri": "KG",
    },
    {
      "Maingroup": "Spares",
      "Quantity": "9",
      "TaxableValue": "5753.77",
      "NetAmt": "6789.43",
      "UMSymbolPri": "MTR",
    },
  ];
}
