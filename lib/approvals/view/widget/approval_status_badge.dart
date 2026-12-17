// approval_status_badge.dart
// "● Awaiting approval" (amber) / "Approved" (green) / "Rejected" (red).

import 'package:erp_app/approvals/model/approval_document_model.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:flutter/material.dart';

class ApprovalStatusBadge extends StatelessWidget {
  final ApprovalStatus status;

  const ApprovalStatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) => switch (status) {
    ApprovalStatus.pending => const StatusBadge(
      '● Awaiting approval',
      kind: BadgeKind.wait,
    ),
    ApprovalStatus.approved => const StatusBadge(
      'Approved',
      kind: BadgeKind.ok,
    ),
    ApprovalStatus.rejected => const StatusBadge(
      'Rejected',
      kind: BadgeKind.no,
    ),
  };
}
