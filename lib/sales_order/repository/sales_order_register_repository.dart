// sales_order_register_repository.dart
// Sales orders (and Purchase orders) from `documents/list`. The server has no order analysis report, so
// the Month and Ledger totals are added up here from the whole list.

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

class SalesOrderRegisterRepository {
  SalesOrderRegisterRepository({
    ApiClient? api,
    this.documentType = 'SalesOrder',
    this.pendingReport = 'pending_sales_orders',
    this.partyWord = 'customer',
  }) : _api = api ?? ApiClient();

  /// The same screen lists purchase orders, from vendors.
  SalesOrderRegisterRepository.purchase({ApiClient? api})
    : this(
        api: api,
        documentType: 'PurchaseOrder',
        pendingReport: 'pending_purchase_orders',
        partyWord: 'vendor',
      );

  final ApiClient _api;
  final String documentType;
  final String pendingReport;
  final String partyWord;

  /// The server sends at most 100 orders a page; 20 pages are read.
  static const int _pageSize = 100;
  static const int _maxPages = 20;

  // Month, Bill and Ledger read the same list, so it is asked for once.
  String _key = '';
  Future<List<Map<dynamic, dynamic>>>? _list;

  Future<List<Map<dynamic, dynamic>>> _orders(
    String fromDt,
    String toDt, {
    bool fresh = false,
  }) async {
    final scope = await ScopeRepository.ids(_api);
    final key = '${scope.companyId}|${scope.fiscalYearId}|$fromDt|$toDt';
    if (fresh || key != _key || _list == null) {
      _key = key;
      _list = _fetch(scope.companyId, scope.fiscalYearId, fromDt, toDt);
    }
    try {
      return await _list!;
    } catch (_) {
      _list = null; // a failed read is asked again next time
      rethrow;
    }
  }

  Future<List<Map<dynamic, dynamic>>> _fetch(
    String companyId,
    String yearId,
    String fromDt,
    String toDt,
  ) async {
    final orders = <Map<dynamic, dynamic>>[];
    var foreign = 0;
    String? cursor;
    for (var page = 0; page < _maxPages; page++) {
      final res = await _api.post(
        ApiUrl.documentsList,
        {
          'companyId': companyId,
          'fiscalYearId': yearId,
          'documentType': documentType,
          'fromDate': _apiDate(fromDt),
          'toDate': _apiDate(toDt),
          'limit': _pageSize,
          'cursor': ?cursor,
        },
        auth: true,
        timeout: const Duration(seconds: 60),
      );
      for (final d in res['documents'] as List? ?? const []) {
        if (d is! Map) continue;
        if (_text(d['status']).toLowerCase().contains('cancel')) continue;
        // Another currency cannot be added to the company's money.
        if (d['foreignCurrency'] == true) {
          foreign++;
          continue;
        }
        orders.add(d);
      }
      cursor = res['nextCursor']?.toString();
      if (cursor == null || cursor.isEmpty) break;
    }
    if (cursor != null && cursor.isNotEmpty) {
      AppToast.show(
        'Only the first ${_pageSize * _maxPages} orders are shown. '
        'Choose a shorter period.',
        kind: ToastKind.bad,
      );
    }
    if (foreign > 0) {
      AppToast.show(
        '$foreign foreign currency order${foreign > 1 ? 's are' : ' is'} '
        'not shown here',
        kind: ToastKind.bad,
      );
    }
    return orders;
  }

  Future<List<SalesRegisterModel>> fetchMonthData({
    required String fromDt,
    required String toDt,
    required String userId,
  }) async {
    final months = <String, List<Map<dynamic, dynamic>>>{};
    for (final o in await _orders(fromDt, toDt, fresh: true)) {
      final date = DateTime.tryParse(_text(o['date']));
      if (date == null) continue;
      months.putIfAbsent(DateFormat('MMMM-yyyy').format(date), () => []).add(o);
    }
    return [
      for (final m in months.entries)
        SalesRegisterModel(
          month: m.key,
          amount: _sum(m.value),
          grandTotalAmt: _sum(m.value),
        ),
    ];
  }

  /// [lgrId] is the chosen customers' names: the list gives no customer id.
  Future<List<SalesBillModel>> fetchBillData({
    required String fromDt,
    required String toDt,
    required String userId,
    String? lgrId,
    String? lgrGrpId,
    String? voucherTypeId,
  }) async {
    final names = (lgrId ?? '').split('\n').where((s) => s.isNotEmpty).toSet();
    return [
      for (final o in await _orders(fromDt, toDt))
        if (names.isEmpty || names.contains(_party(o)))
          SalesBillModel(
            lgrName: _party(o),
            lgrCode: _party(o),
            salesAccount: _text(o['status']),
            transactionDt: _text(o['date']),
            transactionTypeName: _text(o['status']),
            taxableValue: _text(o['amount']),
            netAmt: _text(o['amount']),
            rptPath: '',
            voucherNo: _text(o['number']),
            transactionId: _text(o['documentId']),
            documentType: documentType,
          ),
    ];
  }

  Future<List<SalesLgrModel>> fetchLedgerData({
    required String fromDt,
    required String toDt,
    required String userId,
    String? lgrGrpId,
    String? voucherTypeId,
  }) async {
    final parties = <String, List<Map<dynamic, dynamic>>>{};
    for (final o in await _orders(fromDt, toDt)) {
      parties.putIfAbsent(_party(o), () => []).add(o);
    }
    return [
      for (final p in parties.entries)
        SalesLgrModel(
          lgrName: p.key,
          lgrCode: p.key,
          salesAccount: '',
          transactionDt: '',
          transactionTypeName: '',
          taxableValue: _sum(p.value),
          netAmt: _sum(p.value),
        ),
    ];
  }

  /// Items still to be delivered (`pending_sales_orders`, one row per order line).
  /// The server reports only what is pending, not everything ordered.
  Future<List<SalesStockItemModel>> fetchStockItemData({
    required String fromDt,
    required String toDt,
    required String userId,
  }) async {
    final scope = await ScopeRepository.ids(_api);
    final res = await _api.post(
      ApiUrl.reportsRun,
      {
        'companyId': scope.companyId,
        'fiscalYearId': scope.fiscalYearId,
        'report': pendingReport,
        'filters': {
          'fromDate': _apiDate(fromDt),
          'toDate': _apiDate(toDt),
          'groupBy': 'line',
          'top': 500,
        },
      },
      auth: true,
      timeout: const Duration(seconds: 60),
    );
    if (res['truncated'] == true) {
      AppToast.show(
        'Only 500 of ${res['rowCount']} pending lines are counted. '
        'Choose a shorter period.',
        kind: ToastKind.bad,
      );
    }
    final rows = [
      for (final r in res['rows'] as List? ?? const [])
        if (r is Map) r,
    ];
    if (rows.isEmpty) return const [];

    // The columns are found by their type and name; a missing one is reported,
    // never filled with zero.
    final columns = [
      for (final c in res['columns'] as List? ?? const [])
        if (c is Map) c,
    ];
    String column(String type) {
      final ofType = [
        for (final c in columns)
          if (c['type'] == type) c,
      ];
      for (final c in ofType) {
        final name = '${c['key']} ${c['label']}'.toLowerCase();
        if (name.contains('pending')) return '${c['key']}';
      }
      return ofType.length == 1 ? '${ofType.first['key']}' : '';
    }

    final keys = [for (final c in columns) '${c['key']}'];
    final item = const [
      'item',
      'itemName',
      'label',
    ].firstWhere(keys.contains, orElse: () => '');
    final qty = column('qty');
    final value = column('money');
    if (item.isEmpty || qty.isEmpty || value.isEmpty) {
      throw const ApiException('The pending items could not be read.');
    }
    final unit = const [
      'unit',
      'uom',
    ].firstWhere(keys.contains, orElse: () => '');

    final items = <String, List<Map<dynamic, dynamic>>>{};
    for (final r in rows) {
      items.putIfAbsent(_text(r[item]), () => []).add(r);
    }
    return [
      for (final e in items.entries)
        SalesStockItemModel(
          itemName: e.key.isEmpty ? 'Not Applicable' : e.key,
          quantity: _sum(e.value, qty),
          taxableValue: _sum(e.value, value),
          netAmt: _sum(e.value, value),
          umSymbol: unit.isEmpty ? '' : _text(e.value.first[unit]),
          lgrId: e.key,
        ),
    ];
  }

  // No server source for these; their tabs are hidden.
  Future<List<SalesLgrGrpModel>> fetchLedgerGroupData({
    required String fromDt,
    required String toDt,
    required String userId,
  }) async => const [];

  Future<List<SalesVoucherTypeModel>> fetchVoucherTypeData({
    required String fromDt,
    required String toDt,
    required String userId,
  }) async => const [];

  Future<List<SalesStockGroupModel>> fetchStockGroupData({
    required String fromDt,
    required String toDt,
    required String userId,
  }) async => const [];

  Future<List<SalesStockCategoryModel>> fetchStockCategoryData({
    required String fromDt,
    required String toDt,
    required String userId,
  }) async => const [];

  static String _text(Object? value) => value?.toString() ?? '';

  String _party(Map<dynamic, dynamic> order) {
    final title = _text(order['title']).trim();
    return title.isEmpty ? 'No $partyWord' : title;
  }

  /// Exact sum of decimal texts (four places).
  static String _sum(
    List<Map<dynamic, dynamic>> orders, [
    String key = 'amount',
  ]) {
    var units = 0;
    for (final o in orders) {
      units += ((double.tryParse(_text(o[key])) ?? 0) * 10000).round();
    }
    return (units / 10000).toStringAsFixed(2);
  }

  static String _apiDate(String ddMmmYyyy) =>
      DateFormat('yyyy-MM-dd')
          .format(DateFormat('dd-MMM-yyyy').parse(ddMmmYyyy));
}
