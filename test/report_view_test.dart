// report_view_test.dart
// Opens live reports with MockClient (`reports/list` & `reports/run`) on small and normal phones.

import 'dart:convert';
import 'dart:io';

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/main.dart';
import 'package:erp_app/report_view/repository/report_view_repository.dart';
import 'package:erp_app/report_view/viewmodel/report_view_viewmodel.dart';
import 'package:erp_app/reports/model/report_group_model.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

ReportViewRepository _fakeReportRepo() {
  return ReportViewRepository(
    api: ApiClient(
      client: MockClient((req) async {
        final path = req.url.path;
        final body = jsonDecode(req.body) as Map<String, dynamic>;

        if (path.endsWith('/start/bootstrap')) {
          return http.Response(
            jsonEncode({
              'company': {'companyId': 'comp-1', 'name': 'Acme'},
              'financialYear': {'fiscalYearId': 'fy-1', 'name': 'FY 26-27'},
            }),
            200,
          );
        }

        if (path.endsWith('/reports/run')) {
          final report = body['report']?.toString() ?? '';
          if (report == 'ledger_statement') {
            return http.Response(
              jsonEncode({
                'report': 'ledger_statement',
                'title': 'Ledger statement',
                'subtitle': 'Example Traders',
                'scope': 'Acme · FY 26-27',
                'columns': [
                  {'key': 'date', 'label': 'Date', 'type': 'date'},
                  {'key': 'vchr', 'label': 'Voucher', 'type': 'text'},
                  {'key': 'amount', 'label': 'Amount', 'type': 'money'},
                ],
                'rows': [
                  {
                    'date': '2026-12-05',
                    'vchr': 'SAL/26-27/101',
                    'amount': '53504.0000',
                  },
                ],
                'totals': {'date': 'Closing', 'amount': '53504.0000'},
                'kpis': [],
                'charts': [],
                'notes': [],
                'rowCount': 1,
                'truncated': false,
                'message': null,
              }),
              200,
            );
          }

          return http.Response(
            jsonEncode({
              'report': 'party_outstanding',
              'title': 'Party outstanding',
              'subtitle': 'Receivable ageing',
              'scope': 'Acme · FY 26-27',
              'columns': [
                {'key': 'party', 'label': 'Party', 'type': 'text'},
                {'key': 'outstanding', 'label': 'Outstanding', 'type': 'money'},
              ],
              'rows': [
                {
                  'party': 'Example Traders',
                  'outstanding': '53504.0000',
                  'open': {
                    'kind': 'report',
                    'report': 'ledger_statement',
                    'filters': {'ledgerId': 'lgr-1'},
                  },
                },
              ],
              'totals': {'party': 'Total', 'outstanding': '53504.0000'},
              'kpis': [
                {'label': 'Outstanding', 'value': '53504.0000', 'type': 'money'},
              ],
              'charts': [
                {
                  'id': 'c1',
                  'title': 'By party',
                  'type': 'bar',
                  'series': ['Outstanding'],
                  'points': [
                    {
                      'x': 'Example',
                      'values': ['53504.0000'],
                    },
                  ],
                },
              ],
              'notes': ['All values in INR'],
              'rowCount': 1,
              'truncated': false,
              'message': null,
            }),
            200,
          );
        }

        return http.Response('{}', 200);
      }),
    ),
  );
}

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
    testWidgets('party_outstanding ${size.width.toInt()}', (t) async {
      SharedPreferences.setMockInitialValues({
        'baseUrl': 'https://erp.example.test',
        'companyName': 'Delta Infosoft Pvt. Ltd.',
      });
      await PrefConfig.init();
      Get.testMode = true;
      Get.reset();
      Get.put(ThemeViewModel(), permanent: true);
      t.view.devicePixelRatio = 3;
      t.view.physicalSize = size * 3;
      addTearDown(t.view.reset);

      final meta = ReportItemModel(
        id: 'party_outstanding',
        name: 'Party outstanding',
        presets: const [
          ReportPresetModel(
            key: 'rec',
            label: 'Receivables',
            filters: {'side': 'receivable'},
          ),
        ],
      );
      final repo = _fakeReportRepo();
      Get.put(
        ReportViewViewModel(
          id: 'party_outstanding',
          title: 'Party outstanding',
          companyId: 'comp-1',
          fiscalYearId: 'fy-1',
          reportMeta: meta,
          repository: repo,
        ),
        tag: 'party_outstanding-root',
      );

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
        arguments: {
          'id': 'party_outstanding',
          'title': 'Party outstanding',
          'report': meta,
          'companyId': 'comp-1',
          'fiscalYearId': 'fy-1',
        },
      );
      await t.pumpAndSettle();

      expect(find.text('Party outstanding'), findsWidgets);
      expect(find.text('Example Traders'), findsOneWidget);
      expect(find.text('Receivables'), findsOneWidget);

      await t.tap(find.bySemanticsLabel('Next period'));
      await t.pumpAndSettle();
      await t.drag(find.byType(Scrollable).first, const Offset(0, -1000));
      await t.pumpAndSettle();

      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 3));
      Get.reset();
    });
  }
}
