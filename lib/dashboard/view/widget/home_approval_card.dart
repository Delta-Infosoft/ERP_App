// home_approval_card.dart
// Approval card in the Home strip: icon, pending count, "PO Approval", right badge.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/dashboard/model/dashboard_model.dart';
import 'package:flutter/material.dart';

class HomeApprovalCard extends StatelessWidget {
  final HomeApprovalModel item;
  final VoidCallback onTap;

  const HomeApprovalCard({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final d = DocTypeModel.of(item.code);
    // The pastel fills are for light mode; dark mode tints the card instead.
    final soft = b.isDark
        ? Color.alphaBlend(d.fg.withValues(alpha: 0.18), b.surface)
        : d.soft;
    final line = b.isDark ? d.fg.withValues(alpha: 0.45) : d.line;
    final fg = b.isDark ? Color.lerp(d.fg, Colors.white, 0.45)! : d.fg;
    return SizedBox(
      width: 148,
      child: AppCard(
        onTap: onTap,
        color: soft,
        borderColor: line,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconTile(icon: d.icon, bg: AppColors.white, fg: d.fg),
                const Spacer(),
                Text(
                  '${item.pending}',
                  style: b.font(
                    size: 22,
                    weight: FontWeight.w800,
                    color: fg,
                    height: 1.1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${d.code} Approval',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: b.font(size: 14, weight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            StatusBadge(
              item.canApprove ? 'Can approve' : 'View only',
              kind: item.canApprove ? BadgeKind.ok : BadgeKind.mute,
            ),
          ],
        ),
      ),
    );
  }
}
