// report_list_view.dart
// Reports segment: report groups (FINANCIAL, SALES, …) with one row per report.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/reports/model/report_group_model.dart';
import 'package:flutter/material.dart';

class ReportListView extends StatelessWidget {
  final List<ReportGroupModel> groups;
  final void Function(ReportGroupModel group, ReportItemModel report) onOpen;

  const ReportListView({super.key, required this.groups, required this.onOpen});

  static String iconOf(String id) {
    final k = id.toLowerCase();
    if (k.contains('profit') || k == 'pl') return AppIcons.calc;
    if (k.contains('ledger') || k == 'bs') return AppIcons.ledger;
    if (k.contains('trial') || k.contains('daybook') || k == 'tb') {
      return AppIcons.book;
    }
    if (k.contains('party') || k.contains('customer') || k.contains('sup')) {
      return AppIcons.users;
    }
    if (k.contains('outstanding') || k == 'outst') return AppIcons.coins;
    if (k.contains('purchase') || k.contains('po') || k == 'pendpo') {
      return AppIcons.tag;
    }
    if (k.contains('stock') || k.contains('inventory')) return AppIcons.stock;
    if (k.contains('ageing')) return AppIcons.box;
    if (k.contains('reorder')) return AppIcons.alert;
    return AppIcons.file;
  }

  /// Tile colours cycle green, teal, amber, pink (green follows the theme).
  static (Color, Color) tileColors(AppBrand b, int i) => switch (i % 4) {
    0 => (b.tint(0.10), b.brand),
    1 => (const Color(0xFFE3F5F3), const Color(0xFF0F766E)),
    2 => (const Color(0xFFFFF4DB), const Color(0xFF8A4B06)),
    _ => (const Color(0xFFFCE9F3), const Color(0xFFBE185D)),
  };

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in groups) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              g.locked ? '${g.title} · NO ACCESS' : g.title,
              style: b.font(
                size: 12,
                weight: FontWeight.w700,
                color: b.textMuted,
                letterSpacing: 0.4,
              ),
            ),
          ),
          for (var i = 0; i < g.items.length; i++) ...[
            Builder(
              builder: (_) {
                final item = g.items[i];
                final isLocked = g.locked || !item.access;
                return _ReportRow(
                  report: item,
                  locked: isLocked,
                  colors: isLocked
                      ? (b.badgeMuteBg, b.badgeMuteText)
                      : tileColors(b, i),
                  onTap: () => onOpen(g, item),
                );
              },
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ReportRow extends StatelessWidget {
  final ReportItemModel report;
  final bool locked;
  final (Color, Color) colors;
  final VoidCallback onTap;

  const _ReportRow({
    required this.report,
    required this.locked,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          IconTile(
            icon: ReportListView.iconOf(report.id),
            bg: colors.$1,
            fg: colors.$2,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.name,
                  style: b.font(size: 14, weight: FontWeight.w600),
                ),
                if (report.desc.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    report.desc,
                    style: b.font(size: 12, color: b.textMuted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          locked
              ? const StatusBadge('No access', icon: AppIcons.lock)
              : AppIcon(AppIcons.chevronRight, size: 18, color: b.chevron),
        ],
      ),
    );
  }
}
