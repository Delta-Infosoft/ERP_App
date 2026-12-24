// purchase_register_repository.dart
// Live Purchase tabs from `reports/run` (`purchase_analysis`). The report has the
// same shape as Sales, so the Sales reader does the work and this maps the rows
// into the Purchase models.

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/purchase/model/purchase_bill_model.dart';
import 'package:erp_app/purchase/model/purchase_lgr_model.dart';
import 'package:erp_app/purchase/model/purchase_register_model.dart';
import 'package:erp_app/purchase/model/purchase_stock_category_model.dart';
import 'package:erp_app/purchase/model/purchase_stock_group_model.dart';
import 'package:erp_app/purchase/model/purchase_stock_item_model.dart';
import 'package:erp_app/sales/model/sales_lgr_grp_model.dart';
import 'package:erp_app/sales/model/sales_voucher_type_model.dart';
import 'package:erp_app/sales/repository/sales_register_repository.dart';

class PurchaseRegisterRepository {
  PurchaseRegisterRepository({ApiClient? api})
    : _reader = SalesRegisterRepository(
        api: api,
        report: 'purchase_analysis',
        billType: 'PurchaseBill',
      );

  final SalesRegisterRepository _reader;

  Future<List<PurchaseRegisterModel>> fetchPurchaseRegister({
    required String fromDt,
    required String toDt,
    required String type,
  }) async => [
    for (final r in await _reader.fetchSalesRegister(
      fromDt: fromDt,
      toDt: toDt,
      type: type,
    ))
      PurchaseRegisterModel(
        month: r.month,
        amount: r.amount,
        grandTotalAmt: r.grandTotalAmt,
        crAmount: '0',
        drAmount: '0',
        cgstAmt: '0',
        sgstAmt: '0',
        igstAmt: '0',
        tcsAmt: '0',
        tdsAmt: '0',
        monthNo: '',
        monthFromDt: '',
        monthToDt: '',
      ),
  ];

  Future<List<PurchaseBillModel>> fetchBillData({
    required String fromDt,
    required String toDt,
    String? lgrId,
    String? lgrGrpId,
    String? voucherTypeId,
  }) async => [
    for (final b in await _reader.fetchBillData(
      fromDt: fromDt,
      toDt: toDt,
      lgrId: lgrId,
      lgrGrpId: lgrGrpId,
      voucherTypeId: voucherTypeId,
    ))
      PurchaseBillModel(
        lgrName: b.lgrName,
        lgrCode: b.lgrCode,
        salesAccount: b.salesAccount,
        transactionDt: b.transactionDt,
        transactionTypeName: b.transactionTypeName,
        taxableValue: b.taxableValue,
        netAmt: b.netAmt,
        rptPath: b.rptPath,
        voucherNo: b.voucherNo,
        transactionId: b.transactionId,
        documentType: b.documentType,
      ),
  ];

  Future<List<PurchaseLgrModel>> fetchLedgerData({
    required String fromDt,
    required String toDt,
    String? lgrGrpId,
    String? voucherTypeId,
  }) async => [
    for (final l in await _reader.fetchLedgerData(
      fromDt: fromDt,
      toDt: toDt,
      lgrGrpId: lgrGrpId,
      voucherTypeId: voucherTypeId,
    ))
      PurchaseLgrModel(
        lgrName: l.lgrName,
        lgrId: l.lgrCode,
        taxableValue: l.taxableValue,
        netAmt: l.netAmt,
      ),
  ];

  Future<List<SalesLgrGrpModel>> fetchLedgerGroupData({
    required String fromDt,
    required String toDt,
  }) => _reader.fetchLedgerGroupData(fromDt: fromDt, toDt: toDt);

  Future<List<SalesVoucherTypeModel>> fetchVoucherTypeData({
    required String fromDt,
    required String toDt,
  }) => _reader.fetchVoucherTypeData(fromDt: fromDt, toDt: toDt);

  Future<List<PurchaseStockItemModel>> fetchStockItemData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final i in await _reader.fetchStockItemData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      PurchaseStockItemModel(
        itemName: i.itemName,
        quantity: i.quantity,
        taxableValue: i.taxableValue,
        netAmt: i.netAmt,
        umSymbol: i.umSymbol,
        lgrId: i.lgrId,
      ),
  ];

  Future<List<PurchaseStockCategoryModel>> fetchStockCategoryData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final c in await _reader.fetchStockCategoryData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      PurchaseStockCategoryModel(
        mainGroup: c.mainGroup,
        quantity: c.quantity,
        taxableValue: c.taxableValue,
        netAmt: c.netAmt,
        umSymbol: c.umSymbol,
        lgrId: c.lgrId,
      ),
  ];

  Future<List<PurchaseStockGroupModel>> fetchStockGroupData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final g in await _reader.fetchStockGroupData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      PurchaseStockGroupModel(
        subGroup: g.subGroup,
        quantity: g.quantity,
        taxableValue: g.taxableValue,
        netAmt: g.netAmt,
        umSymbol: g.umSymbol,
        lgrId: g.lgrId,
      ),
  ];
}
