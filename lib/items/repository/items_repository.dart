// items_repository.dart
// Only fetches and parses item / stock data.
// STATIC for now: returns the JSON the items API will send.

import 'package:erp_app/items/model/item_stock_model.dart';

enum ItemsView { summary, group, category }

class ItemsRepository {
  Future<ItemSummaryModel> getSummary() async {
    return ItemSummaryModel.fromJson(const {
      'itemCount': 1271,
      'totalQty': 492370,
      'totalValue': 54171651,
    });
  }

  /// Summary = item-wise, Group = group-wise, Category = category-wise.
  Future<List<ItemStockModel>> getList(ItemsView view) async {
    final rows = switch (view) {
      ItemsView.summary => _items,
      ItemsView.group => _groups,
      ItemsView.category => _categories,
    };
    return rows.map(ItemStockModel.fromJson).toList();
  }

  static const List<Map<String, dynamic>> _items = [
    {'name': 'Self priming FH-520 0.5 HP', 'qty': '25 PCS', 'value': 107500},
    {
      'name': '0.50 HP SP 1440 RPM foot mounted motor',
      'qty': '8 PCS',
      'value': 44000,
    },
    {
      'name': '0.50X10 V4 SP AR sub pump set silver',
      'qty': '58 PCS',
      'value': 370214,
    },
    {
      'name': '0.50X10 V4 SP CR sub pump set regular',
      'qty': '11 PCS',
      'value': 198000,
    },
    {
      'name': '0.50X9 V3 SP CR sub pump set regular',
      'qty': '34 PCS',
      'value': 165478,
    },
    {'name': '0.6 mm golden wire', 'qty': '32 KG', 'value': 25984},
    {'name': '0.6 mm white wire', 'qty': '5 KG', 'value': 3825},
    {'name': 'Cast iron impeller 4"', 'qty': '7 PCS', 'value': 8680},
    {'name': 'PVC column pipe 1.5"', 'qty': '48 MTR', 'value': 8928},
  ];

  static const List<Map<String, dynamic>> _groups = [
    {'name': 'Submersible pump sets', 'qty': '2000 Nos', 'value': 9800000},
    {'name': 'Motors', 'qty': '1740 Nos', 'value': 8500000},
    {'name': 'Winding wire', 'qty': '1480 Nos', 'value': 7200000},
    {'name': 'Castings', 'qty': '1220 Nos', 'value': 5900000},
    {'name': 'Pipes & fittings', 'qty': '960 Nos', 'value': 4600000},
    {'name': 'Packing', 'qty': '700 Nos', 'value': 3300000},
  ];

  static const List<Map<String, dynamic>> _categories = [
    {'name': 'Raw material', 'qty': '5200 Nos', 'value': 14000000},
    {'name': 'Finished goods', 'qty': '4300 Nos', 'value': 11600000},
    {'name': 'Semi finished', 'qty': '3400 Nos', 'value': 9200000},
    {'name': 'Spares', 'qty': '2500 Nos', 'value': 6800000},
    {'name': 'Consumables', 'qty': '1600 Nos', 'value': 4400000},
  ];
}
