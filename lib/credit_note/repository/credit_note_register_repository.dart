// credit_note_register_repository.dart
// Live tabs from `reports/run` (`credit_note_analysis`). The report has the same shape as
// Sales, so the Sales reader does the work and this maps the rows.

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/credit_note/model/credit_note_model.dart';
import 'package:erp_app/sales/repository/sales_register_repository.dart';

class CreditNoteRegisterRepository {
  CreditNoteRegisterRepository({ApiClient? api})
    : _reader = SalesRegisterRepository(
        api: api,
        report: 'credit_note_analysis',
        billType: 'CreditNote',
        voucherGroup: 'series',
      );

  final SalesRegisterRepository _reader;

  Future<List<CreditNoteRegisterModel>> fetchCreditNoteRegister({
    required String fromDt,
    required String toDt,
    required String type,
  }) async => [
    for (final r in await _reader.fetchSalesRegister(
      fromDt: fromDt,
      toDt: toDt,
      type: type,
    ))
      CreditNoteRegisterModel(
        month: r.month,
        amount: r.amount,
        grandTotalAmt: r.grandTotalAmt,
      ),
  ];

  Future<List<CreditNoteBillModel>> fetchBillData({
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
      CreditNoteBillModel(
        lgrName: b.lgrName,
        lgrCode: b.lgrCode,
        lgrId: b.lgrCode,
        salesAccount: b.salesAccount,
        transactionDt: b.transactionDt,
        transactionTypeName: b.transactionTypeName,
        taxableValue: b.taxableValue,
        netAmt: b.netAmt,
        rptPath: '',
        voucherNo: b.voucherNo,
        transactionId: b.transactionId,
      ),
  ];

  Future<List<CreditNoteLgrModel>> fetchLedgerData({
    required String fromDt,
    required String toDt,
    String? voucherTypeId,
    String? lgrGrpId,
  }) async => [
    for (final l in await _reader.fetchLedgerData(
      fromDt: fromDt,
      toDt: toDt,
      lgrGrpId: lgrGrpId,
      voucherTypeId: voucherTypeId,
    ))
      CreditNoteLgrModel(
        lgrName: l.lgrName,
        lgrCode: l.lgrCode,
        lgrId: l.lgrCode,
        taxableValue: l.taxableValue,
        netAmt: l.netAmt,
        lgrGrpId: lgrGrpId,
      ),
  ];

  Future<List<CreditNoteLgrGrpModel>> fetchLedgerGroupData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final g in await _reader.fetchLedgerGroupData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      CreditNoteLgrGrpModel(
        lgrGrpName: g.lgrGrpName,
        lgrGrpId: g.lgrGrpID,
        taxableValue: g.taxableValue,
        netAmt: g.netAmt,
      ),
  ];

  Future<List<CreditNoteVoucherTypeModel>> fetchVoucherTypeData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final v in await _reader.fetchVoucherTypeData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      CreditNoteVoucherTypeModel(
        voucherTypeName: v.voucherTypeName,
        voucherTypeId: v.voucherTypeId,
        taxableValue: v.taxableValue,
        netAmt: v.netAmt,
      ),
  ];

  Future<List<CreditNoteStockItemModel>> fetchStockItemData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final s in await _reader.fetchStockItemData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      CreditNoteStockItemModel(
        itemName: s.itemName,
        itemCode: '',
        quantity: s.quantity,
        umSymbol: s.umSymbol,
        taxableValue: s.taxableValue,
        netAmt: s.netAmt,
      ),
  ];

  Future<List<CreditNoteStockCategoryModel>> fetchStockCategoryData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final s in await _reader.fetchStockCategoryData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      CreditNoteStockCategoryModel(
        mainGroup: s.mainGroup,
        quantity: s.quantity,
        umSymbol: s.umSymbol,
        taxableValue: s.taxableValue,
        netAmt: s.netAmt,
      ),
  ];

  Future<List<CreditNoteStockGroupModel>> fetchStockGroupData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final s in await _reader.fetchStockGroupData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      CreditNoteStockGroupModel(
        subGroup: s.subGroup,
        quantity: s.quantity,
        umSymbol: s.umSymbol,
        taxableValue: s.taxableValue,
        netAmt: s.netAmt,
      ),
  ];
}
