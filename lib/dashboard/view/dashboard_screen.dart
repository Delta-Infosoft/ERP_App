// dashboard_screen.dart
// Home tab, as the prototype: signed-in banner, Receivables / Payables, Overview, Approvals,
// New entry, Analytics & reports, Quick access.

import 'package:erp_app/common/upgrade/server_update.dart';
import 'package:erp_app/common/widget/company_logo.dart';
import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/approvals/viewmodel/approvals_viewmodel.dart';
import 'package:erp_app/common/model/doc_type_model.dart';
import 'package:erp_app/common/model/module_type_model.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/skeleton_widget.dart';
import 'package:erp_app/dashboard/model/dashboard_model.dart';
import 'package:erp_app/dashboard/view/widget/dashboard_header.dart';
import 'package:erp_app/dashboard/view/widget/hero_card.dart';
import 'package:erp_app/dashboard/view/widget/home_analytics_card.dart';
import 'package:erp_app/dashboard/view/widget/home_approval_card.dart';
import 'package:erp_app/dashboard/view/widget/signed_in_banner.dart';
import 'package:erp_app/dashboard/viewmodel/dashboard_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DashboardViewModel vm = Get.put(DashboardViewModel());
    final b = AppBrand.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: b.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardHeader(vm: vm, onMenu: vm.openProfile),
          Expanded(
            child: Obx(() {
              final data = vm.data.value;
              if (data == null) {
                final err = vm.error.value;
                if (err != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            err,
                            textAlign: TextAlign.center,
                            style: b.font(
                              size: 14,
                              weight: FontWeight.w500,
                              color: b.textMuted,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: vm.load,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: b.brand,
                              foregroundColor: b.onBrand,
                            ),
                            child: Text(
                              'Retry',
                              style: b.font(
                                size: 14,
                                weight: FontWeight.w600,
                                color: b.onBrand,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Center(child: CircularProgressIndicator(color: b.brand));
              }
              return TabBody(
                onRefresh: vm.load,
                children: [
                  Obx(
                    () => ServerUpdate.available.value
                        ? Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: UpdateBanner(
                              onClose: ServerUpdate.closeBanner,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  SignedInBanner(role: vm.role, onTap: vm.openRights),
                  const SizedBox(height: 12),

                  // Receivables / Payables
                  TwoColumnGrid(
                    children: [
                      for (var i = 0; i < data.hero.length; i++)
                        HeroCard(
                          item: data.hero[i],
                          accent: i == 0
                              ? AppColors.kpiGreen
                              : AppColors.kpiOrange,
                          tileBorder: i == 0
                              ? const Color(0xFFBCE3DC)
                              : b.badgeWaitBorder,
                          onTap: () => vm.openModule(data.hero[i].key),
                        ),
                    ],
                  ),

                  // Overview
                  const SectionHeader(title: 'Overview'),
                  TwoColumnGrid(
                    columns: 3,
                    children: [
                      for (final o in data.overview)
                        _moduleTile(vm, o.key, _tileAmount(o)),
                    ],
                  ),

                  // Approvals — live counts from the Approvals tab (they change after approve / reject).
                  Obx(() {
                    if (!Get.isRegistered<ApprovalsViewModel>()) {
                      return const SizedBox.shrink();
                    }
                    final hub = Get.find<ApprovalsViewModel>().hub.value;
                    if (hub == null) return _approvalsLoading(vm);
                    final types = hub.types;
                    if (types.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(
                          title: 'Approvals',
                          action: 'View all',
                          onAction: vm.goApprovals,
                        ),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var i = 0; i < types.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 8),
                                  HomeApprovalCard(
                                    item: HomeApprovalModel(
                                      code: types[i].code,
                                      pending: types[i].pending,
                                      canApprove: types[i].canApprove,
                                    ),
                                    onTap: () => Get.find<ApprovalsViewModel>()
                                        .openType(types[i]),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),

                  // New entry
                  if (data.entries.isNotEmpty) ...[
                    SectionHeader(
                      title: 'New entry',
                      action: 'View all',
                      onAction: vm.goEntry,
                    ),
                    // Same tiles, one row that scrolls sideways (like Approvals).
                    // Tile width = a quarter of the row, so 4 show and the rest scroll in.
                    LayoutBuilder(
                      builder: (context, box) {
                        final tileWidth = (box.maxWidth - 3 * 10) / 4;
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (
                                  var i = 0;
                                  i < data.entries.length;
                                  i++
                                ) ...[
                                  if (i > 0) const SizedBox(width: 10),
                                  SizedBox(
                                    width: tileWidth,
                                    child: SmallTile(
                                      icon: DocTypeModel.of(
                                        data.entries[i].code,
                                      ).icon,
                                      bg: DocTypeModel.of(
                                        data.entries[i].code,
                                      ).bg,
                                      fg: DocTypeModel.of(
                                        data.entries[i].code,
                                      ).fg,
                                      label: DocTypeModel.of(
                                        data.entries[i].code,
                                      ).short,
                                      locked: !data.entries[i].canCreate,
                                      onTap: () =>
                                          vm.openEntry(data.entries[i]),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],

                  // Analytics & reports
                  SectionHeader(
                    title: 'Analytics & reports',
                    action: 'Open',
                    onAction: vm.goReports,
                  ),
                  HomeAnalyticsCard(
                    kpis: data.analyticsKpis,
                    reportsText: data.reportsText,
                    onTap: vm.goReports,
                  ),

                  // Quick access
                  const SectionHeader(title: 'Quick access'),
                  TwoColumnGrid(
                    columns: 4,
                    gap: 10,
                    children: [
                      SmallTile(
                        icon: AppIcons.book,
                        bg: b.tint(0.10),
                        fg: b.brand,
                        label: 'Day Book',
                        onTap: vm.openDayBook,
                      ),
                      SmallTile(
                        icon: AppIcons.ledger,
                        bg: const Color(0xFFE3F5F3),
                        fg: const Color(0xFF0F766E),
                        label: 'Ledger',
                        onTap: vm.openLedger,
                      ),
                      SmallTile(
                        icon: AppIcons.box,
                        bg: const Color(0xFFFFF4DB),
                        fg: const Color(0xFF8A4B06),
                        label: 'Items',
                        onTap: vm.goItems,
                      ),
                      SmallTile(
                        icon: AppIcons.pie,
                        bg: const Color(0xFFFCE9F3),
                        fg: const Color(0xFFBE185D),
                        label: 'Analytics',
                        onTap: () => vm.goReports(analytics: true),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  /// The approvals strip while its counts are on their way.
  Widget _approvalsLoading(DashboardViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Approvals',
          action: 'View all',
          onAction: vm.goApprovals,
        ),
        const SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: NeverScrollableScrollPhysics(),
          child: Row(
            children: [
              SkeletonBox(width: 148, height: 120),
              SizedBox(width: 8),
              SkeletonBox(width: 148, height: 120),
              SizedBox(width: 8),
              SkeletonBox(width: 148, height: 120),
            ],
          ),
        ),
      ],
    );
  }

  /// Cash and bank credit balances read "Cr" as on the web, not a minus sign.
  /// The brackets keep it apart from "Cr" for crore.
  String _tileAmount(ModuleAmountModel o) {
    final credit = (o.key == 'bank' || o.key == 'cash') && o.amount < 0;
    return credit
        ? '${AmountFormat.short(o.amount.abs())} (Cr)'
        : AmountFormat.short(o.amount);
  }

  Widget _moduleTile(DashboardViewModel vm, String key, String amount) {
    final m = ModuleTypeModel.of(key);
    return SmallTile(
      icon: m.icon,
      bg: m.bg,
      fg: m.fg,
      label: m.title,
      value: amount,
      onTap: () => vm.openModule(key),
    );
  }
}
