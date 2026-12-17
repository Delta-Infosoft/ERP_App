// approvals_screen.dart
// Approvals tab: what waits on you, its value, and one card per document type.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/approvals/view/widget/approval_type_card.dart';
import 'package:erp_app/approvals/viewmodel/approvals_viewmodel.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApprovalsScreen extends StatelessWidget {
  const ApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ApprovalsViewModel vm = Get.put(ApprovalsViewModel());
    final b = AppBrand.of(context);

    return Obx(() {
      final hub = vm.hub.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabHeader(
            title: 'Approvals',
            subtitle: vm.companyName,
            bottom: TwoColumnGrid(
              children: [
                _HubKpi(
                  label: 'Waiting on you',
                  value: hub == null ? '–' : '${hub.totalPending}',
                  sub: 'documents',
                  accent: AppColors.kpiOrange,
                  icon: AppIcons.clock,
                  tileBg: AppColors.badgeWaitBg,
                  tileFg: AppColors.badgeWaitText,
                  tileBorder: AppColors.badgeWaitBorder,
                ),
                _HubKpi(
                  label: 'Value',
                  value: hub == null ? '–' : AmountFormat.short(hub.totalValue),
                  sub: 'committed by these',
                  accent: AppColors.kpiGreen,
                  icon: AppIcons.rupee,
                  tileBg: AppColors.badgeOkBg,
                  tileFg: AppColors.badgeOkText,
                  tileBorder: AppColors.badgeOkBorder,
                ),
              ],
            ),
          ),
          Expanded(
            child: hub == null
                ? Center(child: CircularProgressIndicator(color: b.brand))
                : TabBody(
                    onRefresh: vm.load,
                    children: [
                      if (hub.anyViewOnly) ...[
                        AppCard(
                          color: AppColors.noteBg,
                          borderColor: AppColors.noteBorder,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AppIcon(
                                AppIcons.info,
                                size: 18,
                                color: AppColors.badgeWaitText,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    style: b.font(
                                      size: 13,
                                      color: AppColors.noteText,
                                    ),
                                    children: [
                                      const TextSpan(text: 'Cards marked '),
                                      TextSpan(
                                        text: 'View only',
                                        style: b.font(
                                          size: 13,
                                          weight: FontWeight.w700,
                                          color: AppColors.noteText,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            ' can be opened, but your role (${vm.role}) can\'t approve or reject them.',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Text(
                        'Document types enabled for you',
                        style: b.font(size: 12, color: b.textMuted),
                      ),
                      const SizedBox(height: 10),
                      if (hub.types.isEmpty)
                        AppCard(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            children: [
                              Text(
                                'No approval workflows',
                                style: b.font(
                                  size: 14,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'No approval types are enabled for you.',
                                textAlign: TextAlign.center,
                                style: b.font(size: 13, color: b.textMuted),
                              ),
                            ],
                          ),
                        ),
                      for (final t in hub.types) ...[
                        ApprovalTypeCard(item: t, onTap: () => vm.openType(t)),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
          ),
        ],
      );
    });
  }
}

class _HubKpi extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color accent;
  final String icon;
  final Color tileBg;
  final Color tileFg;
  final Color tileBorder;

  const _HubKpi({
    required this.label,
    required this.value,
    required this.sub,
    required this.accent,
    required this.icon,
    required this.tileBg,
    required this.tileFg,
    required this.tileBorder,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return KpiCard(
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
                  child: KpiLabel(label),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: tileBg,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: tileBorder),
                ),
                alignment: Alignment.center,
                child: AppIcon(icon, size: 18, color: tileFg),
              ),
            ],
          ),
          Text(
            value,
            style: b.font(
              size: 19,
              weight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          Text(sub, style: b.font(size: 11.5, color: b.textMuted)),
        ],
      ),
    );
  }
}
