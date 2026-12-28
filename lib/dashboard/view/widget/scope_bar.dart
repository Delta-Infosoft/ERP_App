// scope_bar.dart
// Company and financial-year selectors in the Home header (below the name row, above the month bar).
// UI only for now: the lists and the choice live in the DashboardViewModel.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/form_widgets.dart';
import 'package:erp_app/dashboard/viewmodel/dashboard_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ScopeBar extends StatelessWidget {
  final DashboardViewModel vm;

  const ScopeBar({super.key, required this.vm});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Row(
        children: [
          Expanded(
            flex: 5,
            child: _Selector(
              icon: AppIcons.factory,
              text: vm.selectedCompany.value,
              tooltip: 'Switch company',
              onTap: () async {
                // Not loaded yet: an empty sheet would be of no use.
                if (vm.companies.isEmpty) return;
                final i = await showOptionPicker(
                  context,
                  title: 'Switch company',
                  options: [for (final c in vm.companies) PickerOption(c.name)],
                  selected: vm.selectedCompany.value,
                );
                if (i != null) vm.selectCompany(i);
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: _Selector(
              icon: AppIcons.book,
              text: vm.selectedYear.value,
              tooltip: 'Financial year',
              onTap: () async {
                if (vm.years.isEmpty) return;
                final i = await showOptionPicker(
                  context,
                  title: 'Financial year',
                  options: [
                    for (final y in vm.years)
                      PickerOption(
                        y.name,
                        sub: y.isLocked
                            ? 'Closed · read only'
                            : (y.isCurrent ? 'Running year' : null),
                      ),
                  ],
                  selected: vm.selectedYear.value,
                );
                if (i != null) vm.selectYear(i);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Selector extends StatelessWidget {
  final String icon;
  final String text;
  final String tooltip;
  final VoidCallback onTap;

  const _Selector({
    required this.icon,
    required this.text,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: b.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: b.tint(0.2)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            height: 38,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  AppIcon(icon, size: 18, color: b.brand),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: b.font(size: 13, weight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 4),
                  AppIcon(AppIcons.chevronDown, size: 18, color: b.chevron),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
