// approvals_flow_test.dart — approval list → approve / reject with reason → detail, no layout errors.

import 'dart:io';

import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/approvals/repository/approvals_repository.dart';
import 'package:erp_app/approvals/viewmodel/approvals_viewmodel.dart';
import 'package:erp_app/main.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    final loader = FontLoader('Inter');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      loader.addFont(
        Future.value(
          ByteData.view(
            File('test/fonts/Inter_24pt-$w.ttf').readAsBytesSync().buffer,
          ),
        ),
      );
    }
    await loader.load();
    AppBrand.testFontFamily = 'Inter';
  });

  for (final size in const [Size(393, 852), Size(320, 568)]) {
    testWidgets('Approvals flow ${size.width.toInt()}', (t) async {
      SharedPreferences.setMockInitialValues({
        'companyName': 'Delta Infosoft Pvt. Ltd.',
        'userRole': 'Administrator',
      });
      await PrefConfig.init();
      Get.testMode = true;
      Get.reset();
      ApprovalsRepository.reset();
      Get.put(ThemeViewModel(), permanent: true);
      t.view.devicePixelRatio = 3;
      t.view.physicalSize = size * 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        GetMaterialApp(
          theme: ThemeViewModel.to.themeData,
          builder: appBuilder,
          getPages: AppRoutes.pages,
          home: const Scaffold(body: SizedBox()),
        ),
      );
      final hub = Get.put(ApprovalsViewModel());
      await t.pump(const Duration(seconds: 1));
      hub.openCode('GRN');
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 1));
      expect(find.text('GRN Approval'), findsOneWidget);
      expect(find.text('Waiting on me (3)'), findsOneWidget);

      // Select all → bulk bar
      await t.tap(find.byTooltip('Select all pending'));
      await t.pump();
      expect(find.text('3 selected'), findsOneWidget);
      await t.tap(find.byTooltip('Select all pending'));
      await t.pump();

      // Approve the first
      await t.tap(find.text('Approve').first);
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 3));
      expect(find.text('Waiting on me (2)'), findsOneWidget);

      // Reject the next with a quick reason
      await t.tap(find.text('Reject').first);
      await t.pumpAndSettle();
      await t.tap(find.text('Wrong quantity'));
      await t.pump();
      await t.tap(find.text('Confirm reject'));
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 3));
      expect(find.text('Waiting on me (1)'), findsOneWidget);
      expect(hub.hub.value!.totalPending, 7);

      // Detail of the remaining one
      await t.tap(find.text('Details').first);
      await t.pumpAndSettle();
      expect(find.text('Line items'), findsOneWidget);
      await t.dragFrom(
        Offset(size.width / 2, size.height * 0.7),
        const Offset(0, -600),
      );
      await t.pumpAndSettle();
      expect(find.text('Approval trail'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
      Get.reset();
    });
  }
}
