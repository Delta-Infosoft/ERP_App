// report_view_test.dart
// Opens every report on a small and a normal phone and checks it renders with no overflow.

import 'dart:io';

import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/main.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _reports = {
  'pl': 'Profit & Loss',
  'top10': 'Top 10 Customers',
  'topsup': 'Top 10 Suppliers',
  'daybook': 'Day Book',
  'reorder': 'Reorder Level',
  'stock': 'Stock Summary',
};

void main() {
  setUpAll(() async {
    final loader = FontLoader('Inter');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      final bytes = File('test/fonts/Inter_24pt-$w.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
    AppBrand.testFontFamily = 'Inter';
  });

  for (final size in const [Size(300, 500), Size(393, 852)]) {
    for (final e in _reports.entries) {
      testWidgets('${e.key} ${size.width.toInt()}', (t) async {
        SharedPreferences.setMockInitialValues({
          'companyName': 'Delta Infosoft Pvt. Ltd.',
        });
        await PrefConfig.init();
        Get.testMode = true;
        Get.reset();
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
        Get.toNamed(
          AppRoutes.reportView,
          arguments: {'id': e.key, 'title': e.value},
        );
        await t.pumpAndSettle();
        expect(find.text(e.value), findsWidgets);
        await t.tap(find.bySemanticsLabel('Next period'));
        await t.pumpAndSettle();
        await t.drag(find.byType(Scrollable).first, const Offset(0, -2000));
        await t.pumpAndSettle();
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 3));
        Get.reset();
      });
    }
  }
}
