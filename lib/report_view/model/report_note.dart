// report_note.dart
// The server's report notes, said shortly. Only these three are shown; the
// long wording asks for work that can only be done in the web ERP.

import 'package:erp_app/common/utils/amount_format.dart';

class ReportNote {
  final String text;

  /// The figures are incomplete or do not agree.
  final bool warning;

  const ReportNote(this.text, {this.warning = false});

  static final RegExp _missing = RegExp(
    r'(\d+) ledgers? with a balance (is|are) not on the sheet',
    caseSensitive: false,
  );
  static final RegExp _opening = RegExp(
    r'opening balances do not tally.*?differ by ₹\s*([\d,.]+)',
    caseSensitive: false,
  );
  static final RegExp _stock = RegExp(
    r'stock is not in these monthly figures',
    caseSensitive: false,
  );

  /// Null for a note that is not shown.
  static ReportNote? from(String raw) {
    final missing = _missing.firstMatch(raw);
    if (missing != null) {
      final count = missing[1]!;
      final ledgers = count == '1' ? 'ledger is' : 'ledgers are';
      return ReportNote(
        'Balance sheet is incomplete: $count $ledgers not included.',
        warning: true,
      );
    }
    final opening = _opening.firstMatch(raw);
    final amount = double.tryParse(opening?[1]?.replaceAll(',', '') ?? '');
    if (amount != null) {
      return ReportNote(
        'Opening balances differ by ${AmountFormat.short(amount)}.',
        warning: true,
      );
    }
    if (_stock.hasMatch(raw)) {
      return const ReportNote("Monthly figures don't include stock.");
    }
    return null;
  }
}
