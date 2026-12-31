// profile_viewmodel.dart
// Who is signed in, the company and role, and the profile actions (rights, help, log out).

import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/common/widget/app_loader.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/credential/Login/viewmodel/session_viewmodel.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class ProfileViewModel extends GetxController {
  /// From the installed app (pubspec version), empty until read.
  final RxString appVersion = ''.obs;
  final String displayName = PrefConfig.displayName.isNotEmpty
      ? PrefConfig.displayName
      : 'User';
  final String companyName = PrefConfig.companyName;
  final String role = PrefConfig.userRole;

  @override
  void onInit() {
    super.onInit();
    AppErrorReporter.guard(() async {
      final version = (await PackageInfo.fromPlatform()).version;
      if (!isClosed) appVersion.value = version;
    }, reason: 'App version');
  }

  /// "+91 98250 12345"
  String get mobileText {
    final m = PrefConfig.mobileNo;
    if (m.isEmpty) return '—';
    if (m.length != 10) return m;
    return '+91 ${m.substring(0, 5)} ${m.substring(5)}';
  }

  /// "RM" from "Rahul Mehta", "R" from "Rahul".
  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  String get userInitials => initials(displayName);
  String get companyInitials => initials(companyName);

  void openRights() => Get.toNamed(AppRoutes.rights);

  void help() =>
      AppToast.show('Help & support: support desk will call you back');

  Future<void> logout() =>
      withLoader(SessionViewModel.to.signOut, text: 'Logging out…');
}
