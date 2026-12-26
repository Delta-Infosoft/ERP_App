// home_analytics_card.dart
// "Analytics & reports" card on Home: two KPIs and what the Reports tab holds.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/reports/model/analytics_model.dart';
import 'package:flutter/material.dart';

class HomeAnalyticsCard extends StatelessWidget {
  final List<AnalyticsKpiModel> kpis;
  final String reportsText;
  final VoidCallback onTap;

  const HomeAnalyticsCard({
    super.key,
    required this.kpis,
    required this.reportsText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TwoColumnGrid(
            children: [
              for (final k in kpis)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      k.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: b.font(size: 12, color: b.textMuted),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        k.amount != null
                            ? AmountFormat.short(k.amount!)
                            : k.text,
                        maxLines: 1,
                        style: b.font(size: 18, weight: FontWeight.w700),
                      ),
                    ),
                    if (k.note.isNotEmpty)
                      Text(k.note, style: b.font(size: 11, color: b.textMuted)),
                    const SizedBox(height: 4),
                    StatusBadge(
                      k.delta,
                      kind: switch (k.trend) {
                        KpiTrend.up => BadgeKind.ok,
                        KpiTrend.down => BadgeKind.no,
                        KpiTrend.flat => BadgeKind.mute,
                      },
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(reportsText, style: b.font(size: 12, color: b.textMuted)),
        ],
      ),
    );
  }
}
