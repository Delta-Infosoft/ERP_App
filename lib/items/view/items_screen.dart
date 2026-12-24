// items_screen.dart
// Items tab: totals, then items / groups / categories with quantity and value.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/items/model/item_stock_model.dart';
import 'package:erp_app/items/viewmodel/items_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ItemsViewModel vm = Get.put(ItemsViewModel());
    final b = AppBrand.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabHeader(
          title: 'Items',
          subtitle: 'Track your items · ${vm.companyName}',
          action: SquareIconButton(
            icon: AppIcons.search,
            onTap: vm.search,
            tooltip: 'Search items',
          ),
          bottom: Obx(
            () => SegmentedTabs(
              labels: ItemsViewModel.tabs,
              selected: vm.tab.value,
              onChanged: vm.changeTab,
            ),
          ),
        ),
        Expanded(
          child: Obx(() {
            final s = vm.summary.value;
            if (vm.isLoading.value) {
              return Center(child: CircularProgressIndicator(color: b.brand));
            }
            if (s == null) {
              return TabBody(
                onRefresh: vm.load,
                children: [
                  Text(
                    'Could not load items. Pull down to try again.',
                    textAlign: TextAlign.center,
                    style: b.font(size: 13, color: b.textMuted),
                  ),
                ],
              );
            }
            return TabBody(
              onRefresh: vm.load,
              children: [
                TwoColumnGrid(
                  columns: 3,
                  children: [
                    _StatCard(
                      label: 'Items',
                      value: '${s.itemCount}',
                      icon: AppIcons.box,
                      bg: b.tint(0.10),
                      fg: b.brand,
                      accent: AppColors.kpiGreen,
                    ),
                    _StatCard(
                      label: 'Total qty',
                      value: s.totalQty.abs() < 1000
                          ? s.totalQty.toStringAsFixed(0)
                          : '${(s.totalQty / 1000).toStringAsFixed(1)}K',
                      icon: AppIcons.stock,
                      bg: const Color(0xFFE8F1FF),
                      fg: const Color(0xFF1D4ED8),
                      accent: AppColors.kpiBlue,
                    ),
                    _StatCard(
                      label: 'Total value',
                      value: AmountFormat.short(s.totalValue),
                      icon: AppIcons.coins,
                      bg: const Color(0xFFFFF4DB),
                      fg: const Color(0xFF8A4B06),
                      accent: AppColors.kpiOrange,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 14, bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          vm.listTitle,
                          style: b.font(size: 16, weight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        'Qty & amount',
                        style: b.font(size: 12, color: b.textMuted),
                      ),
                    ],
                  ),
                ),
                for (final r in vm.rows) ...[
                  _ItemRow(row: r),
                  const SizedBox(height: 8),
                ],
              ],
            );
          }),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String icon;
  final Color bg;
  final Color fg;
  final Color accent;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.bg,
    required this.fg,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return KpiCard(
      accent: accent,
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: icon, bg: bg, fg: fg),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: b.font(size: 12, color: b.textMuted),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: b.font(size: 15, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final ItemStockModel row;

  const _ItemRow({required this.row});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          IconTile(icon: AppIcons.box, bg: b.tint(0.10), fg: b.brand),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: b.font(size: 14, weight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  row.qty.endsWith('item') || row.qty.endsWith('items')
                      ? row.qty
                      : 'Qty: ${row.qty}',
                  style: b.font(size: 12, color: b.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            AmountFormat.inr(row.value),
            style: b.font(size: 14, weight: FontWeight.w700, color: b.amountCr),
          ),
        ],
      ),
    );
  }
}
