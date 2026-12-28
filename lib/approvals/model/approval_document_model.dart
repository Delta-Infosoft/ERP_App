// approval_document_model.dart
// A document waiting for (or done with) approval: PO, SO, GRN, RC …

import 'package:intl/intl.dart';

import 'package:erp_app/approvals/model/approval_hub_model.dart';
import 'package:erp_app/approvals/model/decision_input_model.dart';

enum ApprovalStatus { pending, approved, rejected }

class ApprovalLineModel {
  final String name;
  final String unit;
  final double qty;
  final double rate;
  final double? _amount;

  ApprovalLineModel({
    required this.name,
    required this.unit,
    required this.qty,
    required this.rate,
    double? amount,
  }) : _amount = amount;

  double get amount => _amount ?? (qty * rate);

  factory ApprovalLineModel.fromJson(Map<String, dynamic> json) =>
      ApprovalLineModel(
        name: json['name']?.toString() ?? '',
        unit: json['unit']?.toString() ?? '',
        qty: double.tryParse(json['qty']?.toString() ?? '') ?? 0,
        rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
        amount: double.tryParse(json['amount']?.toString() ?? ''),
      );

  /// Parses a generic `details.lines.rows[]` entry from `approvals/get`.
  factory ApprovalLineModel.fromDetailRow(
    Map<String, dynamic> row, {
    List<Map<String, dynamic>> columns = const [],
  }) {
    String pickStr(List<String> keys) {
      for (final k in keys) {
        final v = row[k];
        if (v != null && v.toString().trim().isNotEmpty) {
          return v.toString().trim();
        }
      }
      return '';
    }

    double? pickNum(List<String> keys) {
      for (final k in keys) {
        final v = double.tryParse(row[k]?.toString() ?? '');
        if (v != null) return v;
      }
      return null;
    }

    var name = pickStr(['item', 'itemName', 'product', 'name', 'description']);
    if (name.isEmpty && columns.isNotEmpty) {
      final firstKey = columns.first['key']?.toString() ?? '';
      name = row[firstKey]?.toString() ?? '';
    }

    return ApprovalLineModel(
      name: name.isEmpty ? 'Item' : name,
      unit: pickStr(['unit', 'uom', 'unitName']),
      qty: pickNum(['qty', 'quantity', 'requestedQty', 'approvedQty']) ?? 0,
      rate: pickNum(['rate', 'price', 'unitPrice']) ?? 0,
      // A voucher line has a debit or a credit instead: the side that is filled.
      amount:
          pickNum(['amount', 'total', 'netAmount', 'lineTotal']) ??
          [
            for (final k in ['dr', 'debit', 'cr', 'credit']) pickNum([k]),
          ].whereType<double>().where((v) => v != 0).firstOrNull,
    );
  }
}

class ApprovalFactModel {
  final String label;
  final String value;
  final String? type;
  final bool strong;

  const ApprovalFactModel({
    required this.label,
    required this.value,
    this.type,
    this.strong = false,
  });

  /// The server sends money as "3980.0000" and dates as "2026-12-02".
  static String _shown(String value, String? type) {
    if (type == 'date') {
      final d = DateTime.tryParse(value);
      return d == null ? value : DateFormat('dd MMM yyyy').format(d);
    }
    final number = double.tryParse(value);
    final money = type == 'money' || RegExp(r'^-?\d+\.\d{4}$').hasMatch(value);
    if (number == null || !money) return value;
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: number == number.roundToDouble() ? 0 : 2,
    ).format(number);
  }

  factory ApprovalFactModel.fromJson(Map<String, dynamic> json) =>
      ApprovalFactModel(
        label: json['label']?.toString() ?? '',
        value: _shown(
          json['value']?.toString() ?? '',
          json['type']?.toString(),
        ),
        type: json['type']?.toString(),
        strong: json['strong'] == true,
      );
}

class ApprovalChangeModel {
  final String label;
  final String from;
  final String to;

  const ApprovalChangeModel({
    required this.label,
    required this.from,
    required this.to,
  });

  factory ApprovalChangeModel.fromJson(Map<String, dynamic> json) =>
      ApprovalChangeModel(
        label: json['label']?.toString() ?? '',
        from: json['from']?.toString() ?? '—',
        to: json['to']?.toString() ?? '—',
      );
}

class ApprovalTrailStepModel {
  final int stepNo;
  final String name;
  final String status; // Waiting, Pending, Approved, Rejected, Skipped
  final String waitingOn;
  final String by;
  final DateTime? on;
  final String via;
  final String note;

  const ApprovalTrailStepModel({
    required this.stepNo,
    required this.name,
    required this.status,
    required this.waitingOn,
    required this.by,
    required this.on,
    required this.via,
    required this.note,
  });

  factory ApprovalTrailStepModel.fromJson(Map<String, dynamic> json) =>
      ApprovalTrailStepModel(
        stepNo: int.tryParse(json['stepNo']?.toString() ?? '') ?? 0,
        name: json['name']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        waitingOn: json['waitingOn']?.toString() ?? '',
        by: json['by']?.toString() ?? '',
        on: DateTime.tryParse(json['on']?.toString() ?? ''),
        via: json['via']?.toString() ?? '',
        note: json['note']?.toString() ?? '',
      );
}

/// One past event of an approval (`history` of `approvals/get`).
class ApprovalHistoryModel {
  final String action;
  final String by;
  final DateTime? on;
  final String note;
  final String step;
  final String via;
  final int round;

  const ApprovalHistoryModel({
    required this.action,
    required this.by,
    required this.on,
    required this.note,
    required this.step,
    required this.via,
    required this.round,
  });

  factory ApprovalHistoryModel.fromJson(Map<String, dynamic> json) =>
      ApprovalHistoryModel(
        action: json['action']?.toString() ?? '',
        by: json['by']?.toString() ?? '',
        on: DateTime.tryParse(json['on']?.toString() ?? '')?.toLocal(),
        note: json['note']?.toString() ?? '',
        step: json['step']?.toString() ?? '',
        via: json['via']?.toString() ?? '',
        round: int.tryParse(json['round']?.toString() ?? '') ?? 1,
      );
}

class ApprovalDocumentModel {
  final String id;
  final String code; // PO / SO / GRN / RC / IND
  final String entityType;
  final String entityLabel;
  final String no;
  final String party;
  final DateTime date;
  final String raisedBy;
  final ApprovalStatus status;
  final String remark;
  final String actedBy;
  final List<ApprovalLineModel> lines;
  final double? amount;
  final bool waitingOnMe;
  final bool decideOnWeb;
  final String stepLabel;

  ApprovalDocumentModel({
    required this.id,
    required this.code,
    String? entityType,
    this.entityLabel = '',
    required this.no,
    required this.party,
    required this.date,
    required this.raisedBy,
    required this.status,
    required this.remark,
    required this.actedBy,
    required this.lines,
    this.amount,
    this.waitingOnMe = false,
    this.decideOnWeb = false,
    this.stepLabel = '',
  }) : entityType = entityType ?? code;

  double get subTotal => lines.fold(0.0, (s, l) => s + l.amount);
  double get gst => subTotal * 0.18;
  double get grandTotal => amount ?? (subTotal + gst);
  bool get isPending => status == ApprovalStatus.pending;

  ApprovalDocumentModel copyWith({
    ApprovalStatus? status,
    String? remark,
    String? actedBy,
    List<ApprovalLineModel>? lines,
    double? amount,
    bool? waitingOnMe,
    bool? decideOnWeb,
  }) => ApprovalDocumentModel(
    id: id,
    code: code,
    entityType: entityType,
    entityLabel: entityLabel,
    no: no,
    party: party,
    date: date,
    raisedBy: raisedBy,
    status: status ?? this.status,
    remark: remark ?? this.remark,
    actedBy: actedBy ?? this.actedBy,
    lines: lines ?? this.lines,
    amount: amount ?? this.amount,
    waitingOnMe: waitingOnMe ?? this.waitingOnMe,
    decideOnWeb: decideOnWeb ?? this.decideOnWeb,
    stepLabel: stepLabel,
  );

  factory ApprovalDocumentModel.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('approvalRequestId')) {
      return ApprovalDocumentModel.fromApiItem(json);
    }
    return ApprovalDocumentModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      no: json['no']?.toString() ?? '',
      party: json['party']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      raisedBy: json['raisedBy']?.toString() ?? '',
      status: switch (json['status']) {
        'Approved' => ApprovalStatus.approved,
        'Rejected' => ApprovalStatus.rejected,
        _ => ApprovalStatus.pending,
      },
      remark: json['remark']?.toString() ?? '',
      actedBy: json['actedBy']?.toString() ?? '',
      lines: (json['lines'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => ApprovalLineModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  /// Parses `ApprovalItem` from `approvals/list` and `approvals/get`.
  factory ApprovalDocumentModel.fromApiItem(Map<String, dynamic> json) {
    final entityType = json['entityType']?.toString() ?? '';
    final step = json['step'];
    var stepLabel = '';
    if (step is Map) {
      final no = step['no']?.toString() ?? '';
      final of = step['of']?.toString() ?? '';
      final name = step['name']?.toString() ?? '';
      if (no.isNotEmpty && of.isNotEmpty) {
        stepLabel = 'Step $no of $of${name.isNotEmpty ? ' · $name' : ''}';
      }
    }

    final rawDate =
        json['date']?.toString() ??
        json['postingDate']?.toString() ??
        json['raisedOn']?.toString() ??
        '';
    final party = json['party']?.toString().trim() ?? '';
    final title = json['title']?.toString().trim() ?? '';

    return ApprovalDocumentModel(
      id: json['approvalRequestId']?.toString() ?? '',
      code: ApprovalTypeModel.codeForEntity(entityType),
      entityType: entityType,
      entityLabel: json['entityLabel']?.toString() ?? '',
      no: json['number']?.toString() ?? json['billNo']?.toString() ?? '',
      party: party.isNotEmpty ? party : title,
      date: DateTime.tryParse(rawDate) ?? DateTime.now(),
      raisedBy: json['raisedBy']?.toString() ?? '',
      status: switch (json['status']) {
        'Approved' => ApprovalStatus.approved,
        'Rejected' || 'Cancelled' => ApprovalStatus.rejected,
        _ => ApprovalStatus.pending,
      },
      remark: json['closingNote']?.toString() ?? '',
      actedBy: '',
      lines: const [],
      amount: double.tryParse(json['amount']?.toString() ?? ''),
      waitingOnMe: json['waitingOnMe'] == true,
      decideOnWeb: json['decideOnWeb'] == true,
      stepLabel: stepLabel,
    );
  }
}

class ApprovalDetailModel {
  final ApprovalDocumentModel request;
  final bool canApprove;
  final bool canReject;
  final bool noteRequiredOnReject;
  final String reasonIfNot;
  final List<ApprovalFactModel> headerFacts;
  final List<ApprovalFactModel> totalFacts;
  final List<ApprovalLineModel> lines;
  final List<ApprovalChangeModel> changes;
  final List<ApprovalTrailStepModel> trail;
  final List<ApprovalHistoryModel> history;
  final DecisionInputModel? decisionInput;

  const ApprovalDetailModel({
    required this.request,
    required this.canApprove,
    required this.canReject,
    required this.noteRequiredOnReject,
    required this.reasonIfNot,
    required this.headerFacts,
    required this.totalFacts,
    required this.lines,
    required this.changes,
    required this.trail,
    this.history = const [],
    this.decisionInput,
  });

  factory ApprovalDetailModel.fromJson(Map<String, dynamic> json) {
    final reqMap = json['request'] is Map
        ? Map<String, dynamic>.from(json['request'] as Map)
        : const <String, dynamic>{};
    final actions = json['actions'] is Map
        ? Map<String, dynamic>.from(json['actions'] as Map)
        : const <String, dynamic>{};
    final doc = json['document'] is Map
        ? Map<String, dynamic>.from(json['document'] as Map)
        : const <String, dynamic>{};

    final linesObj = doc['lines'];
    final columns = <Map<String, dynamic>>[];
    final parsedLines = <ApprovalLineModel>[];
    if (linesObj is Map) {
      for (final c in linesObj['columns'] as List? ?? const []) {
        if (c is Map) columns.add(Map<String, dynamic>.from(c));
      }
      for (final r in linesObj['rows'] as List? ?? const []) {
        if (r is Map) {
          parsedLines.add(
            ApprovalLineModel.fromDetailRow(
              Map<String, dynamic>.from(r),
              columns: columns,
            ),
          );
        }
      }
    }

    final req = ApprovalDocumentModel.fromApiItem(reqMap)
        .copyWith(lines: parsedLines);

    return ApprovalDetailModel(
      request: req,
      canApprove: actions['canApprove'] == true,
      canReject: actions['canReject'] == true,
      noteRequiredOnReject: actions['noteRequiredOnReject'] != false,
      reasonIfNot: actions['reasonIfNot']?.toString() ?? '',
      headerFacts: [
        for (final f in doc['header'] as List? ?? const [])
          if (f is Map)
            ApprovalFactModel.fromJson(Map<String, dynamic>.from(f)),
      ],
      totalFacts: [
        for (final f in doc['totals'] as List? ?? const [])
          if (f is Map)
            ApprovalFactModel.fromJson(Map<String, dynamic>.from(f)),
      ],
      lines: parsedLines,
      changes: [
        for (final c in json['changes'] as List? ?? const [])
          if (c is Map)
            ApprovalChangeModel.fromJson(Map<String, dynamic>.from(c)),
      ],
      trail: [
        for (final t in json['trail'] as List? ?? const [])
          if (t is Map)
            ApprovalTrailStepModel.fromJson(Map<String, dynamic>.from(t)),
      ],
      history: [
        for (final h in json['history'] as List? ?? const [])
          if (h is Map)
            ApprovalHistoryModel.fromJson(Map<String, dynamic>.from(h)),
      ],
      decisionInput: json['decisionInput'] is Map
          ? DecisionInputModel.fromJson(
              Map<String, dynamic>.from(json['decisionInput'] as Map),
            )
          : null,
    );
  }
}

class ApprovalDecideResult {
  final String approvalRequestId;
  final String status;
  final bool finished;
  final String message;
  final String warning;

  const ApprovalDecideResult({
    required this.approvalRequestId,
    required this.status,
    required this.finished,
    required this.message,
    required this.warning,
  });

  factory ApprovalDecideResult.fromJson(Map<String, dynamic> json) =>
      ApprovalDecideResult(
        approvalRequestId: json['approvalRequestId']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        finished: json['finished'] == true,
        message: json['message']?.toString() ?? '',
        warning: json['warning']?.toString() ?? '',
      );
}
