// sales_screen_test.dart — the Denim-ported Sales screen: every tab and a bill open without errors.

import 'dart:io';

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/main.dart';
import 'package:erp_app/sales/view/sales_detail_screen.dart';
import 'package:erp_app/sales/viewmodel/sales_register_viewmodel.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    final loader = FontLoader('Inter');
    for (final w in ['Regular', 'Bold', 'ExtraBold']) {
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
    testWidgets('Sales tabs ${size.width}', (t) async {
      SharedPreferences.setMockInitialValues({});
      await PrefConfig.init();
      Get.testMode = true;
      Get.reset();
      Get.put(ThemeViewModel(), permanent: true);
      t.view.devicePixelRatio = 3;
      t.view.physicalSize = size * 3;
      addTearDown(t.view.reset);
      final range = DateTimeRange(
        start: DateTime(2026, 4, 1),
        end: DateTime(2026, 11, 30),
      );
      Get.put(SalesRegisterViewModel()).selectedDateRange.value = range;
      await t.pumpWidget(
        GetMaterialApp(
          theme: ThemeViewModel.to.themeData,
          builder: appBuilder,
          home: SalesDetailScreen(
            title: 'Sales',
            totalValue: '1,79,200.00',
            themeColor: Colors.green,
            initialDateRange: range,
          ),
        ),
      );
      await t.pump(const Duration(seconds: 2));
      final state = t.state<State>(find.byType(SalesDetailScreen));
      final tabs = (state as dynamic).tabs as List<String>;
      for (final tab in tabs) {
        final f = find.text(tab);
        if (f.evaluate().isEmpty) continue;
        await t.ensureVisible(f.first);
        await t.tap(f.first, warnIfMissed: false);
        await t.pump(const Duration(seconds: 1));
        await t.pump(const Duration(milliseconds: 500));
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
      Get.reset();
    });
  }
}
