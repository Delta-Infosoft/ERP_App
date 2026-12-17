// approval_list_viewmodel.dart
// One document type's approvals (as the prototype): Waiting on me / Approved / Rejected,
// selection for bulk actions, approve, reject with a reason. The detail screen uses it too.

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/approvals/model/approval_document_model.dart';
import 'package:erp_app/approvals/repository/approvals_repository.dart';
import 'package:erp_app/approvals/viewmodel/approvals_viewmodel.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:get/get.dart';

class ApprovalListViewModel extends GetxController {
  ApprovalListViewModel({required this.code, required this.canApprove});

  final String code;
  final bool canApprove;
  final ApprovalsRepository _repository = ApprovalsRepository();

  static const filters = [
    ApprovalStatus.pending,
    ApprovalStatus.approved,
    ApprovalStatus.rejected,
  ];

  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxList<ApprovalDocumentModel> docs = <ApprovalDocumentModel>[].obs;
  final Rx<ApprovalStatus> filter = ApprovalStatus.pending.obs;
  final RxSet<String> selected = <String>{}.obs;

  List<ApprovalDocumentModel> get shown =>
      docs.where((d) => d.status == filter.value).toList();
  int countOf(ApprovalStatus s) => docs.where((d) => d.status == s).length;
  ApprovalDocumentModel? byId(String id) =>
      docs.firstWhereOrNull((d) => d.id == id);

  static String filterLabel(ApprovalStatus s) => switch (s) {
    ApprovalStatus.pending => 'Waiting on me',
    ApprovalStatus.approved => 'Approved',
    ApprovalStatus.rejected => 'Rejected',
  };

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      docs.assignAll(await _repository.getDocuments(code));
    } catch (e, s) {
      AppErrorReporter.report(
        e,
        s,
        reason: 'Approval documents load failed: $e',
      );
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(ApprovalStatus s) {
    filter.value = s;
    selected.clear();
  }

  void toggle(String id) =>
      selected.contains(id) ? selected.remove(id) : selected.add(id);

  /// Select-all button: every pending document (or clear when all are selected).
  void selectAllPending() {
    final ids = docs.where((d) => d.isPending).map((d) => d.id).toSet();
    if (selected.length == ids.length) {
      selected.clear();
    } else {
      selected
        ..clear()
        ..addAll(ids);
    }
  }

  Future<void> approve(List<String> ids) async {
    if (ids.isEmpty || isSaving.value) return;
    isSaving.value = true;
    try {
      await _repository.approve(ids);
      await _afterChange();
      AppToast.show(
        '${ids.length} document${ids.length > 1 ? 's' : ''} approved',
        kind: ToastKind.ok,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> reject(List<String> ids, String remark) async {
    if (ids.isEmpty || remark.trim().isEmpty || isSaving.value) return;
    isSaving.value = true;
    try {
      await _repository.reject(ids, remark.trim());
      await _afterChange();
      AppToast.show(
        '${ids.length} document${ids.length > 1 ? 's' : ''} rejected',
        kind: ToastKind.bad,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> _afterChange() async {
    selected.clear();
    docs.assignAll(await _repository.getDocuments(code));
    // Approvals tab, Home strip and the nav badge follow the new counts.
    if (Get.isRegistered<ApprovalsViewModel>()) {
      await Get.find<ApprovalsViewModel>().load();
    }
  }
}
