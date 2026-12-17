// layout_overflow_test.dart
// Renders every screen on many device sizes and system font sizes, scrolls each to the end,
// and fails on any layout overflow (the yellow-black stripes). Uses the real Inter font.
//
// Run: flutter test test/layout_overflow_test.dart

import 'dart:io';

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/credential/Login/view/login_screen.dart';
import 'package:erp_app/credential/Login/view/otp_screen.dart';
import 'package:erp_app/credential/Login/model/login_response_model.dart';
import 'package:erp_app/credential/Login/viewmodel/mfa_viewmodel.dart';
import 'package:erp_app/home/view/home_screen.dart';
import 'package:erp_app/home/viewmodel/home_viewmodel.dart';
import 'package:erp_app/items/viewmodel/items_viewmodel.dart';
import 'package:erp_app/main.dart';
import 'package:erp_app/profile/view/profile_screen.dart';
import 'package:erp_app/reports/viewmodel/reports_viewmodel.dart';
import 'package:erp_app/rights/view/rights_screen.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Logical screen sizes (dp / points).
const devices = <String, Size>{
  'Small Android 320x568': Size(320, 568),
  'Galaxy Z Flip cover 300x500': Size(300, 500),
  'Galaxy Z Fold cover 344x882': Size(344, 882),
  'Android 360x640': Size(360, 640),
  'iPhone SE 375x667': Size(375, 667),
  'iPhone 16 393x852': Size(393, 852),
  'Galaxy Z Flip inner 412x1004': Size(412, 1004),
  'iPhone Pro Max 440x956': Size(440, 956),
  'Galaxy Z Fold inner 884x1104': Size(884, 1104),
  'Tablet 800x1280': Size(800, 1280),
  'Landscape phone 852x393': Size(852, 393),
};

/// System font sizes: smaller, normal, larger than the app's cap.
const textScales = [0.85, 1.0, 1.3];

Future<void> _loadInter() async {
  final loader = FontLoader('Inter');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('test/fonts/Inter_24pt-$w.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
  AppBrand.testFontFamily = 'Inter';
}

Future<void> _setUpApp({String company = 'Delta Infosoft Pvt. Ltd.'}) async {
  SharedPreferences.setMockInitialValues({
    'isLoggedIn': true,
    'displayName': 'Rahul',
    'userRole': 'Administrator',
    'companyName': company,
    'finYearName': '2026-27',
    'mobileNo': '9825012345',
  });
  await PrefConfig.init();
  Get.testMode = true;
  Get.reset();
  Get.put(ThemeViewModel(), permanent: true);
}

Future<void> _pump(
  WidgetTester t,
  Widget screen,
  Size size,
  double scale,
) async {
  t.view.devicePixelRatio = 3;
  t.view.physicalSize = size * 3;
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  await t.pumpWidget(
    GetMaterialApp(
      theme: ThemeViewModel.to.themeData,
      builder: appBuilder,
      home: screen,
    ),
  );
  await t.pump(
    const Duration(seconds: 2),
  ); // static repositories answer after a short delay
  await t.pump(const Duration(milliseconds: 300));
}

/// Scroll the visible screen to its end, laying out every row on the way.
Future<void> _scrollThrough(WidgetTester t, Size size) async {
  for (var i = 0; i < 14; i++) {
    await t.dragFrom(
      Offset(size.width / 2, size.height * 0.7),
      const Offset(0, -350),
    );
    await t.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  setUpAll(_loadInter);
  tearDown(Get.reset);

  for (final device in devices.entries) {
    for (final scale in textScales) {
      final size = device.value;
      final label = '${device.key} · font ×$scale';

      testWidgets('Login — $label', (t) async {
        await _setUpApp();
        await _pump(t, const LoginScreen(), size, scale);
        await _scrollThrough(t, size);
      });

      testWidgets('OTP — $label', (t) async {
        await _setUpApp();
        final vm = Get.put(
          MfaViewModel(
            step: LoginResponseModel.fromJson({
              'mfaStep': 'challenge',
              'pendingToken': 'p',
              'methods': ['totp', 'whatsapp'],
              'whatsappTo': '******2345',
              'recoveryAvailable': true,
            }),
          ),
        );
        vm.otp.value = '12';
        await _pump(t, const OtpScreen(), size, scale);
        await _scrollThrough(t, size);
      });

      testWidgets('Home tabs — $label', (t) async {
        await _setUpApp();
        await _pump(t, const HomeScreen(), size, scale);
        for (var tab = 0; tab < 5; tab++) {
          HomeViewModel.to.changeTab(tab);
          await t.pump(const Duration(milliseconds: 300));
          await _scrollThrough(t, size);
          if (tab == 4) {
            // Analytics end: "Sales by category" bar and legend are shown.
            expect(find.text('Sales by category'), findsOneWidget);
            expect(find.text('Pumps'), findsOneWidget);
            expect(find.text('42%'), findsOneWidget);
          }
        }
        // Items: Group and Category lists. Reports: the report list.
        HomeViewModel.to.changeTab(3);
        for (final seg in [1, 2]) {
          // Not awaited: its static delay only runs while the test pumps.
          Get.find<ItemsViewModel>().changeTab(seg);
          await t.pump(const Duration(milliseconds: 500));
          await t.pump(const Duration(milliseconds: 100));
          await _scrollThrough(t, size);
        }
        HomeViewModel.to.changeTab(4);
        Get.find<ReportsViewModel>().changeTab(1);
        await t.pump(const Duration(milliseconds: 300));
        await _scrollThrough(t, size);
      });

      testWidgets('Profile — $label', (t) async {
        await _setUpApp();
        await _pump(t, const ProfileScreen(), size, scale);
        await _scrollThrough(t, size);
      });

      testWidgets('My access rights — $label', (t) async {
        await _setUpApp();
        await _pump(t, const RightsScreen(), size, scale);
        await _scrollThrough(t, size);
      });
    }
  }

  testWidgets('Very long company name — iPhone SE, font ×1.3', (t) async {
    await _setUpApp(
      company: 'Delta Infosoft Private Limited — Ahmedabad Head Office Branch',
    );
    await _pump(t, const HomeScreen(), const Size(375, 667), 1.3);
    for (var tab = 0; tab < 5; tab++) {
      HomeViewModel.to.changeTab(tab);
      await t.pump(const Duration(milliseconds: 300));
      await _scrollThrough(t, const Size(375, 667));
    }
  });
}
