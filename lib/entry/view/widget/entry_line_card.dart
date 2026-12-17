// entry_line_card.dart
// One item on an entry form: name + delete, qty stepper, rate (editable or locked), amount.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/form_widgets.dart';
import 'package:erp_app/entry/model/entry_form_field_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EntryLineCard extends StatelessWidget {
  final EntryLineModel line;
  final bool showRate;
  final bool rateLocked;
  final VoidCallback onRemove;
  final VoidCallback onDec;
  final VoidCallback onInc;
  final ValueChanged<String> onRate;

  const EntryLineCard({
    super.key,
    required this.line,
    required this.showRate,
    required this.rateLocked,
    required this.onRemove,
    required this.onDec,
    required this.onInc,
    required this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  line.name,
                  style: b.font(size: 14, weight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Remove item',
                child: Material(
                  color: AppColors.toastBadBg,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: onRemove,
                    child: const SizedBox(
                      width: 32,
                      height: 32,
                      child: Center(
                        child: AppIcon(
                          AppIcons.trash,
                          size: 18,
                          color: AppColors.amountDr,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              QtyStepper(
                text: '${line.qty} ${line.unit}',
                onDec: onDec,
                onInc: onInc,
              ),
              const SizedBox(width: 10),
              const Spacer(),
              if (showRate)
                Flexible(
                  flex: 100,
                  child: rateLocked
                      ? FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: ReadOnlyBox(
                            AmountFormat.inr(line.rate),
                            icon: AppIcons.lock,
                            height: 40,
                          ),
                        )
                      : SizedBox(
                          width: 110,
                          height: 40,
                          child: TextFormField(
                            initialValue: line.rate.toStringAsFixed(
                              line.rate == line.rate.roundToDouble() ? 0 : 2,
                            ),
                            onChanged: onRate,
                            textAlign: TextAlign.right,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.]'),
                              ),
                            ],
                            style: b.font(size: 15),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.inputBorder,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: b.brand,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
            ],
          ),
          if (showRate) ...[
            const SizedBox(height: 10),
            KeyValueRow(label: 'Amount', value: AmountFormat.inr(line.amount)),
          ],
        ],
      ),
    );
  }
}
