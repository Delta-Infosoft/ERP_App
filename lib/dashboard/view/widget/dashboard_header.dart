// dashboard_header.dart
// Menu · name · refresh · settings · month bar (Denim header).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/outstanding/round_icon_button.dart';
import 'package:erp_app/common/widget/scrolling_text.dart';
import 'package:erp_app/common/widget/responsive_center.dart';
import 'package:erp_app/dashboard/view/widget/scope_bar.dart';
import 'package:erp_app/dashboard/viewmodel/dashboard_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardHeader extends StatelessWidget {
  final DashboardViewModel vm;
  final VoidCallback onMenu;

  const DashboardHeader({super.key, required this.vm, required this.onMenu});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        MediaQuery.paddingOf(context).top + 10,
        12,
        10,
      ),
      decoration: BoxDecoration(
        color: b.surface,
        border: Border(bottom: BorderSide(color: b.border)),
      ),
      child: ResponsiveCenter(
        maxWidth: kContentMaxWidth - 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SquareIconButton(
                  icon: AppIcons.menu,
                  onTap: onMenu,
                  tooltip: 'Menu and profile',
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ScrollingText(
                        vm.userName,
                        style: b.font(
                          size: 18,
                          weight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                RoundIconButton(
                  icon: Icons.refresh_rounded,
                  onTap: vm.sync,
                  tooltip: 'Refresh',
                ),
                const SizedBox(width: 12),
                RoundIconButton(
                  icon: Icons.settings_rounded,
                  onTap: vm.openSettings,
                  tooltip: 'Settings',
                ),
              ],
            ),
            const SizedBox(height: 8),
            ScopeBar(vm: vm),
            const SizedBox(height: 8),
            Obx(
              () => PeriodBar(
                text: vm.periodText,
                onPrevious: vm.previousPeriod,
                onNext: vm.nextPeriod,
                onPick: () => vm.pickPeriod(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
