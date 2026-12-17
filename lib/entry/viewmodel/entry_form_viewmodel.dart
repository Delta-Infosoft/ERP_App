// entry_form_viewmodel.dart
// One "New …" entry form (as the prototype): header fields, items with qty / rate, totals,
// remarks, Save draft and Submit (for approval).

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/approvals/viewmodel/approvals_viewmodel.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/entry/model/entry_form_field_model.dart';
import 'package:erp_app/entry/repository/entry_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// What the submitted screen shows.
class EntryResult {
  final String code;
  final String no;
  final String party;
  final int itemCount;
  final String amount;
  final bool sentForApproval;

  EntryResult({
    required this.code,
    required this.no,
    required this.party,
    required this.itemCount,
    required this.amount,
    required this.sentForApproval,
  });
}

class EntryFormViewModel extends GetxController {
  EntryFormViewModel({required this.code, required this.canEditRate});

  final String code;
  final bool canEditRate;
  final EntryRepository _repository = EntryRepository();

  /// Types that go to an approver after submit (the others are just saved).
  static const _needsApproval = {'PO', 'SO', 'GRN', 'RC'};

  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxList<EntryFormFieldModel> fields = <EntryFormFieldModel>[].obs;
  final RxMap<String, String> values = <String, String>{}.obs;
  final RxList<EntryLineModel> lines = <EntryLineModel>[].obs;
  final List<EntryItemModel> items = [];
  final TextEditingController remarks = TextEditingController();
  final Map<String, TextEditingController> textControllers = {};

  DocTypeModel get doc => DocTypeModel.of(code);
  bool get showRate => doc.hasRate;
  bool get rateLocked => showRate && !canEditRate;
  bool get needsApproval => _needsApproval.contains(code);
  String get submitLabel => needsApproval ? 'Submit for approval' : 'Submit';
  String get documentNo => '${_repository.nextNumber(code)} (auto)';

  double get subTotal => lines.fold(0.0, (s, l) => s + l.amount);
  double get gst => subTotal * 0.18;
  double get grandTotal => subTotal + gst;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    remarks.dispose();
    for (final c in textControllers.values) {
      c.dispose();
    }
    super.onClose();
  }

  Future<void> load() async {
    try {
      final results = await Future.wait([
        _repository.getFields(code),
        _repository.getItems(),
      ]);
      fields.assignAll(results[0] as List<EntryFormFieldModel>);
      items
        ..clear()
        ..addAll(results[1] as List<EntryItemModel>);
      for (final f in fields.where((f) => f.type == EntryFieldType.text)) {
        textControllers[f.key] = TextEditingController();
      }
    } catch (e, s) {
      AppErrorReporter.report(e, s, reason: 'Entry form load ($code)');
      AppToast.show('Could not load the form', kind: ToastKind.bad);
    } finally {
      isLoading.value = false;
    }
  }

  void setValue(String key, String value) => values[key] = value;

  void addItem(EntryItemModel it) => lines.add(
    EntryLineModel(name: it.name, unit: it.unit, qty: 1, rate: it.rate),
  );

  void removeLine(int i) => lines.removeAt(i);

  void changeQty(int i, int delta) {
    final q = (lines[i].qty + delta).clamp(1, 99999);
    lines[i] = lines[i].copyWith(qty: q);
  }

  void setRate(int i, String text) {
    lines[i] = lines[i].copyWith(
      rate: double.tryParse(text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0,
    );
  }

  void saveDraft() => AppToast.show('Draft saved on this device');

  Future<void> submit() async {
    final partyField = fields.firstWhereOrNull((f) => f.key == 'party');
    final party = values['party'] ?? '';
    if (partyField != null && party.isEmpty) {
      AppToast.show(
        'Select ${partyField.label.toLowerCase()} first',
        kind: ToastKind.bad,
      );
      return;
    }
    if (lines.isEmpty) {
      AppToast.show('Add at least one item', kind: ToastKind.bad);
      return;
    }
    if (isSaving.value) return;
    isSaving.value = true;
    try {
      final no = await _repository.submit(
        code: code,
        needsApproval: needsApproval,
        party: party,
        lines: lines.toList(),
        hasRate: showRate,
        remarks: remarks.text.trim(),
      );
      if (needsApproval && Get.isRegistered<ApprovalsViewModel>()) {
        await Get.find<ApprovalsViewModel>().load();
      }
      Get.offNamed(
        AppRoutes.entryDone,
        arguments: EntryResult(
          code: code,
          no: no,
          party: party,
          itemCount: lines.length,
          amount: showRate ? AmountFormat.inr(grandTotal) : 'Not applicable',
          sentForApproval: needsApproval,
        ),
      );
    } catch (e, s) {
      AppErrorReporter.report(e, s, reason: 'Entry submit ($code)');
      AppToast.show('Could not submit. Please try again', kind: ToastKind.bad);
    } finally {
      isSaving.value = false;
    }
  }
}
