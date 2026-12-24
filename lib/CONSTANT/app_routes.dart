// app_routes.dart
import 'package:erp_app/approvals/view/approval_detail_screen.dart';
import 'package:erp_app/approvals/view/approval_list_screen.dart';
import 'package:erp_app/credential/Login/view/forgot_password_screen.dart';
import 'package:erp_app/credential/Login/view/login_screen.dart';
import 'package:erp_app/credential/Login/view/mfa_setup_screen.dart';
import 'package:erp_app/entry/view/entry_denied_screen.dart';
import 'package:erp_app/entry/view/entry_done_screen.dart';
import 'package:erp_app/entry/view/entry_form_screen.dart';
import 'package:erp_app/credential/Login/view/otp_screen.dart';
import 'package:erp_app/credential/SplashScreen/splash_screen.dart';
import 'package:erp_app/home/view/home_screen.dart';
import 'package:erp_app/payables/view/payables_screen.dart';
import 'package:erp_app/profile/view/change_password_screen.dart';
import 'package:erp_app/receivables/view/receivables_screen.dart';
import 'package:erp_app/report_view/view/report_view_screen.dart';
import 'package:erp_app/profile/view/profile_screen.dart';
import 'package:erp_app/rights/view/rights_screen.dart';
import 'package:erp_app/settings/view/settings_screen.dart';
import 'package:erp_app/common/widget/light_scope.dart';
import 'package:get/get.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String mfaSetup = '/mfa_setup';
  static const String forgotPassword = '/forgot_password';
  static const String home = '/home';
  static const String approvalList = '/approval_list';
  static const String approvalDetail = '/approval_detail';
  static const String entryForm = '/entry_form';
  static const String entryDenied = '/entry_denied';
  static const String entryDone = '/entry_done';
  static const String profile = '/profile';
  static const String rights = '/rights';
  static const String changePassword = '/change_password';
  static const String settings = '/settings';
  static const String receivables = '/receivables';
  static const String payables = '/payables';
  static const String reportView = '/report_view';

  static final List<GetPage> pages = [
    GetPage(
      name: splash,
      page: () => const SplashScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: login,
      page: () => const LoginScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: otp,
      page: () => const OtpScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: forgotPassword,
      page: () => const ForgotPasswordScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: mfaSetup,
      page: () => const MfaSetupScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: home,
      page: () => const HomeScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 180),
    ),
    GetPage(
      name: profile,
      page: () => const ProfileScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: changePassword,
      page: () => const ChangePasswordScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: rights,
      page: () => const RightsScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: receivables,
      page: () =>
          const LightScope(followDark: true, child: ReceivablesScreen()),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: payables,
      page: () => const LightScope(followDark: true, child: PayablesScreen()),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: settings,
      page: () => const SettingsScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: approvalList,
      page: () => const ApprovalListScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: approvalDetail,
      page: () => const ApprovalDetailScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: entryForm,
      page: () => const EntryFormScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: entryDenied,
      page: () => const EntryDeniedScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: entryDone,
      page: () => const EntryDoneScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: reportView,
      page: () => const ReportViewScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
  ];
}
