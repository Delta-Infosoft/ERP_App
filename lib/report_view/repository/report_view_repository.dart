// report_view_repository.dart
// Runs a report via `POST /api/mobile/v1/reports/run` and resolves record pickers via `records/find`.

import 'package:erp_app/receivables/repository/receivables_repository.dart';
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
      return ReportRunResponseModel.fromJson(
        _byMonth(switch (report) {
          'party_dues' => _partyDues(json),
          'party_outstanding' => _payableOverdue(json),
          _ => json,
        }),
      );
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

  /// One party's bills can repeat an advance as "Advance / on account". The
  /// repeat is found as on the Receivables screen, and then also taken out of
  /// the figures that counted it.
  static Map<String, dynamic> _partyDues(Map<String, dynamic> json) {
    final kpis = [
      for (final k in json['kpis'] as List? ?? const [])
        if (k is Map) Map<String, dynamic>.from(k),
    ];
    final payable = kpis.any(
      (k) => '${k['label']}'.toLowerCase().startsWith('to pay'),
    );
    final all = [
      for (final r in json['rows'] as List? ?? const [])
        if (r is Map) Map<String, dynamic>.from(r),
    ];
    final kept = ReceivablesRepository.withoutRepeat({
      ...json,
      'rows': all,
    }, payable ? 'payable' : 'receivable');
    if (kept.length == all.length) return json;

    // Only the "Unapplied" lines are ever left out.
    for (final row in all.where((r) => r['kind'] == 'Unapplied')) {
      final amount = double.tryParse('${row['remaining']}') ?? 0;
      final side = '${row['direction']}'.toLowerCase();
      for (final k in kpis) {
        final label = '${k['label']}'.toLowerCase();
        final value = double.tryParse('${k['value']}');
        if (value == null) continue;
        if (label == 'open bills') {
          k['value'] = '${(value - 1).round()}';
        } else if (side.isNotEmpty && label == 'bills $side') {
          k['value'] = (value - amount).toStringAsFixed(4);
        }
      }
    }
    return {...json, 'rows': kept, 'kpis': kpis, 'rowCount': kept.length};
  }

  /// The server sends what is overdue to vendors with the sign reversed. A
  /// negative "Payable overdue" shows that, and then it and the vendors' own
  /// figures are turned round. A server that sends it positive is left alone.
  static Map<String, dynamic> _payableOverdue(Map<String, dynamic> json) {
    double? number(Object? v) => double.tryParse('$v');
    final kpis = json['kpis'] as List? ?? const [];
    bool isOverdue(Object? k) =>
        k is Map && '${k['label']}'.toLowerCase() == 'payable overdue';
    final reversed = kpis.any(
      (k) => isOverdue(k) && (number((k as Map)['value']) ?? 0) < 0,
    );
    if (!reversed) return json;

    Map<String, dynamic> turned(Map map, String key) {
      final value = number(map[key]);
      return {
        ...Map<String, dynamic>.from(map),
        if (value != null && value != 0) key: (-value).toStringAsFixed(4),
      };
    }

    final totals = json['totals'];
    return {
      ...json,
      'kpis': [for (final k in kpis) isOverdue(k) ? turned(k, 'value') : k],
      'rows': [
        for (final r in json['rows'] as List? ?? const [])
          if (r is Map)
            '${r['side']}'.toLowerCase() == 'payable'
                ? turned(r, 'overdue')
                : r,
      ],
      if (totals is Map) 'totals': turned(totals, 'overdue'),
    };
  }

  /// The server can send month names ("Aug 2026") in alphabetical order, in
  /// the rows and in the charts. Lists made up only of months go by date.
  static Map<String, dynamic> _byMonth(Map<String, dynamic> json) {
    List<dynamic>? sorted(Object? list, String key) {
      if (list is! List || list.length < 2) return null;
      final dated = <(int, dynamic)>[];
      for (final item in list) {
        final month = item is Map ? _monthNumber('${item[key]}') : null;
        if (month == null) return null;
        dated.add((month, item));
      }
      dated.sort((a, b) => a.$1.compareTo(b.$1));
      return [for (final d in dated) d.$2];
    }

    final columns = json['columns'];
    final first = columns is List && columns.isNotEmpty ? columns.first : null;
    final rows = first is Map ? sorted(json['rows'], '${first['key']}') : null;
    final charts = json['charts'];
    return {
      ...json,
      'rows': ?rows,
      if (charts is List)
        'charts': [
          for (final c in charts)
            if (c is Map)
              {
                ...Map<String, dynamic>.from(c),
                'points': ?sorted(c['points'], 'x'),
              },
        ],
    };
  }

  /// "Aug 2026" as a number that grows with time, or null for other text.
  static int? _monthNumber(String text) {
    const names = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final m = RegExp(r'^([A-Z][a-z]{2}) (\d{4})$').firstMatch(text.trim());
    final month = m == null ? -1 : names.indexOf(m[1]!);
    return month < 0 ? null : int.parse(m![2]!) * 12 + month;
  }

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

  /// The server's ledger search leaves out customers and suppliers, which are
  /// ledgers too, so a ledger box asks the party search as well.
  Future<({List<EntryRecordModel> records, String message})> findRecords({
    String companyId = '',
    String fiscalYearId = '',
    required String kind,
    String search = '',
    int limit = 20,
  }) async {
    Future<({List<EntryRecordModel> records, String message})> find(
      String kind,
    ) => _find(
      companyId: companyId,
      fiscalYearId: fiscalYearId,
      kind: kind,
      search: search,
      limit: limit,
    );
    if (kind != 'ledger') return find(kind);
    final both = await Future.wait([find('ledger'), find('party')]);
    final records =
        {
          for (final res in both)
            for (final r in res.records) r.id: r,
        }.values.toList()..sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    return (
      records: records,
      message: records.isEmpty ? both.first.message : '',
    );
  }

  Future<({List<EntryRecordModel> records, String message})> _find({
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
  /// needs two letters, so ledgers come from the trial balance, parties from
  /// the outstanding report and items from the stock report. They carry no id;
  /// the picker looks it up.
  static const _listed = {'ledger', 'party', 'customer', 'vendor', 'item'};

  static bool canList(String kind) => _listed.contains(kind);

  Future<List<EntryRecordModel>> allRecords(
    String kind, {
    String companyId = '',
    String fiscalYearId = '',
  }) async {
    final ledger = kind == 'ledger';
    final item = kind == 'item';
    final res = await runReport(
      companyId: companyId,
      fiscalYearId: fiscalYearId,
      report: ledger
          ? 'trial_balance'
          : item
          ? 'stock_position'
          : 'party_outstanding',
      filters: {
        if (item) 'groupBy': 'item',
        if (!ledger && !item)
          'side': switch (kind) {
            'customer' => 'receivable',
            'vendor' => 'payable',
            _ => 'all',
          },
        'top': 500,
      },
    );
    final name = ledger
        ? 'ledger'
        : item
        ? 'item'
        : 'party';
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
