// sales_register_repository.dart
// Fetches live Sales tabs from `reports/run` (`sales_analysis`),
// mapping the responses into the existing Sales models so SalesDetailScreen stays unchanged.

import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/sales/model/sales_bill_model.dart';
import 'package:erp_app/sales/model/sales_lgr_grp_model.dart';
import 'package:erp_app/sales/model/sales_lgr_model.dart';
import 'package:erp_app/sales/model/sales_register_model.dart';
import 'package:erp_app/sales/model/sales_stock_category_model.dart';
import 'package:erp_app/sales/model/sales_stock_group_model.dart';
import 'package:erp_app/sales/model/sales_stock_item_model.dart';
import 'package:erp_app/sales/model/sales_voucher_type_model.dart';
import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:intl/intl.dart';

class SalesRegisterRepository {
  /// Purchase reads the same report shape, so it passes its own report and
  /// bill type here.
  SalesRegisterRepository({
    ApiClient? api,
    this.report = 'sales_analysis',
    this.billType = 'SalesInvoice',
    this.voucherGroup = 'voucherType',
    this.partyFilter = true,
  }) : _api = api ?? ApiClient();

  final ApiClient _api;
  final String report;
  final String billType;

  /// What the Voucher Type tab groups by (notes use their numbering series).
  final String voucherGroup;

  /// False for reports that cannot be asked about one party (receipts and
  /// payments). Parties are then known, and picked, by name.
  final bool partyFilter;

  bool get _payable =>
      const ['PurchaseBill', 'DebitNote', 'CashPayment'].contains(billType);

  static String _toApiDate(String ddMmmYyyy) {
    final s = ddMmmYyyy.trim();
    if (RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(s)) return s.substring(0, 10);
    for (final fmt in const ['dd-MMM-yyyy', 'dd-MM-yyyy', 'M/d/yyyy']) {
      try {
        final d = DateFormat(fmt).parseStrict(s);
        return DateFormat('yyyy-MM-dd').format(d);
      } catch (_) {}
    }
    final d = DateTime.tryParse(s);
    return d != null ? DateFormat('yyyy-MM-dd').format(d) : s;
  }

  Future<Map<String, dynamic>> _runSalesAnalysis({
    required String fromDt,
    required String toDt,
    required Map<String, dynamic> filters,
  }) async {
    final scope = await ScopeRepository.ids(_api);
    final res = await _api.post(
      ApiUrl.reportsRun,
      {
        'companyId': scope.companyId,
        'fiscalYearId': scope.fiscalYearId,
        'report': report,
        'filters': {
          'fromDate': _toApiDate(fromDt),
          'toDate': _toApiDate(toDt),
          'top': _maxRows,
          ...filters,
        },
      },
      auth: true,
      timeout: const Duration(seconds: 60),
    );
    // One reply holds a limited number of bills, so a longer list is asked for
    // again as two halves of the period and joined, newest first as the server
    // sends it. Grouped totals cannot be joined this way.
    if (res['truncated'] == true && filters['view'] == 'documents') {
      final from = DateTime.parse('${_toApiDate(fromDt)}T00:00:00Z');
      final to = DateTime.parse('${_toApiDate(toDt)}T00:00:00Z');
      final days = to.difference(from).inDays;
      if (days >= 1) {
        String day(DateTime d) => d.toIso8601String().substring(0, 10);
        final middle = from.add(Duration(days: days ~/ 2));
        final older = await _runSalesAnalysis(
          fromDt: day(from),
          toDt: day(middle),
          filters: filters,
        );
        final newer = await _runSalesAnalysis(
          fromDt: day(middle.add(const Duration(days: 1))),
          toDt: day(to),
          filters: filters,
        );
        return {
          ...res,
          'rows': [...?newer['rows'] as List?, ...?older['rows'] as List?],
          'truncated': false,
        };
      }
    }
    if (res['truncated'] == true) {
      AppToast.show(
        'Some rows could not be loaded. '
        'Choose a shorter period.',
        kind: ToastKind.bad,
      );
    }
    return res;
  }

  /// The server sends 25 rows unless asked; this is the most it allows.
  static const int _maxRows = 500;

  // ── Drill-down by voucher type or ledger group ──
  // The report cannot filter by either, so the rows are picked here and checked
  // against the server's own bill count. A list that does not add up is never shown.

  static const _cannotMatch = ApiException(
    'The bills of this choice could not be matched exactly. Please check on the web.',
  );

  static String _label(Map<String, dynamic> row) =>
      _pickStr(row, const ['label', 'name']);

  static int _count(Map<String, dynamic> row) =>
      int.tryParse(row['count']?.toString() ?? '') ?? 0;

  static String _plain(String text) =>
      text.toLowerCase().replaceAll(RegExp('[^a-z]'), '');

  static String _partyId(Map<String, dynamic> row) {
    final id = _pickStr(row, const [
      'partyId',
      'customerId',
      'vendorId',
      'ledgerId',
    ]);
    return id.isNotEmpty
        ? id
        : _filterIdFromOpen(row, const [
            'partyIds',
            'customerId',
            'vendorId',
            'ledgerId',
          ]);
  }

  /// The customers / vendors (rows of the party report) under one ledger group.
  Future<List<Map<String, dynamic>>> _partiesInGroup({
    required String fromDt,
    required String toDt,
    required String group,
  }) async {
    final answers = await Future.wait([
      for (final by in const ['party', 'partyGroup'])
        _runSalesAnalysis(fromDt: fromDt, toDt: toDt, filters: {'groupBy': by}),
    ]);
    final parties = _rows(answers[0]);
    final groups = _rows(answers[1]);
    if (groups.length == 1 && _label(groups.first) == group) return parties;

    // Outstanding lists each party with its group: one call for most of them.
    final known = <String, String>{};
    try {
      final scope = await ScopeRepository.ids(_api);
      final res = await _api.post(
        ApiUrl.reportsRun,
        {
          'companyId': scope.companyId,
          'fiscalYearId': scope.fiscalYearId,
          'report': 'party_outstanding',
          'filters': {
            'side': _payable ? 'payable' : 'receivable',
            'top': _maxRows,
          },
        },
        auth: true,
        timeout: const Duration(seconds: 60),
      );
      for (final row in _rows(res)) {
        known['${row['party']}'] = '${row['group']}';
      }
    } on ApiException {
      // No right to that report: each party is asked for below.
    }

    // The rest (nothing outstanding) are asked one by one, four at a time.
    final unknown = [
      for (final p in parties)
        if (partyFilter &&
            !known.containsKey(_label(p)) &&
            _partyId(p).isNotEmpty)
          p,
    ];
    for (var i = 0; i < unknown.length; i += 4) {
      await Future.wait([
        for (final p in unknown.skip(i).take(4))
          () async {
            final res = await _runSalesAnalysis(
              fromDt: fromDt,
              toDt: toDt,
              filters: {
                'groupBy': 'partyGroup',
                'partyIds': [_partyId(p)],
              },
            );
            final rows = _rows(res);
            if (rows.length == 1) known[_label(p)] = _label(rows.first);
          }(),
      ]);
    }

    final found = [
      for (final p in parties)
        if (known[_label(p)] == group) p,
    ];
    final expected = groups.where((g) => _label(g) == group);
    if (expected.isEmpty ||
        found.fold(0, (n, p) => n + _count(p)) != _count(expected.first)) {
      throw _cannotMatch;
    }
    return found;
  }

  Future<List<Map<String, dynamic>>> _voucherTypes(
    String fromDt,
    String toDt,
  ) async => _rows(
    await _runSalesAnalysis(
      fromDt: fromDt,
      toDt: toDt,
      filters: {'groupBy': voucherGroup},
    ),
  );

  /// The bills (rows of the documents view) of one voucher type. [whole] is false
  /// when the rows are only one party's, so there is no count to check against.
  List<Map<String, dynamic>> _billsOfType(
    List<Map<String, dynamic>> bills, {
    required List<Map<String, dynamic>> types,
    required String type,
    bool whole = true,
  }) {
    if (types.length == 1 && _label(types.first) == type) return bills;

    final found = bills.where((row) {
      final open = row['open'];
      if (voucherGroup == 'series') return '${row['series']}' == type;
      // Expenses open as purchase bills; only their number tells them apart.
      final kind = '${row['docNo']}'.startsWith('EXP')
          ? 'expense'
          : _plain(open is Map ? '${open['documentType']}' : '');
      return kind == _plain(type);
    }).toList();
    final expected = types.where((t) => _label(t) == type);
    if (whole && (expected.isEmpty || found.length != _count(expected.first))) {
      throw _cannotMatch;
    }
    return found;
  }

  /// Exact sum of decimal texts (four places), for one party's bills.
  static String _sum(Iterable<Map<String, dynamic>> rows, String key) {
    var units = 0;
    for (final r in rows) {
      units += ((double.tryParse('${r[key]}') ?? 0) * 10000).round();
    }
    return (units / 10000).toStringAsFixed(4);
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

  static String _pickNumStr(
    Map<String, dynamic> row,
    List<String> keys, {
    List<Map<String, dynamic>> columns = const [],
    bool preferLastMoney = false,
  }) {
    for (final k in keys) {
      final raw = row[k]?.toString().trim() ?? '';
      if (raw.isNotEmpty && double.tryParse(raw) != null) return raw;
    }
    final moneyKeys = [
      for (final c in columns)
        if (c['type'] == 'money' && c['key'] != null) c['key'].toString(),
    ];
    final ordered = preferLastMoney ? moneyKeys.reversed : moneyKeys;
    for (final k in ordered) {
      final raw = row[k]?.toString().trim() ?? '';
      if (raw.isNotEmpty && double.tryParse(raw) != null) return raw;
    }
    return '0';
  }

  static ({String taxable, String net}) _pickAmounts(
    Map<String, dynamic> row,
    List<Map<String, dynamic>> columns,
  ) {
    final moneyCols = [
      for (final c in columns)
        if (c['type'] == 'money' && c['key'] != null) c['key'].toString(),
    ];
    var taxable = _pickNumStr(row, const [
      'taxable',
      'taxableValue',
      'taxableAmount',
      'amountWithoutTax',
      'baseAmount',
      'amt',
    ]);
    var net = _pickNumStr(row, const [
      'net',
      'netAmount',
      'grandTotal',
      'total',
      'totalAmount',
      'withTax',
      'amountWithTax',
      'sales',
      'amount',
      'value',
    ]);

    if (taxable == '0' && moneyCols.isNotEmpty) {
      for (final k in moneyCols) {
        final l = k.toLowerCase();
        if (l.contains('taxable') || l.contains('base')) {
          final v = row[k]?.toString().trim() ?? '';
          if (v.isNotEmpty && double.tryParse(v) != null) {
            taxable = v;
            break;
          }
        }
      }
    }
    if (net == '0' && moneyCols.isNotEmpty) {
      for (final k in moneyCols) {
        final l = k.toLowerCase();
        if (l.contains('total') ||
            l.contains('net') ||
            l.contains('gross') ||
            l.contains('amount') ||
            l.contains('sales')) {
          final v = row[k]?.toString().trim() ?? '';
          if (v.isNotEmpty && double.tryParse(v) != null) {
            net = v;
            break;
          }
        }
      }
      if (net == '0') {
        net = _pickNumStr(
          row,
          const [],
          columns: columns,
          preferLastMoney: true,
        );
      }
    }
    if (taxable == '0' && net != '0') taxable = net;
    if (net == '0' && taxable != '0') net = taxable;
    return (taxable: taxable, net: net);
  }

  static String _normalizePeriod(String raw, String type) {
    final s = raw.trim();
    if (s.isEmpty) return s;
    final lower = type.toLowerCase();
    if (lower == 'day') {
      final d = DateTime.tryParse(s);
      if (d != null) return DateFormat('dd-MMM-yyyy').format(d);
      for (final fmt in const ['dd-MM-yyyy', 'dd/MM/yyyy', 'dd MMM yyyy']) {
        try {
          return DateFormat('dd-MMM-yyyy')
              .format(DateFormat(fmt).parseStrict(s));
        } catch (_) {}
      }
      return s;
    }
    // Month: normalize into "MMMM-yyyy" (e.g. "December-2026") for sorting & _getShortMonth
    final ym = RegExp(r'^(\d{4})-(\d{1,2})$').firstMatch(s);
    if (ym != null) {
      final y = int.parse(ym.group(1)!);
      final m = int.parse(ym.group(2)!);
      return DateFormat('MMMM-yyyy').format(DateTime(y, m));
    }
    for (final fmt in const [
      'MMMM-yyyy',
      'MMMM yyyy',
      'MMM-yyyy',
      'MMM yyyy',
    ]) {
      try {
        return DateFormat('MMMM-yyyy').format(DateFormat(fmt).parseStrict(s));
      } catch (_) {}
    }
    final d = DateTime.tryParse(s);
    if (d != null) return DateFormat('MMMM-yyyy').format(d);
    return s;
  }

  static String _filterIdFromOpen(Map<String, dynamic> row, List<String> keys) {
    final open = row['open'];
    if (open is! Map) return '';
    final filters = open['filters'];
    if (filters is! Map) return '';
    for (final k in keys) {
      final v = filters[k];
      if (v is List && v.isNotEmpty) return v.first.toString();
      if (v != null && v.toString().trim().isNotEmpty) {
        return v.toString().trim();
      }
    }
    return '';
  }

  Future<List<SalesRegisterModel>> fetchSalesRegister({
    required String fromDt,
    required String toDt,
    required String type,
  }) async {
    final groupBy = switch (type.toLowerCase()) {
      'day' => 'day',
      'quarter' => 'quarter',
      _ => 'month',
    };
    final res = await _runSalesAnalysis(
      fromDt: fromDt,
      toDt: toDt,
      filters: {'groupBy': groupBy},
    );
    final cols = _columns(res);
    final firstKey = cols.isNotEmpty ? cols.first['key']?.toString() ?? '' : '';

    return [
      for (final row in _rows(res))
        () {
          final rawPeriod = _pickStr(row, const [
            'month',
            'period',
            'date',
            'day',
            'label',
            'name',
          ], firstKey);
          final amts = _pickAmounts(row, cols);
          return SalesRegisterModel(
            month: _normalizePeriod(rawPeriod, type),
            amount: amts.taxable,
            grandTotalAmt: amts.net,
          );
        }(),
    ];
  }

  Future<List<SalesBillModel>> fetchBillData({
    required String fromDt,
    required String toDt,
    String? lgrId,
    String? lgrGrpId,
    String? voucherTypeId,
  }) async {
    final ids = (lgrId ?? '')
        .split(partyFilter ? ',' : '\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final res = await _runSalesAnalysis(
      fromDt: fromDt,
      toDt: toDt,
      filters: {
        'view': 'documents',
        'order': 'date',
        if (ids.isNotEmpty && partyFilter) 'partyIds': ids,
      },
    );
    final cols = _columns(res);
    final firstKey = cols.isNotEmpty ? cols.first['key']?.toString() ?? '' : '';
    var rows = _rows(res);
    if (ids.isNotEmpty && !partyFilter) {
      rows = rows.where((r) => ids.contains('${r['party']}')).toList();
    }
    if ((lgrGrpId ?? '').isNotEmpty) {
      final parties = await _partiesInGroup(
        fromDt: fromDt,
        toDt: toDt,
        group: lgrGrpId!,
      );
      final names = {for (final p in parties) _label(p)};
      rows = rows.where((r) => names.contains('${r['party']}')).toList();
      if (ids.isEmpty &&
          rows.length != parties.fold(0, (n, p) => n + _count(p))) {
        throw _cannotMatch;
      }
    }
    if ((voucherTypeId ?? '').isNotEmpty) {
      rows = _billsOfType(
        rows,
        types: await _voucherTypes(fromDt, toDt),
        type: voucherTypeId!,
        whole: ids.isEmpty && (lgrGrpId ?? '').isEmpty,
      );
    }
    final bills = <SalesBillModel>[];
    for (final row in rows) {
      final open = row['open'] is Map
          ? Map<String, dynamic>.from(row['open'] as Map)
          : const <String, dynamic>{};
      final docId = _pickStr(row, const [
        'documentId',
        'id',
        'transactionId',
      ], '');
      final resolvedId = docId.isNotEmpty
          ? docId
          : (open['documentId']?.toString() ?? '');
      final docType =
          open['documentType']?.toString() ??
          row['documentType']?.toString() ??
          billType;
      final partyName = _pickStr(row, const [
        'party',
        'customer',
        'vendor',
        'supplier',
        'title',
        'ledger',
        'lgrName',
        'name',
      ], firstKey);
      final partyId = _pickStr(row, const [
        'partyId',
        'customerId',
        'vendorId',
        'ledgerId',
        'lgrId',
      ]);
      final amts = _pickAmounts(row, cols);

      bills.add(
        SalesBillModel(
          lgrName: partyName,
          lgrCode: partyId,
          salesAccount: _pickStr(row, const [
            'series',
            'account',
            'voucherType',
          ]),
          transactionDt: _pickStr(row, const [
            'date',
            'docDate',
            'transactionDate',
            'postingDate',
          ]),
          transactionTypeName: _pickStr(row, const [
            'voucherType',
            'documentType',
            'type',
          ]),
          voucherNo: _pickStr(row, const [
            'number',
            'docNo',
            'voucherNo',
            'documentNo',
            'billNo',
          ]),
          taxableValue: amts.taxable,
          netAmt: amts.net,
          rptPath: '',
          transactionId: resolvedId,
          documentType: docType,
        ),
      );
    }
    return bills;
  }

  Future<List<SalesLgrModel>> fetchLedgerData({
    required String fromDt,
    required String toDt,
    String? lgrGrpId,
    String? voucherTypeId,
  }) async {
    final res = await _runSalesAnalysis(
      fromDt: fromDt,
      toDt: toDt,
      filters: {'groupBy': 'party'},
    );
    final cols = _columns(res);
    final firstKey = cols.isNotEmpty ? cols.first['key']?.toString() ?? '' : '';

    var rows = _rows(res);
    if ((lgrGrpId ?? '').isNotEmpty) {
      rows = await _partiesInGroup(
        fromDt: fromDt,
        toDt: toDt,
        group: lgrGrpId!,
      );
    } else if ((voucherTypeId ?? '').isNotEmpty) {
      final types = await _voucherTypes(fromDt, toDt);
      // With one type, every party's total already is that type's total.
      if (types.length != 1 || _label(types.first) != voucherTypeId) {
        final documents = await _runSalesAnalysis(
          fromDt: fromDt,
          toDt: toDt,
          filters: {'view': 'documents', 'order': 'date'},
        );
        final bills = _billsOfType(
          _rows(documents),
          types: types,
          type: voucherTypeId!,
        );
        // Each party's total for this type only.
        rows = [
          for (final party in rows)
            if (bills.any((b) => '${b['party']}' == _label(party)))
              {
                ...party,
                for (final key in [
                  for (final c in _columns(documents))
                    if (c['type'] == 'money') '${c['key']}',
                ])
                  key: _sum(
                    bills.where((b) => '${b['party']}' == _label(party)),
                    key,
                  ),
              },
        ];
      }
    }

    return [
      for (final row in rows)
        () {
          final name = _pickStr(row, const [
            'party',
            'customer',
            'vendor',
            'supplier',
            'ledger',
            'name',
            'label',
          ], firstKey);
          final id =
              _pickStr(row, const [
                'partyId',
                'customerId',
                'vendorId',
                'ledgerId',
                'id',
              ]).isNotEmpty
              ? _pickStr(row, const [
                  'partyId',
                  'customerId',
                  'vendorId',
                  'ledgerId',
                  'id',
                ])
              : _filterIdFromOpen(row, const [
                  'partyIds',
                  'customerId',
                  'vendorId',
                  'ledgerId',
                ]);
          final amts = _pickAmounts(row, cols);
          return SalesLgrModel(
            lgrName: name,
            lgrCode: id.isNotEmpty && partyFilter ? id : name,
            salesAccount: '',
            transactionDt: '',
            transactionTypeName: '',
            taxableValue: amts.taxable,
            netAmt: amts.net,
            lgrGrpId: lgrGrpId,
          );
        }(),
    ];
  }

  Future<List<SalesLgrGrpModel>> fetchLedgerGroupData({
    required String fromDt,
    required String toDt,
  }) async {
    final res = await _runSalesAnalysis(
      fromDt: fromDt,
      toDt: toDt,
      filters: {'groupBy': 'partyGroup'},
    );
    final cols = _columns(res);
    final firstKey = cols.isNotEmpty ? cols.first['key']?.toString() ?? '' : '';

    return [
      for (final row in _rows(res))
        () {
          final name = _pickStr(row, const [
            'partyGroup',
            'group',
            'ledgerGroup',
            'name',
            'label',
          ], firstKey);
          final id = _pickStr(row, const ['partyGroupId', 'groupId', 'id']);
          final amts = _pickAmounts(row, cols);
          return SalesLgrGrpModel(
            lgrGrpName: name,
            lgrGrpID: id.isNotEmpty ? id : name,
            taxableValue: amts.taxable,
            netAmt: amts.net,
          );
        }(),
    ];
  }

  Future<List<SalesVoucherTypeModel>> fetchVoucherTypeData({
    required String fromDt,
    required String toDt,
  }) async {
    Map<String, dynamic> res;
    try {
      res = await _runSalesAnalysis(
        fromDt: fromDt,
        toDt: toDt,
        filters: {'groupBy': voucherGroup},
      );
    } on ApiException catch (e) {
      if (e.status == 400) {
        res = await _runSalesAnalysis(
          fromDt: fromDt,
          toDt: toDt,
          filters: {'groupBy': 'series'},
        );
      } else {
        rethrow;
      }
    }
    final cols = _columns(res);
    final firstKey = cols.isNotEmpty ? cols.first['key']?.toString() ?? '' : '';

    return [
      for (final row in _rows(res))
        () {
          final name = _pickStr(row, const [
            'voucherType',
            'series',
            'type',
            'name',
            'label',
          ], firstKey);
          final id = _pickStr(row, const ['voucherTypeId', 'seriesId', 'id']);
          final amts = _pickAmounts(row, cols);
          return SalesVoucherTypeModel(
            voucherTypeName: name,
            voucherTypeId: id.isNotEmpty ? id : name,
            taxableValue: amts.taxable,
            netAmt: amts.net,
          );
        }(),
    ];
  }

  Future<List<SalesStockItemModel>> fetchStockItemData({
    required String fromDt,
    required String toDt,
  }) async {
    final res = await _runSalesAnalysis(
      fromDt: fromDt,
      toDt: toDt,
      filters: {'groupBy': 'item'},
    );
    final cols = _columns(res);
    final firstKey = cols.isNotEmpty ? cols.first['key']?.toString() ?? '' : '';

    return [
      for (final row in _rows(res))
        () {
          final name = _pickStr(row, const [
            'item',
            'itemName',
            'product',
            'name',
            'label',
          ], firstKey);
          final amts = _pickAmounts(row, cols);
          return SalesStockItemModel(
            itemName: name.isEmpty ? 'Not Applicable' : name,
            quantity: _pickNumStr(row, const ['qty', 'quantity', 'soldQty']),
            taxableValue: amts.taxable,
            netAmt: amts.net,
            umSymbol: _pickStr(row, const ['unit', 'uom', 'unitName']),
            lgrId: name,
          );
        }(),
    ];
  }

  Future<List<SalesStockCategoryModel>> fetchStockCategoryData({
    required String fromDt,
    required String toDt,
  }) async {
    final Map<String, dynamic> res;
    try {
      res = await _runSalesAnalysis(
        fromDt: fromDt,
        toDt: toDt,
        filters: {'groupBy': 'itemCategory'},
      );
    } on ApiException catch (e) {
      if (e.status == 400) return const [];
      rethrow;
    }
    final cols = _columns(res);
    final firstKey = cols.isNotEmpty ? cols.first['key']?.toString() ?? '' : '';

    return [
      for (final row in _rows(res))
        () {
          final name = _pickStr(row, const [
            'itemCategory',
            'category',
            'name',
            'label',
          ], firstKey);
          final amts = _pickAmounts(row, cols);
          return SalesStockCategoryModel(
            mainGroup: name.isEmpty ? 'No item category' : name,
            quantity: _pickNumStr(row, const ['qty', 'quantity']),
            taxableValue: amts.taxable,
            netAmt: amts.net,
            umSymbol: _pickStr(row, const ['unit', 'uom']),
            lgrId: name,
          );
        }(),
    ];
  }

  Future<List<SalesStockGroupModel>> fetchStockGroupData({
    required String fromDt,
    required String toDt,
  }) async {
    final res = await _runSalesAnalysis(
      fromDt: fromDt,
      toDt: toDt,
      filters: {'groupBy': 'itemGroup'},
    );
    final cols = _columns(res);
    final firstKey = cols.isNotEmpty ? cols.first['key']?.toString() ?? '' : '';

    return [
      for (final row in _rows(res))
        () {
          final name = _pickStr(row, const [
            'itemGroup',
            'group',
            'name',
            'label',
          ], firstKey);
          final amts = _pickAmounts(row, cols);
          return SalesStockGroupModel(
            subGroup: name.isEmpty ? 'Not Applicable' : name,
            quantity: _pickNumStr(row, const ['qty', 'quantity']),
            taxableValue: amts.taxable,
            netAmt: amts.net,
            umSymbol: _pickStr(row, const ['unit', 'uom']),
            lgrId: name,
          );
        }(),
    ];
  }
}
