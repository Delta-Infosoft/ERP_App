// approval_hub_model.dart

/// One document type on the Approvals tab: what waits for approval and whether the user may approve it.
class ApprovalTypeModel {
  final String code; // IND / PO / SO / GRN / RC
  final String entityType; // Server entityType for approvals/list
  final String label;
  final int pending;
  final double pendingValue;
  final bool canApprove; // false = "View only"

  ApprovalTypeModel({
    required this.code,
    String? entityType,
    this.label = '',
    required this.pending,
    required this.pendingValue,
    required this.canApprove,
  }) : entityType = entityType ?? code;

  /// Maps a server entityType (e.g. "PurchaseOrder", "Indent") to the app's short code.
  static String codeForEntity(String entityType) {
    final plain = entityType.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    return switch (plain) {
      'indent' => 'IND',
      'purchaseorder' => 'PO',
      'salesorder' => 'SO',
      'grn' || 'goodsreceipt' || 'goodsreceiptnote' => 'GRN',
      'ratecontract' => 'RC',
      _ => entityType,
    };
  }

  /// Goods receipts and payment requisitions can ask for more than a yes
  /// (quantities, bank), so they are approved from their own screen.
  static bool mayNeedInput(String entityType) =>
      codeForEntity(entityType) == 'GRN' ||
      entityType.toLowerCase().contains('requisition');

  factory ApprovalTypeModel.fromJson(Map<String, dynamic> json) =>
      ApprovalTypeModel(
        code: json['code']?.toString() ?? '',
        entityType: json['entityType']?.toString(),
        label: json['label']?.toString() ?? '',
        pending: int.tryParse(json['pending']?.toString() ?? '') ?? 0,
        pendingValue:
            double.tryParse(json['pendingValue']?.toString() ?? '') ?? 0,
        canApprove: json['canApprove'] == true,
      );
}

class ApprovalHubModel {
  final List<ApprovalTypeModel> types;
  final int? _mineCount;

  ApprovalHubModel({required this.types, int? mineCount})
    : _mineCount = mineCount;

  int get totalPending => _mineCount ?? types.fold(0, (s, t) => s + t.pending);
  double get totalValue => types.fold(0, (s, t) => s + t.pendingValue);
  bool get anyViewOnly => types.any((t) => !t.canApprove);

  factory ApprovalHubModel.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('byType')) {
      return ApprovalHubModel.fromDashboardJson(json);
    }
    return ApprovalHubModel(
      types: (json['types'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => ApprovalTypeModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  /// Parses `POST /api/mobile/v1/approvals/dashboard`.
  factory ApprovalHubModel.fromDashboardJson(Map<String, dynamic> json) {
    final waiting = (json['waitingOnMe'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    final valueByType = <String, double>{};
    final canApproveByType = <String, bool>{};
    for (final item in waiting) {
      final et = item['entityType']?.toString() ?? '';
      final amt = double.tryParse(item['amount']?.toString() ?? '') ?? 0;
      valueByType[et] = (valueByType[et] ?? 0) + amt;
      if (item['waitingOnMe'] == true && item['decideOnWeb'] != true) {
        canApproveByType[et] = true;
      } else {
        canApproveByType.putIfAbsent(et, () => false);
      }
    }

    final counts = json['counts'];
    final mineCount = counts is Map
        ? int.tryParse(counts['mine']?.toString() ?? '')
        : null;

    final types = <ApprovalTypeModel>[];
    for (final raw in json['byType'] as List? ?? const []) {
      if (raw is! Map) continue;
      final t = Map<String, dynamic>.from(raw);
      final entityType = t['entityType']?.toString() ?? '';
      final mine = int.tryParse(t['mine']?.toString() ?? '') ?? 0;
      types.add(
        ApprovalTypeModel(
          code: ApprovalTypeModel.codeForEntity(entityType),
          entityType: entityType,
          label: t['label']?.toString() ?? '',
          pending: mine,
          pendingValue: valueByType[entityType] ?? 0,
          canApprove: canApproveByType[entityType] ?? (mine > 0),
        ),
      );
    }

    return ApprovalHubModel(types: types, mineCount: mineCount);
  }
}
