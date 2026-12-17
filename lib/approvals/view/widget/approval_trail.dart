// approval_trail.dart
// Raised → You / Approver → Approved / Rejected, as dots joined by lines (like the web approval trail).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/approvals/model/approval_document_model.dart';
import 'package:flutter/material.dart';

class ApprovalTrail extends StatelessWidget {
  final ApprovalStatus status;
  final bool canApprove;
  final bool actedByYou;

  const ApprovalTrail({
    super.key,
    required this.status,
    required this.canApprove,
    required this.actedByYou,
  });

  static const _green = Color(0xFF16A34A);
  static const _orange = Color(0xFFE8890C);
  static const _red = Color(0xFFE5484D);
  static const _grey = Color(0xFFC3CBD3);

  @override
  Widget build(BuildContext context) {
    final pending = status == ApprovalStatus.pending;
    final done = status == ApprovalStatus.approved ? _green : _red;
    final steps = <(String, Color, Color)>[
      ('Raised', _green, _green),
      pending
          ? (canApprove ? 'You' : 'Approver', Colors.white, _orange)
          : (actedByYou ? 'You' : 'Approver', done, done),
      switch (status) {
        ApprovalStatus.approved => ('Approved', _green, _green),
        ApprovalStatus.rejected => ('Rejected', _red, _red),
        ApprovalStatus.pending => ('Approved', Colors.white, _grey),
      },
    ];
    final lines = [_green, pending ? _grey : done];
    final b = AppBrand.of(context);

    return Semantics(
      label: 'Approval trail',
      child: Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              SizedBox(
                width: 58,
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: steps[i].$2,
                        shape: BoxShape.circle,
                        border: Border.all(color: steps[i].$3, width: 2),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      steps[i].$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: b.font(size: 10.5, color: b.textMuted),
                    ),
                  ],
                ),
              ),
              if (i < lines.length)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.only(top: 5),
                    decoration: BoxDecoration(
                      color: lines[i],
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
