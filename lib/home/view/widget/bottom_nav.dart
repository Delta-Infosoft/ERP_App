// bottom_nav.dart
// Bottom navigation: Home · Approvals · Entry · Items · Reports (prototype look).

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/common/widget/responsive_center.dart';
import 'package:erp_app/home/viewmodel/home_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  static const List<(String, String)> _items = [
    (AppIcons.home, 'Home'),
    (AppIcons.approvals, 'Approvals'),
    (AppIcons.entry, 'Entry'),
    (AppIcons.box, 'Items'),
    (AppIcons.chart, 'Reports'),
  ];

  @override
  Widget build(BuildContext context) {
    final vm = HomeViewModel.to;
    final b = AppBrand.of(context);
    return Container(
      decoration: BoxDecoration(
        color: b.surface,
        border: Border(top: BorderSide(color: b.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: ResponsiveCenter(
            maxWidth: kContentMaxWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Obx(
                () => Row(
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      Expanded(
                        child: _NavItem(
                          icon: _items[i].$1,
                          label: _items[i].$2,
                          selected: vm.currentIndex.value == i,
                          badge: i == 1 ? vm.approvalBadge.value : 0,
                          brand: b,
                          onTap: () => vm.changeTab(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon;
  final String label;
  final bool selected;
  final int badge;
  final AppBrand brand;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.badge,
    required this.brand,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final b = brand;
    final color = selected ? b.brand : AppColors.navInactive;
    return Semantics(
      button: true,
      selected: selected,
      label: badge > 0 ? '$label, $badge pending' : label,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 52,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? b.tint(0.10) : Colors.transparent,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: AppIcon(icon, color: color),
                  ),
                  if (badge > 0)
                    Positioned(
                      right: 6,
                      top: -2,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 18),
                        height: 18,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: AppColors.badgeBg,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: b.surface, width: 1.5),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$badge',
                          style: b.font(
                            size: 10,
                            weight: FontWeight.w800,
                            color: AppColors.badge,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: b.font(
                      size: 11,
                      weight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
