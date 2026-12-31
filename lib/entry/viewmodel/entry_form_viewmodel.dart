// entry_form_viewmodel.dart
// Dynamic entry form backed by `entry/form`, `records/find`, and `entry/save`.

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/approvals/viewmodel/approvals_viewmodel.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_loader.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/entry/model/entry_form_field_model.dart';
import 'package:erp_app/entry/repository/entry_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// What the submitted screen shows.
class EntryResult {
  final String code;
  final String documentType;
  final String no;
  final String status;
  final String waitingOn;
  final String message;
  final String warning;
  final int itemCount;
  final bool sentForApproval;

  EntryResult({
    required this.code,
    required this.documentType,
    required this.no,
    required this.status,
    required this.waitingOn,
    required this.message,
    required this.warning,
    required this.itemCount,
    required this.sentForApproval,
  });
}

class EntryFormViewModel extends GetxController {
  EntryFormViewModel({
    required this.code,
    required this.documentType,
    this.initialTitle = '',
    EntryRepository? repository,
  }) : _repository = repository ?? EntryRepository();

  final String code;
  final String documentType;
  final String initialTitle;
  final EntryRepository _repository;

  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxString errorMessage = ''.obs;
  final Rxn<EntryFormSpecModel> spec = Rxn<EntryFormSpecModel>();

  /// Header field values (key -> String | bool | List<String>).
  final RxMap<String, dynamic> values = <String, dynamic>{}.obs;

  /// Display names for selected header `record` fields (key -> label or list of labels).
  final RxMap<String, String> recordLabels = <String, String>{}.obs;

  /// Multi-select record objects (key -> list of EntryRecordModel).
  final RxMap<String, List<EntryRecordModel>> multiRecords =
      <String, List<EntryRecordModel>>{}.obs;

  /// Line items.
  final RxList<EntryLineRowModel> lines = <EntryLineRowModel>[].obs;

  /// Text controllers for header text/multiline/number/qty/money fields.
  final Map<String, TextEditingController> textControllers = {};

  DocTypeModel get doc => DocTypeModel.of(code);

  String get title {
    final s = spec.value?.title ?? '';
    if (s.isNotEmpty) return s;
    if (initialTitle.isNotEmpty) return 'New $initialTitle';
    return 'New ${doc.name}';
  }

  List<EntryFormFieldModel> get fields => spec.value?.fields ?? const [];
  EntryLinesSpecModel? get linesSpec => spec.value?.lines;
  List<String> get notes => spec.value?.notes ?? const [];

  /// The form's buttons. One the server does not allow stays on screen,
  /// greyed out; `notes` says why.
  List<EntryActionModel> get actions {
    final raw = spec.value?.actions ?? const [];
    if (raw.isNotEmpty) return raw;
    return const [
      EntryActionModel(
        key: 'submit',
        label: 'Submit',
        submit: true,
        allowed: true,
      ),
    ];
  }

  /// The record a line is added for: the form's `idKey` field, or else its
  /// first record field.
  EntryFormFieldModel? get primaryLineRecordField {
    final records = [
      for (final f in linesSpec?.fields ?? const <EntryFormFieldModel>[])
        if (f.type == EntryFieldType.record) f,
    ];
    return records.firstWhereOrNull((f) => f.key == linesSpec?.idKey) ??
        records.firstOrNull;
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    for (final c in textControllers.values) {
      c.dispose();
    }
    super.onClose();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await _repository.getForm(documentType);
      if (isClosed) return;
      spec.value = res;
      for (final c in textControllers.values) {
        c.dispose();
      }
      textControllers.clear();
      values.clear();
      _headerPicks.clear();
      recordLabels.clear();
      multiRecords.clear();
      lines.clear();

      for (final f in res.fields) {
        if (_isTextInput(f.type)) {
          final def = f.defaultValue?.toString() ?? '';
          textControllers[f.key] = TextEditingController(text: def);
          if (def.isNotEmpty) values[f.key] = def;
        } else if (f.type == EntryFieldType.yesno) {
          values[f.key] = f.defaultValue == true;
        } else if (f.defaultValue != null) {
          if (f.type == EntryFieldType.date &&
              f.defaultValue.toString().toLowerCase() == 'today') {
            values[f.key] = _ymd(DateTime.now());
          } else {
            values[f.key] = f.defaultValue;
          }
        }
      }
    } catch (e, s) {
      if (isClosed) return;
      if (e is! ApiException) {
        AppErrorReporter.report(
          e,
          s,
          reason: 'Entry form load ($documentType)',
        );
      }
      errorMessage.value = e is ApiException
          ? e.message
          : 'Could not load the form.';
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  static bool _isTextInput(EntryFieldType t) =>
      t == EntryFieldType.text ||
      t == EntryFieldType.multiline ||
      t == EntryFieldType.number ||
      t == EntryFieldType.qty ||
      t == EntryFieldType.money;

  static String _ymd(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void setValue(String key, dynamic value) {
    final changed = '${values[key]}' != '$value';
    values[key] = value;
    if (changed) _clearDependents(key);
  }

  void setRecord(String key, EntryRecordModel record) {
    final changed = values[key] != record.id;
    values[key] = record.id;
    recordLabels[key] = record.name;
    if (changed) _clearDependents(key);
    final before = _headerPicks[key];
    _headerPicks[key] = record;
    for (final k in before?.fill.keys ?? const <String>[]) {
      if (!record.fill.containsKey(k)) _setHeaderFill(k, null);
    }
    record.fill.forEach(_setHeaderFill);
  }

  void setMultiRecords(String key, List<EntryRecordModel> records) {
    final ids = [for (final r in records) r.id];
    final changed = '${values[key]}' != '$ids';
    multiRecords[key] = records;
    values[key] = ids;
    recordLabels[key] = records.map((r) => r.name).join(', ');
    if (changed) _clearDependents(key);
  }

  /// An answer changed: empty what was picked from it, in the header and lines.
  void _clearDependents(String key) {
    for (final f in fields) {
      if (!f.dependsOn.contains(key) || !values.containsKey(f.key)) continue;
      values.remove(f.key);
      recordLabels.remove(f.key);
      multiRecords.remove(f.key);
      textControllers[f.key]?.clear();
      for (final k
          in _headerPicks.remove(f.key)?.fill.keys ?? const <String>[]) {
        _setHeaderFill(k, null);
      }
      _clearDependents(f.key);
    }

    final lineFields = linesSpec?.fields ?? const <EntryFormFieldModel>[];
    // A line field of the same name is answered on the line, not in the header.
    if (lineFields.any((f) => f.key == key)) return;
    final primary = primaryLineRecordField;
    var removed = 0;
    for (var i = lines.length - 1; i >= 0; i--) {
      for (final f in lineFields) {
        if (!f.dependsOn.contains(key) || !lines[i].values.containsKey(f.key)) {
          continue;
        }
        // A line without the record it was added for is of no use.
        if (f.key == primary?.key) {
          lines.removeAt(i);
          removed++;
          break;
        }
        _clearLineValue(i, f.key);
      }
    }
    if (removed > 0) {
      AppToast.show('Lines that no longer match were removed');
    }
  }

  void _clearLineValue(int index, String key) {
    final row = lines[index];
    final next = Map<String, dynamic>.from(row.values)..remove(key);
    _applyLineFill(next, const {}, before: row.selectedRecords[key]);
    lines[index] = row.copyWith(
      values: next,
      selectedRecords: Map<String, EntryRecordModel>.from(row.selectedRecords)
        ..remove(key),
      redraw: true,
    );
    _clearLineDependents(index, key);
  }

  void _clearLineDependents(int index, String key) {
    for (final f in linesSpec?.fields ?? const <EntryFormFieldModel>[]) {
      if (f.dependsOn.contains(key) && lines[index].values.containsKey(f.key)) {
        _clearLineValue(index, f.key);
      }
    }
  }

  Future<({List<EntryRecordModel> records, String message})> findRecords({
    required String kind,
    String search = '',
    Map<String, dynamic> values = const {},
  }) => _repository.findRecords(kind: kind, search: search, values: values);

  /// The answers a picker's list depends on: from its own line first, then from
  /// the header.
  Map<String, dynamic> dependsValues(EntryFormFieldModel f, {int? lineIndex}) {
    final row = lineIndex == null ? null : lines[lineIndex].values;
    return {
      for (final key in f.dependsOn)
        if (_hasAnswer(row?[key] ?? values[key])) key: row?[key] ?? values[key],
    };
  }

  /// Header picks that set other fields, by the picking field's key.
  final Map<String, EntryRecordModel> _headerPicks = {};

  List<EntryFormFieldModel> get _lineFields =>
      linesSpec?.fields ?? const <EntryFormFieldModel>[];

  /// A filled value in the form the field holds it.
  static dynamic _asValue(EntryFormFieldModel? f, dynamic v) {
    if (v == null || f?.type == EntryFieldType.yesno) return v;
    if (v is num && v == v.truncate()) return v.truncate().toString();
    return '$v';
  }

  void _setHeaderFill(String key, dynamic value) {
    final f = fields.firstWhereOrNull((f) => f.key == key);
    final next = _asValue(f, value);
    textControllers[key]?.text = next?.toString() ?? '';
    recordLabels.remove(key);
    if (next == null) {
      final had = values.containsKey(key);
      values.remove(key);
      if (had) _clearDependents(key);
    } else {
      setValue(key, next);
    }
  }

  /// A pick on a line: empties what the record before it had set, then sets the
  /// new record's fields on the line, or in the header for a header field.
  void _applyLineFill(
    Map<String, dynamic> row,
    Map<String, dynamic> fill, {
    EntryRecordModel? before,
  }) {
    final lineKeys = {for (final f in _lineFields) f.key};
    final headerKeys = {for (final f in fields) f.key};
    for (final key in before?.fill.keys ?? const <String>[]) {
      if (!fill.containsKey(key)) row.remove(key);
    }
    for (final e in fill.entries) {
      if (!lineKeys.contains(e.key) && headerKeys.contains(e.key)) {
        _setHeaderFill(e.key, e.value);
      } else {
        row[e.key] = _asValue(
          _lineFields.firstWhereOrNull((f) => f.key == e.key),
          e.value,
        );
      }
    }
  }

  static bool _hasAnswer(Object? v) =>
      v != null && '$v'.trim().isNotEmpty && !(v is List && v.isEmpty);

  Future<List<EntryRecordModel>> Function()? allRecords(String kind) =>
      _repository.allRecords(kind);

  void addLineWithRecord(EntryRecordModel record) {
    final specLines = linesSpec;
    final primary = primaryLineRecordField;
    final uniqueKey = specLines?.uniqueBy;
    if (uniqueKey != null &&
        uniqueKey.isNotEmpty &&
        primary != null &&
        uniqueKey == primary.key) {
      final exists = lines.any((l) => l.values[uniqueKey] == record.id);
      if (exists) {
        AppToast.show('${record.name} is already added', kind: ToastKind.bad);
        return;
      }
    }

    final map = <String, dynamic>{};
    final recMap = <String, EntryRecordModel>{};
    if (primary != null) {
      map[primary.key] = record.id;
      recMap[primary.key] = record;
    }
    for (final f in specLines?.fields ?? const <EntryFormFieldModel>[]) {
      if (primary != null && f.key == primary.key) continue;
      if (f.defaultValue != null) {
        map[f.key] = f.defaultValue.toString();
      } else if (f.type == EntryFieldType.qty ||
          f.type == EntryFieldType.number) {
        map[f.key] = '1';
      } else if (f.type == EntryFieldType.yesno) {
        map[f.key] = false;
      }
    }
    _applyLineFill(map, record.fill);
    lines.add(EntryLineRowModel(values: map, selectedRecords: recMap));
  }

  void addEmptyLine() {
    final map = <String, dynamic>{};
    for (final f in linesSpec?.fields ?? const <EntryFormFieldModel>[]) {
      if (f.defaultValue != null) {
        map[f.key] = f.defaultValue.toString();
      } else if (f.type == EntryFieldType.qty ||
          f.type == EntryFieldType.number) {
        map[f.key] = '1';
      } else if (f.type == EntryFieldType.yesno) {
        map[f.key] = false;
      }
    }
    lines.add(EntryLineRowModel(values: map));
  }

  void removeLine(int index) => lines.removeAt(index);

  void setLineValue(int index, String key, dynamic value) {
    final row = lines[index];
    final changed = '${row.values[key]}' != '$value';
    final next = Map<String, dynamic>.from(row.values)..[key] = value;
    lines[index] = row.copyWith(values: next);
    if (changed) _clearLineDependents(index, key);
  }

  void setLineRecord(int index, String key, EntryRecordModel record) {
    final uniqueKey = linesSpec?.uniqueBy;
    if (uniqueKey == key) {
      final exists = lines.asMap().entries.any(
        (e) => e.key != index && e.value.values[key] == record.id,
      );
      if (exists) {
        AppToast.show(
          '${record.name} is already selected',
          kind: ToastKind.bad,
        );
        return;
      }
    }
    final row = lines[index];
    final nextVals = Map<String, dynamic>.from(row.values)..[key] = record.id;
    final nextRecs = Map<String, EntryRecordModel>.from(row.selectedRecords)
      ..[key] = record;
    _applyLineFill(nextVals, record.fill, before: row.selectedRecords[key]);
    lines[index] = row.copyWith(
      values: nextVals,
      selectedRecords: nextRecs,
      redraw: true,
    );
    if (row.values[key] != record.id) _clearLineDependents(index, key);
  }

  void changeLineQty(int index, String key, int delta) {
    final current =
        double.tryParse(lines[index].values[key]?.toString() ?? '') ?? 1;
    final next = (current + delta).clamp(1, 999999);
    final str = next == next.roundToDouble()
        ? next.toInt().toString()
        : next.toString();
    setLineValue(index, key, str);
  }

  String? _validateField(
    EntryFormFieldModel f,
    dynamic val,
    Map<String, dynamic> scopeValues,
  ) {
    final str = val?.toString().trim() ?? '';
    final isEmpty =
        val == null ||
        (val is String && str.isEmpty) ||
        (val is List && val.isEmpty);

    if (f.required && isEmpty) {
      return '${f.label} is required';
    }
    if (isEmpty) return null;

    if (f.maxLength != null && str.length > f.maxLength!) {
      return '${f.label} must be at most ${f.maxLength} characters';
    }

    if (f.type == EntryFieldType.number ||
        f.type == EntryFieldType.qty ||
        f.type == EntryFieldType.money) {
      final numVal = double.tryParse(str);
      if (numVal == null) return '${f.label} must be a valid number';
      final minVal = double.tryParse(f.min?.toString() ?? '');
      final maxVal = double.tryParse(f.max?.toString() ?? '');
      if (minVal != null && numVal < minVal) {
        return '${f.label} must be at least ${f.min}';
      }
      if (maxVal != null && numVal > maxVal) {
        return '${f.label} must be at most ${f.max}';
      }
    }

    if (f.type == EntryFieldType.date) {
      final dt = DateTime.tryParse(str);
      if (dt == null) return '${f.label} must be a valid date';
      final minDt = DateTime.tryParse(f.min?.toString() ?? '');
      final maxDt = DateTime.tryParse(f.max?.toString() ?? '');
      if (minDt != null && dt.isBefore(minDt)) {
        return '${f.label} cannot be before ${f.min}';
      }
      if (maxDt != null && dt.isAfter(maxDt)) {
        return '${f.label} cannot be after ${f.max}';
      }
      if (f.notBefore.isNotEmpty) {
        final otherStr = scopeValues[f.notBefore]?.toString() ?? '';
        final otherDt = DateTime.tryParse(otherStr);
        if (otherDt != null && dt.isBefore(otherDt)) {
          return '${f.label} cannot be before $otherStr';
        }
      }
    }

    if (f.not.isNotEmpty) {
      final other = scopeValues[f.not]?.toString().trim() ?? '';
      if (other.isNotEmpty && str == other) {
        return '${f.label} must be different';
      }
    }

    return null;
  }

  /// A save whose answer was lost: it may already exist, so it is never sent again
  /// from this form. The user checks the entries first.
  bool _maybeSaved = false;

  Future<void> submitAction(EntryActionModel action) async {
    if (isSaving.value || !action.allowed) return;
    if (_maybeSaved) {
      AppToast.show(
        'The last save may have gone through. Check your entries, then open a new form.',
        kind: ToastKind.bad,
      );
      return;
    }

    // Validate header fields
    for (final f in fields) {
      final err = _validateField(f, values[f.key], values);
      if (err != null) {
        AppToast.show(err, kind: ToastKind.bad);
        return;
      }
    }

    // Validate lines
    final specLines = linesSpec;
    if (specLines != null) {
      if (lines.length < specLines.min) {
        AppToast.show(
          'Add at least ${specLines.min} ${specLines.label.toLowerCase()}',
          kind: ToastKind.bad,
        );
        return;
      }
      final seenUnique = <String>{};
      for (var i = 0; i < lines.length; i++) {
        final row = lines[i].values;
        final idKey = specLines.idKey;
        if (idKey != null && idKey.isNotEmpty && !_hasAnswer(row[idKey])) {
          final name =
              specLines.fields.firstWhereOrNull((f) => f.key == idKey)?.label ??
              'An item';
          AppToast.show('Row ${i + 1}: $name is required', kind: ToastKind.bad);
          return;
        }
        for (final lf in specLines.fields) {
          final err = _validateField(lf, row[lf.key], row);
          if (err != null) {
            AppToast.show('Row ${i + 1}: $err', kind: ToastKind.bad);
            return;
          }
        }
        final uk = specLines.uniqueBy;
        if (uk != null && uk.isNotEmpty) {
          final v = row[uk]?.toString() ?? '';
          if (v.isNotEmpty && !seenUnique.add(v)) {
            AppToast.show(
              'Duplicate entry in ${specLines.label}',
              kind: ToastKind.bad,
            );
            return;
          }
        }
      }
    }

    isSaving.value = true;
    try {
      final cleanValues = <String, dynamic>{};
      for (final f in fields) {
        final v = values[f.key];
        if (v == null) continue;
        if (v is String && v.trim().isEmpty) continue;
        if (v is List && v.isEmpty) continue;
        cleanValues[f.key] = v is String ? v.trim() : v;
      }
      // A pick may set a header value the form does not show.
      for (final pick in _headerPicks.values) {
        for (final key in pick.fill.keys) {
          if (values[key] != null) cleanValues[key] = values[key];
        }
      }

      final cleanLines = <Map<String, dynamic>>[
        for (final row in lines)
          {
            for (final e in row.values.entries)
              if (e.value != null && e.value.toString().trim().isNotEmpty)
                e.key: e.value is String ? e.value.toString().trim() : e.value,
          },
      ];

      final (res, sentForApproval) = await withLoader(() async {
        final res = await _repository.saveEntry(
          documentType: spec.value?.documentType.isNotEmpty == true
              ? spec.value!.documentType
              : documentType,
          submit: action.submit,
          values: cleanValues,
          lines: cleanLines,
        );

        final sentForApproval =
            res.approvalStatus.toLowerCase() == 'pending' ||
            res.waitingOn.isNotEmpty;

        if (sentForApproval && Get.isRegistered<ApprovalsViewModel>()) {
          await Get.find<ApprovalsViewModel>().load();
        }
        return (res, sentForApproval);
      }, text: 'Saving…');

      Get.offNamed(
        AppRoutes.entryDone,
        arguments: EntryResult(
          code: code,
          documentType: res.documentType.isNotEmpty
              ? res.documentType
              : documentType,
          no: res.number,
          status: res.status,
          waitingOn: res.waitingOn,
          message: res.message,
          warning: res.warning,
          itemCount: lines.length,
          sentForApproval: sentForApproval,
        ),
      );
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Entry submit ($documentType)');
      }
      if (e is ApiException && e.lost) {
        _maybeSaved = true;
        AppToast.show(
          'No answer from the server. It may have been saved: check your entries before trying again.',
          kind: ToastKind.bad,
        );
      } else {
        AppToast.show(
          e is ApiException ? e.message : 'Could not submit. Please try again',
          kind: ToastKind.bad,
        );
      }
    } finally {
      if (!isClosed) isSaving.value = false;
    }
  }
}
