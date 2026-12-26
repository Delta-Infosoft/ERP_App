// bill_detail_item_model.dart — ported from the Denim app.

import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:intl/intl.dart';

/// Represents a single line-item returned by the
/// monthWiseRegisterRptURL API when called with type = "Details".
class BillDetailItemModel {
  final String lgrName;
  final String lgrCode;
  final String transactionDt;
  final String transactionNo;
  final String itemName;
  final String quantity;
  final String shortCloseQty;
  final String rate;
  final String umSymbolPri; // unit of measurement
  final String gRate;
  final String discPercent;
  final String netAmt;
  final String cgstAmt;
  final String sgstAmt;
  final String igstAmt;
  final String taxableValue;
  final String description;
  final String rptPath;

  /// The credit line of a voucher: it balances the debit lines, so it is left
  /// out of the totals.
  final bool creditSide;

  /// "Debit" or "Credit" on a voucher line, which has no quantity or rate;
  /// empty on an item line.
  final String side;

  BillDetailItemModel({
    required this.lgrName,
    required this.lgrCode,
    required this.transactionDt,
    required this.transactionNo,
    required this.itemName,
    required this.quantity,
    required this.shortCloseQty,
    required this.rate,
    required this.umSymbolPri,
    required this.gRate,
    required this.discPercent,
    required this.netAmt,
    required this.cgstAmt,
    required this.sgstAmt,
    required this.igstAmt,
    required this.taxableValue,
    required this.description,
    required this.rptPath,
    this.creditSide = false,
    this.side = '',
  });

  factory BillDetailItemModel.fromJson(Map<String, dynamic> json) {
    final rawName = json['ItemName']?.toString() ?? json['ItmName']?.toString();

    final double cgst =
        double.tryParse(json['CGSTAmt']?.toString() ?? '0') ?? 0.0;
    final double sgst =
        double.tryParse(json['SGSTAmt']?.toString() ?? '0') ?? 0.0;
    final double igst =
        double.tryParse(json['IGSTAmt']?.toString() ?? '0') ?? 0.0;
    final String type = json['Type']?.toString() ?? '';
    final bool isCreditOrDebitNote =
        type == 'CreditNote' || type == 'DebitNote';
    final double taxable = isCreditOrDebitNote
        ? (double.tryParse(json['GrossAmt']?.toString() ?? '0') ?? 0.0)
        : (double.tryParse(json['TaxableValue']?.toString() ?? '0') ?? 0.0);
    final double cess =
        double.tryParse(json['CessAmt']?.toString() ?? '0') ?? 0.0;
    final double calculatedNetAmt = taxable + cgst + sgst + igst + cess;

    final double originalNet =
        double.tryParse(json['NetAmt']?.toString() ?? '0') ?? 0.0;
    final double finalNetAmt = (calculatedNetAmt == 0.0 && originalNet != 0.0)
        ? originalNet
        : calculatedNetAmt;

    return BillDetailItemModel(
      side: json['Side']?.toString() ?? '',
      creditSide: json['CreditSide'] == true,
      lgrName: (json['LgrName']?.toString() ?? '')
          .replaceAll('u0026', '&')
          .replaceAll(r'\u0026', '&')
          .replaceAll(r'\\u0026', '&'),
      lgrCode: json['LgcCode']?.toString() ?? json['LgrCode']?.toString() ?? '',
      transactionDt: json['TransactionDt']?.toString() ?? '',
      transactionNo:
          json['TransactionNo']?.toString() ??
          json['VchrNo']?.toString() ??
          json['VoucherNo']?.toString() ??
          '',
      itemName: (rawName == null || rawName.trim().isEmpty)
          ? 'Not Applicable'
          : rawName,
      quantity: (json['Quantity'] ?? json['Qty'] ?? json['QtyPriUM'] ?? '0')
          .toString(),
      shortCloseQty: json['ShortCloseQty']?.toString() ?? '',
      rate: (json['Rate'] ?? '0').toString(),
      umSymbolPri: (json['UMSymbolPri'] ?? json['UMSymbol'] ?? '').toString(),
      gRate: (json['GrRate'] ?? json['GRate'] ?? json['Rate'] ?? '0')
          .toString(),
      discPercent:
          json['DiscPercent']?.toString() ?? json['DiscPer']?.toString() ?? '',
      netAmt: finalNetAmt.toString(),
      cgstAmt: (json['CGSTAmt'] ?? '0').toString(),
      sgstAmt: (json['SGSTAmt'] ?? '0').toString(),
      igstAmt: (json['IGSTAmt'] ?? '0').toString(),
      taxableValue: taxable.toString(),
      description: json['Description']?.toString() ?? '',
      rptPath: json['RptPath']?.toString() ?? '',
    );
  }

  String get formattedDate {
    if (transactionDt.isEmpty) return '';
    try {
      DateTime dt = DateFormat('M/d/yyyy').parse(transactionDt);
      return DateFormat(PrefConfig.dateFormat).format(dt);
    } catch (_) {
      try {
        DateTime dt = DateTime.parse(transactionDt);
        return DateFormat(PrefConfig.dateFormat).format(dt);
      } catch (_) {
        return transactionDt;
      }
    }
  }

  String get formattedQty =>
      '${_cleanDecimal(quantity)} ${umSymbolPri.isNotEmpty ? umSymbolPri : ''}'
          .trim();

  String get formattedShortCloseQty {
    final clean = _cleanDecimal(shortCloseQty);
    final value = clean.isEmpty ? '0' : clean;
    return '$value ${umSymbolPri.isNotEmpty ? umSymbolPri : ''}'.trim();
  }

  String _cleanDecimal(String val) {
    try {
      final d = double.parse(val);
      if (d == d.truncateToDouble()) return d.toInt().toString();
      return d.toStringAsFixed(2);
    } catch (_) {
      return val;
    }
  }

  String _formatCurrency(String value) {
    if (value.isEmpty) return '0.00';
    try {
      double amt = double.parse(value);
      return amt.toFormattedCurrency();
    } catch (_) {
      return value;
    }
  }

  bool get hasRptPath => rptPath.isNotEmpty;

  /// Decoded rptPath with u0026 → &
  String get rptPathDecoded => rptPath
      .replaceAll('u0026', '&')
      .replaceAll(r'\u0026', '&')
      .replaceAll(r'\\u0026', '&');

  String get formattedRate => _formatCurrency(rate);
  String get formattedGRate => _formatCurrency(gRate);
  String get formattedNetAmt => _formatCurrency(netAmt);
  String get formattedTaxableValue => _formatCurrency(taxableValue);
  String get formattedCgst => _formatCurrency(cgstAmt);
  String get formattedSgst => _formatCurrency(sgstAmt);
  String get formattedIgst => _formatCurrency(igstAmt);

  /// Shows discount percentage or '-' if empty/zero
  String get formattedDiscount {
    if (discPercent.isEmpty) return '-';
    final d = double.tryParse(discPercent);
    if (d == null || d == 0) return '-';
    return '${_cleanDecimal(discPercent)}%';
  }
}
