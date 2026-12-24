// denim_screens_test.dart — the Denim-ported screens lay out without errors on small and normal phones.

import 'dart:convert';
import 'dart:io';

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/main.dart';
import 'package:erp_app/payables/repository/payables_repository.dart';
import 'package:erp_app/payables/view/payables_screen.dart';
import 'package:erp_app/payables/viewmodel/payables_viewmodel.dart';
import 'package:erp_app/receivables/repository/receivables_repository.dart';
import 'package:erp_app/receivables/view/receivables_screen.dart';
import 'package:erp_app/receivables/viewmodel/receivables_viewmodel.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

ApiClient _fakeOutstandingClient() => ApiClient(
  client: MockClient((req) async {
    final path = req.url.path;
    final body = jsonDecode(req.body) as Map<String, dynamic>;

    if (path.endsWith('/reports/run')) {
      final report = body['report']?.toString() ?? '';
      final filters = body['filters'] is Map
          ? Map<String, dynamic>.from(body['filters'] as Map)
          : const <String, dynamic>{};

      if (report == 'party_outstanding') {
        final isPayable = filters['side'] == 'payable';
        return http.Response(
          jsonEncode({
            'columns': [
              {'key': 'party', 'label': 'Party', 'type': 'text'},
              {'key': 'outstanding', 'label': 'Outstanding', 'type': 'money'},
            ],
            'rows': [
              {
                'party': isPayable
                    ? 'Sunrise Steel Traders'
                    : 'Aadarsh Exotica',
                'partyId': isPayable ? 'v-1' : 'c-1',
                'outstanding': isPayable ? '360500.0000' : '244000.0000',
              },
            ],
          }),
          200,
        );
      }

      if (report == 'party_dues') {
        final isPayable = filters['partyId'] == 'v-1';
        return http.Response(
          jsonEncode({
            'columns': [
              {'key': 'billNo', 'label': 'Bill No', 'type': 'text'},
              {'key': 'date', 'label': 'Date', 'type': 'date'},
              {'key': 'pending', 'label': 'Pending', 'type': 'money'},
            ],
            'rows': [
              {
                'billNo': isPayable ? 'PUR/26-27/1003' : 'INV/26-27/1005',
                'date': '2026-10-10',
                'dueDate': '2026-11-10',
                'dueDays': '30',
                'documentType': isPayable ? 'PurchaseBill' : 'SalesInvoice',
                'billAmount': isPayable ? '360500.0000' : '244000.0000',
                'pending': isPayable ? '360500.0000' : '244000.0000',
                'unapplied': '0.0000',
              },
            ],
          }),
          200,
        );
      }
    }

    return http.Response('{}', 200);
  }),
);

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
        SharedPreferences.setMockInitialValues({
          'baseUrl': 'https://erp.example.test',
          'companyId': 'comp-1',
          'fiscalYearId': 'fy-1',
        });
        await PrefConfig.init();
        Get.testMode = true;
        Get.reset();
        Get.put(ThemeViewModel(), permanent: true);
        final api = _fakeOutstandingClient();
        if (entry.key == 'Receivables') {
          Get.put(
            ReceivablesViewModel(
              repository: ReceivablesRepository(api: api),
            ),
          );
        } else {
          Get.put(
            PayablesViewModel(repository: PayablesRepository(api: api)),
          );
        }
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
