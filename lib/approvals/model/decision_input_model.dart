// What `approvals/get` asks for before Approve (`decisionInput`, guide section 11):
// received quantities for a goods receipt, or the bank for a payment requisition.
// Quantities stay decimal text, as the server sends them.

class DecisionLot {
  final String batchNo;
  final String qty;

  const DecisionLot({required this.batchNo, required this.qty});
}

class DecisionLine {
  final String lineId;
  final String item;
  final String unit;
  final String received;
  final String approved;
  final String rejected;
  final bool canReject;

  /// Batches to count one by one; empty for an ordinary line.
  final List<DecisionLot> lots;

  const DecisionLine({
    required this.lineId,
    required this.item,
    required this.unit,
    required this.received,
    required this.approved,
    required this.rejected,
    required this.canReject,
    required this.lots,
  });

  factory DecisionLine.fromJson(Map<String, dynamic> json) => DecisionLine(
    lineId: json['lineId']?.toString() ?? '',
    item: json['item']?.toString() ?? 'Item',
    unit: json['unit']?.toString() ?? '',
    received: trimQty(json['received']),
    approved: trimQty(json['approved']),
    rejected: trimQty(json['rejected']),
    canReject: json['canReject'] == true,
    lots: [
      for (final l in json['lots'] as List? ?? const [])
        if (l is Map)
          DecisionLot(
            batchNo: l['batchNo']?.toString() ?? '',
            qty: trimQty(l['qty']),
          ),
    ],
  );
}

class DecisionBank {
  final String id;
  final String name;

  const DecisionBank({required this.id, required this.name});

  /// The guide does not show a bank's fields, so the likely names are accepted.
  factory DecisionBank.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final k in keys) {
        final v = json[k]?.toString().trim() ?? '';
        if (v.isNotEmpty) return v;
      }
      return '';
    }

    return DecisionBank(
      id: pick(['ledgerId', 'bankLedgerId', 'id', 'value']),
      name: pick(['name', 'ledgerName', 'label']),
    );
  }
}

class DecisionInputModel {
  final String kind;
  final String note;
  final List<DecisionLine> lines;
  final bool bankRequired;
  final List<DecisionBank> banks;

  const DecisionInputModel({
    required this.kind,
    required this.note,
    required this.lines,
    required this.bankRequired,
    required this.banks,
  });

  bool get isGrnCount => kind == 'grnCount';
  bool get isRequisition => kind == 'requisition';

  /// An unknown kind is decided on the web.
  bool get isKnown => isGrnCount || isRequisition;

  factory DecisionInputModel.fromJson(Map<String, dynamic> json) =>
      DecisionInputModel(
        kind: json['kind']?.toString() ?? '',
        note: json['note']?.toString() ?? '',
        lines: [
          for (final l in json['lines'] as List? ?? const [])
            if (l is Map) DecisionLine.fromJson(Map<String, dynamic>.from(l)),
        ],
        bankRequired: json['bankRequired'] == true,
        banks: [
          for (final b in json['banks'] as List? ?? const [])
            if (b is Map) DecisionBank.fromJson(Map<String, dynamic>.from(b)),
        ].where((b) => b.id.isNotEmpty).toList(),
      );
}

/// "100.0000" → "100", "2.5000" → "2.5".
String trimQty(Object? value) {
  var text = value?.toString().trim() ?? '';
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '');
    text = text.replaceFirst(RegExp(r'\.$'), '');
  }
  return text.isEmpty ? '0' : text;
}
