// receivables_repository.dart
// Fetches live Receivables / Payables data from `reports/run` (`party_outstanding` & `party_dues`)
// and maps it into the existing CustomerModel / ReceivablesModel shapes so the UI stays unchanged.

import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/receivables/model/customer_model.dart';
import 'package:erp_app/receivables/model/receivables_model.dart';
import 'package:erp_app/scope/repository/scope_repository.dart';

class ReceivablesRepository {
  ReceivablesRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<Map<String, dynamic>> _runReport(
    String report,
    Map<String, dynamic> filters,
  ) async {
    final scope = await ScopeRepository.ids(_api);
    return _api.post(
      ApiUrl.reportsRun,
      {
        'companyId': scope.companyId,
        'fiscalYearId': scope.fiscalYearId,
        'report': report,
        'filters': filters,
      },
      auth: true,
      timeout: const Duration(seconds: 60),
    );
  }

  static List<Map<String, dynamic>> _columns(Map<String, dynamic> res) => [
    for (final c in res['columns'] as List? ?? const [])
      if (c is Map) Map<String, dynamic>.from(c),
  ];

  static List<Map<String, dynamic>> _rows(Map<String, dynamic> res) => [
    for (final r in res['rows'] as List? ?? const [])
      if (r is Map) Map<String, dynamic>.from(r),
  ];

  static String _pickStr(
    Map<String, dynamic> row,
    List<String> keys, [
    String fallbackKey = '',
  ]) {
    for (final k in keys) {
      final v = row[k]?.toString().trim() ?? '';
      if (v.isNotEmpty) return v;
    }
    if (fallbackKey.isNotEmpty) {
      final v = row[fallbackKey]?.toString().trim() ?? '';
      if (v.isNotEmpty) return v;
    }
    return '';
  }

  static double _pickDouble(
    Map<String, dynamic> row,
    List<String> keys, {
    List<Map<String, dynamic>> columns = const [],
    double fallback = 0.0,
  }) {
    for (final k in keys) {
      final v = double.tryParse(row[k]?.toString().trim() ?? '');
      if (v != null) return v;
    }
    for (final c in columns) {
      if (c['type'] == 'money' && c['key'] != null) {
        final v = double.tryParse(
          row[c['key'].toString()]?.toString().trim() ?? '',
        );
        if (v != null) return v;
      }
    }
    return fallback;
  }

  static String _partyIdFromRow(Map<String, dynamic> row) {
    final direct = _pickStr(row, const ['partyId', 'ledgerId', 'lgrId', 'id']);
    if (direct.isNotEmpty) return direct;
    final open = row['open'];
    if (open is Map) {
      final filters = open['filters'];
      if (filters is Map) {
        for (final k in const ['partyId', 'ledgerId', 'partyIds']) {
          final v = filters[k];
          if (v is List && v.isNotEmpty) return v.first.toString();
          if (v != null && v.toString().trim().isNotEmpty) {
            return v.toString().trim();
          }
        }
      }
    }
    return '';
  }

  /// Pending bills (`party_outstanding` + `party_dues`) for Receivables.
  Future<ReceivablesModel> getReceivables({
    String? partyId,
    String partyName = '',
  }) => fetchOutstanding(
    side: 'receivable',
    partyId: partyId,
    partyName: partyName,
  );

  /// Parties for the Receivables dropdown.
  Future<CustomerModel> getParties() => fetchParties(side: 'receivable');

  /// Shared by Receivables (`side: 'receivable'`) and Payables (`side: 'payable'`).
  Future<CustomerModel> fetchParties({required String side}) async {
    final res = await _runReport('party_outstanding', {'side': side});
    final cols = _columns(res);
    final firstKey = cols.isNotEmpty ? cols.first['key']?.toString() ?? '' : '';

    final parties = <CustomerResult>[];
    final seen = <String>{};
    for (final row in _rows(res)) {
      final name = _pickStr(row, const [
        'party',
        'name',
        'customer',
        'vendor',
        'ledger',
        'label',
      ], firstKey);
      if (name.isEmpty) continue;
      final id = _partyIdFromRow(row);
      final key = id.isNotEmpty ? id : name;
      if (!seen.add(key)) continue;
      parties.add(
        CustomerResult(
          lgrId: key,
          name: name,
          closingBalance: _pickDouble(row, const [
            'outstanding',
            'pending',
            'balance',
            'amount',
          ], columns: cols).toString(),
        ),
      );
    }
    parties.sort(
      (a, b) =>
          (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()),
    );
    return CustomerModel(status: '200', message: 'OK', result: parties);
  }

  /// Shared by Receivables (`side: 'receivable'`) and Payables (`side: 'payable'`).
  Future<ReceivablesModel> fetchOutstanding({
    required String side,
    String? partyId,
    String partyName = '',
  }) async {
    final defaultDocType = side == 'payable' ? 'Purchase' : 'Sales';

    if (partyId != null && partyId.isNotEmpty) {
      final dues = await _fetchPartyDues(
        partyId: partyId,
        partyName: partyName,
        defaultType: defaultDocType,
        side: side,
      );
      return ReceivablesModel(status: '200', message: 'OK', result: dues);
    }

    final outRes = await _runReport('party_outstanding', {'side': side});
    final cols = _columns(outRes);
    final firstKey = cols.isNotEmpty ? cols.first['key']?.toString() ?? '' : '';

    // One call for everybody: the report already splits each party into age bands.
    // A party's bills are fetched only when the party is opened.
    final results = <ReceivableResult>[];
    for (final row in _rows(outRes)) {
      final name = _pickStr(row, const [
        'party',
        'name',
        'customer',
        'vendor',
        'ledger',
        'label',
      ], firstKey);
      if (name.isEmpty) continue;
      final id = _partyIdFromRow(row);
      // Signed, as the server sends it: an advance stays a minus.
      final outstanding = _pickDouble(row, const [
        'outstanding',
        'pending',
        'balance',
        'amount',
      ], columns: cols);

      ReceivableResult part(double amount, String days) => ReceivableResult(
        partyId: id,
        partyName: name,
        type: defaultDocType,
        invoiceNo: 'Outstanding',
        invoiceDate: '',
        billAmount: amount,
        pendingAmt: amount,
        dueOn: '',
        dueDays: days,
        unAppliedAmt: 0,
      );

      // Band column → a day count inside the screen's own age filters.
      var banded = 0.0;
      for (final band in _bands.entries) {
        final amount = double.tryParse(row[band.key]?.toString() ?? '') ?? 0;
        if (amount == 0) continue;
        banded += amount;
        results.add(part(amount, band.value));
      }
      // Not yet due, on account and advances: in the total, in no age filter.
      final rest = outstanding - banded;
      if (rest.abs() > 0.00005) results.add(part(rest, ''));
    }

    return ReceivablesModel(status: '200', message: 'OK', result: results);
  }

  /// The bills can end with an "Advance / on account" line that repeats amounts
  /// already listed. It is left out only when the rows then add up to the
  /// server's own balance for the party, and do not with it.
  static List<Map<String, dynamic>> _withoutRepeat(
    Map<String, dynamic> res,
    String side,
  ) {
    final rows = _rows(res);
    final ours = side == 'payable' ? 'We owe them' : 'They owe us';
    double? balance; // positive on this list's side
    for (final k in res['kpis'] as List? ?? const []) {
      if (k is! Map) continue;
      final label = '${k['label']}'.toLowerCase();
      final receive = label.startsWith('to receive');
      if (!receive && !label.startsWith('to pay')) continue;
      final value = double.tryParse('${k['value']}');
      if (value != null) {
        balance = receive == (side != 'payable') ? value : -value;
      }
    }
    if (balance == null) return rows;

    bool adds(List<Map<String, dynamic>> list) {
      var total = 0.0;
      for (final r in list) {
        final direction = r['direction']?.toString() ?? '';
        final amount = double.tryParse('${r['remaining']}') ?? 0;
        total += direction.isNotEmpty && direction != ours ? -amount : amount;
      }
      return (total - balance!).abs() < 0.01;
    }

    if (adds(rows)) return rows;
    final bills = [
      for (final r in rows)
        if (r['kind'] != 'Unapplied') r,
    ];
    return adds(bills) ? bills : rows;
  }

  static const Map<String, String> _bands = {
    'b_le30': '15',
    'b_le60': '45',
    'b_le90': '75',
    'b_le120': '105',
    'b_gt120': '150',
    // Some companies split the last band in two.
    'b_le150': '135',
    'b_gt150': '180',
  };

  Future<List<ReceivableResult>> _fetchPartyDues({
    required String partyId,
    required String partyName,
    required String defaultType,
    required String side,
  }) async {
    final res = await _runReport('party_dues', {'partyId': partyId});
    final cols = _columns(res);
    final firstKey = cols.isNotEmpty ? cols.first['key']?.toString() ?? '' : '';
    final resolvedParty = partyName.isNotEmpty
        ? partyName
        : res['subtitle']?.toString().trim() ?? '';

    final bills = <ReceivableResult>[];
    for (final row in _withoutRepeat(res, side)) {
      final billNo = _pickStr(row, const [
        'billNo',
        'invoiceNo',
        'number',
        'voucherNo',
        'documentNo',
      ], firstKey);
      final rowParty = _pickStr(row, const [
        'party',
        'name',
        'customer',
        'vendor',
      ]);
      final billDate = _pickStr(row, const [
        'docDate',
        'date',
        'invoiceDate',
        'billDate',
        'postingDate',
      ]);
      final dueDate = _pickStr(row, const ['dueDate', 'dueOn']);
      var dueDays = _pickStr(row, const [
        'dueDays',
        'overdueDays',
        'days',
        'ageDays',
      ]);
      if (dueDays.isEmpty && dueDate.isNotEmpty) {
        final parsedDue = DateTime.tryParse(dueDate);
        if (parsedDue != null) {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final dueDay = DateTime(
            parsedDue.year,
            parsedDue.month,
            parsedDue.day,
          );
          dueDays = today.difference(dueDay).inDays.toString();
        }
      }
      // A bill running the other way (an advance, a return) counts against
      // this list, so it carries a minus.
      final direction = row['direction']?.toString() ?? '';
      final ours = side == 'payable' ? 'We owe them' : 'They owe us';
      final sign = direction.isNotEmpty && direction != ours ? -1 : 1;
      final billAmt = _pickDouble(row, const [
        'original',
        'billAmount',
        'amount',
        'total',
        'net',
      ], columns: cols);
      final pending = _pickDouble(
        row,
        const ['remaining', 'pending', 'pendingAmt', 'outstanding', 'balance'],
        columns: cols,
        fallback: billAmt,
      );
      final unapplied = _pickDouble(row, const [
        'unapplied',
        'unAppliedAmt',
        'onAccount',
      ]).abs();

      final open = row['open'];
      final document = open is Map && open['kind'] == 'document' ? open : null;

      bills.add(
        ReceivableResult(
          partyId: partyId,
          partyName: rowParty.isNotEmpty ? rowParty : resolvedParty,
          type:
              _pickStr(row, const [
                'kind',
                'type',
                'voucherType',
              ], '').isNotEmpty
              ? _pickStr(row, const ['kind', 'type', 'voucherType'])
              : defaultType,
          invoiceNo: billNo,
          invoiceDate: billDate,
          billAmount: billAmt != 0 ? billAmt : pending,
          pendingAmt: pending * sign,
          documentType: document?['documentType']?.toString() ?? '',
          documentId: document?['documentId']?.toString() ?? '',
          dueOn: dueDate,
          dueDays: dueDays,
          unAppliedAmt: unapplied,
        ),
      );
    }
    return bills;
  }
}
