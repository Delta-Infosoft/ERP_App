// approval_doc_card.dart
// One document on the approval list: number, date · age, status, party, items · raised by, amount,
// trail, remark, and Details / Reject / Approve (or "No approve right").

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/approvals/model/approval_document_model.dart';
import 'package:erp_app/approvals/view/widget/approval_status_badge.dart';
import 'package:erp_app/approvals/view/widget/approval_trail.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:flutter/material.dart';

class ApprovalDocCard extends StatelessWidget {
  final ApprovalDocumentModel doc;
  final bool canApprove;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onDetails;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const ApprovalDocCard({
    super.key,
    required this.doc,
    required this.canApprove,
    required this.selected,
    required this.onToggle,
    required this.onDetails,
    required this.onApprove,
    required this.onReject,
  });

  /// "29 Nov 2026"
  static String dateText(DateTime d) => AmountFormat.date(
    '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}',
    format: 'dd MMM yyyy',
  );

  /// "Today" / "2 days ago"
  static String ageText(DateTime d) {
    final now = DateTime.now();
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(d.year, d.month, d.day)).inDays;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    return '$days days ago';
  }

  static String itemsText(ApprovalDocumentModel d) =>
      // The list from the server carries no lines: say nothing, not "0 items".
      d.lines.isEmpty
      ? ''
      : '${d.lines.length} item${d.lines.length == 1 ? '' : 's'}';

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final hasRate = DocTypeModel.of(doc.code).hasRate;
    final pending = doc.isPending;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (pending && canApprove) ...[
                SelectBox(selected: selected, onTap: onToggle),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doc.no,
                      style: b.font(size: 14, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${dateText(doc.date)} · ${ageText(doc.date)}',
                      style: b.font(size: 12, color: b.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ApprovalStatusBadge(doc.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doc.party,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: b.font(
                        size: 13,
                        weight: FontWeight.w500,
                        color: b.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (doc.lines.isNotEmpty) itemsText(doc),
                        'by ${doc.raisedBy}',
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: b.font(size: 12, color: b.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                hasRate ? AmountFormat.short(doc.grandTotal) : itemsText(doc),
                style: b.font(size: 16, weight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ApprovalTrail(
            status: doc.status,
            canApprove: canApprove,
            actedByYou: doc.actedBy == 'You',
          ),
          if (doc.remark.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: b.fieldFill,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Remark: ${doc.remark}',
                style: b.font(size: 12, color: b.textMuted),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: b.border)),
            ),
            // Prototype: Details on the left, Reject / Approve on the right, one row.
            child: Row(
              children: [
                ActionButton(
                  label: 'Details',
                  kind: ActionKind.soft,
                  onTap: onDetails,
                ),
                const SizedBox(width: 8),
                const Spacer(),
                if (pending && canApprove)
                  Flexible(
                    flex: 100,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ActionButton(
                            label: 'Reject',
                            kind: ActionKind.no,
                            icon: AppIcons.cross,
                            onTap: onReject,
                          ),
                          const SizedBox(width: 8),
                          ActionButton(
                            label: 'Approve',
                            kind: ActionKind.ok,
                            icon: AppIcons.check,
                            onTap: onApprove,
                          ),
                        ],
                      ),
                    ),
                  ),
                if (pending && !canApprove)
                  const StatusBadge('No approve right', icon: AppIcons.lock),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
