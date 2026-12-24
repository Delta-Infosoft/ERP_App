// ledger_repository.dart
// The statement of one account (Bank and Cash ledger screens), from `reports/run`
// (`ledger_statement`), in the rows the Denim screens read.

import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/common/model/lgr_report_model.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:intl/intl.dart';

class LedgerRepository {
  LedgerRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  /// The most rows the server allows in one reply.
  static const int _maxRows = 500;

  /// The first row is the "Opening Balance". Dates are dd-MMM-yyyy.
  Future<List<LgrReportModel>> fetchLgrReport({
    required String fromDt,
    required String toDt,
    required String lgrId,
    String lgrName = '',
    String branchName = '',
    String divisionId = '',
    String showPDF = '',
    void Function(String?)? onCombineRptPath,
  }) async {
    onCombineRptPath?.call('');
    final scope = await ScopeRepository.ids(_api);
    final ids = {
      'companyId': scope.companyId,
      'fiscalYearId': scope.fiscalYearId,
    };
    final res = await _statement(
      ids,
      lgrId.isNotEmpty ? lgrId : await _findId(ids, lgrName),
      DateTime.parse('${_apiDate(fromDt)}T00:00:00Z'),
      DateTime.parse('${_apiDate(toDt)}T00:00:00Z'),
    );
    if (res['truncated'] == true) {
      AppToast.show(
        'Some entries could not be loaded. Choose a shorter period.',
        kind: ToastKind.bad,
      );
    }

    final rows = [
      for (final r in res['rows'] as List? ?? const [])
        if (r is Map && (r['voucherNo'] ?? '').toString().isNotEmpty) r,
    ];

    return [
      _opening(res, rows),
      for (final r in rows)
        LgrReportModel(
          transactionDt: _date(r['date']),
          transactionTypeName: _text(r['type']),
          transactionNo: _text(r['voucherNo']),
          lgrName: _text(r['particulars']),
          narration: _text(r['narration']),
          drAmt: _amount(r['debit']),
          crAmt: _amount(r['credit']),
          transactionId: r['open'] is Map
              ? _text((r['open'] as Map)['documentId'])
              : '',
          documentType: r['open'] is Map
              ? _text((r['open'] as Map)['documentType'])
              : '',
        ),
    ];
  }

  /// One statement reply holds a limited number of entries, so a longer one is
  /// asked for again as two halves of the period and joined. The first half
  /// keeps the opening figure.
  Future<Map<String, dynamic>> _statement(
    Map<String, String> ids,
    String ledgerId,
    DateTime from,
    DateTime to,
  ) async {
    String day(DateTime d) => d.toIso8601String().substring(0, 10);
    final res = await _api.post(
      ApiUrl.reportsRun,
      {
        ...ids,
        'report': 'ledger_statement',
        'filters': {
          'ledgerId': ledgerId,
          'fromDate': day(from),
          'toDate': day(to),
          'top': _maxRows,
        },
      },
      auth: true,
      timeout: const Duration(seconds: 60),
    );
    final days = to.difference(from).inDays;
    if (res['truncated'] != true || days < 1) return res;

    final middle = from.add(Duration(days: days ~/ 2));
    final first = await _statement(ids, ledgerId, from, middle);
    final second = await _statement(
      ids,
      ledgerId,
      middle.add(const Duration(days: 1)),
      to,
    );
    return {
      ...first,
      'rows': [...?first['rows'] as List?, ...?second['rows'] as List?],
      'truncated': first['truncated'] == true || second['truncated'] == true,
    };
  }

  /// The server's opening figure; without one, the first entry's running
  /// balance with that entry taken back out.
  static LgrReportModel _opening(
    Map<String, dynamic> res,
    List<Map<dynamic, dynamic>> rows,
  ) {
    var balance = 0.0; // debit positive
    Map<dynamic, dynamic>? figure;
    for (final k in res['kpis'] as List? ?? const []) {
      if (k is Map && _text(k['label']).toLowerCase().contains('opening')) {
        figure = k;
      }
    }
    if (figure != null) {
      balance = _number(figure['value']);
      if (_text(figure['suffix']) == 'Cr') balance = -balance;
    } else if (rows.isNotEmpty) {
      final first = rows.first;
      final after = _number(first['balance']);
      balance =
          (_text(first['balanceSide']) == 'Cr' ? -after : after) -
          _number(first['debit']) +
          _number(first['credit']);
    }
    return LgrReportModel(
      transactionTypeName: 'Opening Balance',
      lgrName: 'Opening Balance',
      drAmt: (balance > 0 ? balance : 0).toStringAsFixed(2),
      crAmt: (balance < 0 ? -balance : 0).toStringAsFixed(2),
    );
  }

  /// Trial balance gives names only, so the id is looked up by the exact name.
  Future<String> _findId(Map<String, String> ids, String name) async {
    final json = await _api.post(ApiUrl.recordsFind, {
      ...ids,
      'kind': 'ledger',
      'search': name.trim(),
      'limit': 50,
    }, auth: true);
    for (final r in json['records'] as List? ?? const []) {
      // Capitals count: two accounts can differ by nothing else.
      if (r is Map && _text(r['name']).trim() == name.trim()) {
        return _text(r['id']);
      }
    }
    // The search leaves some accounts out; the Balance Sheet's ledger list
    // carries the same ids.
    final sheet = await _api.post(
      ApiUrl.reportsRun,
      {
        ...ids,
        'report': 'balance_sheet',
        'filters': {'detail': 'ledgers'},
      },
      auth: true,
      timeout: const Duration(seconds: 60),
    );
    for (final r in sheet['rows'] as List? ?? const []) {
      if (r is! Map || _text(r['name']).trim() != name.trim()) continue;
      final open = r['open'];
      final filters = open is Map ? open['filters'] : null;
      final id = filters is Map ? _text(filters['ledgerId']) : '';
      if (id.isNotEmpty) return id;
    }
    throw ApiException('Could not find the account "$name".');
  }

  static String _text(Object? value) => value?.toString() ?? '';

  static double _number(Object? value) => double.tryParse(_text(value)) ?? 0;

  static String _amount(Object? value) => _number(value).toStringAsFixed(2);

  /// The form the screens format ("dd-MM-yyyy HH:mm:ss").
  static String _date(Object? value) {
    final d = DateTime.tryParse(_text(value));
    return d == null
        ? _text(value)
        : DateFormat('dd-MM-yyyy HH:mm:ss').format(d);
  }

  static String _apiDate(String ddMmmYyyy) {
    // The screens send the month in capitals ("01-DEC-2026").
    final parts = ddMmmYyyy.split('-');
    if (parts.length != 3 || parts[1].length < 3) return ddMmmYyyy;
    final month =
        parts[1][0].toUpperCase() + parts[1].substring(1).toLowerCase();
    return DateFormat(
      'yyyy-MM-dd',
    ).format(DateFormat('dd-MMM-yyyy').parse('${parts[0]}-$month-${parts[2]}'));
  }
}
