// approval_document_model.dart
// A document waiting for (or done with) approval: PO, SO, GRN, RC …

enum ApprovalStatus { pending, approved, rejected }

class ApprovalLineModel {
  final String name;
  final String unit;
  final double qty;
  final double rate;

  ApprovalLineModel({
    required this.name,
    required this.unit,
    required this.qty,
    required this.rate,
  });

  double get amount => qty * rate;

  factory ApprovalLineModel.fromJson(Map<String, dynamic> json) =>
      ApprovalLineModel(
        name: json['name']?.toString() ?? '',
        unit: json['unit']?.toString() ?? '',
        qty: double.tryParse(json['qty']?.toString() ?? '') ?? 0,
        rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
      );
}

class ApprovalDocumentModel {
  final String id;
  final String code; // PO / SO / GRN / RC
  final String no;
  final String party;
  final DateTime date;
  final String raisedBy;
  final ApprovalStatus status;
  final String remark;
  final String actedBy;
  final List<ApprovalLineModel> lines;

  ApprovalDocumentModel({
    required this.id,
    required this.code,
    required this.no,
    required this.party,
    required this.date,
    required this.raisedBy,
    required this.status,
    required this.remark,
    required this.actedBy,
    required this.lines,
  });

  double get subTotal => lines.fold(0.0, (s, l) => s + l.amount);
  double get gst => subTotal * 0.18;
  double get grandTotal => subTotal + gst;
  bool get isPending => status == ApprovalStatus.pending;

  ApprovalDocumentModel copyWith({
    ApprovalStatus? status,
    String? remark,
    String? actedBy,
  }) => ApprovalDocumentModel(
    id: id,
    code: code,
    no: no,
    party: party,
    date: date,
    raisedBy: raisedBy,
    status: status ?? this.status,
    remark: remark ?? this.remark,
    actedBy: actedBy ?? this.actedBy,
    lines: lines,
  );

  factory ApprovalDocumentModel.fromJson(
    Map<String, dynamic> json,
  ) => ApprovalDocumentModel(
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
