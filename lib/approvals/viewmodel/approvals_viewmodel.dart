// approvals_viewmodel.dart

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/approvals/model/approval_hub_model.dart';
import 'package:erp_app/approvals/repository/approvals_repository.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/home/viewmodel/home_viewmodel.dart';
import 'package:get/get.dart';

class ApprovalsViewModel extends GetxController {
  ApprovalsViewModel({ApprovalsRepository? repository})
    : _repository = repository ?? ApprovalsRepository();

  final ApprovalsRepository _repository;

  final Rxn<ApprovalHubModel> hub = Rxn<ApprovalHubModel>();
  // Read when shown: right after sign-in the company is not saved yet.
  String get companyName => PrefConfig.companyName;
  final String role = PrefConfig.userRole;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      final res = await _repository.getHub();
      // A company switch closed this one: its count is not the new company's.
      if (isClosed) return;
      hub.value = res;
      if (Get.isRegistered<HomeViewModel>()) {
        HomeViewModel.to.approvalBadge.value = res.totalPending;
      }
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Approvals load failed: $e');
      }
      hub.value ??= ApprovalHubModel(types: const []);
      AppToast.show(
        e is ApiException ? e.message : 'Could not load approvals.',
        kind: ToastKind.bad,
      );
    }
  }

  /// Opens the documents of a type, with the user's Approve right for it.
  void openType(ApprovalTypeModel t) => Get.toNamed(
    AppRoutes.approvalList,
    arguments: {
      'code': t.code,
      'entityType': t.entityType,
      'canApprove': t.canApprove,
    },
  );

  void openCode(String code) {
    final t = hub.value?.types.firstWhereOrNull((x) => x.code == code);
    Get.toNamed(
      AppRoutes.approvalList,
      arguments: {
        'code': code,
        'entityType': t?.entityType ?? code,
        'canApprove': t?.canApprove ?? false,
      },
    );
  }
}
