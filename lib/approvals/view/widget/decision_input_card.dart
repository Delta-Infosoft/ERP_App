// The extra fields some approvals need, above Approve / Reject.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/approvals/viewmodel/decision_form.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class DecisionInputSection extends StatelessWidget {
  final DecisionForm form;

  const DecisionInputSection({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final input = form.input;
    if (input.isRequisition && !input.bankRequired) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: input.isGrnCount ? 'Received count' : 'Pay from'),
        if (input.note.isNotEmpty) ...[
          Text(input.note, style: b.font(size: 12, color: b.textMuted)),
          const SizedBox(height: 8),
        ],
        if (input.isRequisition)
          Obx(
            () => PickerField(
              value: form.bank.value?.name,
              placeholder: 'Choose bank',
              onTap: () => _pickBank(context),
            ),
          )
        else
          for (final f in form.lines) ...[
            _LineCard(fields: f),
            const SizedBox(height: 8),
          ],
      ],
    );
  }

  Future<void> _pickBank(BuildContext context) async {
    final banks = form.input.banks;
    final i = await showOptionPicker(
      context,
      title: 'Pay from',
      options: [for (final bank in banks) PickerOption(bank.name)],
      selected: form.bank.value?.name,
    );
    if (i != null) form.bank.value = banks[i];
  }
}

class _LineCard extends StatelessWidget {
  final DecisionLineFields fields;

  const _LineCard({required this.fields});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final line = fields.line;
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(line.item, style: b.font(size: 14, weight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(
            'Received ${line.received} ${line.unit}',
            style: b.font(size: 12, color: b.textMuted),
          ),
          for (var i = 0; i < fields.lots.length; i++) ...[
            const SizedBox(height: 10),
            _QtyField(
              label: 'Batch ${line.lots[i].batchNo}',
              controller: fields.lots[i],
            ),
          ],
          if (fields.lots.isEmpty || line.canReject) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (fields.lots.isEmpty)
                  Expanded(
                    child: _QtyField(
                      label: 'Approved',
                      controller: fields.approved,
                    ),
                  ),
                if (fields.lots.isEmpty && line.canReject)
                  const SizedBox(width: 10),
                if (line.canReject)
                  Expanded(
                    child: _QtyField(
                      label: 'Rejected',
                      controller: fields.rejected,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QtyField extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const _QtyField({required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: b.font(size: 12, color: b.textMuted)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
          ],
          style: b.font(size: 15),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: border(b.inputBorder),
            focusedBorder: border(b.brand, 2),
          ),
        ),
      ],
    );
  }
}
