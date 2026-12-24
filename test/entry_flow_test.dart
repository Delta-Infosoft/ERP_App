// entry_flow_test.dart — entry hub → dynamic Indent form → live pickers → submit (201) → done screen.

import 'dart:convert';
import 'dart:io';

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/entry/repository/entry_repository.dart';
import 'package:erp_app/entry/viewmodel/entry_viewmodel.dart';
import 'package:erp_app/main.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

EntryRepository _fakeEntryRepo() {
  return EntryRepository(
    api: ApiClient(
      client: MockClient((req) async {
        final path = req.url.path;
        final body = jsonDecode(req.body) as Map<String, dynamic>;

        if (path.endsWith('/start/bootstrap')) {
          return http.Response(
            jsonEncode({
              'company': {'companyId': 'comp-1', 'name': 'Acme'},
              'financialYear': {'fiscalYearId': 'fy-1', 'isLocked': false},
              'features': {'yearClosed': false},
              'menu': {
                'entries': [
                  {'documentType': 'Indent', 'label': 'Indent', 'allowed': true},
                ],
              },
            }),
            200,
          );
        }

        if (path.endsWith('/entry/form')) {
          return http.Response(
            jsonEncode({
              'documentType': 'Indent',
              'title': 'New Indent',
              'notes': ['Items marked * are mandatory.'],
              'fields': [
                {
                  'key': 'IndentingLocationId',
                  'label': 'Store',
                  'type': 'record',
                  'recordKind': 'store',
                  'required': true,
                },
                {
                  'key': 'Priority',
                  'label': 'Priority',
                  'type': 'choice',
                  'required': false,
                  'default': 'Normal',
                  'options': [
                    {'value': 'Normal', 'label': 'Normal'},
                    {'value': 'Urgent', 'label': 'Urgent'},
                  ],
                },
                {
                  'key': 'Purpose',
                  'label': 'Purpose',
                  'type': 'text',
                  'required': false,
                },
              ],
              'lines': {
                'label': 'Items',
                'min': 1,
                'uniqueBy': 'ProductId',
                'fields': [
                  {
                    'key': 'ProductId',
                    'label': 'Item',
                    'type': 'record',
                    'recordKind': 'item',
                    'required': true,
                  },
                  {
                    'key': 'RequestedQty',
                    'label': 'Qty',
                    'type': 'qty',
                    'required': true,
                    'min': 1,
                  },
                ],
              },
              'actions': [
                {
                  'key': 'draft',
                  'label': 'Save draft',
                  'submit': false,
                  'allowed': true,
                },
                {
                  'key': 'submit',
                  'label': 'Submit',
                  'submit': true,
                  'allowed': true,
                },
              ],
            }),
            200,
          );
        }

        if (path.endsWith('/records/find')) {
          final kind = body['kind']?.toString() ?? '';
          if (kind == 'store') {
            return http.Response(
              jsonEncode({
                'kind': 'store',
                'records': [
                  {'id': 'store-1', 'name': 'Main Store', 'code': 'MS'},
                ],
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'kind': 'item',
              'records': [
                {
                  'id': 'item-1',
                  'name': 'Self priming FH-520 0.5 HP',
                  'unit': 'PCS',
                },
              ],
            }),
            200,
          );
        }

        if (path.endsWith('/entry/save')) {
          return http.Response(
            jsonEncode({
              'documentType': 'Indent',
              'documentId': 'doc-101',
              'number': 'IND/26-27/0003',
              'status': 'Submitted',
              'approvalStatus': 'Pending',
              'waitingOn': 'Store Manager',
              'message':
                  'Indent IND/26-27/0003 created — sent to Store Manager for approval',
              'warning': null,
            }),
            201,
          );
        }

        return http.Response('{}', 200);
      }),
    ),
  );
}

Future<void> _start(WidgetTester t, Size size) async {
  SharedPreferences.setMockInitialValues({
    'baseUrl': 'https://erp.example.test',
    'companyName': 'Delta Infosoft Pvt. Ltd.',
    'userRole': 'Administrator',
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
    testWidgets('Indent entry flow ${size.width.toInt()}', (t) async {
      await _start(t, size);
      final repo = _fakeEntryRepo();
      final entryVm = Get.put(EntryViewModel(repository: repo));
      await t.pumpAndSettle();

      entryVm.openCode('IND');
      await t.pumpAndSettle();
      expect(find.text('New Indent'), findsOneWidget);

      // Select Store (recordKind: store loads immediately)
      await t.tap(find.text('Select store'));
      await t.pumpAndSettle();
      await t.tap(find.text('Main Store'));
      await t.pumpAndSettle();

      // Add Item
      await t.scrollUntilVisible(
        find.text('Add first items'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.text('Add first items'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).last, 'Self');
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      await t.tap(find.text('Self priming FH-520 0.5 HP'));
      await t.pumpAndSettle();

      // Increase qty
      await t.scrollUntilVisible(
        find.bySemanticsLabel('Increase quantity'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.bySemanticsLabel('Increase quantity'));
      await t.pump();
      expect(find.textContaining('2 PCS'), findsOneWidget);

      // Submit (201)
      await t.tap(find.text('Submit'));
      await t.pumpAndSettle();
      expect(find.text('Submitted for approval'), findsOneWidget);
      expect(find.text('IND/26-27/0003'), findsOneWidget);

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
