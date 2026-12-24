// debit_note_repository.dart
// Live tabs from `reports/run` (`debit_note_analysis`). The report has the same shape as
// Sales, so the Sales reader does the work and this maps the rows.

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/debit_note/model/debit_note_model.dart';
import 'package:erp_app/sales/repository/sales_register_repository.dart';

class DebitNoteRepository {
  DebitNoteRepository({ApiClient? api})
    : _reader = SalesRegisterRepository(
        api: api,
        report: 'debit_note_analysis',
        billType: 'DebitNote',
        voucherGroup: 'series',
      );

  final SalesRegisterRepository _reader;

  Future<List<DebitNoteRegisterModel>> fetchDebitNoteRegister({
    required String fromDt,
    required String toDt,
    required String type,
    bool withTaxable = false,
  }) async => [
    for (final r in await _reader.fetchSalesRegister(
      fromDt: fromDt,
      toDt: toDt,
      type: type,
    ))
      DebitNoteRegisterModel(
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

  Future<List<DebitNoteBillModel>> fetchBillData({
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
      DebitNoteBillModel(
        lgrName: b.lgrName,
        lgrCode: b.lgrCode,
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

  Future<List<DebitNoteLgrModel>> fetchLedgerData({
    required String fromDt,
    required String toDt,
    String? voucherTypeId,
    String? lgrGrpId,
    String? lgrId,
  }) async => [
    for (final l in await _reader.fetchLedgerData(
      fromDt: fromDt,
      toDt: toDt,
      lgrGrpId: lgrGrpId,
      voucherTypeId: voucherTypeId,
    ))
      if ((lgrId ?? '').isEmpty || l.lgrCode == lgrId)
        DebitNoteLgrModel(
          lgrName: l.lgrName,
          lgrId: l.lgrCode,
          taxableValue: l.taxableValue,
          netAmt: l.netAmt,
        ),
  ];

  Future<List<DebitNoteLgrGrpModel>> fetchLedgerGroupData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final g in await _reader.fetchLedgerGroupData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      DebitNoteLgrGrpModel(
        lgrGrpName: g.lgrGrpName,
        lgrGrpID: g.lgrGrpID,
        taxableValue: g.taxableValue,
        netAmt: g.netAmt,
      ),
  ];

  Future<List<DebitNoteVoucherTypeModel>> fetchVoucherTypeData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final v in await _reader.fetchVoucherTypeData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      DebitNoteVoucherTypeModel(
        voucherTypeName: v.voucherTypeName,
        voucherTypeId: v.voucherTypeId,
        taxableValue: v.taxableValue,
        netAmt: v.netAmt,
      ),
  ];

  Future<List<DebitNoteStockItemModel>> fetchStockItemData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final s in await _reader.fetchStockItemData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      DebitNoteStockItemModel(
        itemName: s.itemName,
        lgrId: s.lgrId,
        quantity: s.quantity,
        umSymbol: s.umSymbol,
        taxableValue: s.taxableValue,
        netAmt: s.netAmt,
      ),
  ];

  Future<List<DebitNoteStockCategoryModel>> fetchStockCategoryData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final s in await _reader.fetchStockCategoryData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      DebitNoteStockCategoryModel(
        mainGroup: s.mainGroup,
        lgrId: s.lgrId,
        quantity: s.quantity,
        umSymbol: s.umSymbol,
        taxableValue: s.taxableValue,
        netAmt: s.netAmt,
      ),
  ];

  Future<List<DebitNoteStockGroupModel>> fetchStockGroupData({
    required String fromDt,
    required String toDt,
  }) async => [
    for (final s in await _reader.fetchStockGroupData(
      fromDt: fromDt,
      toDt: toDt,
    ))
      DebitNoteStockGroupModel(
        subGroup: s.subGroup,
        lgrId: s.lgrId,
        quantity: s.quantity,
        umSymbol: s.umSymbol,
        taxableValue: s.taxableValue,
        netAmt: s.netAmt,
      ),
  ];
}
