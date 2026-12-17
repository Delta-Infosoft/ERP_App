// item_stock_model.dart

/// One row of the Items list: an item, a group or a category, with quantity and value.
class ItemStockModel {
  final String name;
  final String qty; // "25 PCS"
  final double value;

  ItemStockModel({required this.name, required this.qty, required this.value});

  factory ItemStockModel.fromJson(Map<String, dynamic> json) => ItemStockModel(
    name: json['name']?.toString() ?? '',
    qty: json['qty']?.toString() ?? '',
    value: double.tryParse(json['value']?.toString() ?? '') ?? 0,
  );
}

/// Items tab totals.
class ItemSummaryModel {
  final int itemCount;
  final double totalQty;
  final double totalValue;

  ItemSummaryModel({
    required this.itemCount,
    required this.totalQty,
    required this.totalValue,
  });

  factory ItemSummaryModel.fromJson(Map<String, dynamic> json) =>
      ItemSummaryModel(
        itemCount: int.tryParse(json['itemCount']?.toString() ?? '') ?? 0,
        totalQty: double.tryParse(json['totalQty']?.toString() ?? '') ?? 0,
        totalValue: double.tryParse(json['totalValue']?.toString() ?? '') ?? 0,
      );
}
