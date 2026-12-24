// approvals_flow_test.dart — approval list → approve / reject with reason → detail, no layout errors.

import 'dart:convert';
import 'dart:io';

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/approvals/repository/approvals_repository.dart';
import 'package:erp_app/approvals/viewmodel/approval_list_viewmodel.dart';
import 'package:erp_app/approvals/viewmodel/approvals_viewmodel.dart';
import 'package:erp_app/main.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

ApprovalsRepository _fakeApprovalsRepo() {
  final items = <Map<String, dynamic>>[
    for (var i = 0; i < 3; i++)
      {
        'approvalRequestId': 'GRN-$i',
        'entityType': 'GRN',
        'entityLabel': 'Goods Receipt Note',
        'number': 'GRN/26-27/${100 - i}',
        'party': 'Sunrise Steel Traders',
        'amount': '45000.0000',
        'date': '2026-12-16',
        'status': 'Pending',
        'raisedBy': 'Amit Shah',
        'waitingOnMe': true,
        'decideOnWeb': false,
      },
  ];

  return ApprovalsRepository(
    api: ApiClient(
      client: MockClient((req) async {
        final path = req.url.path;
        final body = jsonDecode(req.body) as Map<String, dynamic>;

        if (path.endsWith('/approvals/dashboard')) {
          final pendingGrn = items
              .where((e) => e['status'] == 'Pending')
              .toList();
          return http.Response(
            jsonEncode({
              'counts': {'mine': pendingGrn.length + 6},
              'byType': [
                {'entityType': 'PO', 'label': 'Purchase Order', 'mine': 6},
                {
                  'entityType': 'GRN',
                  'label': 'Goods Receipt Note',
                  'mine': pendingGrn.length,
                },
              ],
              'waitingOnMe': pendingGrn,
            }),
            200,
          );
        }

        if (path.endsWith('/approvals/list')) {
          final view = body['view']?.toString() ?? 'mine';
          final filtered = items.where((e) {
            if (view == 'mine') return e['status'] == 'Pending';
            return e['status'] != 'Pending';
          }).toList();
          return http.Response(
            jsonEncode({'items': filtered, 'nextCursor': null}),
            200,
          );
        }

        if (path.endsWith('/approvals/decide')) {
          final id = body['approvalRequestId']?.toString() ?? '';
          final decision = body['decision']?.toString() ?? 'Approve';
          final note = body['note']?.toString() ?? '';
          for (final item in items) {
            if (item['approvalRequestId'] == id) {
              item['status'] = decision == 'Approve' ? 'Approved' : 'Rejected';
              item['closingNote'] = note;
              item['waitingOnMe'] = false;
            }
          }
          return http.Response(
            jsonEncode({
              'approvalRequestId': id,
              'status': decision == 'Approve' ? 'Approved' : 'Rejected',
              'finished': true,
              'message': decision == 'Approve' ? 'Approved' : 'Rejected',
              'warning': null,
            }),
            200,
          );
        }

        if (path.endsWith('/approvals/get')) {
          final id = body['approvalRequestId']?.toString() ?? '';
          final item = items.firstWhere(
            (e) => e['approvalRequestId'] == id,
            orElse: () => items.first,
          );
          return http.Response(
            jsonEncode({
              'request': item,
              'actions': {
                'canApprove': item['status'] == 'Pending',
                'canReject': item['status'] == 'Pending',
                'noteRequiredOnReject': true,
                'reasonIfNot': null,
              },
              'document': {
                'header': [
                  {'label': 'Raised by', 'value': 'Amit Shah'},
                  {'label': 'Date', 'value': '16 Dec 2026'},
                ],
                'lines': {
                  'columns': [
                    {'key': 'item', 'label': 'Item'},
                    {'key': 'qty', 'label': 'Qty'},
                    {'key': 'rate', 'label': 'Rate'},
                  ],
                  'rows': [
                    {
                      'item': 'Self priming FH-520',
                      'unit': 'PCS',
                      'qty': '10',
                      'rate': '4500',
                    },
                  ],
                },
                'totals': [
                  {'label': 'Grand total', 'value': '₹45,000', 'strong': true},
                ],
              },
              'trail': [
                {
                  'stepNo': 1,
                  'name': 'Store Manager',
                  'status': 'Pending',
                  'waitingOn': 'You',
                },
              ],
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

      final repo = _fakeApprovalsRepo();
      await t.pumpWidget(
        GetMaterialApp(
          theme: ThemeViewModel.to.themeData,
          builder: appBuilder,
          getPages: AppRoutes.pages,
          home: const Scaffold(body: SizedBox()),
        ),
      );
      final hub = Get.put(ApprovalsViewModel(repository: repo));
      Get.put(
        ApprovalListViewModel(
          code: 'GRN',
          entityType: 'GRN',
          canApprove: true,
          repository: repo,
        ),
        tag: 'GRN',
      );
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
