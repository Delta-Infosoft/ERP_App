// sales_screen_test.dart — the Denim-ported Sales screen: every tab and a bill open with live API payloads without errors.

import 'dart:convert';
import 'dart:io';

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/bill_detail/repository/bill_detail_repository.dart';
import 'package:erp_app/bill_detail/view/bill_detail_screen.dart';
import 'package:erp_app/main.dart';
import 'package:erp_app/sales/repository/sales_register_repository.dart';
import 'package:erp_app/sales/view/sales_detail_screen.dart';
import 'package:erp_app/sales/viewmodel/sales_register_viewmodel.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

ApiClient _fakeClient() => ApiClient(
  client: MockClient((req) async {
    final path = req.url.path;
    final body = jsonDecode(req.body) as Map<String, dynamic>;

    if (path.endsWith('/reports/run')) {
      final filters = body['filters'] is Map
          ? Map<String, dynamic>.from(body['filters'] as Map)
          : const <String, dynamic>{};
      final groupBy = filters['groupBy']?.toString() ?? '';
      final view = filters['view']?.toString() ?? '';

      if (view == 'documents') {
        return http.Response(
          jsonEncode({
            'columns': [
              {'key': 'number', 'label': 'Bill No', 'type': 'text'},
              {'key': 'date', 'label': 'Date', 'type': 'date'},
              {'key': 'party', 'label': 'Party', 'type': 'text'},
              {'key': 'taxable', 'label': 'Taxable', 'type': 'money'},
              {'key': 'net', 'label': 'Total', 'type': 'money'},
            ],
            'rows': [
              {
                'number': 'SAL/26-27/1000',
                'date': '2026-05-13',
                'party': 'Gurukrupa Pump',
                'partyId': 'p-1',
                'voucherType': 'Sales Invoice',
                'taxable': '775965.3400',
                'net': '915639.1000',
                'open': {
                  'kind': 'document',
                  'documentType': 'SalesInvoice',
                  'documentId': 'doc-1000',
                },
              },
            ],
          }),
          200,
        );
      }

      if (groupBy == 'month') {
        return http.Response(
          jsonEncode({
            'columns': [
              {'key': 'month', 'label': 'Month', 'type': 'text'},
              {'key': 'taxable', 'label': 'Taxable', 'type': 'money'},
              {'key': 'net', 'label': 'Total', 'type': 'money'},
            ],
            'rows': [
              {
                'month': '2026-04',
                'taxable': '1628327.7100',
                'net': '1921426.6700',
              },
              {
                'month': '2026-05',
                'taxable': '2811851.7700',
                'net': '3317985.0700',
              },
            ],
          }),
          200,
        );
      }

      if (groupBy == 'party') {
        return http.Response(
          jsonEncode({
            'columns': [
              {'key': 'party', 'label': 'Party', 'type': 'text'},
              {'key': 'taxable', 'label': 'Taxable', 'type': 'money'},
              {'key': 'net', 'label': 'Total', 'type': 'money'},
            ],
            'rows': [
              {
                'party': 'Gurukrupa Pump',
                'partyId': 'p-1',
                'taxable': '775965.3400',
                'net': '915639.1000',
              },
            ],
          }),
          200,
        );
      }

      if (groupBy == 'item' ||
          groupBy == 'itemGroup' ||
          groupBy == 'itemCategory') {
        return http.Response(
          jsonEncode({
            'columns': [
              {'key': 'name', 'label': 'Name', 'type': 'text'},
              {'key': 'qty', 'label': 'Qty', 'type': 'qty'},
              {'key': 'taxable', 'label': 'Taxable', 'type': 'money'},
              {'key': 'net', 'label': 'Total', 'type': 'money'},
            ],
            'rows': [
              {
                'name': 'Submersible Pump 5HP',
                'qty': '10.000',
                'unit': 'PCS',
                'taxable': '50000.0000',
                'net': '59000.0000',
              },
            ],
          }),
          200,
        );
      }

      return http.Response(
        jsonEncode({
          'columns': [
            {'key': 'name', 'label': 'Name', 'type': 'text'},
            {'key': 'taxable', 'label': 'Taxable', 'type': 'money'},
            {'key': 'net', 'label': 'Total', 'type': 'money'},
          ],
          'rows': [
            {
              'name': 'Sales Invoice',
              'taxable': '775965.3400',
              'net': '915639.1000',
            },
          ],
        }),
        200,
      );
    }

    if (path.endsWith('/documents/get')) {
      return http.Response(
        jsonEncode({
          'document': {
            'documentType': 'SalesInvoice',
            'documentId': 'doc-1000',
            'number': 'SAL/26-27/1000',
            'date': '2026-05-13',
            'title': 'Gurukrupa Pump',
            'amount': '915639.1000',
          },
          'details': {
            'header': [],
            'lines': {
              'columns': [
                {'key': 'item', 'label': 'Item', 'type': 'text'},
                {'key': 'qty', 'label': 'Qty', 'type': 'qty'},
                {'key': 'rate', 'label': 'Rate', 'type': 'money'},
              ],
              'rows': [
                {
                  'item': 'Submersible Pump 5HP',
                  'qty': '10',
                  'unit': 'PCS',
                  'rate': '77596.53',
                  'taxable': '775965.34',
                  'cgst': '69836.88',
                  'sgst': '69836.88',
                  'igst': '0',
                  'net': '915639.10',
                },
              ],
            },
            'totals': [],
            'missing': false,
          },
          'approval': null,
          'attachments': [],
          'settlements': {'rows': [], 'total': '0.0000'},
        }),
        200,
      );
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
    testWidgets('Sales tabs ${size.width}', (t) async {
      SharedPreferences.setMockInitialValues({
        'baseUrl': 'https://erp.example.test',
        'companyId': 'comp-1',
        'fiscalYearId': 'fy-1',
      });
      await PrefConfig.init();
      Get.testMode = true;
      Get.reset();
      Get.put(ThemeViewModel(), permanent: true);
      t.view.devicePixelRatio = 3;
      t.view.physicalSize = size * 3;
      addTearDown(t.view.reset);

      final api = _fakeClient();
      final range = DateTimeRange(
        start: DateTime(2026, 4, 1),
        end: DateTime(2026, 11, 30),
      );
      Get.put(
        SalesRegisterViewModel(
          repository: SalesRegisterRepository(api: api),
        ),
      ).selectedDateRange.value = range;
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

  testWidgets('BillDetailScreen loads live documents/get', (t) async {
    SharedPreferences.setMockInitialValues({
      'baseUrl': 'https://erp.example.test',
      'companyId': 'comp-1',
      'fiscalYearId': 'fy-1',
    });
    await PrefConfig.init();
    Get.testMode = true;
    Get.reset();
    Get.put(ThemeViewModel(), permanent: true);
    t.view.devicePixelRatio = 3;
    t.view.physicalSize = const Size(393, 852) * 3;
    addTearDown(t.view.reset);

    final api = _fakeClient();
    await t.pumpWidget(
      GetMaterialApp(
        theme: ThemeViewModel.to.themeData,
        builder: appBuilder,
        home: BillDetailScreen(
          billNo: 'SAL/26-27/1000',
          partyName: 'Gurukrupa Pump',
          date: '13-May-2026',
          voucherType: 'Sales',
          netAmount: '9,15,639.10',
          themeColor: Colors.green,
          transactionId: 'doc-1000',
          regType: 'SalesInvoice',
          repository: BillDetailRepository(api: api),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Submersible Pump 5HP'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
    Get.reset();
  });
}
