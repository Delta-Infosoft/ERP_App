// approvals_repository.dart
// Only fetches, approves and rejects approval documents.
// STATIC for now: documents live in memory for the session (as the prototype), and the hub
// totals are worked out from them, so counts change after you approve or reject.
// Replace the bodies with the API calls later.

import 'package:erp_app/approvals/model/approval_document_model.dart';
import 'package:erp_app/approvals/model/approval_hub_model.dart';
import 'package:flutter/foundation.dart';

class ApprovalsRepository {
  /// The user's Approve right per document type (from the rights API later).
  static const Map<String, bool> _canApprove = {
    'PO': true,
    'SO': true,
    'GRN': true,
    'RC': true,
  };

  static List<ApprovalDocumentModel>? _docs;
  static List<ApprovalDocumentModel> get _all => _docs ??= _seed();

  /// A new document raised from an entry form, waiting for approval (newest first).
  static void addPending(Map<String, dynamic> json) {
    _docs = [ApprovalDocumentModel.fromJson(json), ..._all];
  }

  /// Tests only: back to the seeded documents.
  @visibleForTesting
  static void reset() => _docs = null;

  /// Approvals tab: pending count and value per type.
  Future<ApprovalHubModel> getHub() async {
    return ApprovalHubModel(
      types: [
        for (final code in _canApprove.keys)
          ApprovalTypeModel(
            code: code,
            pending: _all.where((d) => d.code == code && d.isPending).length,
            pendingValue: _all
                .where((d) => d.code == code && d.isPending)
                .fold(0.0, (s, d) => s + d.grandTotal),
            canApprove: _canApprove[code] ?? false,
          ),
      ],
    );
  }

  Future<List<ApprovalDocumentModel>> getDocuments(String code) async {
    return _all.where((d) => d.code == code).toList();
  }

  Future<void> approve(List<String> ids) =>
      _set(ids, ApprovalStatus.approved, '');

  Future<void> reject(List<String> ids, String remark) =>
      _set(ids, ApprovalStatus.rejected, remark);

  Future<void> _set(
    List<String> ids,
    ApprovalStatus status,
    String remark,
  ) async {
    _docs = [
      for (final d in _all)
        ids.contains(d.id)
            ? d.copyWith(status: status, remark: remark, actedBy: 'You')
            : d,
    ];
  }

  // ── Static documents, as the prototype seeds them ──

  static const _suppliers = [
    'Sunrise Steel Traders',
    'Gujarat Polymers',
    'Patel Hardware Co.',
    'Mahavir Packaging',
    'Kaveri Electricals',
    'Shakti Castings',
    'Om Copper Wires',
  ];
  static const _customers = [
    'Aadarsh Exotica',
    'Aaditya Poly Pipes',
    'Aagam Palace',
    'AB Esmer & Co.',
    'Rajubhai Gamda',
    'G T Traders',
    'Gurukrupa Pump',
    'Rimco Thermopack',
  ];
  static const _raisers = [
    'Amit Shah',
    'Neha Joshi',
    'Kiran Patel',
    'Vikas Rana',
    'Pooja Desai',
  ];
  static const _items = [
    ['Self priming FH-520 0.5 HP', 'PCS', 4300],
    ['0.50 HP SP 1440 RPM foot mounted motor', 'PCS', 5500],
    ['0.50X10 V4 SP AR sub pump set silver', 'PCS', 6383],
    ['0.50X9 V3 SP CR sub pump set regular', 'PCS', 4867],
    ['0.6 mm golden wire', 'KG', 812],
    ['Cast iron impeller 4"', 'PCS', 1240],
    ['PVC column pipe 1.5"', 'MTR', 186],
  ];

  /// Per type: [pending count]; each type also has one approved and one rejected document.
  static List<ApprovalDocumentModel> _seed() {
    const pendingByType = {'PO': 2, 'SO': 2, 'GRN': 3, 'RC': 2};
    final today = DateTime.now();
    final out = <ApprovalDocumentModel>[];
    var t = 0;
    pendingByType.forEach((code, pending) {
      final parties = code == 'SO' ? _customers : _suppliers;
      final n = pending + 2;
      for (var i = 0; i < n; i++) {
        final seed = t * 17 + i * 7 + 1;
        final status = i < pending
            ? 'Pending'
            : (i == pending ? 'Approved' : 'Rejected');
        final lines = [
          for (var j = 0; j < 1 + seed % 3; j++)
            {
              'name': _items[(seed + j * 3) % _items.length][0],
              'unit': _items[(seed + j * 3) % _items.length][1],
              'qty': 2 + (seed * (j + 3)) % 28,
              'rate': _items[(seed + j * 3) % _items.length][2],
            },
        ];
        out.add(
          ApprovalDocumentModel.fromJson({
            'id': '$code-$i',
            'code': code,
            'no': '$code/26-27/${142 - t * 9 - i * 3}',
            'party': parties[seed % parties.length],
            'date': today.subtract(Duration(days: i * 2)).toIso8601String(),
            'raisedBy': _raisers[seed % _raisers.length],
            'status': status,
            'remark': status == 'Rejected'
                ? 'Rate higher than last purchase'
                : '',
            'actedBy': status == 'Pending' ? '' : 'Suresh Iyer',
            'lines': lines,
          }),
        );
      }
      t++;
    });
    return out;
  }
}
