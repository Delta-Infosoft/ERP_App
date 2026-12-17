// hero_card.dart
// RECEIVABLES / PAYABLES KPI card: coloured left edge, icon tile, amount, change, "Details ↗".

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/model/module_type_model.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/dashboard/model/dashboard_model.dart';
import 'package:flutter/material.dart';

class HeroCard extends StatelessWidget {
  final ModuleAmountModel item;
  final Color accent;
  final Color tileBorder;
  final VoidCallback onTap;

  const HeroCard({
    super.key,
    required this.item,
    required this.accent,
    required this.tileBorder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final m = ModuleTypeModel.of(item.key);
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: KpiCard(
          accent: accent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: KpiLabel(m.title),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: m.bg,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: tileBorder),
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(m.icon, size: 18, color: m.fg),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  AmountFormat.short(item.amount),
                  maxLines: 1,
                  style: b.font(
                    size: 19,
                    weight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.delta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: b.font(size: 11.5, color: b.textMuted),
              ),
              const SizedBox(height: 2),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Details',
                      style: b.font(size: 11, color: b.textMuted),
                    ),
                    const SizedBox(width: 3),
                    AppIcon(
                      AppIcons.arrowUpRight,
                      size: 10,
                      color: b.textMuted,
                      strokeWidth: 2.2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
