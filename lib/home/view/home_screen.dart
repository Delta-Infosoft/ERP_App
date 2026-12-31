// home_screen.dart
// Shell with the bottom navigation: Home · Approvals · Entry · Items · Reports.

import 'package:flutter/services.dart';
import 'package:erp_app/CONSTANT/app_status_bar.dart';
import 'package:erp_app/entry/viewmodel/entry_viewmodel.dart';
import 'package:erp_app/approvals/viewmodel/approvals_viewmodel.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/approvals/view/approvals_screen.dart';
import 'package:erp_app/dashboard/view/dashboard_screen.dart';
import 'package:erp_app/entry/view/entry_screen.dart';
import 'package:erp_app/home/view/widget/bottom_nav.dart';
import 'package:erp_app/home/viewmodel/home_viewmodel.dart';
import 'package:erp_app/items/view/items_screen.dart';
import 'package:erp_app/reports/view/reports_screen.dart';
import 'package:erp_app/scope/viewmodel/scope_switcher.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// A company or year change builds everything under Home afresh, in place:
  /// the old tabs go and the new ones make their own viewmodels.
  @override
  Widget build(BuildContext context) =>
      Obx(() => _HomeShell(key: ValueKey(ScopeSwitcher.generation.value)));
}

class _HomeShell extends StatelessWidget {
  const _HomeShell({super.key});

  static const List<Widget> _tabs = [
    DashboardScreen(),
    ApprovalsScreen(),
    EntryScreen(),
    ItemsScreen(),
    ReportsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final HomeViewModel vm = Get.put(HomeViewModel());
    // Home reads these two (approval strip, badge, new-entry tiles), so they exist from the start.
    Get.put(ApprovalsViewModel());
    Get.put(EntryViewModel());
    final b = AppBrand.of(context);
    // Back on another tab goes to Home first; on Home it closes the app.
    return Obx(
      () => PopScope(
        canPop: vm.currentIndex.value == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) vm.changeTab(0);
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: kStatusBarDark,
          child: Scaffold(
            backgroundColor: b.background,
            // A tab is built the first time it is opened, then kept alive (fast start, instant switching).
            body: Obx(() {
              final i = vm.currentIndex.value;
              vm.visited.add(i);
              return IndexedStack(
                index: i,
                children: [
                  for (var t = 0; t < _tabs.length; t++)
                    vm.visited.contains(t) ? _tabs[t] : const SizedBox.shrink(),
                ],
              );
            }),
            bottomNavigationBar: const BottomNav(),
          ),
        ),
      ),
    );
  }
}
