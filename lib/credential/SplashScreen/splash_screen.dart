// splash_screen.dart
// Logo while the session is checked, then Home when signed in, otherwise Sign in.

import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_toast.dart';
import 'package:erp_app/common/widget/delta_logo.dart';
import 'package:erp_app/credential/Login/viewmodel/session_viewmodel.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSessionAndNavigate();
  }

  Future<void> _checkSessionAndNavigate() async {
    // Renew the token while the logo shows.
    final restoring = SessionViewModel.to.restore();
    // Logo briefly while the bundled fonts load (no font jump on the next screen).
    await Future.wait([
      Future.delayed(const Duration(milliseconds: 300)),
      preloadAppFonts(ThemeViewModel.to.theme.value.font.family),
    ]);
    final session = await restoring;
    // Fetch the company theme on every launch (it can change on the website).
    // After the token is renewed, so it is not sent with the old one.
    if (session.signedIn) ThemeViewModel.to.refresh();
    if (!mounted) return;
    Get.offAllNamed(session.signedIn ? AppRoutes.home : AppRoutes.login);
    if (session.message.isNotEmpty) {
      AppToast.show(session.message, kind: ToastKind.bad);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Scaffold(
      backgroundColor: b.surface,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            const Center(child: DeltaLogo(markWidth: 52)),
            const SizedBox(height: 28),
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: b.brand,
              ),
            ),
            const Spacer(),
            Text(
              'ERP App',
              style: b.font(
                size: 13,
                weight: FontWeight.w600,
                color: b.textMuted,
              ),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }
}
