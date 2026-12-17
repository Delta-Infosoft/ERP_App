// entry_form_screen.dart
// "New Purchase Order" etc. (as the prototype): rights note, document no. + date, header fields,
// items, totals, remarks, Save draft / Submit for approval.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_text_field.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/form_widgets.dart';
import 'package:erp_app/entry/model/entry_form_field_model.dart';
import 'package:erp_app/entry/view/widget/entry_line_card.dart';
import 'package:erp_app/entry/viewmodel/entry_form_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class EntryFormScreen extends StatelessWidget {
  const EntryFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = (Get.arguments as Map?) ?? const {};
    final code = args['code']?.toString() ?? 'PO';
    final vm = Get.put(
      EntryFormViewModel(code: code, canEditRate: args['canEditRate'] == true),
      tag: code,
    );
    final b = AppBrand.of(context);

    Future<void> pickField(EntryFormFieldModel f) async {
      final i = await showOptionPicker(
        context,
        title: f.label,
        options: [for (final o in f.options) PickerOption(o)],
        selected: vm.values[f.key],
      );
      if (i != null) vm.setValue(f.key, f.options[i]);
    }

    Future<void> pickItem() async {
      final i = await showOptionPicker(
        context,
        title: 'Add item',
        options: [
          for (final it in vm.items)
            PickerOption(
              it.name,
              sub: vm.showRate
                  ? '${AmountFormat.inr(it.rate)} / ${it.unit}'
                  : it.unit,
            ),
        ],
      );
      if (i != null) vm.addItem(vm.items[i]);
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: b.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DetailHeader(
              title: 'New ${vm.doc.name}',
              subtitle: PrefConfig.companyName,
            ),
            Expanded(
              child: Obx(() {
                if (vm.isLoading.value) {
                  return Center(
                    child: CircularProgressIndicator(color: b.brand),
                  );
                }
                return TabBody(
                  children: [
                    // Rights checked
                    AppCard(
                      color: const Color(0xFFF2FAF4),
                      borderColor: const Color(0xFFCFE9D7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppIcon(
                            AppIcons.shieldCheck,
                            size: 18,
                            color: AppColors.badgeOkText,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    style: b.font(
                                      size: 13,
                                      color: AppColors.badgeOkText,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Rights checked. ',
                                        style: b.font(
                                          size: 13,
                                          weight: FontWeight.w700,
                                          color: AppColors.badgeOkText,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            '${PrefConfig.userRole} can create ${vm.doc.name}.',
                                      ),
                                    ],
                                  ),
                                ),
                                if (vm.rateLocked) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rate is locked for your role. It comes from the price list / rate contract.',
                                    style: b.font(
                                      size: 12,
                                      color: const Color(0xFF3F5A47),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TwoColumnGrid(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const FieldLabel('Document no.'),
                            ReadOnlyBox(vm.documentNo, scrollable: true),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const FieldLabel('Date'),
                            ReadOnlyBox(
                              DateFormat('dd MMM yyyy').format(DateTime.now()),
                              scrollable: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Header fields
                    for (final f in vm.fields) ...[
                      const SizedBox(height: 14),
                      FieldLabel(f.label, required: f.required),
                      if (f.type == EntryFieldType.pick)
                        PickerField(
                          value: vm.values[f.key],
                          placeholder: 'Select ${f.label.toLowerCase()}',
                          onTap: () => pickField(f),
                        )
                      else
                        AppTextField(
                          controller: vm.textControllers[f.key]!,
                          hint: f.placeholder,
                          borderColor: AppColors.inputBorder,
                          onChanged: (v) => vm.setValue(f.key, v),
                        ),
                    ],
                    // Items
                    SectionHeader(
                      title: 'Items (${vm.lines.length})',
                      action: '+ Add item',
                      onAction: pickItem,
                    ),
                    if (vm.lines.isEmpty)
                      DashedAddButton(label: 'Add first item', onTap: pickItem),
                    for (var i = 0; i < vm.lines.length; i++) ...[
                      EntryLineCard(
                        key: ValueKey(
                          '${vm.lines[i].name}-$i-${vm.lines.length}',
                        ),
                        line: vm.lines[i],
                        showRate: vm.showRate,
                        rateLocked: vm.rateLocked,
                        onRemove: () => vm.removeLine(i),
                        onDec: () => vm.changeQty(i, -1),
                        onInc: () => vm.changeQty(i, 1),
                        onRate: (v) => vm.setRate(i, v),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (vm.showRate && vm.lines.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      TotalsCard(
                        subTotal: AmountFormat.inr(vm.subTotal),
                        gst: AmountFormat.inr(vm.gst),
                        grandTotal: AmountFormat.inr(vm.grandTotal),
                      ),
                    ],
                    const SizedBox(height: 14),
                    const FieldLabel('Remarks'),
                    AppTextArea(
                      controller: vm.remarks,
                      hint: 'Add a note for the approver (optional)',
                    ),
                  ],
                );
              }),
            ),
            Obx(
              () => BottomActionBar(
                children: [
                  Expanded(
                    child: ActionButton(
                      label: 'Save draft',
                      kind: ActionKind.soft,
                      large: true,
                      onTap: vm.saveDraft,
                    ),
                  ),
                  Expanded(
                    child: ActionButton(
                      label: vm.submitLabel,
                      kind: ActionKind.ok,
                      large: true,
                      onTap: vm.isSaving.value ? null : vm.submit,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
