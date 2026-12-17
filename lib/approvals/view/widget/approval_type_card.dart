// approval_type_card.dart
// One document type on the Approvals tab: icon, "PO · Purchase Order", pending count and value, right badge.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/approvals/model/approval_hub_model.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:flutter/material.dart';

class ApprovalTypeCard extends StatelessWidget {
  final ApprovalTypeModel item;
  final VoidCallback onTap;

  const ApprovalTypeCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final d = DocTypeModel.of(item.code);
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          IconTile(
            icon: d.icon,
            bg: d.bg,
            fg: d.fg,
            size: 48,
            radius: 14,
            iconSize: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: d.code,
                        style: b.font(size: 14, weight: FontWeight.w600),
                      ),
                      TextSpan(
                        text: '  · ${d.name}',
                        style: b.font(size: 12, color: b.textMuted),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.pending} pending · ${AmountFormat.short(item.pendingValue)}',
                  style: b.font(size: 12, color: b.textMuted),
                ),
                const SizedBox(height: 6),
                StatusBadge(
                  item.canApprove ? 'Can approve' : 'View only',
                  kind: item.canApprove ? BadgeKind.ok : BadgeKind.mute,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            constraints: const BoxConstraints(minWidth: 36),
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: d.bg,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: Text(
              '${item.pending}',
              style: b.font(size: 15, weight: FontWeight.w800, color: d.fg),
            ),
          ),
        ],
      ),
    );
  }
}
