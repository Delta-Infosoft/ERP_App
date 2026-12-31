// approvals_repository.dart
// Fetches, approves, rejects and prints approval documents via the live approvals API.

import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/approvals/model/approval_document_model.dart';
import 'package:erp_app/approvals/model/approval_hub_model.dart';
import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:flutter/foundation.dart';

class ApprovalsRepository {
  ApprovalsRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  /// The company chosen in the app (without one, the server answers for all).
  Map<String, dynamic> get _company => {
    if (PrefConfig.companyId.isNotEmpty) 'companyId': PrefConfig.companyId,
  };

  /// Kept as a no-op so static EntryRepository compiles without modification.
  static void addPending(Map<String, dynamic> json) {}

  /// Tests only.
  @visibleForTesting
  static void reset() {}

  /// Approvals tab: pending counts and waiting items from `approvals/dashboard`.
  Future<ApprovalHubModel> getHub() async {
    // Just after sign-in no company is chosen yet, and without one the server
    // counts the approvals of every company.
    if (PrefConfig.isLoggedIn && PrefConfig.companyId.isEmpty) {
      await ScopeRepository.ids(_api);
    }
    final json = await _api.post(
      ApiUrl.approvalsDashboard,
      _company,
      auth: true,
    );
    // The dashboard lists only some of the waiting documents, so amounts added
    // from it fall short. The rest are read from the "mine" list.
    final counts = json['counts'];
    final mine = counts is Map ? int.tryParse('${counts['mine']}') ?? 0 : 0;
    final listed = (json['waitingOnMe'] as List?)?.length ?? 0;
    if (mine > listed) {
      try {
        final all = await _allPages('mine', ''); // every type
        return ApprovalHubModel.fromDashboardJson({
          ...json,
          'waitingOnMe': all,
        });
      } on ApiException {
        // The counts still stand; only the amounts stay partial.
      }
    }
    return ApprovalHubModel.fromDashboardJson(json);
  }

  /// Fetches "Waiting on me" (`mine`) and "Approved / Rejected" (`history`) for
  /// an entity type. History can be many pages, so the waiting ones are handed to
  /// [onWaiting] as soon as they arrive.
  Future<List<ApprovalDocumentModel>> getDocuments(
    String entityType, {
    void Function(List<ApprovalDocumentModel> waiting)? onWaiting,
  }) async {
    final seen = <String>{};
    final out = <ApprovalDocumentModel>[];
    void add(List<dynamic> res) {
      for (final raw in res) {
        if (raw is! Map) continue;
        final doc = ApprovalDocumentModel.fromApiItem(
          Map<String, dynamic>.from(raw),
        );
        if (doc.id.isNotEmpty && seen.add(doc.id)) out.add(doc);
      }
    }

    final mine = await _allPages('mine', entityType);
    add(mine);
    onWaiting?.call(List.of(out));
    final waiting = {
      for (final raw in mine.whereType<Map>()) _documentKey(raw),
    };
    add(_latestPerDocument(await _allPages('history', entityType), waiting));
    return out;
  }

  /// The document a request is for. Numbers repeat between types and companies.
  static String _documentKey(Map raw) =>
      '${raw['entityType']}|${raw['number'] ?? ''}|${raw['company']}';

  /// A document sent for approval again has a new request beside the old one.
  /// It is listed once: as waiting if it waits, else as its newest request.
  List<dynamic> _latestPerDocument(List<dynamic> history, Set<String> waiting) {
    String raised(Map raw) => '${raw['raisedOn'] ?? ''}';

    final newest = <String, String>{};
    for (final raw in history.whereType<Map>()) {
      final id = _documentKey(raw);
      if (raised(raw).compareTo(newest[id] ?? '') > 0) newest[id] = raised(raw);
    }
    return [
      for (final raw in history.whereType<Map>())
        // Without a number two documents cannot be told apart: keep both.
        if ('${raw['number'] ?? ''}'.isEmpty ||
            (!waiting.contains(_documentKey(raw)) &&
                raised(raw) == (newest[_documentKey(raw)] ?? '')))
          raw,
    ];
  }

  /// Every page of one view (100 at a time, at most 10 pages).
  Future<List<dynamic>> _allPages(String view, String entityType) async {
    final items = <dynamic>[];
    String? cursor;
    for (var page = 0; page < 10; page++) {
      final res = await _api.post(ApiUrl.approvalsList, {
        'view': view,
        ..._company,
        if (entityType.isNotEmpty) 'entityType': entityType,
        'limit': 100,
        'cursor': ?cursor,
      }, auth: true);
      items.addAll(res['items'] as List? ?? const []);
      cursor = res['nextCursor']?.toString();
      if (cursor == null || cursor.isEmpty || cursor == 'null') break;
    }
    return items;
  }

  /// Full detail, line items, trail and action rights for one approval request.
  Future<ApprovalDetailModel> getDetail(String approvalRequestId) async {
    final json = await _api.post(ApiUrl.approvalsGet, {
      'approvalRequestId': approvalRequestId,
    }, auth: true);
    return ApprovalDetailModel.fromJson(json);
  }

  Future<ApprovalDecideResult> approve(
    List<String> ids, {
    Map<String, dynamic>? extra,
  }) => _decide(ids, 'Approve', '', extra: extra);

  Future<ApprovalDecideResult> reject(List<String> ids, String remark) =>
      _decide(ids, 'Reject', remark);

  Future<ApprovalDecideResult> _decide(
    List<String> ids,
    String decision,
    String remark, {
    Map<String, dynamic>? extra,
  }) async {
    if (ids.length == 1) {
      final json = await _api.post(ApiUrl.approvalsDecide, {
        'approvalRequestId': ids.first,
        'decision': decision,
        if (remark.isNotEmpty) 'note': remark,
        ...?extra,
      }, auth: true);
      return ApprovalDecideResult.fromJson(json);
    }

    final json = await _api.post(ApiUrl.approvalsDecideBatch, {
      'approvalRequestIds': ids,
      'decision': decision,
      if (remark.isNotEmpty) 'note': remark,
    }, auth: true);
    final decided = int.tryParse(json['decided']?.toString() ?? '') ?? 0;
    final failed = int.tryParse(json['failed']?.toString() ?? '') ?? 0;
    final verb = decision == 'Approve' ? 'approved' : 'rejected';
    final msg = failed > 0
        ? '$decided $verb, $failed failed'
        : '$decided document${decided == 1 ? '' : 's'} $verb';
    return ApprovalDecideResult(
      approvalRequestId: '',
      status: decision,
      finished: failed == 0,
      message: msg,
      warning: '',
    );
  }

  /// Fetches printable HTML (or metadata) for an approval request.
  /// The document as a PDF. A server that cannot make one gives [html] instead.
  Future<({Uint8List? pdf, String html})> printDocument(
    String approvalRequestId,
  ) async {
    Map<String, String> body(String format) => {
      'approvalRequestId': approvalRequestId,
      'format': format,
    };
    try {
      final pdf = await _api.postFile(ApiUrl.approvalsPrint, body('pdf'));
      return (pdf: pdf, html: '');
    } on ApiException catch (e) {
      if (e.status != 503) rethrow;
      final answer = await _api.post(
        ApiUrl.approvalsPrint,
        body('html'),
        auth: true,
      );
      return (pdf: null, html: '${answer['html'] ?? ''}');
    }
  }
}
