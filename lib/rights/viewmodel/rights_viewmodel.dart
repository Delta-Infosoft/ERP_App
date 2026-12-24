// rights_viewmodel.dart

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/rights/model/doc_right_model.dart';
import 'package:erp_app/rights/repository/rights_repository.dart';
import 'package:get/get.dart';

class RightsViewModel extends GetxController {
  final RightsRepository _repository = RightsRepository();

  final RxBool isLoading = true.obs;

  /// Screens under their module name, in the server's order.
  final RxMap<String, List<ScreenRightModel>> modules =
      <String, List<ScreenRightModel>>{}.obs;
  final String companyName = PrefConfig.companyName;
  final String role = PrefConfig.userRole;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      final grouped = <String, List<ScreenRightModel>>{};
      for (final screen in await _repository.getScreens()) {
        grouped.putIfAbsent(screen.module, () => []).add(screen);
      }
      modules.assignAll(grouped);
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Rights load failed');
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not load your rights.',
        kind: ToastKind.bad,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
