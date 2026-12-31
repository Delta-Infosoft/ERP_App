// entry_form_screen.dart
// Dynamic entry form driven by `entry/form`, `records/find`, and `entry/save`.

import 'dart:async';

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_text_field.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/form_widgets.dart';
import 'package:erp_app/entry/model/entry_form_field_model.dart';
import 'package:erp_app/entry/repository/entry_repository.dart';
import 'package:erp_app/entry/view/widget/entry_line_card.dart';
import 'package:erp_app/entry/viewmodel/entry_form_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class EntryFormScreen extends StatelessWidget {
  const EntryFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = (Get.arguments as Map?) ?? const {};
    final code = args['code']?.toString() ?? 'IND';
    final docType = args['documentType']?.toString() ?? 'Indent';
    final initialTitle = args['label']?.toString() ?? '';
    final repo = args['repository'] is EntryRepository
        ? args['repository'] as EntryRepository
        : null;
    final tag = docType;
    final vm = Get.put(
      EntryFormViewModel(
        code: code,
        documentType: docType,
        initialTitle: initialTitle,
        repository: repo,
      ),
      tag: tag,
    );
    final b = AppBrand.of(context);

    Future<void> pickChoice(EntryFormFieldModel f, {int? lineIndex}) async {
      final currentVal = lineIndex == null
          ? vm.values[f.key]?.toString()
          : vm.lines[lineIndex].values[f.key]?.toString();
      final selectedLabel = f.options
          .firstWhereOrNull((o) => o.value == currentVal)
          ?.label;
      final i = await showOptionPicker(
        context,
        title: f.label,
        options: [for (final o in f.options) PickerOption(o.label)],
        selected: selectedLabel,
      );
      if (i == null) return;
      if (lineIndex == null) {
        vm.setValue(f.key, f.options[i].value);
      } else {
        vm.setLineValue(lineIndex, f.key, f.options[i].value);
      }
    }

    Future<void> pickDate(EntryFormFieldModel f, {int? lineIndex}) async {
      final currentStr = lineIndex == null
          ? vm.values[f.key]?.toString() ?? ''
          : vm.lines[lineIndex].values[f.key]?.toString() ?? '';
      final initial = DateTime.tryParse(currentStr) ?? DateTime.now();
      final first =
          DateTime.tryParse(f.min?.toString() ?? '') ?? DateTime(2000);
      final last =
          DateTime.tryParse(f.max?.toString() ?? '') ??
          DateTime(DateTime.now().year + 5);
      final safeInitial = initial.isBefore(first)
          ? first
          : (initial.isAfter(last) ? last : initial);
      final picked = await showDatePicker(
        context: context,
        initialDate: safeInitial,
        firstDate: first,
        lastDate: last,
      );
      if (picked == null) return;
      final ymd =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      if (lineIndex == null) {
        vm.setValue(f.key, ymd);
      } else {
        vm.setLineValue(lineIndex, f.key, ymd);
      }
    }

    Future<void> pickRecord(
      EntryFormFieldModel f, {
      int? lineIndex,
      bool addAsNewLine = false,
    }) async {
      final narrowedBy = vm.dependsValues(f, lineIndex: lineIndex);
      if (f.many && lineIndex == null) {
        final picked = await _showMultiRecordPickerSheet(
          context,
          title: f.label,
          kind: f.recordKind.isEmpty ? 'party' : f.recordKind,
          initialSelected: vm.multiRecords[f.key] ?? const [],
          // The full list would ignore what this one depends on.
          allFn: f.dependsOn.isEmpty
              ? vm.allRecords(f.recordKind.isEmpty ? 'party' : f.recordKind)
              : null,
          searchFn: (q) => vm.findRecords(
            kind: f.recordKind.isEmpty ? 'party' : f.recordKind,
            search: q,
            values: narrowedBy,
          ),
        );
        if (picked != null) vm.setMultiRecords(f.key, picked);
        return;
      }

      final picked = await _showRecordPickerSheet(
        context,
        title: addAsNewLine ? 'Add ${f.label}' : f.label,
        kind: f.recordKind.isEmpty ? 'item' : f.recordKind,
        allFn: f.dependsOn.isEmpty
            ? vm.allRecords(f.recordKind.isEmpty ? 'item' : f.recordKind)
            : null,
        searchFn: (q) => vm.findRecords(
          kind: f.recordKind.isEmpty ? 'item' : f.recordKind,
          search: q,
          values: narrowedBy,
        ),
      );
      if (picked == null) return;
      if (addAsNewLine) {
        vm.addLineWithRecord(picked);
      } else if (lineIndex == null) {
        vm.setRecord(f.key, picked);
      } else {
        vm.setLineRecord(lineIndex, f.key, picked);
      }
    }

    Future<void> handlePickField(
      EntryFormFieldModel f, {
      int? lineIndex,
    }) async {
      switch (f.type) {
        case EntryFieldType.choice:
          await pickChoice(f, lineIndex: lineIndex);
        case EntryFieldType.date:
          await pickDate(f, lineIndex: lineIndex);
        case EntryFieldType.record:
          await pickRecord(f, lineIndex: lineIndex);
        default:
          break;
      }
    }

    Future<void> addLine() async {
      final primary = vm.primaryLineRecordField;
      if (primary != null) {
        await pickRecord(primary, addAsNewLine: true);
      } else {
        vm.addEmptyLine();
      }
    }

    String displayDate(String ymd) {
      final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(ymd);
      if (m == null) return ymd;
      return AmountFormat.date('${m.group(3)}-${m.group(2)}-${m.group(1)}');
    }

    Widget headerInput(EntryFormFieldModel f) {
      switch (f.type) {
        case EntryFieldType.choice:
          final val = vm.values[f.key]?.toString() ?? '';
          final label =
              f.options.firstWhereOrNull((o) => o.value == val)?.label ?? val;
          return PickerField(
            value: label,
            placeholder: 'Select ${f.label.toLowerCase()}',
            onTap: () => pickChoice(f),
          );
        case EntryFieldType.record:
          return PickerField(
            value: vm.recordLabels[f.key],
            placeholder: 'Select ${f.label.toLowerCase()}',
            onTap: () => pickRecord(f),
          );
        case EntryFieldType.date:
          final raw = vm.values[f.key]?.toString() ?? '';
          return PickerField(
            value: raw.isEmpty ? '' : displayDate(raw),
            placeholder: 'Select ${f.label.toLowerCase()}',
            onTap: () => pickDate(f),
          );
        case EntryFieldType.yesno:
          final checked = vm.values[f.key] == true;
          return AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(f.label, style: b.font(size: 14)),
              subtitle: f.help.isNotEmpty
                  ? Text(f.help, style: b.font(size: 12, color: b.textMuted))
                  : null,
              value: checked,
              activeThumbColor: b.brand,
              onChanged: (v) => vm.setValue(f.key, v),
            ),
          );
        case EntryFieldType.multiline:
          return AppTextArea(
            controller: vm.textControllers[f.key]!,
            hint: f.help.isNotEmpty ? f.help : 'Enter ${f.label.toLowerCase()}',
            onChanged: (v) => vm.setValue(f.key, v),
          );
        case EntryFieldType.number:
        case EntryFieldType.qty:
        case EntryFieldType.money:
          return TextField(
            controller: vm.textControllers[f.key]!,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            onChanged: (v) => vm.setValue(f.key, v),
            style: b.font(size: 15),
            decoration: InputDecoration(
              hintText: f.help.isNotEmpty
                  ? f.help
                  : 'Enter ${f.label.toLowerCase()}',
              hintStyle: b.font(size: 14, color: b.hintText),
              suffixText: f.suffix.isNotEmpty ? f.suffix : null,
              filled: true,
              fillColor: b.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: b.inputBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: b.brand, width: 2),
              ),
            ),
          );
        case EntryFieldType.text:
          return AppTextField(
            controller: vm.textControllers[f.key]!,
            hint: f.help.isNotEmpty ? f.help : 'Enter ${f.label.toLowerCase()}',
            borderColor: b.inputBorder,
            onChanged: (v) => vm.setValue(f.key, v),
          );
      }
    }

    // A read-only field is shown but takes no input.
    Widget buildHeaderField(EntryFormFieldModel f) => f.readOnly
        ? IgnorePointer(child: Opacity(opacity: 0.6, child: headerInput(f)))
        : headerInput(f);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: b.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Obx(
              () => DetailHeader(
                title: vm.title,
                subtitle: PrefConfig.companyName,
              ),
            ),
            Expanded(
              child: Obx(() {
                if (vm.isLoading.value) {
                  return Center(
                    child: CircularProgressIndicator(color: b.brand),
                  );
                }
                if (vm.errorMessage.value.isNotEmpty && vm.spec.value == null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: AppCard(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              vm.errorMessage.value,
                              textAlign: TextAlign.center,
                              style: b.font(size: 14, weight: FontWeight.w600),
                            ),
                            const SizedBox(height: 12),
                            ActionButton(
                              label: 'Retry',
                              kind: ActionKind.soft,
                              onTap: vm.load,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return TabBody(
                  children: [
                    // Rights checked
                    AppCard(
                      color: b.badgeOkBg,
                      borderColor: b.badgeOkBorder,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppIcon(
                            AppIcons.shieldCheck,
                            size: 18,
                            color: b.badgeOkText,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: b.font(size: 13, color: b.badgeOkText),
                                children: [
                                  TextSpan(
                                    text: 'Rights checked. ',
                                    style: b.font(
                                      size: 13,
                                      weight: FontWeight.w700,
                                      color: b.badgeOkText,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        '${PrefConfig.userRole} can create ${vm.doc.name}.',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Server notes (yellow box on top)
                    if (vm.notes.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      NoteCard(
                        icon: AppIcons.info,
                        text: TextSpan(text: vm.notes.join('\n')),
                      ),
                    ],
                    // Dynamic header fields
                    for (final f in vm.fields) ...[
                      const SizedBox(height: 14),
                      if (f.type != EntryFieldType.yesno)
                        FieldLabel(f.label, required: f.required),
                      buildHeaderField(f),
                      if (f.help.isNotEmpty &&
                          f.type != EntryFieldType.yesno &&
                          (f.type == EntryFieldType.choice ||
                              f.type == EntryFieldType.record ||
                              f.type == EntryFieldType.date)) ...[
                        const SizedBox(height: 4),
                        Text(
                          f.help,
                          style: b.font(size: 11, color: b.textMuted),
                        ),
                      ],
                    ],
                    // Dynamic line items
                    if (vm.linesSpec != null) ...[
                      SectionHeader(
                        title: '${vm.linesSpec!.label} (${vm.lines.length})',
                        action: '+ Add',
                        onAction: addLine,
                      ),
                      if (vm.lines.isEmpty)
                        DashedAddButton(
                          label:
                              'Add first ${vm.linesSpec!.label.toLowerCase()}',
                          onTap: addLine,
                        ),
                      for (var i = 0; i < vm.lines.length; i++) ...[
                        EntryLineCard(
                          key: ValueKey('line-$i-${vm.lines.length}'),
                          index: i,
                          row: vm.lines[i],
                          fields: vm.linesSpec!.fields,
                          primaryRecordField: vm.primaryLineRecordField,
                          onRemove: () => vm.removeLine(i),
                          onStepQty: (k, d) => vm.changeLineQty(i, k, d),
                          onChanged: (k, v) => vm.setLineValue(i, k, v),
                          onPickField: (f) => handlePickField(f, lineIndex: i),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ],
                );
              }),
            ),
            Obx(() {
              if (vm.isLoading.value || vm.spec.value == null) {
                return const SizedBox.shrink();
              }
              return BottomActionBar(
                children: [
                  for (final act in vm.actions)
                    Expanded(
                      child: ActionButton(
                        label: act.label,
                        kind: act.submit ? ActionKind.ok : ActionKind.soft,
                        large: true,
                        onTap: vm.isSaving.value || !act.allowed
                            ? null
                            : () => vm.submitAction(act),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

Future<EntryRecordModel?> _showRecordPickerSheet(
  BuildContext context, {
  required String title,
  required String kind,
  Future<List<EntryRecordModel>> Function()? allFn,
  required Future<({List<EntryRecordModel> records, String message})> Function(
    String query,
  )
  searchFn,
}) {
  return showModalBottomSheet<EntryRecordModel>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppBrand.of(context).surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheet) => _RecordPickerSheet(
      title: title,
      kind: kind,
      allFn: allFn,
      searchFn: searchFn,
    ),
  );
}

Future<List<EntryRecordModel>?> _showMultiRecordPickerSheet(
  BuildContext context, {
  required String title,
  required String kind,
  Future<List<EntryRecordModel>> Function()? allFn,
  required List<EntryRecordModel> initialSelected,
  required Future<({List<EntryRecordModel> records, String message})> Function(
    String query,
  )
  searchFn,
}) {
  return showModalBottomSheet<List<EntryRecordModel>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppBrand.of(context).surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheet) => _RecordPickerSheet(
      title: title,
      kind: kind,
      multi: true,
      initialSelected: initialSelected,
      allFn: allFn,
      searchFn: searchFn,
    ),
  );
}

class _RecordPickerSheet extends StatefulWidget {
  final String title;
  final String kind;
  final bool multi;
  final List<EntryRecordModel> initialSelected;

  /// Lists everything before anything is typed.
  final Future<List<EntryRecordModel>> Function()? allFn;
  final Future<({List<EntryRecordModel> records, String message})> Function(
    String query,
  )
  searchFn;

  const _RecordPickerSheet({
    required this.title,
    required this.kind,
    this.multi = false,
    this.initialSelected = const [],
    this.allFn,
    required this.searchFn,
  });

  @override
  State<_RecordPickerSheet> createState() => _RecordPickerSheetState();
}

class _RecordPickerSheetState extends State<_RecordPickerSheet> {
  final TextEditingController _ctrl = TextEditingController();
  Timer? _debounce;
  bool _loading = false;
  String _message = '';
  List<EntryRecordModel> _records = const [];
  final Map<String, EntryRecordModel> _picked = {};

  /// Section titles, by the row each one stands above.
  Map<int, String> _headers = const {};

  /// The vendor box opens with recently used names and those with payment due.
  bool get _sections => widget.kind == 'vendor';

  /// A store list and a form's own list open with nothing typed; the large
  /// master lists need 2 letters before they are searched.
  bool get _opensEmpty => !const {
    'customer',
    'vendor',
    'party',
    'ledger',
    'item',
  }.contains(widget.kind);

  @override
  void initState() {
    super.initState();
    for (final r in widget.initialSelected) {
      _picked[r.id] = r;
    }
    if (_opensEmpty) {
      _runSearch('');
      return;
    }
    _narrow('');
    if (widget.allFn != null) _showAll();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  List<EntryRecordModel>? _all;

  Future<void> _showAll() async {
    setState(() => _loading = true);
    try {
      _all = await widget.allFn!();
    } catch (_) {
      // No right to that report: searching by name still works.
    }
    if (!mounted || _ctrl.text.trim().length >= 2) return;
    _narrow(_ctrl.text.trim());
  }

  /// Too short to search: narrows the full list instead.
  void _narrow(String typed) {
    final part = typed.toLowerCase();
    bool matches(EntryRecordModel r) => r.name.toLowerCase().contains(part);
    final recent = [
      if (_sections)
        for (final name in PrefConfig.recentVendors)
          if (name.toLowerCase().contains(part))
            EntryRecordModel(id: '', name: name),
    ];
    final due = (_all ?? const <EntryRecordModel>[]).where(matches).toList();
    setState(() {
      _records = [...recent, ...due];
      _headers = {
        if (recent.isNotEmpty) 0: 'Recently used',
        if (_sections && due.isNotEmpty) recent.length: 'With payment due',
      };
      _message = _records.isEmpty ? 'Type at least 2 letters to search' : '';
      _loading = false;
    });
  }

  /// A name from the full list has a name only; its id, unit and decimals are
  /// looked up.
  Future<void> _select(EntryRecordModel record) async {
    var found = record;
    if (record.id.isEmpty) {
      final name = record.name.trim().toLowerCase();
      final already = _picked.values.toList().firstWhereOrNull(
        (r) => r.name.trim().toLowerCase() == name,
      );
      if (already != null) {
        setState(() => _picked.remove(already.id));
        return;
      }
      try {
        final res = await widget.searchFn(record.name);
        if (!mounted) return;
        final match = res.records.firstWhereOrNull(
          (r) => r.name.trim().toLowerCase() == name,
        );
        if (match == null) {
          AppToast.show('Could not select this name', kind: ToastKind.bad);
          return;
        }
        found = match;
      } catch (e) {
        if (!mounted) return;
        AppToast.show(
          e is ApiException ? e.message : 'Could not select this name',
          kind: ToastKind.bad,
        );
        return;
      }
    }
    if (_sections) PrefConfig.addRecentVendor(found.name);
    if (!widget.multi) {
      Navigator.of(context).pop(found);
      return;
    }
    setState(() {
      if (_picked.remove(found.id) == null) _picked[found.id] = found;
    });
  }

  Future<void> _runSearch(String query) async {
    setState(() {
      _loading = true;
      _message = '';
    });
    try {
      final res = await widget.searchFn(query);
      // An answer for text that has since changed is dropped.
      if (!mounted || query != _ctrl.text.trim()) return;
      setState(() {
        _records = res.records;
        _headers = const {};
        _message = res.message.isNotEmpty
            ? res.message
            : (res.records.isEmpty ? 'No matching records found' : '');
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _message = e is ApiException ? e.message : 'Could not search records.';
      });
      AppToast.show(_message, kind: ToastKind.bad);
    }
  }

  void _onChanged(String val) {
    _debounce?.cancel();
    final q = val.trim();
    if (!_opensEmpty && q.length < 2) {
      _narrow(q);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () => _runSearch(q));
  }

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: b.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.title,
                            style: b.font(size: 16, weight: FontWeight.w700),
                          ),
                        ),
                        if (widget.multi)
                          ActionButton(
                            label: 'Done (${_picked.length})',
                            kind: ActionKind.ok,
                            onTap: () => Navigator.of(
                              context,
                            ).pop(_picked.values.toList()),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _ctrl,
                      hint: _opensEmpty
                          ? 'Filter ${widget.title.toLowerCase()}...'
                          : 'Search ${widget.title.toLowerCase()}...',
                      onChanged: _onChanged,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? Center(child: CircularProgressIndicator(color: b.brand))
                    : _records.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _message,
                            textAlign: TextAlign.center,
                            style: b.font(size: 13, color: b.textMuted),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        itemCount: _records.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final r = _records[i];
                          final isSelected = r.id.isNotEmpty
                              ? _picked.containsKey(r.id)
                              : _picked.values.any((p) => p.name == r.name);
                          final sub = [
                            if (r.code.isNotEmpty) r.code,
                            if (r.unit.isNotEmpty) r.unit,
                            if (r.detail.isNotEmpty) r.detail,
                          ].join(' · ');
                          final card = AppCard(
                            borderColor: isSelected ? b.brand : null,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            onTap: () => _select(r),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.name,
                                        style: b.font(
                                          size: 14,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                      if (sub.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          sub,
                                          style: b.font(
                                            size: 12,
                                            color: b.textMuted,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  AppIcon(
                                    AppIcons.check,
                                    size: 18,
                                    color: b.brand,
                                  ),
                              ],
                            ),
                          );
                          final header = _headers[i];
                          if (header == null) return card;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(
                                  header,
                                  style: b.font(
                                    size: 12,
                                    weight: FontWeight.w700,
                                    color: b.textMuted,
                                  ),
                                ),
                              ),
                              card,
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
