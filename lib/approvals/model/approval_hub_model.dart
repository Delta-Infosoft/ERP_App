// approval_hub_model.dart

/// One document type on the Approvals tab: what waits for approval and whether the user may approve it.
class ApprovalTypeModel {
  final String code; // IND / PO / SO / GRN / RC
  final int pending;
  final double pendingValue;
  final bool canApprove; // false = "View only"

  ApprovalTypeModel({
    required this.code,
    required this.pending,
    required this.pendingValue,
    required this.canApprove,
  });

  factory ApprovalTypeModel.fromJson(Map<String, dynamic> json) =>
      ApprovalTypeModel(
        code: json['code']?.toString() ?? '',
        pending: int.tryParse(json['pending']?.toString() ?? '') ?? 0,
        pendingValue:
            double.tryParse(json['pendingValue']?.toString() ?? '') ?? 0,
        canApprove: json['canApprove'] == true,
      );
}

class ApprovalHubModel {
  final List<ApprovalTypeModel> types;

  ApprovalHubModel({required this.types});

  int get totalPending => types.fold(0, (s, t) => s + t.pending);
  double get totalValue => types.fold(0, (s, t) => s + t.pendingValue);
  bool get anyViewOnly => types.any((t) => !t.canApprove);

  factory ApprovalHubModel.fromJson(Map<String, dynamic> json) =>
      ApprovalHubModel(
        types: (json['types'] as List? ?? const [])
            .whereType<Map>()
            .map(
              (e) => ApprovalTypeModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList(),
      );
}
