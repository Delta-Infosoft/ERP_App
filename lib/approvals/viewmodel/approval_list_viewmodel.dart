// approval_list_viewmodel.dart
// One document type's approvals (as the prototype): Waiting on me / Approved / Rejected,
// selection for bulk actions, approve, reject with a reason. The detail screen uses it too.

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/approvals/model/approval_document_model.dart';
import 'package:erp_app/approvals/model/approval_hub_model.dart';
import 'package:erp_app/approvals/repository/approvals_repository.dart';
import 'package:erp_app/approvals/viewmodel/approvals_viewmodel.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';

class ApprovalListViewModel extends GetxController {
  ApprovalListViewModel({
    required this.code,
    String? entityType,
    required this.canApprove,
    ApprovalsRepository? repository,
  }) : entityType = (entityType != null && entityType.isNotEmpty)
           ? entityType
           : code,
       _repository = repository ?? ApprovalsRepository();

  final String code;
  final String entityType;
  final bool canApprove;
  final ApprovalsRepository _repository;

  static const filters = [
    ApprovalStatus.pending,
    ApprovalStatus.approved,
    ApprovalStatus.rejected,
  ];

  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxBool isLoadingDetail = false.obs;
  final RxList<ApprovalDocumentModel> docs = <ApprovalDocumentModel>[].obs;
  final Rxn<ApprovalDetailModel> detail = Rxn<ApprovalDetailModel>();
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
      await _fetchDocs();
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(
          e,
          s,
          reason: 'Approval documents load failed: $e',
        );
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not load approvals.',
        kind: ToastKind.bad,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Shows the waiting documents first; past decisions follow when they arrive.
  Future<void> _fetchDocs() async {
    final all = await _repository.getDocuments(
      entityType,
      onWaiting: (waiting) {
        if (isClosed) return;
        final ids = {for (final d in waiting) d.id};
        docs.assignAll([
          ...waiting,
          ...docs.where((d) => !d.isPending && !ids.contains(d.id)),
        ]);
        isLoading.value = false;
      },
    );
    if (!isClosed) docs.assignAll(all);
  }

  Future<void> loadDetail(String id) async {
    if (id.isEmpty) return;
    isLoadingDetail.value = true;
    if (detail.value?.request.id != id) {
      detail.value = null;
    }
    try {
      final res = await _repository.getDetail(id);
      if (!isClosed) detail.value = res;
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Approval detail failed: $e');
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not load document details.',
        kind: ToastKind.bad,
      );
    } finally {
      if (!isClosed) isLoadingDetail.value = false;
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

  bool needsOwnScreen(String id) =>
      ApprovalTypeModel.mayNeedInput(byId(id)?.entityType ?? entityType);

  /// Approve from the list: documents that may ask for more are left to be opened.
  Future<void> approveFromList(List<String> ids) async {
    final ready = ids.where((id) => !needsOwnScreen(id)).toList();
    final left = ids.length - ready.length;
    if (left > 0) {
      AppToast.show(
        'Open ${left == 1 ? 'this document' : 'these $left documents one by one'} to approve',
        kind: ToastKind.bad,
      );
    }
    await approve(ready);
  }

  Future<void> approve(List<String> ids, {Map<String, dynamic>? extra}) async {
    if (ids.isEmpty || isSaving.value) return;
    isSaving.value = true;
    try {
      final res = await _repository.approve(ids, extra: extra);
      await _afterChange(ids);
      AppToast.show(
        res.message.isNotEmpty
            ? res.message
            : '${ids.length} document${ids.length > 1 ? 's' : ''} approved',
        kind: ToastKind.ok,
      );
      if (res.warning.isNotEmpty) {
        AppToast.show(res.warning, kind: ToastKind.bad);
      }
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Approval failed: $e');
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not approve.',
        kind: ToastKind.bad,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> reject(List<String> ids, String remark) async {
    if (ids.isEmpty || remark.trim().isEmpty || isSaving.value) return;
    isSaving.value = true;
    try {
      final res = await _repository.reject(ids, remark.trim());
      await _afterChange(ids);
      AppToast.show(
        res.message.isNotEmpty
            ? res.message
            : '${ids.length} document${ids.length > 1 ? 's' : ''} rejected',
        kind: ToastKind.bad,
      );
      if (res.warning.isNotEmpty) {
        AppToast.show(res.warning, kind: ToastKind.bad);
      }
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Reject failed: $e');
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not reject.',
        kind: ToastKind.bad,
      );
    } finally {
      isSaving.value = false;
    }
  }

  bool _printing = false;

  /// Opens the share sheet with the PDF, to print, save or send it.
  Future<void> printDoc(String id, String number) async {
    if (id.isEmpty || _printing) return;
    _printing = true;
    try {
      AppToast.show('Getting the PDF…');
      final res = await _repository.printDocument(id);
      final name = number.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '-');
      final file = '${name.isEmpty ? 'document' : name}.pdf';
      final pdf = res.pdf;
      if (pdf != null) {
        await Printing.sharePdf(bytes: pdf, filename: file);
      } else {
        await Printing.layoutPdf(
          name: file,
          // The package's one way to print HTML.
          // ignore: deprecated_member_use
          onLayout: (format) =>
              Printing.convertHtml(format: format, html: res.html),
        );
      }
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Print failed: $e');
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not print document.',
        kind: ToastKind.bad,
      );
    } finally {
      _printing = false;
    }
  }

  Future<void> _afterChange(List<String> ids) async {
    selected.clear();
    await _fetchDocs();
    final currentDetailId = detail.value?.request.id;
    if (currentDetailId != null && ids.contains(currentDetailId)) {
      await loadDetail(currentDetailId);
    }
    // Approvals tab, Home strip and the nav badge follow the new counts.
    if (Get.isRegistered<ApprovalsViewModel>()) {
      await Get.find<ApprovalsViewModel>().load();
    }
  }
}
