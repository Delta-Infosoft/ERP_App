// rights_viewmodel.dart

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/rights/model/doc_right_model.dart';
import 'package:erp_app/rights/repository/rights_repository.dart';
import 'package:get/get.dart';

class RightsViewModel extends GetxController {
  final RightsRepository _repository = RightsRepository();

  final RxBool isLoading = true.obs;
  final RxList<DocRightModel> rights = <DocRightModel>[].obs;
  final String companyName = PrefConfig.companyName;
  final String role = PrefConfig.userRole;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      rights.assignAll(await _repository.getRights());
    } catch (e, s) {
      AppErrorReporter.report(e, s, reason: 'Rights load failed: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
