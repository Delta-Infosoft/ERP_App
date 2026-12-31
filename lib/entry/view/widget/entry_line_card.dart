// entry_line_card.dart
// One dynamic line item on an entry form: record title + delete, qty stepper, and any custom line fields.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_text_field.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/form_widgets.dart';
import 'package:erp_app/entry/model/entry_form_field_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EntryLineCard extends StatelessWidget {
  final int index;
  final EntryLineRowModel row;
  final List<EntryFormFieldModel> fields;
  final EntryFormFieldModel? primaryRecordField;
  final VoidCallback onRemove;
  final void Function(String key, int delta) onStepQty;
  final void Function(String key, dynamic value) onChanged;
  final Future<void> Function(EntryFormFieldModel field) onPickField;

  const EntryLineCard({
    super.key,
    required this.index,
    required this.row,
    required this.fields,
    required this.primaryRecordField,
    required this.onRemove,
    required this.onStepQty,
    required this.onChanged,
    required this.onPickField,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final primaryRec = primaryRecordField != null
        ? row.selectedRecords[primaryRecordField!.key]
        : null;

    final qtyField = fields.cast<EntryFormFieldModel?>().firstWhere(
      (f) => f!.type == EntryFieldType.qty,
      orElse: () => null,
    );

    final extraFields = [
      for (final f in fields)
        if (f.key != primaryRecordField?.key && f.key != qtyField?.key) f,
    ];

    final title = primaryRec?.name ?? 'Row ${index + 1}';
    final sub = [
      if (primaryRec != null && primaryRec.code.isNotEmpty) primaryRec.code,
      if (primaryRec != null && primaryRec.unit.isNotEmpty) primaryRec.unit,
      if (primaryRec != null && primaryRec.detail.isNotEmpty) primaryRec.detail,
    ].join(' · ');

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: b.font(size: 14, weight: FontWeight.w600),
                    ),
                    if (sub.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(sub, style: b.font(size: 12, color: b.textMuted)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Remove item',
                child: Material(
                  color: b.toastBadBg,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: onRemove,
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: Center(
                        child: AppIcon(
                          AppIcons.trash,
                          size: 18,
                          color: b.amountDr,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (qtyField != null) ...[
            const SizedBox(height: 10),
            _locked(
              qtyField,
              Row(
                children: [
                  Text(
                    qtyField.label,
                    style: b.font(size: 12, color: b.textMuted),
                  ),
                  if (qtyField.required)
                    Text(' *', style: b.font(size: 12, color: b.amountDr)),
                  const Spacer(),
                  QtyStepper(
                    text:
                        '${row.values[qtyField.key] ?? '1'}${primaryRec != null && primaryRec.unit.isNotEmpty ? ' ${primaryRec.unit}' : ''}',
                    onDec: () => onStepQty(qtyField.key, -1),
                    onInc: () => onStepQty(qtyField.key, 1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _locked(
              qtyField,
              SizedBox(
                height: 40,
                child: TextFormField(
                  key: ValueKey('qty-${row.revision}-${qtyField.key}'),
                  initialValue: row.values[qtyField.key]?.toString() ?? '1',
                  onChanged: (v) => onChanged(qtyField.key, v),
                  textAlign: TextAlign.right,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  style: b.font(size: 14),
                  decoration: InputDecoration(
                    hintText: qtyField.label,
                    suffixText: primaryRec?.unit.isNotEmpty == true
                        ? primaryRec!.unit
                        : (qtyField.suffix.isNotEmpty ? qtyField.suffix : null),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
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
                ),
              ),
            ),
          ],
          for (final f in extraFields) ...[
            const SizedBox(height: 10),
            FieldLabel(f.label, required: f.required),
            _locked(
              f,
              KeyedSubtree(
                key: ValueKey('${row.revision}-${f.key}'),
                child: _buildExtraField(context, b, f),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// A read-only field is shown but takes no input.
  Widget _locked(EntryFormFieldModel f, Widget child) => f.readOnly
      ? IgnorePointer(child: Opacity(opacity: 0.6, child: child))
      : child;

  Widget _buildExtraField(
    BuildContext context,
    AppBrand b,
    EntryFormFieldModel f,
  ) {
    final val = row.values[f.key];
    switch (f.type) {
      case EntryFieldType.choice:
        final str = val?.toString() ?? '';
        final optLabel = f.options
            .firstWhere(
              (o) => o.value == str,
              orElse: () => EntryChoiceOption(value: str, label: str),
            )
            .label;
        return PickerField(
          value: optLabel,
          placeholder: 'Select ${f.label.toLowerCase()}',
          onTap: () => onPickField(f),
        );
      case EntryFieldType.record:
        // A filled record comes as an id without a name: the id is not shown.
        final recName =
            row.selectedRecords[f.key]?.name ??
            (val == null ? null : 'Set automatically');
        return PickerField(
          value: recName,
          placeholder: 'Select ${f.label.toLowerCase()}',
          onTap: () => onPickField(f),
        );
      case EntryFieldType.date:
        return PickerField(
          value: val?.toString(),
          placeholder: 'Select ${f.label.toLowerCase()}',
          onTap: () => onPickField(f),
        );
      case EntryFieldType.yesno:
        final checked = val == true;
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(f.label, style: b.font(size: 13)),
          value: checked,
          activeThumbColor: b.brand,
          onChanged: (v) => onChanged(f.key, v),
        );
      case EntryFieldType.number:
      case EntryFieldType.qty:
      case EntryFieldType.money:
        return TextFormField(
          initialValue: val?.toString() ?? '',
          onChanged: (v) => onChanged(f.key, v),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          style: b.font(size: 14),
          decoration: InputDecoration(
            hintText: f.help.isNotEmpty ? f.help : f.label,
            suffixText: f.suffix.isNotEmpty ? f.suffix : null,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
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
      case EntryFieldType.multiline:
        return TextFormField(
          initialValue: val?.toString() ?? '',
          minLines: 2,
          maxLines: 4,
          maxLength: f.maxLength,
          onChanged: (v) => onChanged(f.key, v),
          style: b.font(size: 14),
          decoration: InputDecoration(
            hintText: f.help.isNotEmpty ? f.help : f.label,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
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
          controller: TextEditingController(text: val?.toString() ?? '')
            ..selection = TextSelection.collapsed(
              offset: (val?.toString() ?? '').length,
            ),
          hint: f.help.isNotEmpty ? f.help : f.label,
          borderColor: b.inputBorder,
          onChanged: (v) => onChanged(f.key, v),
        );
    }
  }
}
