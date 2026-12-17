// reject_reason_sheet.dart
// "Reject N documents": a reason is required (quick reasons or typed). Returns the reason, or null.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:flutter/material.dart';

Future<String?> showRejectReasonSheet(
  BuildContext context, {
  required int count,
}) {
  final b = AppBrand.of(context);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: b.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _RejectSheet(count: count),
  );
}

class _RejectSheet extends StatefulWidget {
  final int count;

  const _RejectSheet({required this.count});

  @override
  State<_RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends State<_RejectSheet> {
  static const _quick = [
    'Rate too high',
    'Wrong quantity',
    'Budget exceeded',
    'Duplicate entry',
  ];
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final reason = _controller.text.trim();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              Text(
                'Reject ${widget.count} document${widget.count > 1 ? 's' : ''}',
                style: b.font(size: 16, weight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'A reason is required. It is shared with the person who raised the document.',
                style: b.font(size: 13, color: b.textMuted),
              ),
              const SizedBox(height: 14),
              Text(
                'Reason for rejection',
                style: b.font(size: 12, color: b.textMuted),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _controller,
                minLines: 3,
                maxLines: 5,
                onChanged: (_) => setState(() {}),
                style: b.font(size: 14),
                decoration: InputDecoration(
                  hintText: 'e.g. Rate higher than last purchase',
                  hintStyle: b.font(size: 14, color: AppColors.hintText),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.inputBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: b.brand, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final q in _quick)
                    ActionChip(
                      label: Text(
                        q,
                        style: b.font(
                          size: 12,
                          weight: FontWeight.w600,
                          color: AppColors.chipText,
                        ),
                      ),
                      backgroundColor: b.surface,
                      shape: const StadiumBorder(
                        side: BorderSide(color: AppColors.chipBorder),
                      ),
                      onPressed: () => setState(() {
                        _controller.text = q;
                        _controller.selection = TextSelection.collapsed(
                          offset: q.length,
                        );
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ActionButton(
                      label: 'Cancel',
                      kind: ActionKind.soft,
                      large: true,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ActionButton(
                      label: 'Confirm reject',
                      kind: ActionKind.no,
                      large: true,
                      onTap: reason.isEmpty
                          ? null
                          : () => Navigator.of(context).pop(reason),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
