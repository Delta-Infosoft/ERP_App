// entry_viewmodel.dart

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/entry/model/entry_form_model.dart';
import 'package:erp_app/entry/repository/entry_repository.dart';
import 'package:get/get.dart';

class EntryViewModel extends GetxController {
  final EntryRepository _repository = EntryRepository();

  final RxBool isLoading = true.obs;
  final RxList<EntryFormModel> forms = <EntryFormModel>[].obs;
  final String companyName = PrefConfig.companyName;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      forms.assignAll(await _repository.getForms());
    } catch (e, s) {
      AppErrorReporter.report(e, s, reason: 'Entry forms load failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// "Create" / "Create · rate locked" / "No create right"
  String rightLabel(EntryFormModel f) {
    if (!f.canCreate) return 'No create right';
    final noRate = !DocTypeModel.of(f.code).hasRate;
    return f.canEditRate || noRate ? 'Create' : 'Create · rate locked';
  }

  /// Opens the entry form, or "Access restricted" when the role has no Create right (as the prototype).
  void open(EntryFormModel f) {
    if (!f.canCreate) {
      Get.toNamed(AppRoutes.entryDenied, arguments: {'code': f.code});
      return;
    }
    Get.toNamed(
      AppRoutes.entryForm,
      arguments: {'code': f.code, 'canEditRate': f.canEditRate},
    );
  }

  /// Same, by document code (Home's New entry tiles).
  void openCode(String code) {
    final f = forms.firstWhereOrNull((x) => x.code == code);
    if (f != null) open(f);
  }
}
