// profile_screen.dart
// Profile (opened by the ☰ button on Home): user, current company, rights, help, version, log out.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:erp_app/profile/viewmodel/profile_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileViewModel vm = Get.put(ProfileViewModel());
    final b = AppBrand.of(context);
    const chevron = AppIcon(
      AppIcons.chevronRight,
      size: 18,
      color: AppColors.chevron,
    );

    return Scaffold(
      backgroundColor: b.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailHeader(
            title: 'Profile',
            bottom: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: b.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: b.tint(0.2)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    vm.userInitials,
                    style: b.font(
                      size: 20,
                      weight: FontWeight.w800,
                      color: b.brand,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vm.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: b.font(size: 16, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        vm.mobileText,
                        style: b.font(size: 13, color: b.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBody(
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current company',
                        style: b.font(size: 12, color: b.textMuted),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: b.tint(0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              vm.companyInitials,
                              style: b.font(
                                size: 14,
                                weight: FontWeight.w800,
                                color: b.brand,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vm.companyName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: b.font(
                                    size: 14,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  vm.role,
                                  style: b.font(size: 12, color: b.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ListRow(
                  icon: AppIcons.shieldCheck,
                  bg: b.tint(0.10),
                  fg: b.brand,
                  title: 'My access rights',
                  trailing: chevron,
                  onTap: vm.openRights,
                ),
                const SizedBox(height: 8),
                ListRow(
                  icon: AppIcons.phone,
                  bg: const Color(0xFFE3F5F3),
                  fg: const Color(0xFF0F766E),
                  title: 'Help & support',
                  trailing: chevron,
                  onTap: vm.help,
                ),
                const SizedBox(height: 8),
                ListRow(
                  icon: AppIcons.info,
                  bg: AppColors.badgeMuteBg,
                  fg: AppColors.badgeMuteText,
                  title: 'App version',
                  trailing: Obx(
                    () => Text(
                      vm.appVersion.value,
                      style: b.font(size: 12, color: b.textMuted),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ListRow(
                  icon: AppIcons.logout,
                  bg: AppColors.toastBadBg,
                  fg: AppColors.amountDr,
                  title: 'Log out',
                  titleColor: AppColors.amountDr,
                  onTap: vm.logout,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
