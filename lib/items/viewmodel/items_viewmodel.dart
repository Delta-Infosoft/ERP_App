// items_viewmodel.dart

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/items/model/item_stock_model.dart';
import 'package:erp_app/items/repository/items_repository.dart';
import 'package:get/get.dart';

class ItemsViewModel extends GetxController {
  final ItemsRepository _repository = ItemsRepository();

  static const List<String> tabs = ['Summary', 'Group', 'Category'];

  final RxInt tab = 0.obs;
  final Rxn<ItemSummaryModel> summary = Rxn<ItemSummaryModel>();
  final RxList<ItemStockModel> rows = <ItemStockModel>[].obs;
  final RxBool isLoading = true.obs;
  final String companyName = PrefConfig.companyName;

  String get listTitle => tab.value == 0 ? 'List' : '${tabs[tab.value]} wise';

  /// What each tab already has, so changing tabs does not ask again.
  final Map<int, StockList> _loaded = {};

  @override
  void onInit() {
    super.onInit();
    _show(0);
  }

  /// Pull down to read the stock again.
  Future<void> load() async {
    _loaded.clear();
    await _show(tab.value);
  }

  Future<void> changeTab(int i) async {
    if (i == tab.value) return;
    tab.value = i;
    await _show(i);
  }

  Future<void> _show(int i) async {
    final ready = _loaded[i];
    if (ready != null) {
      rows.assignAll(ready.rows);
      isLoading.value = false;
      return;
    }
    rows.clear();
    isLoading.value = true;
    try {
      final stock = await _repository.getStock(ItemsView.values[i]);
      if (isClosed) return;
      _loaded[i] = stock;
      // The cards count items, so they come from the item list only.
      if (i == 0) summary.value = stock.summary;
      if (tab.value == i) rows.assignAll(stock.rows);
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Items load failed: $e');
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not load items',
        kind: ToastKind.bad,
      );
    } finally {
      if (tab.value == i) isLoading.value = false;
    }
  }

  void search() => AppToast.show('Search opens here');
}
