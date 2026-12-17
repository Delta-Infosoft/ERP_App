// form_widgets.dart
// Reusable form pieces, as the prototype draws them: field label, read-only box, picker field,
// text area, qty stepper, dashed "Add first item", option picker sheet, totals card,
// key/value card and the big icon used on result screens.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:flutter/material.dart';

/// "Supplier *" above a field.
class FieldLabel extends StatelessWidget {
  final String text;
  final bool required;

  const FieldLabel(this.text, {super.key, this.required = false});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text.rich(
        TextSpan(
          style: b.font(size: 12, color: b.textMuted),
          children: [
            TextSpan(text: text),
            if (required)
              TextSpan(
                text: ' *',
                style: b.font(size: 12, color: AppColors.amountDr),
              ),
          ],
        ),
      ),
    );
  }
}

/// Grey 48 px box for values the user can't change (document no., date, locked rate).
class ReadOnlyBox extends StatelessWidget {
  final String text;
  final String? icon;
  final double height;

  /// Long text scrolls sideways instead of being cut with "…" (document no.).
  final bool scrollable;

  const ReadOnlyBox(
    this.text, {
    super.key,
    this.icon,
    this.height = 48,
    this.scrollable = false,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final style = b.font(
      size: icon != null ? 14 : 15,
      color: AppColors.chipText,
    );
    final box = BoxDecoration(
      color: AppColors.fieldFill,
      borderRadius: BorderRadius.circular(12),
    );
    if (scrollable) {
      return Container(
        constraints: BoxConstraints(minHeight: height),
        decoration: box,
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.centerLeft,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(text, maxLines: 1, softWrap: false, style: style),
        ),
      );
    }
    return Container(
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: box,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppIcon(
              icon!,
              size: 14,
              color: AppColors.chipText,
              strokeWidth: 2.2,
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

/// White 48 px field that opens a picker; shows the value or "Select …" in grey.
class PickerField extends StatelessWidget {
  final String? value;
  final String placeholder;
  final VoidCallback onTap;

  const PickerField({
    super.key,
    required this.value,
    required this.placeholder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final has = value != null && value!.isNotEmpty;
    return Material(
      color: b.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.inputBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  has ? value! : placeholder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: b.font(
                    size: 15,
                    color: has ? b.text : const Color(0xFF6B7186),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const AppIcon(
                AppIcons.chevronDown,
                size: 18,
                color: AppColors.chevron,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Multi-line text box (Remarks, reasons).
class AppTextArea extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  const AppTextArea({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c, width: w),
    );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      minLines: 3,
      maxLines: 6,
      style: b.font(size: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: b.font(size: 14, color: AppColors.hintText),
        filled: true,
        fillColor: b.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        enabledBorder: border(AppColors.inputBorder, 1),
        focusedBorder: border(b.brand, 2),
      ),
    );
  }
}

/// [−]  12 PCS  [+]
class QtyStepper extends StatelessWidget {
  final String text;
  final VoidCallback onDec;
  final VoidCallback onInc;

  const QtyStepper({
    super.key,
    required this.text,
    required this.onDec,
    required this.onInc,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    Widget step(String icon, String label, VoidCallback onTap) => Semantics(
      button: true,
      label: label,
      child: Material(
        color: b.tint(0.10),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Center(child: AppIcon(icon, size: 18, color: b.brand)),
          ),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        step(AppIcons.dash, 'Decrease quantity', onDec),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 54),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: b.font(size: 14, weight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        step(AppIcons.plus, 'Increase quantity', onInc),
      ],
    );
  }
}

/// Dashed 64 px button: "+ Add first item".
class DashedAddButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const DashedAddButton({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedBorder(color: const Color(0xFFC3CBD3)),
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(AppIcons.plus, size: 18, color: b.brand),
              const SizedBox(width: 8),
              Text(
                label,
                style: b.font(
                  size: 14,
                  weight: FontWeight.w600,
                  color: b.brand,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  final Color color;

  _DashedBorder({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      );
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorder oldDelegate) =>
      oldDelegate.color != color;
}

/// One choice in [showOptionPicker].
class PickerOption {
  final String label;
  final String? sub;

  const PickerOption(this.label, {this.sub});
}

/// Bottom sheet list of options (prototype "picker" sheet). Returns the picked index, or null.
Future<int?> showOptionPicker(
  BuildContext context, {
  required String title,
  required List<PickerOption> options,
  String? selected,
}) {
  final b = AppBrand.of(context);
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: b.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheet) => SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheet).height * 0.82,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD5D8E4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(title, style: b.font(size: 16, weight: FontWeight.w700)),
            const SizedBox(height: 12),
            for (var i = 0; i < options.length; i++) ...[
              AppCard(
                onTap: () => Navigator.of(sheet).pop(i),
                borderColor: options[i].label == selected ? b.brand : null,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            options[i].label,
                            style: b.font(size: 14, weight: FontWeight.w600),
                          ),
                          if (options[i].sub != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              options[i].sub!,
                              style: b.font(size: 12, color: b.textMuted),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (options[i].label == selected)
                      AppIcon(AppIcons.check, size: 18, color: b.brand),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Sub total / GST (18%) / Grand total card.
class TotalsCard extends StatelessWidget {
  final String subTotal;
  final String gst;
  final String grandTotal;

  const TotalsCard({
    super.key,
    required this.subTotal,
    required this.gst,
    required this.grandTotal,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          KeyValueRow(label: 'Sub total', value: subTotal),
          const SizedBox(height: 8),
          KeyValueRow(label: 'GST (18%)', value: gst),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.only(top: 8),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFEEF0F4))),
            ),
            child: KeyValueRow(
              label: 'Grand total',
              value: grandTotal,
              strong: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Label ……… Value" row.
class KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;

  const KeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Row(
      children: [
        Text(
          label,
          style: strong
              ? b.font(size: 14, weight: FontWeight.w600)
              : b.font(size: 13, color: b.textMuted),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: b.font(size: strong ? 16 : 14, weight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// Big rounded icon at the top of a result screen (✓ submitted, 🔒 access restricted).
class ResultHero extends StatelessWidget {
  final String icon;
  final Color bg;
  final Color fg;
  final bool round;

  const ResultHero({
    super.key,
    required this.icon,
    required this.bg,
    required this.fg,
    this.round = true,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: 96,
    height: 96,
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(round ? 48 : 28),
    ),
    alignment: Alignment.center,
    child: AppIcon(icon, size: 44, color: fg, strokeWidth: round ? 2 : 1.6),
  );
}
