// approvals_viewmodel.dart

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/approvals/model/approval_hub_model.dart';
import 'package:erp_app/approvals/repository/approvals_repository.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/home/viewmodel/home_viewmodel.dart';
import 'package:get/get.dart';

class ApprovalsViewModel extends GetxController {
  final ApprovalsRepository _repository = ApprovalsRepository();

  final Rxn<ApprovalHubModel> hub = Rxn<ApprovalHubModel>();
  final String companyName = PrefConfig.companyName;
  final String role = PrefConfig.userRole;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      final res = await _repository.getHub();
      hub.value = res;
      if (Get.isRegistered<HomeViewModel>()) {
        HomeViewModel.to.approvalBadge.value = res.totalPending;
      }
    } catch (e, s) {
      AppErrorReporter.report(e, s, reason: 'Approvals load failed: $e');
    }
  }

  /// Opens the documents of a type, with the user's Approve right for it.
  void openType(ApprovalTypeModel t) => openCode(t.code);
  void openCode(String code) {
    final t = hub.value?.types.firstWhereOrNull((x) => x.code == code);
    Get.toNamed(
      AppRoutes.approvalList,
      arguments: {'code': code, 'canApprove': t?.canApprove ?? false},
    );
  }
}
