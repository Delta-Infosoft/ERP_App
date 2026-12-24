// report_view_repository.dart
// Runs a report via `POST /api/mobile/v1/reports/run` and resolves record pickers via `records/find`.

import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/entry/model/entry_form_field_model.dart';
import 'package:erp_app/report_view/model/report_view_model.dart';
import 'package:erp_app/reports/model/report_group_model.dart';

class ReportViewRepository {
  ReportViewRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  String _companyId = '';
  String _fiscalYearId = '';

  Future<({String companyId, String fiscalYearId})> _ensureScope(
    String companyId,
    String fiscalYearId,
  ) async {
    if (companyId.isNotEmpty && fiscalYearId.isNotEmpty) {
      _companyId = companyId;
      _fiscalYearId = fiscalYearId;
      return (companyId: companyId, fiscalYearId: fiscalYearId);
    }
    if (_companyId.isNotEmpty && _fiscalYearId.isNotEmpty) {
      return (companyId: _companyId, fiscalYearId: _fiscalYearId);
    }
    final json = await ScopeRepository.bootstrap(_api);
    final comp = json['company'];
    final fy = json['financialYear'];
    if (comp is Map) _companyId = comp['companyId']?.toString() ?? '';
    if (fy is Map) _fiscalYearId = fy['fiscalYearId']?.toString() ?? '';
    return (companyId: _companyId, fiscalYearId: _fiscalYearId);
  }

  Future<ReportRunResponseModel> runReport({
    String companyId = '',
    String fiscalYearId = '',
    required String report,
    Map<String, dynamic>? filters,
  }) async {
    final scope = await _ensureScope(companyId, fiscalYearId);
    Future<ReportRunResponseModel> run(Map<String, dynamic>? filters) async {
      final json = await _api.post(
        ApiUrl.reportsRun,
        {
          'companyId': scope.companyId,
          'fiscalYearId': scope.fiscalYearId,
          'report': report,
          if (filters != null && filters.isNotEmpty) 'filters': filters,
        },
        auth: true,
        timeout: const Duration(seconds: 60),
      );
      return ReportRunResponseModel.fromJson(json);
    }

    final first = await run(filters);
    if (!first.truncated) return first;
    // A chosen "Top 10" is meant to be short. The usual 200 is only the
    // server's (or the preset's) default, so the rest is asked for.
    final top = int.tryParse('${filters?['top'] ?? ''}');
    if (top != null && (top < 200 || top >= _maxRows)) return first;
    ReportRunResponseModel full;
    try {
      full = await run({...?filters, 'top': _maxRows});
    } on ApiException {
      return first;
    }
    // The Day Book can still be cut short over a long period: join its halves.
    if (full.truncated && report == 'day_book') {
      final from = DateTime.tryParse('${filters?['fromDate']}T00:00:00Z');
      final to = DateTime.tryParse('${filters?['toDate']}T00:00:00Z');
      if (from != null && to != null) {
        await _fill(full, run, {...?filters, 'top': _maxRows}, from, to);
      }
    }
    return full;
  }

  static const int _maxRows = 500;

  /// Replaces [whole]'s rows with those of the two halves of its period. Its
  /// figures and totals already cover the whole period, so they stay.
  Future<void> _fill(
    ReportRunResponseModel whole,
    Future<ReportRunResponseModel> Function(Map<String, dynamic>?) run,
    Map<String, dynamic> filters,
    DateTime from,
    DateTime to,
  ) async {
    final days = to.difference(from).inDays;
    if (days < 1) return;
    String day(DateTime d) => d.toIso8601String().substring(0, 10);
    final middle = from.add(Duration(days: days ~/ 2));
    final rows = <List<Map<String, dynamic>>>[];
    for (final (start, end) in [
      (from, middle),
      (middle.add(const Duration(days: 1)), to),
    ]) {
      final part = await run({
        ...filters,
        'fromDate': day(start),
        'toDate': day(end),
      });
      if (part.truncated) await _fill(part, run, filters, start, end);
      rows.add(part.rows);
    }
    // Join in the order the server sends: newest first, or oldest first.
    final dates = whole.columns.where((c) => c.type == 'date');
    final key = dates.isEmpty ? 'date' : dates.first.key;
    final newestFirst =
        whole.rows.length > 1 &&
        '${whole.rows.first[key]}'.compareTo('${whole.rows.last[key]}') > 0;
    whole.rows
      ..clear()
      ..addAll([
        for (final part in newestFirst ? rows.reversed : rows) ...part,
      ]);
  }

  Future<ReportItemModel?> getReportMetadata({
    String companyId = '',
    String fiscalYearId = '',
    required String report,
  }) async {
    final scope = await _ensureScope(companyId, fiscalYearId);
    final json = await _api.post(ApiUrl.reportsList, {
      'companyId': scope.companyId,
      'fiscalYearId': scope.fiscalYearId,
    }, auth: true);
    for (final raw in json['reports'] as List? ?? const []) {
      if (raw is! Map) continue;
      if (raw['report']?.toString() == report) {
        return ReportItemModel.fromApiJson(Map<String, dynamic>.from(raw));
      }
    }
    return null;
  }

  Future<({List<EntryRecordModel> records, String message})> findRecords({
    String companyId = '',
    String fiscalYearId = '',
    required String kind,
    String search = '',
    int limit = 20,
  }) async {
    final scope = await _ensureScope(companyId, fiscalYearId);
    final json = await _api.post(ApiUrl.recordsFind, {
      'companyId': scope.companyId,
      'fiscalYearId': scope.fiscalYearId,
      'kind': kind,
      'search': search,
      'limit': limit,
    }, auth: true);
    return (
      records: [
        for (final r in json['records'] as List? ?? const [])
          if (r is Map) EntryRecordModel.fromJson(Map<String, dynamic>.from(r)),
      ],
      message: json['message']?.toString() ?? '',
    );
  }

  /// The choices a search list shows before anything is typed. The record search
  /// needs two letters, so ledgers come from the trial balance and parties from
  /// the outstanding report. They carry no id; the picker looks it up.
  static const _listed = {'ledger', 'party', 'customer', 'vendor'};

  static bool canList(String kind) => _listed.contains(kind);

  Future<List<EntryRecordModel>> allRecords(
    String kind, {
    String companyId = '',
    String fiscalYearId = '',
  }) async {
    final ledger = kind == 'ledger';
    final res = await runReport(
      companyId: companyId,
      fiscalYearId: fiscalYearId,
      report: ledger ? 'trial_balance' : 'party_outstanding',
      filters: {
        if (!ledger)
          'side': switch (kind) {
            'customer' => 'receivable',
            'vendor' => 'payable',
            _ => 'all',
          },
        'top': 500,
      },
    );
    final name = ledger ? 'ledger' : 'party';
    final found = <String, String>{
      for (final row in res.rows)
        if ('${row[name] ?? ''}'.trim().isNotEmpty)
          '${row[name]}'.trim(): '${row['group'] ?? ''}',
    };
    return [
      for (final e in found.entries)
        EntryRecordModel(id: '', name: e.key, detail: e.value),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }
}
