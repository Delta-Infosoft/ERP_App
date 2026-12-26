// items_repository.dart
// Only fetches and parses item / stock data from the `stock_position` report.

import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/items/model/item_stock_model.dart';
import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:intl/intl.dart';

enum ItemsView { summary, group, category }

/// One tab's rows, and the totals the server gave with them.
class StockList {
  final List<ItemStockModel> rows;
  final ItemSummaryModel summary;

  const StockList(this.rows, this.summary);
}

class ItemsRepository {
  ItemsRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  /// The most rows the server sends for one report.
  static const int _maxRows = 500;

  /// Summary = item-wise, Group = group-wise, Category = category-wise.
  Future<StockList> getStock(ItemsView view) async {
    final scope = await ScopeRepository.ids(_api);
    final res = await _api.post(
      ApiUrl.reportsRun,
      {
        'companyId': scope.companyId,
        'fiscalYearId': scope.fiscalYearId,
        'report': 'stock_position',
        'filters': {
          'groupBy': switch (view) {
            ItemsView.summary => 'item',
            ItemsView.group => 'group',
            ItemsView.category => 'category',
          },
          'withValue': true,
          'top': _maxRows,
        },
      },
      auth: true,
      timeout: const Duration(seconds: 60),
    );

    final columns = [
      for (final c in res['columns'] as List? ?? const [])
        if (c is Map) c,
    ];
    final data = [
      for (final r in res['rows'] as List? ?? const [])
        if (r is Map) r,
    ];
    final truncated = res['truncated'] == true;
    final count = int.tryParse('${res['rowCount']}') ?? data.length;
    if (data.isEmpty) {
      return StockList(
        const [],
        ItemSummaryModel(itemCount: 0, totalQty: 0, totalValue: 0),
      );
    }

    // Columns are found by type and name. A missing one is reported, never
    // shown as zero.
    String column(String type, List<String> words) {
      final ofType = [
        for (final c in columns)
          if (c['type'] == type) c,
      ];
      for (final word in words) {
        for (final c in ofType) {
          if ('${c['key']} ${c['label']}'.toLowerCase().contains(word)) {
            return '${c['key']}';
          }
        }
      }
      return ofType.length == 1 ? '${ofType.first['key']}' : '';
    }

    final keys = [for (final c in columns) '${c['key']}'];
    String first(List<String> wanted) =>
        wanted.firstWhere(keys.contains, orElse: () => '');

    var name = first([
      'item',
      'itemName',
      'group',
      'category',
      'name',
      'label',
    ]);
    if (name.isEmpty) name = column('text', const []);
    // The quantity held goes by its own key first: "Minimum" is keyed minStock
    // and must never be read as the stock.
    var qty = first(['qty', 'closing', 'closingQty', 'inHand']);
    if (qty.isEmpty) {
      qty = column('qty', const ['closing', 'hand', 'qty', 'stock']);
    }
    final value = column('money', const ['value', 'amount']);
    final unit = first(['unit', 'uom']);
    // Group and category rows give how many items they hold, not a quantity.
    final held = view == ItemsView.summary
        ? ''
        : column('count', const ['item']);
    if (name.isEmpty || value.isEmpty || (qty.isEmpty && held.isEmpty)) {
      throw const ApiException('The stock list could not be read.');
    }

    /// The server's own total; the rows are added only when all were sent.
    double total(String key) {
      final totals = res['totals'];
      final given = totals is Map ? double.tryParse('${totals[key]}') : null;
      if (given != null) return given;
      final type = key == qty ? 'qty' : 'money';
      for (final k in res['kpis'] as List? ?? const []) {
        if (k is Map && k['type'] == type) {
          final v = double.tryParse('${k['value']}');
          if (v != null) return v;
        }
      }
      if (truncated) {
        throw const ApiException('The stock totals could not be read.');
      }
      return data.fold(0, (s, r) => s + (double.tryParse('${r[key]}') ?? 0));
    }

    if (truncated) {
      AppToast.show(
        'Only the first $_maxRows of $count rows are listed.',
        kind: ToastKind.bad,
      );
    }

    final number = NumberFormat('#,##,##0.###', 'en_IN');
    final rows = [
      for (final r in data)
        ItemStockModel(
          name: '${r[name] ?? ''}'.isEmpty ? 'No name' : '${r[name]}',
          qty: held.isNotEmpty
              ? '${r[held] ?? 0} ${'${r[held]}' == '1' ? 'item' : 'items'}'
              : [
                  number.format(double.tryParse('${r[qty]}') ?? 0),
                  if (unit.isNotEmpty && r[unit] != null) '${r[unit]}',
                ].join(' '),
          value: double.tryParse('${r[value]}') ?? 0,
        ),
    ];
    return StockList(
      rows,
      ItemSummaryModel(
        itemCount: count,
        totalQty: qty.isEmpty ? 0 : total(qty),
        totalValue: total(value),
      ),
    );
  }
}
