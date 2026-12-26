// dashboard_repository.dart
// Only fetches and parses dashboard data:
// "bootstrap" (company, year, what this user may see) then "home" (the figures).

import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/dashboard/model/dashboard_model.dart';
import 'package:erp_app/reports/model/analytics_model.dart';
import 'package:flutter/foundation.dart';

class DashboardRepository {
  DashboardRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  static const String _needsUpdate =
      "Your company's ERP needs an update before the app can be used. "
      'Please contact Delta Infosoft.';

  /// The server asks for a few figures at a time.
  static const int _perCall = 4;

  BootstrapModel? _start;

  /// The company, year and choices of the last Home load.
  BootstrapModel? get start => _start;

  /// [problem] is the server's words for a figure it could not give.
  Future<({DashboardModel data, String problem})> getDashboard({
    required DateTime from,
    required DateTime to,
    bool reload = true,
  }) async {
    final start = reload || _start == null ? await _bootstrap() : _start!;
    final keys = [for (final t in start.tiles) t.key];
    final answers = await Future.wait([
      for (var i = 0; i < keys.length; i += _perCall)
        _api.post(ApiUrl.home, {
          'companyId': start.companyId,
          'fiscalYearId': start.fiscalYearId,
          'fromDate': _date(from),
          'toDate': _date(to),
          'keys': keys.skip(i).take(_perCall).toList(),
        }, auth: true),
    ]);
    final figures = <String, HomeFigureModel>{
      for (final answer in answers)
        for (final f in answer['figures'] as List? ?? const [])
          if (f is Map)
            '${f['key']}': HomeFigureModel.fromJson(
              Map<String, dynamic>.from(f),
            ),
    };

    final hero = <ModuleAmountModel>[];
    final overview = <ModuleAmountModel>[];
    var problem = '';
    for (final tile in start.tiles) {
      final figure = figures[tile.key];
      if (figure == null) continue;
      if (figure.error.isNotEmpty) problem = figure.error;
      final value = figure.value;
      // These cards show money only; a tile without an amount is left out
      // rather than shown as ₹0.
      if (value == null || (figure.type != 'money' && figure.type.isNotEmpty)) {
        continue;
      }
      final key = moduleKey(tile.key, tile.label);
      // A credit balance of cash or bank is money owed: show it as minus.
      final minus =
          (key == 'bank' || key == 'cash') &&
          figure.suffix == 'Cr' &&
          value > 0;
      final item = ModuleAmountModel(
        key: key,
        amount: minus ? -value : value,
        delta: [
          figure.suffix,
          figure.note,
        ].where((t) => t.isNotEmpty).join(' · '),
      );
      (tile.group == 'balances' ? hero : overview).add(item);
    }

    // Analytics card: this month's sales against the month before.
    HomeTileModel? salesTile;
    for (final t in start.tiles) {
      if (moduleKey(t.key, t.label) == 'sales') salesTile = t;
    }
    final sales = figures[salesTile?.key];

    // The month before, and the profit of both months, asked for together.
    final monthStart = DateTime(from.year, from.month - 1);
    final monthEnd = DateTime(from.year, from.month, 0);
    final (before, profit, profitBefore) = await (
      salesTile == null || sales?.value == null
          ? Future<HomeFigureModel?>.value()
          : _monthBefore(start, salesTile.key, from),
      _grossProfit(start, from, to),
      _grossProfit(start, monthStart, monthEnd),
    ).wait;

    return (
      data: DashboardModel(
        hero: hero,
        overview: overview,
        pendingApprovals: 0,
        pendingAmount: 0,
        approvals: const [],
        entries: [
          for (final e in start.entries)
            if (docCode(e.type) != null)
              HomeEntryModel(code: docCode(e.type)!, canCreate: e.allowed),
        ],
        analyticsKpis: [
          salesKpi(sales, before),
          _monthKpi('Gross profit', profit, profitBefore),
        ],
        reportsText: [
          '${start.reportCount} reports available',
          if (start.role.isNotEmpty) ' for ${start.role}',
          if (start.companyName.isNotEmpty) ' in ${start.companyName}',
          ' · sales trend, top customers and more',
        ].join(),
      ),
      problem: problem,
    );
  }

  /// Sales of the month before [from]; null when the server cannot give it.
  Future<HomeFigureModel?> _monthBefore(
    BootstrapModel start,
    String key,
    DateTime from,
  ) async {
    try {
      final answer = await _api.post(ApiUrl.home, {
        'companyId': start.companyId,
        'fiscalYearId': start.fiscalYearId,
        'fromDate': _date(DateTime(from.year, from.month - 1)),
        'toDate': _date(DateTime(from.year, from.month, 0)),
        'keys': [key],
      }, auth: true);
      final first = (answer['figures'] as List?)?.firstOrNull;
      if (first is! Map) return null;
      return HomeFigureModel.fromJson(Map<String, dynamic>.from(first));
    } on ApiException {
      // Only the percentage is lost; the rest of Home still shows.
      return null;
    }
  }

  /// Home has no profit figure, so it is read from the profit and loss report.
  /// Null when this user may not run it or the server cannot give it.
  Future<double?> _grossProfit(
    BootstrapModel start,
    DateTime from,
    DateTime to,
  ) async {
    try {
      final answer = await _api.post(ApiUrl.reportsRun, {
        'companyId': start.companyId,
        'fiscalYearId': start.fiscalYearId,
        'report': 'profit_and_loss',
        'filters': {'fromDate': _date(from), 'toDate': _date(to)},
      }, auth: true);
      for (final k in answer['kpis'] as List? ?? const []) {
        if (k is! Map) continue;
        final label = _plain('${k['label']}');
        if (!label.startsWith('gross')) continue;
        final value = double.tryParse('${k['value']}');
        if (value == null) return null;
        // A "Gross loss" is money lost: show it as minus.
        return label.contains('loss') ? -value.abs() : value;
      }
      return null;
    } on ApiException {
      return null;
    }
  }

  /// Sales before GST, with the amount including GST under it. A server that
  /// sends no amount before GST leaves the one figure it has, unqualified.
  static AnalyticsKpiModel salesKpi(
    HomeFigureModel? now,
    HomeFigureModel? before, {
    String noChange = '—',
  }) {
    final total = now?.value;
    final taxable = now?.taxable;
    if (total == null || taxable == null) {
      return _monthKpi('Net sales', total, before?.value, noChange: noChange);
    }
    return _monthKpi(
      'Net sales (before GST)',
      taxable,
      before?.taxable,
      noChange: noChange,
      note: '${AmountFormat.short(total)} with GST',
    );
  }

  static AnalyticsKpiModel _monthKpi(
    String label,
    double? now,
    double? before, {
    String noChange = '—',
    String note = '',
  }) {
    // A percentage needs something to compare with.
    final change = now == null || before == null || before <= 0
        ? null
        : (now - before) / before * 100;
    return AnalyticsKpiModel(
      label: label,
      amount: now,
      text: '—',
      note: note,
      delta: change == null
          ? noChange
          : '${change < 0 ? '' : '+'}${change.toStringAsFixed(1)}%',
      trend: change == null || change == 0
          ? KpiTrend.flat
          : change > 0
          ? KpiTrend.up
          : KpiTrend.down,
    );
  }

  Future<BootstrapModel> _bootstrap() async {
    final Map<String, dynamic> json;
    try {
      json = await ScopeRepository.bootstrap(_api);
    } on ApiException catch (e) {
      if (e.status == 404) throw const ApiException(_needsUpdate);
      rethrow;
    }
    final start = BootstrapModel.fromJson(json);
    if (kDebugMode) {
      debugPrint(
        'Home tiles: ${[for (final t in start.tiles) '${t.key} (${t.label}, ${t.group})']}\n'
        'Entries: ${[for (final e in start.entries) e.type]}',
      );
    }
    return _start = start;
  }

  static String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _plain(String text) =>
      text.toLowerCase().replaceAll(RegExp('[^a-z]'), '');

  /// The app's module for a server tile (icon, colours, screen). Unknown tiles
  /// keep the server's label.
  static String moduleKey(String key, String label) {
    for (final text in [_plain(key), _plain(label)]) {
      if (text.contains('receivable')) return 'receivables';
      if (text.contains('payable')) return 'payables';
      if (text.contains('salesorder')) return 'so';
      if (text.contains('purchaseorder')) continue;
      if (text.contains('creditnote')) return 'credit';
      if (text.contains('debitnote')) return 'debit';
      if (text.contains('sale')) return 'sales';
      if (text.contains('purchase')) return 'purchase';
      if (text.contains('receipt') && !text.contains('goods')) return 'receipt';
      if (text.contains('payment')) return 'payment';
      if (text.contains('bank')) return 'bank';
      if (text.contains('cash')) return 'cash';
    }
    return label.isEmpty ? key : label;
  }

  /// The app's code for a server document type; null when the app has no form for it.
  static String? docCode(String type) => switch (_plain(type)) {
    'indent' => 'IND',
    'purchaseorder' => 'PO',
    'salesorder' => 'SO',
    'grn' || 'goodsreceipt' || 'goodsreceiptnote' => 'GRN',
    'ratecontract' => 'RC',
    _ => null,
  };
}
