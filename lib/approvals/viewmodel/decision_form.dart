// What the user has typed for one document's `decisionInput`. Kept outside the
// widgets so scrolling never loses it.

import 'package:erp_app/approvals/model/decision_input_model.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class DecisionLineFields {
  DecisionLineFields(this.line)
    : approved = TextEditingController(text: line.approved),
      rejected = TextEditingController(text: line.rejected),
      lots = [for (final l in line.lots) TextEditingController(text: l.qty)];

  final DecisionLine line;
  final TextEditingController approved;
  final TextEditingController rejected;
  final List<TextEditingController> lots;

  void dispose() {
    approved.dispose();
    rejected.dispose();
    for (final c in lots) {
      c.dispose();
    }
  }
}

class DecisionForm {
  DecisionForm(this.input)
    : lines = [for (final l in input.lines) DecisionLineFields(l)];

  final DecisionInputModel input;
  final List<DecisionLineFields> lines;
  final Rxn<DecisionBank> bank = Rxn<DecisionBank>();

  /// What to send with Approve, or why it cannot be sent yet.
  ({Map<String, dynamic> extra, String problem}) build() {
    ({Map<String, dynamic> extra, String problem}) no(String problem) =>
        (extra: const {}, problem: problem);

    if (input.isRequisition) {
      final chosen = bank.value;
      if (input.bankRequired && chosen == null) {
        return no('Choose the bank to pay from.');
      }
      return (
        extra: {if (chosen != null) 'payFromBankLedgerId': chosen.id},
        problem: '',
      );
    }

    final count = <Map<String, dynamic>>[];
    for (final f in lines) {
      final line = f.line;
      var approved = f.approved.text.trim();
      final lots = <Map<String, String>>[];
      if (f.lots.isNotEmpty) {
        var total = 0;
        for (var i = 0; i < f.lots.length; i++) {
          final qty = f.lots[i].text.trim();
          final units = _units(qty);
          if (units == null) {
            return no(
              'Enter a quantity for ${line.item}, batch ${line.lots[i].batchNo}.',
            );
          }
          total += units;
          lots.add({'batchNo': line.lots[i].batchNo, 'qty': qty});
        }
        approved = _text(total);
      }
      if (_units(approved) == null) {
        return no('Enter the approved quantity for ${line.item}.');
      }
      final rejected = f.rejected.text.trim();
      if (line.canReject && _units(rejected) == null) {
        return no('Enter the rejected quantity for ${line.item}.');
      }
      count.add({
        'lineId': line.lineId,
        'approved': approved,
        if (line.canReject) 'rejected': rejected,
        if (lots.isNotEmpty) 'lots': lots,
      });
    }
    return (extra: {'grnCount': count}, problem: '');
  }

  void dispose() {
    for (final f in lines) {
      f.dispose();
    }
  }

  /// A quantity in ten-thousandths, so batches add up exactly; null if not a number.
  static int? _units(String text) {
    final m = RegExp(r'^(\d{0,12})(?:\.(\d{0,4}))?$').firstMatch(text);
    if (m == null) return null;
    final whole = m.group(1) ?? '';
    final part = m.group(2) ?? '';
    if (whole.isEmpty && part.isEmpty) return null;
    return int.parse(whole.isEmpty ? '0' : whole) * 10000 +
        int.parse(part.padRight(4, '0'));
  }

  static String _text(int units) => trimQty(
    '${units ~/ 10000}.${(units % 10000).toString().padLeft(4, '0')}',
  );
}
