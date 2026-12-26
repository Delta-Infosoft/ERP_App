// analytics_view.dart
// Analytics segment: period bar, KPI grid, monthly trend bars, top customers, split by category.

import 'dart:math' as math;

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/reports/model/analytics_model.dart';
import 'package:flutter/material.dart';

class AnalyticsView extends StatelessWidget {
  final AnalyticsModel data;
  final String periodText;
  final VoidCallback onPickPeriod;

  const AnalyticsView({
    super.key,
    required this.data,
    required this.periodText,
    required this.onPickPeriod,
  });

  static const _accents = [
    AppColors.kpiGreen,
    AppColors.kpiOrange,
    AppColors.kpiBlue,
    AppColors.kpiRed,
  ];

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Period
        Material(
          color: b.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: b.tint(0.2)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onPickPeriod,
            child: SizedBox(
              height: 38,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(AppIcons.calendar, size: 18, color: b.brand),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        periodText,
                        style: b.font(size: 14, weight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // KPIs
        if (data.kpis.isNotEmpty) ...[
          TwoColumnGrid(
            children: [
              for (var i = 0; i < data.kpis.length; i++)
                KpiCard(
                  accent: _accents[i % _accents.length],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      KpiLabel(data.kpis[i].label, maxLines: 2),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          data.kpis[i].amount != null
                              ? AmountFormat.short(data.kpis[i].amount!)
                              : data.kpis[i].text,
                          maxLines: 1,
                          style: b.font(
                            size: 19,
                            weight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      if (data.kpis[i].note.isNotEmpty)
                        Text(
                          data.kpis[i].note,
                          style: b.font(size: 11, color: b.textMuted),
                        ),
                      const SizedBox(height: 2),
                      StatusBadge(
                        data.kpis[i].delta,
                        kind: switch (data.kpis[i].trend) {
                          KpiTrend.up => BadgeKind.ok,
                          KpiTrend.down => BadgeKind.no,
                          KpiTrend.flat => BadgeKind.mute,
                        },
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],

        // Trend
        if (data.trend.isNotEmpty) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        data.trendTitle,
                        style: b.font(size: 16, weight: FontWeight.w700),
                      ),
                    ),
                    if (data.finYear.isNotEmpty)
                      StatusBadge(data.finYear, kind: BadgeKind.info),
                  ],
                ),
                const SizedBox(height: 10),
                _TrendBars(points: data.trend),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Top customers
        if (data.top.isNotEmpty) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  data.topTitle,
                  style: b.font(size: 16, weight: FontWeight.w700),
                ),
                for (final t in data.top) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: b.font(size: 13, color: b.text),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        AmountFormat.short(t.value),
                        style: b.font(size: 14, weight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: t.percent / 100,
                      minHeight: 6,
                      backgroundColor: b.track,
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.progress,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Split
        if (data.split.isNotEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  data.splitTitle,
                  style: b.font(size: 16, weight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: SizedBox(
                    height: 14,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < data.split.length; i++) ...[
                          if (i > 0) const SizedBox(width: 2),
                          Expanded(
                            flex: math.max(1, data.split[i].percent),
                            child: ColoredBox(
                              color:
                                  AppColors.split[i % AppColors.split.length],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TwoColumnGrid(
                  children: [
                    for (var i = 0; i < data.split.length; i++)
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color:
                                  AppColors.split[i % AppColors.split.length],
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              data.split[i].name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: b.font(size: 12, color: b.textMuted),
                            ),
                          ),
                          Text(
                            '${data.split[i].percent}%',
                            style: b.font(size: 13, weight: FontWeight.w600),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Monthly bars; months without data show a short grey stub.
class _TrendBars extends StatelessWidget {
  final List<TrendPointModel> points;

  const _TrendBars({required this.points});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final max = points.fold<double>(0.01, (m, p) => math.max(m, p.value ?? 0));
    return SizedBox(
      height: 130,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < points.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final v = points[i].value;
                          final f = v == null ? 0.03 : v / max;
                          return Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: math.min(18, box.maxWidth),
                              height: box.maxHeight * f,
                              decoration: BoxDecoration(
                                color: v == null
                                    ? b.chartEmpty
                                    : AppColors.chartBar,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                  bottom: Radius.circular(2),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        points[i].label,
                        style: b.font(size: 10, color: b.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
