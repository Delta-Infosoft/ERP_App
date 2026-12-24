// entry_viewmodel.dart

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/entry/model/entry_form_model.dart';
import 'package:erp_app/entry/repository/entry_repository.dart';
import 'package:get/get.dart';

class EntryViewModel extends GetxController {
  EntryViewModel({EntryRepository? repository})
    : _repository = repository ?? EntryRepository();

  final EntryRepository _repository;

  final RxBool isLoading = true.obs;
  final RxList<EntryFormModel> forms = <EntryFormModel>[].obs;
  final String companyName = PrefConfig.companyName;

  EntryRepository get repository => _repository;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    try {
      forms.assignAll(await _repository.getForms());
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Entry forms load failed: $e');
      }
      AppToast.show(
        e is ApiException ? e.message : 'Could not load entry forms.',
        kind: ToastKind.bad,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// "Create" / "Year closed" / "No create right"
  String rightLabel(EntryFormModel f) {
    if (f.yearClosed) return 'Year closed';
    return f.canCreate ? 'Create' : 'No create right';
  }

  /// Opens the entry form, or "Access restricted" when the role has no Create right.
  void open(EntryFormModel f) {
    if (!f.canCreate) {
      Get.toNamed(
        AppRoutes.entryDenied,
        arguments: {
          'code': f.code,
          'documentType': f.documentType,
          'label': f.label,
        },
      );
      return;
    }
    Get.toNamed(
      AppRoutes.entryForm,
      arguments: {
        'code': f.code,
        'documentType': f.documentType,
        'label': f.label,
        'repository': _repository,
      },
    );
  }

  /// Same, by document code or documentType (Home's New entry tiles / Done screen).
  void openCode(String code) {
    final f = forms.firstWhereOrNull(
      (x) => x.code == code || x.documentType == code,
    );
    if (f != null) {
      open(f);
      return;
    }
    Get.toNamed(
      AppRoutes.entryForm,
      arguments: {
        'code': EntryFormModel.codeForDocumentType(code),
        'documentType': switch (code) {
          'IND' => 'Indent',
          'PO' => 'PurchaseOrder',
          'SO' => 'SalesOrder',
          'RC' => 'RateContract',
          _ => code,
        },
        'repository': _repository,
      },
    );
  }
}
