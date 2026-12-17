// entry_flow_test.dart — every entry form opens; a PO is filled, submitted and shows up in approvals.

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

Future<void> _start(WidgetTester t, Size size) async {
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
}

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
    for (final code in ['IND', 'PO', 'SO', 'GRN', 'RC']) {
      testWidgets('$code form ${size.width.toInt()}', (t) async {
        await _start(t, size);
        Get.toNamed(
          AppRoutes.entryForm,
          arguments: {'code': code, 'canEditRate': code != 'GRN'},
        );
        await t.pumpAndSettle();
        expect(find.textContaining('New '), findsOneWidget);
        await t.scrollUntilVisible(
          find.text('Add first item'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.scrollUntilVisible(
          find.text('Add first item'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.ensureVisible(find.text('Add first item'));
        await t.pumpAndSettle();
        await t.tap(find.text('Add first item'));
        await t.pumpAndSettle();
        await t.tap(find.text('Self priming FH-520 0.5 HP').last);
        await t.pumpAndSettle();
        await t.scrollUntilVisible(
          find.bySemanticsLabel('Increase quantity'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.ensureVisible(find.bySemanticsLabel('Increase quantity'));
        await t.pumpAndSettle();
        await t.tap(find.bySemanticsLabel('Increase quantity'));
        await t.pump();
        expect(find.textContaining('2 PCS'), findsOneWidget);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
        Get.reset();
      });
    }

    testWidgets('PO submit → approvals ${size.width.toInt()}', (t) async {
      await _start(t, size);
      final hub = Get.put(ApprovalsViewModel());
      await t.pump(const Duration(seconds: 1));
      Get.toNamed(
        AppRoutes.entryForm,
        arguments: {'code': 'PO', 'canEditRate': true},
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Select supplier'));
      await t.pumpAndSettle();
      await t.tap(find.text('Gujarat Polymers').last);
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Add first item'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.text('Add first item'));
      await t.pumpAndSettle();
      await t.tap(find.text('Self priming FH-520 0.5 HP'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Submit for approval'));
      await t.tap(find.text('Submit for approval'));
      for (var i = 0; i < 4; i++) {
        await t.pump(const Duration(seconds: 1));
      }
      await t.pumpAndSettle();
      expect(find.text('Submitted for approval'), findsOneWidget);
      expect(hub.hub.value!.types.firstWhere((x) => x.code == 'PO').pending, 3);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 3));
      Get.reset();
    });
  }

  testWidgets('Access restricted screen', (t) async {
    await _start(t, const Size(320, 568));
    Get.toNamed(AppRoutes.entryDenied, arguments: {'code': 'GRN'});
    await t.pumpAndSettle();
    expect(find.text('Access restricted'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  });
}
