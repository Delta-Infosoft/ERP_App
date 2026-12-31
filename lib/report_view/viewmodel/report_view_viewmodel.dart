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
       _repository = repository ?? ReportViewRepository(),
       _openedWithFilters = initialFilters?.isNotEmpty ?? false {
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
  final bool _openedWithFilters;

  final RxString title;
  final Rxn<ReportItemModel> reportMeta;
  final RxBool isLoading = true.obs;

  /// Another period, tab or filter was chosen: the figures on screen are not
  /// its figures, so a loader stands in for them until the new ones come.
  final RxBool isChanging = false.obs;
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

  /// The period the figures on screen cover, as the server states it: sent no
  /// dates, it answers some reports for the whole year. The date bar's own
  /// dates show while loading, and when the answer names none.
  String get periodText {
    final keys = {for (final f in filterFields) f.key};
    final asOnOnly =
        keys.contains('asOnDate') &&
        !keys.contains('fromDate') &&
        !keys.contains('toDate');
    final own = asOnOnly
        ? 'As on ${AmountFormat.shortDate(periodEnd.value)}'
        : '${AmountFormat.shortDate(periodStart.value)} - ${AmountFormat.shortDate(periodEnd.value)}';
    final answered = response.value?.subtitle ?? '';
    if (isLoading.value) return own;
    return answeredPeriod(answered) ?? own;
  }

  /// Reads "1 Apr 2026 to 31 Mar 2027", "as on 24 Dec 2026", "up to
  /// 24 Dec 2026" or "as on today" off the start of a report's subtitle.
  static String? answeredPeriod(String subtitle) {
    if (subtitle.toLowerCase().startsWith('as on today')) {
      return 'As on ${AmountFormat.shortDate(DateTime.now())}';
    }
    const day = r'(\d{1,2}) ([A-Z][a-z]{2})[a-z]* (\d{4})';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    String? short(RegExpMatch m, int at) {
      final month = months.indexOf(m[at + 1]!) + 1;
      if (month == 0) return null;
      return AmountFormat.shortDate(
        DateTime(int.parse(m[at + 2]!), month, int.parse(m[at]!)),
      );
    }

    final range = RegExp('^$day to $day').firstMatch(subtitle);
    if (range != null) {
      final from = short(range, 1);
      final to = short(range, 4);
      return from == null || to == null ? null : '$from - $to';
    }
    final single = RegExp(
      '^(as on|up to) $day',
      caseSensitive: false,
    ).firstMatch(subtitle);
    final date = single == null ? null : short(single, 2);
    if (date == null) return null;
    return single![1]!.toLowerCase() == 'as on' ? 'As on $date' : 'Up to $date';
  }

  List<ReportPresetModel> get presets => reportMeta.value?.presets ?? const [];
  List<EntryFormFieldModel> get filterFields =>
      reportMeta.value?.filters ?? const [];

  /// The filters the user has set, apart from what the date bar shows and what the report or its selected tab sets by itself.
  List<({String key, String text, bool removable})> get appliedFilters {
    final list = <({String key, String text, bool removable})>[];
    for (final f in filterFields) {
      final value = filters[f.key];
      // The date bar already shows these three.
      final onDateBar =
          supportsPeriod &&
          const ['fromDate', 'toDate', 'asOnDate'].contains(f.key);
      if (onDateBar || _isEmpty(value)) continue;
      final usual = _usualValue(f);
      if (value.toString() == usual?.toString()) continue;
      if (f.type == EntryFieldType.yesno && value != true && usual == null) {
        continue;
      }
      final chosen = f.type == EntryFieldType.choice
          ? f.options
                .firstWhereOrNull((o) => o.value == value.toString())
                ?.label
          : f.type == EntryFieldType.date
          ? _shortDay(value)
          : filterLabels[f.key];
      final text = switch (f.type) {
        EntryFieldType.yesno => value == true ? f.label : '${f.label}: No',
        EntryFieldType.record =>
          chosen == null ? f.label : '${f.label}: $chosen',
        _ => '${f.label}: ${chosen ?? value}',
      };
      list.add((key: f.key, text: text, removable: !f.required));
    }
    return list;
  }

  static String? _shortDay(dynamic value) {
    final date = DateTime.tryParse(value.toString());
    return date == null ? null : AmountFormat.shortDate(date);
  }

  dynamic _usualValue(EntryFormFieldModel f) =>
      presets
          .firstWhereOrNull((p) => p.key == selectedPresetKey.value)
          ?.filters[f.key] ??
      f.defaultValue;

  /// Puts one filter back to what the report uses by itself.
  void removeFilter(String key) {
    final field = filterFields.firstWhereOrNull((f) => f.key == key);
    if (field == null) return;
    final next = Map<String, dynamic>.from(filters);
    final usual = _usualValue(field);
    if (usual == null) {
      next.remove(key);
    } else {
      next[key] = usual;
    }
    applyFilters(next, Map<String, String>.from(filterLabels)..remove(key));
  }

  bool get supportsPeriod {
    final keys = {for (final f in filterFields) f.key};
    return keys.contains('fromDate') ||
        keys.contains('toDate') ||
        keys.contains('asOnDate') ||
        filters.containsKey('fromDate') ||
        filters.containsKey('toDate');
  }

  int _loads = 0;

  /// The list for a missing required choice opens by itself only once.
  bool askedForRecord = false;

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

  /// With no date chosen the server answers for the financial year up to
  /// today, so the date bar says that from the start. The ledger statement and
  /// the day book send the bar's own dates, which stay on the current month.
  void _showDefaultPeriod() {
    if (id == 'ledger_statement' || id == 'day_book') return;
    final asOn = DateTime.tryParse(filters['asOnDate']?.toString() ?? '');
    if (asOn != null) {
      periodEnd.value = asOn;
      return;
    }
    if (filters.containsKey('fromDate') || filters.containsKey('toDate')) {
      return;
    }
    final now = DateTime.now();
    // The year's name ("2026-27") says when it began, on 1 April.
    final year =
        int.tryParse(PrefConfig.finYearName.split('-').first.trim()) ??
        (now.month >= 4 ? now.year : now.year - 1);
    final start = DateTime(year, 4);
    final yearEnd = DateTime(year + 1, 3, 31);
    var end = DateTime(now.year, now.month, now.day);
    if (end.isAfter(yearEnd)) end = yearEnd;
    if (end.isBefore(start)) end = start;
    periodStart.value = start;
    periodEnd.value = end;
  }

  bool _openingTabChosen = false;

  bool _shows(ReportPresetModel p) => p.filters.entries.every(
    (e) => filters[e.key]?.toString() == e.value?.toString(),
  );

  /// The tab whose filters are on screen, the most exact one first.
  ReportPresetModel? get _matchingPreset {
    ReportPresetModel? best;
    for (final p in presets) {
      if (p.filters.isEmpty || !_shows(p)) continue;
      if (best == null || p.filters.length > best.filters.length) best = p;
    }
    return best;
  }

  /// A report with tabs opens on the first one, highlighted, with its figures.
  void _chooseOpeningTab() {
    if (_openingTabChosen || presets.isEmpty) return;
    _openingTabChosen = true;
    final first = presets.first;
    if (_openedWithFilters && filters.isNotEmpty) {
      // Opened from a row: keep what it asked for.
      final match = _matchingPreset;
      if (match != null) {
        selectedPresetKey.value = match.key;
        return;
      }
      for (final e in first.filters.entries) {
        filters.putIfAbsent(e.key, () => e.value);
      }
      if (_shows(first)) selectedPresetKey.value = first.key;
    } else {
      filters.addAll(first.filters);
      selectedPresetKey.value = first.key;
    }
    _syncPeriodFromFilters();
  }

  Future<void> load() async {
    if (isClosed) return;
    _chooseOpeningTab();
    _showDefaultPeriod();
    final run = ++_loads;
    final missing = _missingRequired;
    if (missing.isNotEmpty) {
      // Nothing to ask the server yet.
      response.value = null;
      needsFilters.value = true;
      errorMessage.value =
          'Choose ${missing.map((m) => m.toLowerCase()).join(' and ')} '
          'to run this report.';
      isLoading.value = false;
      isChanging.value = false;
      return;
    }
    needsFilters.value = false;
    // These show the period written on the date bar. Sent nothing, the server
    // answers the Day Book for today only.
    if (id == 'ledger_statement' || id == 'day_book') {
      filters.putIfAbsent('fromDate', () => _ymd(periodStart.value));
      filters.putIfAbsent('toDate', () => _ymd(periodEnd.value));
    }
    // Like the web, the pending order reports open on every order still open:
    // the chosen financial year up to today, written on the date bar.
    if (id.startsWith('pending_') &&
        filterFields.any((f) => f.key == 'fromDate') &&
        !filters.containsKey('fromDate') &&
        !filters.containsKey('toDate')) {
      filters['fromDate'] = _ymd(periodStart.value);
      filters['toDate'] = _ymd(periodEnd.value);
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
      if (run != _loads || isClosed) return;
      if (res.title.isNotEmpty) title.value = res.title;
      response.value = res;
    } catch (e, s) {
      if (run != _loads || isClosed) return;
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Report load failed: $e');
      }
      errorMessage.value = e is ApiException
          ? e.message
          : 'Could not run report.';
      // The screen still holds the earlier figures: say they were not updated.
      if (response.value != null) {
        AppToast.show(errorMessage.value, kind: ToastKind.bad);
      }
    } finally {
      if (run == _loads && !isClosed) {
        isLoading.value = false;
        isChanging.value = false;
      }
    }
  }

  Future<void> _loadChanged() {
    isChanging.value = true;
    return load();
  }

  void applyPreset(ReportPresetModel preset) {
    selectedPresetKey.value = preset.key;
    // A date already chosen stays when the tab changes.
    filters.assignAll({
      for (final k in const ['fromDate', 'toDate', 'asOnDate'])
        if (filters[k] != null) k: filters[k],
      ...preset.filters,
    });
    filterLabels.clear();
    _syncPeriodFromFilters();
    _loadChanged();
  }

  void applyFilters(
    Map<String, dynamic> nextFilters,
    Map<String, String> nextLabels,
  ) {
    filters.assignAll(_withNumbers(nextFilters));
    filterLabels.assignAll(nextLabels);
    // Cleared filters go back to the opening tab.
    if (nextFilters.isEmpty) _openingTabChosen = false;
    final current = presets.firstWhereOrNull(
      (p) => p.key == selectedPresetKey.value,
    );
    selectedPresetKey.value =
        current != null && nextFilters.isNotEmpty && _shows(current)
        ? current.key
        : _matchingPreset?.key ?? '';
    _syncPeriodFromFilters();
    _loadChanged();
  }

  /// A typed box gives text, and the server refuses text where it wants a
  /// number (such as "Rows"). Anything that is not a number is left out.
  Map<String, dynamic> _withNumbers(Map<String, dynamic> values) {
    final next = Map<String, dynamic>.from(values);
    for (final f in filterFields) {
      final value = next[f.key];
      if (f.type != EntryFieldType.number || value is! String) continue;
      final number = num.tryParse(value.trim());
      if (number == null) {
        next.remove(f.key);
      } else {
        next[f.key] = number;
      }
    }
    return next;
  }

  void _shift(int months) {
    // From the month the period ends in: a whole year steps to last month.
    final nextStart = DateTime(
      periodEnd.value.year,
      periodEnd.value.month + months,
      1,
    );
    final nextEnd = DateTime(nextStart.year, nextStart.month + 1, 0);
    periodStart.value = nextStart;
    periodEnd.value = nextEnd;
    _applyPeriodToFilters();
    _loadChanged();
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
    _loadChanged();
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
