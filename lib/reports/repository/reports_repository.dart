// reports_repository.dart
// Fetches the live report list (`reports/list`) and builds live analytics (`start/home` & `reports/run`).

import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/dashboard/repository/dashboard_repository.dart';
import 'package:erp_app/reports/model/analytics_model.dart';
import 'package:erp_app/reports/model/report_group_model.dart';
import 'package:intl/intl.dart';

class ReportsRepository {
  ReportsRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  String _companyId = '';
  String _fiscalYearId = '';
  String _finYearName = '';
  DateTime? _fyStart;
  DateTime? _fyEnd;
  List<Map<String, dynamic>> _tiles = const [];

  String get companyId => _companyId;
  String get fiscalYearId => _fiscalYearId;

  Future<void> _ensureScope() async {
    if (_companyId.isNotEmpty && _fiscalYearId.isNotEmpty) return;
    final json = await ScopeRepository.bootstrap(_api);
    final comp = json['company'];
    final fy = json['financialYear'];
    final menu = json['menu'];

    if (comp is Map) _companyId = comp['companyId']?.toString() ?? '';
    if (fy is Map) {
      _fiscalYearId = fy['fiscalYearId']?.toString() ?? '';
      _finYearName = fy['name']?.toString() ?? '';
      _fyStart = DateTime.tryParse(fy['startDate']?.toString() ?? '');
      _fyEnd = DateTime.tryParse(fy['endDate']?.toString() ?? '');
    }
    final home = menu is Map ? menu['home'] : null;
    final rawTiles = home is Map ? home['tiles'] as List? : null;
    _tiles = [
      for (final t in rawTiles ?? const [])
        if (t is Map) Map<String, dynamic>.from(t),
    ];
  }

  /// Fetches reports from `POST /api/mobile/v1/reports/list` and groups them by `group`.
  Future<List<ReportGroupModel>> getReportGroups() async {
    await _ensureScope();
    final json = await _api.post(ApiUrl.reportsList, {
      'companyId': _companyId,
      'fiscalYearId': _fiscalYearId,
    }, auth: true);

    final grouped = <String, List<ReportItemModel>>{};
    for (final raw in json['reports'] as List? ?? const []) {
      if (raw is! Map) continue;
      final item = ReportItemModel.fromApiJson(Map<String, dynamic>.from(raw));
      final grp = item.group.isNotEmpty ? item.group : 'REPORTS';
      grouped.putIfAbsent(grp, () => []).add(item);
    }

    return [
      for (final entry in grouped.entries)
        ReportGroupModel(
          title: entry.key,
          locked: entry.value.every((r) => !r.access),
          items: entry.value,
        ),
    ];
  }

  /// Fetches live analytics KPIs and monthly sales trend from `start/home` (and optional top parties).
  Future<AnalyticsModel> getAnalytics({
    required DateTime from,
    required DateTime to,
    List<ReportGroupModel>? existingGroups,
  }) async {
    await _ensureScope();

    String? findTileKey(String match) {
      for (final t in _tiles) {
        final k = (t['key']?.toString() ?? '').toLowerCase();
        final l = (t['label']?.toString() ?? '').toLowerCase();
        final mapped = DashboardRepository.moduleKey(k, l);
        if (mapped == match) return t['key']?.toString();
      }
      return null;
    }

    final salesKey = findTileKey('sales');
    final receiptsKey = findTileKey('receipt');
    final receivableKey = findTileKey('receivables');
    final payableKey = findTileKey('payables');
    final keys = [
      if (salesKey != null) salesKey,
      if (receiptsKey != null) receiptsKey,
      if (receivableKey != null) receivableKey,
      if (payableKey != null) payableKey,
    ];

    final figures = <String, double>{};
    if (keys.isNotEmpty) {
      try {
        final res = await _api.post(ApiUrl.home, {
          'companyId': _companyId,
          'fiscalYearId': _fiscalYearId,
          'fromDate': _ymd(from),
          'toDate': _ymd(to),
          'keys': keys,
        }, auth: true);
        for (final f in res['figures'] as List? ?? const []) {
          if (f is! Map) continue;
          final v = double.tryParse(f['value']?.toString() ?? '');
          if (v != null) figures['${f['key']}'] = v;
        }
      } on ApiException {
        // Leave figures empty if home call fails; analytics still shows safely.
      }
    }

    double? prevSales;
    if (salesKey != null) {
      try {
        final prevFrom = DateTime(from.year, from.month - 1);
        final prevTo = DateTime(from.year, from.month, 0);
        final res = await _api.post(ApiUrl.home, {
          'companyId': _companyId,
          'fiscalYearId': _fiscalYearId,
          'fromDate': _ymd(prevFrom),
          'toDate': _ymd(prevTo),
          'keys': [salesKey],
        }, auth: true);
        final first = (res['figures'] as List?)?.firstOrNull;
        if (first is Map) {
          prevSales = double.tryParse(first['value']?.toString() ?? '');
        }
      } on ApiException {
        prevSales = null;
      }
    }

    final kpis = <AnalyticsKpiModel>[];
    if (salesKey != null && figures.containsKey(salesKey)) {
      final now = figures[salesKey]!;
      final pct = (prevSales != null && prevSales > 0)
          ? (now - prevSales) / prevSales * 100
          : null;
      kpis.add(
        AnalyticsKpiModel(
          label: 'Net sales',
          amount: now,
          text: '—',
          delta: pct == null
              ? 'Selected period'
              : '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(1)}%',
          trend: pct == null || pct == 0
              ? KpiTrend.flat
              : (pct > 0 ? KpiTrend.up : KpiTrend.down),
        ),
      );
    }
    if (receiptsKey != null && figures.containsKey(receiptsKey)) {
      kpis.add(
        AnalyticsKpiModel(
          label: 'Collections',
          amount: figures[receiptsKey]!,
          text: '—',
          delta: 'Receipts',
          trend: KpiTrend.flat,
        ),
      );
    }
    if (receivableKey != null && figures.containsKey(receivableKey)) {
      kpis.add(
        AnalyticsKpiModel(
          label: 'Receivables',
          amount: figures[receivableKey]!,
          text: '—',
          delta: 'Closing balance',
          trend: KpiTrend.flat,
        ),
      );
    }
    if (payableKey != null && figures.containsKey(payableKey)) {
      kpis.add(
        AnalyticsKpiModel(
          label: 'Payables',
          amount: figures[payableKey]!,
          text: '—',
          delta: 'Closing balance',
          trend: KpiTrend.flat,
        ),
      );
    }

    // Monthly sales trend across the financial year (up to current month).
    final trend = <TrendPointModel>[];
    if (salesKey != null) {
      final fyStart =
          _fyStart ??
          DateTime(from.month >= 4 ? from.year : from.year - 1, 4, 1);
      final fyEnd = _fyEnd ?? DateTime(fyStart.year + 1, 3, 31);
      final now = DateTime.now();
      final months = <DateTime>[];
      var cur = DateTime(fyStart.year, fyStart.month, 1);
      while (!cur.isAfter(fyEnd) && months.length < 12) {
        months.add(cur);
        cur = DateTime(cur.year, cur.month + 1, 1);
      }

      final pastMonths = [
        for (final m in months)
          if (!m.isAfter(DateTime(now.year, now.month, 1))) m,
      ];

      final valuesByMonth = <String, double?>{};
      await Future.wait([
        for (final m in pastMonths)
          _api
              .post(ApiUrl.home, {
                'companyId': _companyId,
                'fiscalYearId': _fiscalYearId,
                'fromDate': _ymd(m),
                'toDate': _ymd(DateTime(m.year, m.month + 1, 0)),
                'keys': [salesKey],
              }, auth: true)
              .then((ans) {
                final first = (ans['figures'] as List?)?.firstOrNull;
                if (first is Map) {
                  valuesByMonth[_ymd(m)] = double.tryParse(
                    first['value']?.toString() ?? '',
                  );
                }
              })
              .catchError((_) {}),
      ]);

      for (final m in months) {
        final key = _ymd(m);
        trend.add(
          TrendPointModel(
            label: DateFormat('MMM').format(m),
            value: valuesByMonth[key],
          ),
        );
      }
    }

    // Top parties if `party_outstanding` is available in reports/list.
    final top = <ShareModel>[];
    final hasOutstanding = (existingGroups ?? const []).any(
      (g) => g.items.any((r) => r.id == 'party_outstanding' && r.access),
    );
    if (hasOutstanding) {
      try {
        final res = await _api.post(
          ApiUrl.reportsRun,
          {
            'companyId': _companyId,
            'fiscalYearId': _fiscalYearId,
            'report': 'party_outstanding',
            'filters': {'side': 'receivable'},
          },
          auth: true,
          timeout: const Duration(seconds: 60),
        );
        final rows = (res['rows'] as List? ?? const [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        final parsed = <({String name, double val})>[];
        for (final r in rows) {
          final name = (r['party'] ?? r['name'] ?? r['ledger'] ?? '')
              .toString()
              .trim();
          final val =
              double.tryParse(
                (r['outstanding'] ?? r['amount'] ?? r['balance'] ?? '')
                    .toString(),
              )?.abs() ??
              0;
          if (name.isNotEmpty && val > 0) {
            parsed.add((name: name, val: val));
          }
        }
        parsed.sort((a, b) => b.val.compareTo(a.val));
        final top5 = parsed.take(5).toList();
        final maxVal = top5.isNotEmpty ? top5.first.val : 0.0;
        for (final p in top5) {
          top.add(
            ShareModel(
              name: p.name,
              value: p.val,
              percent: maxVal > 0 ? ((p.val / maxVal) * 100).round() : 0,
            ),
          );
        }
      } on ApiException {
        // Optional section; ignore if report cannot run.
      }
    }

    return AnalyticsModel(
      kpis: kpis,
      trendTitle: 'Sales trend',
      finYear: _finYearName,
      trend: trend,
      topTitle: 'Top receivables',
      top: top,
      splitTitle: '',
      split: const [],
    );
  }

  static String _ymd(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
