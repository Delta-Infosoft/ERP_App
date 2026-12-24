// report_view_viewmodel.dart
// Dynamic report runner (`reports/run`) with presets, filters, period bar, and row tap-through.

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/bill_detail/view/bill_detail_screen.dart';
import 'package:erp_app/common/utils/number_extension.dart';
import 'package:erp_app/common/widget/light_scope.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/entry/model/entry_form_field_model.dart';
import 'package:erp_app/report_view/model/report_view_model.dart';
import 'package:erp_app/report_view/repository/report_view_repository.dart';
import 'package:erp_app/reports/model/report_group_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ReportViewViewModel extends GetxController {
  ReportViewViewModel({
    required this.id,
    required String title,
    this.companyId = '',
    this.fiscalYearId = '',
    ReportItemModel? reportMeta,
    Map<String, dynamic>? initialFilters,
    ReportViewRepository? repository,
  }) : title = title.obs,
       reportMeta = Rxn<ReportItemModel>(reportMeta),
       _repository = repository ?? ReportViewRepository() {
    if (initialFilters != null && initialFilters.isNotEmpty) {
      filters.assignAll(initialFilters);
    } else if (reportMeta != null) {
      for (final f in reportMeta.filters) {
        if (f.defaultValue != null) {
          filters[f.key] = f.defaultValue;
        }
      }
    }
  }

  final String id;
  final String companyId;
  final String fiscalYearId;
  final ReportViewRepository _repository;

  final RxString title;
  final Rxn<ReportItemModel> reportMeta;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  /// The report needs a filter (such as a ledger) that is not chosen yet.
  final RxBool needsFilters = false.obs;
  final Rxn<ReportRunResponseModel> response = Rxn<ReportRunResponseModel>();
  final RxMap<String, dynamic> filters = <String, dynamic>{}.obs;
  final RxMap<String, String> filterLabels = <String, String>{}.obs;
  final RxString selectedPresetKey = ''.obs;

  final Rx<DateTime> periodStart = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  ).obs;
  final Rx<DateTime> periodEnd = DateTime(
    DateTime.now().year,
    DateTime.now().month + 1,
    0,
  ).obs;

  String get periodText =>
      '${AmountFormat.shortDate(periodStart.value)} - ${AmountFormat.shortDate(periodEnd.value)}';

  List<ReportPresetModel> get presets => reportMeta.value?.presets ?? const [];
  List<EntryFormFieldModel> get filterFields =>
      reportMeta.value?.filters ?? const [];

  bool get supportsPeriod {
    final keys = {for (final f in filterFields) f.key};
    return keys.contains('fromDate') ||
        keys.contains('toDate') ||
        keys.contains('asOnDate') ||
        filters.containsKey('fromDate') ||
        filters.containsKey('toDate');
  }

  int _loads = 0;

  @override
  void onInit() {
    super.onInit();
    _syncPeriodFromFilters();
    if (reportMeta.value == null) {
      // The filters it needs are known only from the report list.
      _loadMeta().whenComplete(load);
    } else {
      load();
    }
  }

  /// Labels of the required filters that have no value yet.
  List<String> get _missingRequired => [
    for (final f in filterFields)
      if (f.required && _isEmpty(filters[f.key])) f.label,
  ];

  /// The first required choice (such as the ledger) still to be made.
  EntryFormFieldModel? get missingRecord => filterFields.firstWhereOrNull(
    (f) =>
        f.required &&
        f.type == EntryFieldType.record &&
        _isEmpty(filters[f.key]),
  );

  static bool _isEmpty(dynamic v) =>
      v == null || (v is Iterable && v.isEmpty) || v.toString().trim().isEmpty;

  Future<void> _loadMeta() async {
    try {
      final meta = await _repository.getReportMetadata(
        companyId: companyId,
        fiscalYearId: fiscalYearId,
        report: id,
      );
      if (meta != null && !isClosed) {
        reportMeta.value = meta;
        if (meta.name.isNotEmpty) title.value = meta.name;
      }
    } catch (_) {
      // Optional metadata enhancement; ignore failures.
    }
  }

  void _syncPeriodFromFilters() {
    final f = DateTime.tryParse(filters['fromDate']?.toString() ?? '');
    final t = DateTime.tryParse(filters['toDate']?.toString() ?? '');
    if (f != null && t != null) {
      periodStart.value = f;
      periodEnd.value = t;
    }
  }

  static String _ymd(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> load() async {
    if (isClosed) return;
    final num = ++_loads;
    final missing = _missingRequired;
    if (missing.isNotEmpty) {
      // Nothing to ask the server yet.
      response.value = null;
      needsFilters.value = true;
      errorMessage.value =
          'Choose ${missing.map((m) => m.toLowerCase()).join(' and ')} '
          'to run this report.';
      isLoading.value = false;
      return;
    }
    needsFilters.value = false;
    // These show the period written on the date bar. Sent nothing, the server
    // answers the Day Book for today only.
    if (id == 'ledger_statement' || id == 'day_book') {
      filters.putIfAbsent('fromDate', () => _ymd(periodStart.value));
      filters.putIfAbsent('toDate', () => _ymd(periodEnd.value));
    }
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await _repository.runReport(
        companyId: companyId,
        fiscalYearId: fiscalYearId,
        report: id,
        filters: Map<String, dynamic>.from(filters),
      );
      if (num != _loads || isClosed) return;
      if (res.title.isNotEmpty) title.value = res.title;
      response.value = res;
    } catch (e, s) {
      if (num != _loads || isClosed) return;
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Report load failed: $e');
      }
      errorMessage.value = e is ApiException
          ? e.message
          : 'Could not run report.';
    } finally {
      if (num == _loads && !isClosed) isLoading.value = false;
    }
  }

  void applyPreset(ReportPresetModel preset) {
    selectedPresetKey.value = preset.key;
    filters.assignAll(preset.filters);
    filterLabels.clear();
    _syncPeriodFromFilters();
    load();
  }

  void applyFilters(
    Map<String, dynamic> nextFilters,
    Map<String, String> nextLabels,
  ) {
    selectedPresetKey.value = '';
    filters.assignAll(nextFilters);
    filterLabels.assignAll(nextLabels);
    _syncPeriodFromFilters();
    load();
  }

  void _shift(int months) {
    final nextStart = DateTime(
      periodStart.value.year,
      periodStart.value.month + months,
      1,
    );
    final nextEnd = DateTime(nextStart.year, nextStart.month + 1, 0);
    periodStart.value = nextStart;
    periodEnd.value = nextEnd;
    _applyPeriodToFilters();
    load();
  }

  void _applyPeriodToFilters() {
    final keys = {for (final f in filterFields) f.key};
    if (keys.contains('fromDate') ||
        keys.contains('toDate') ||
        filters.containsKey('fromDate') ||
        filters.containsKey('toDate') ||
        filterFields.isEmpty) {
      filters['fromDate'] = _ymd(periodStart.value);
      filters['toDate'] = _ymd(periodEnd.value);
    } else if (keys.contains('asOnDate')) {
      filters['asOnDate'] = _ymd(periodEnd.value);
    }
  }

  void previousPeriod() => _shift(-1);
  void nextPeriod() => _shift(1);

  Future<void> pickPeriod(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 2),
      initialDateRange: DateTimeRange(
        start: periodStart.value,
        end: periodEnd.value,
      ),
    );
    if (picked == null) return;
    periodStart.value = picked.start;
    periodEnd.value = picked.end;
    _applyPeriodToFilters();
    load();
  }

  Future<({List<EntryRecordModel> records, String message})> findRecords({
    required String kind,
    String search = '',
  }) => _repository.findRecords(
    companyId: companyId,
    fiscalYearId: fiscalYearId,
    kind: kind,
    search: search,
  );

  /// The full list for a search sheet; null when this kind has none.
  Future<List<EntryRecordModel>> Function()? allRecords(String kind) =>
      ReportViewRepository.canList(kind)
      ? () => _repository.allRecords(
          kind,
          companyId: companyId,
          fiscalYearId: fiscalYearId,
        )
      : null;

  void openRow(Map<String, dynamic> row) {
    final rawOpen = row['open'];
    if (rawOpen is! Map) return;
    final open = ReportOpenModel.fromJson(Map<String, dynamic>.from(rawOpen));
    if (open.kind == 'report' && open.report.isNotEmpty) {
      Get.toNamed(
        AppRoutes.reportView,
        preventDuplicates: false,
        arguments: {
          'id': open.report,
          'title': open.report.replaceAll('_', ' ').capitalize ?? open.report,
          'companyId': companyId,
          'fiscalYearId': fiscalYearId,
          'initialFilters': open.filters,
        },
      );
      return;
    }
    if (open.kind == 'document' && open.documentId.isNotEmpty) {
      _openDocument(open, row);
      return;
    }
    if (open.kind == 'document' || open.kind == 'documents') {
      AppToast.show('Document screen opens here');
    }
  }

  /// The bill screen, headed with what the tapped row already shows.
  void _openDocument(ReportOpenModel open, Map<String, dynamic> row) {
    String first(List<String> keys) {
      for (final k in keys) {
        final value = row[k]?.toString().trim() ?? '';
        if (value.isNotEmpty) return value;
      }
      return '';
    }

    final date = first(const ['date', 'docDate', 'soDate', 'poDate']);
    final parsed = DateTime.tryParse(date);
    final amount = double.tryParse(
      first(const ['total', 'amount', 'net', 'value', 'debit', 'credit']),
    );
    // "SalesInvoice" reads as "Sales Invoice".
    final type = open.documentType.replaceAllMapped(
      RegExp('(?<=[a-z])(?=[A-Z])'),
      (_) => ' ',
    );
    toLight(
      () => BillDetailScreen(
        billNo: first(const [
          'docNo',
          'voucherNo',
          'number',
          'soNumber',
          'poNumber',
        ]),
        partyName: first(const [
          'party',
          'customer',
          'vendor',
          'ledger',
          'particulars',
        ]),
        date: parsed == null
            ? date
            : DateFormat(PrefConfig.dateFormat).format(parsed),
        voucherType: type,
        netAmount: amount?.toFormattedCurrency() ?? '',
        themeColor: kBrandColor,
        transactionId: open.documentId,
        regType: open.documentType,
      ),
    );
  }

  void exportPdf() => AppToast.show('Export is not available for reports yet');
}
