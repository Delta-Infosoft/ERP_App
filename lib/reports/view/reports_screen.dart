// reports_screen.dart
// Reports tab: "Analytics & reports" with Analytics / Reports segments.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_loader.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/reports/view/widget/analytics_view.dart';
import 'package:erp_app/reports/view/widget/report_list_view.dart';
import 'package:erp_app/reports/viewmodel/reports_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ReportsViewModel vm = Get.put(ReportsViewModel());
    final b = AppBrand.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabHeader(
          title: 'Analytics & reports',
          subtitle: vm.companyName,
          bottom: Obx(
            () => SegmentedTabs(
              labels: ReportsViewModel.tabs,
              selected: vm.tab.value,
              onChanged: vm.changeTab,
            ),
          ),
        ),
        Expanded(
          child: Obx(() {
            final a = vm.analytics.value;
            // The report list arrives before the figures, so each tab waits for its own.
            final nothingYet = vm.tab.value == 0
                ? a == null
                : vm.groups.isEmpty;
            if (nothingYet && vm.isLoading.value) return const AppLoader();
            if (nothingYet && vm.errorMessage.value.isNotEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: AppCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          vm.errorMessage.value,
                          textAlign: TextAlign.center,
                          style: b.font(size: 14, weight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        ActionButton(
                          label: 'Retry',
                          kind: ActionKind.soft,
                          onTap: vm.load,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            return TabBody(
              onRefresh: vm.load,
              children: vm.tab.value == 0
                  ? [
                      if (a != null)
                        AnalyticsView(
                          data: a,
                          periodText: vm.periodText,
                          onPickPeriod: () => vm.pickPeriod(context),
                        ),
                    ]
                  : [
                      if (vm.groups.isEmpty)
                        AppCard(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            children: [
                              Text(
                                'No reports available',
                                style: b.font(
                                  size: 14,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'No reports are configured for your role.',
                                textAlign: TextAlign.center,
                                style: b.font(size: 13, color: b.textMuted),
                              ),
                            ],
                          ),
                        )
                      else
                        ReportListView(
                          groups: vm.groups,
                          onOpen: vm.openReport,
                        ),
                    ],
            );
          }),
        ),
      ],
    );
  }
}
