// reports_screen.dart
// Reports tab: "Analytics & reports" with Analytics / Reports segments.

import 'package:erp_app/CONSTANT/app_theme.dart';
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
            if (vm.isLoading.value || a == null) {
              return Center(child: CircularProgressIndicator(color: b.brand));
            }
            return TabBody(
              onRefresh: vm.load,
              children: vm.tab.value == 0
                  ? [
                      AnalyticsView(
                        data: a,
                        periodText: vm.periodText,
                        onPickPeriod: vm.pickPeriod,
                      ),
                    ]
                  : [ReportListView(groups: vm.groups, onOpen: vm.openReport)],
            );
          }),
        ),
      ],
    );
  }
}
