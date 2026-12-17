// denim_screens_test.dart — the Denim-ported screens lay out without errors on small and normal phones.

import 'dart:io';

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/main.dart';
import 'package:erp_app/payables/view/payables_screen.dart';
import 'package:erp_app/receivables/view/receivables_screen.dart';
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
    for (final entry in {
      'Receivables': const ReceivablesScreen(),
      'Payables': const PayablesScreen(),
    }.entries) {
      testWidgets('${entry.key} + detail ${size.width}', (t) async {
        SharedPreferences.setMockInitialValues({});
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
            home: entry.value,
          ),
        );
        await t.pump(const Duration(seconds: 1));
        expect(find.text(entry.key), findsOneWidget);
        await t.tap(find.byIcon(Icons.arrow_forward_ios_rounded).first);
        await t.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 5),
        );
        await t.pump(const Duration(seconds: 1));
        Get.reset();
      });
    }
  }
}
