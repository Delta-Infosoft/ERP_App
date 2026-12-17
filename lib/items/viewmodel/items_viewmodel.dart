// items_viewmodel.dart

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

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      summary.value = await _repository.getSummary();
      await _loadRows();
    } catch (e, s) {
      AppErrorReporter.report(e, s, reason: 'Items load failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeTab(int i) async {
    if (i == tab.value) return;
    tab.value = i;
    await _loadRows();
  }

  Future<void> _loadRows() async {
    final list = await AppErrorReporter.guard(
      () => _repository.getList(ItemsView.values[tab.value]),
      reason: 'Items list',
      toast: 'Could not load items',
    );
    if (list != null) rows.assignAll(list);
  }

  void search() => AppToast.show('Search opens here');
}
