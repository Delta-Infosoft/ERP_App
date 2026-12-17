// overview_screens_test.dart — every Denim-ported overview screen opens and every tab lays out
// without errors, on a normal and a small phone.

import 'dart:io';

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/bank/view/bank_detail_screen.dart';
import 'package:erp_app/bank/viewmodel/bank_viewmodel.dart';
import 'package:erp_app/cash/view/cash_detail_screen.dart';
import 'package:erp_app/cash/viewmodel/cash_viewmodel.dart';
import 'package:erp_app/credit_note/view/credit_note_detail_screen.dart';
import 'package:erp_app/credit_note/viewmodel/credit_note_register_viewmodel.dart';
import 'package:erp_app/debit_note/view/debit_note_detail_screen.dart';
import 'package:erp_app/debit_note/viewmodel/debit_note_viewmodel.dart';
import 'package:erp_app/main.dart';
import 'package:erp_app/payment/view/payment_detail_screen.dart';
import 'package:erp_app/payment/viewmodel/payment_register_viewmodel.dart';
import 'package:erp_app/purchase/view/purchase_detail_screen.dart';
import 'package:erp_app/purchase/viewmodel/purchase_register_viewmodel.dart';
import 'package:erp_app/receipt/view/receipt_detail_screen.dart';
import 'package:erp_app/receipt/viewmodel/receipt_register_viewmodel.dart';
import 'package:erp_app/sales_order/view/sales_order_detail_screen.dart';
import 'package:erp_app/sales_order/viewmodel/sales_order_register_viewmodel.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

final range = DateTimeRange(
  start: DateTime(2026, 4, 1),
  end: DateTime(2026, 11, 30),
);

final screens = <String, (void Function(), Widget Function())>{
  'Purchase': (
    () => Get.put(PurchaseRegisterViewModel()).selectedDateRange.value = range,
    () => PurchaseDetailScreen(
      title: 'Purchase',
      totalValue: '10,70,300.00',
      themeColor: Colors.green,
      initialDateRange: range,
    ),
  ),
  'Sales Order': (
    () =>
        Get.put(SalesOrderRegisterViewModel()).selectedDateRange.value = range,
    () => SalesOrderDetailScreen(
      title: 'Sales Order',
      totalValue: '6,46,800.00',
      themeColor: Colors.green,
      initialDateRange: range,
    ),
  ),
  'Receipt': (
    () => Get.put(ReceiptRegisterViewModel()).selectedDateRange.value = range,
    () => ReceiptDetailScreen(
      title: 'Receipt',
      totalValue: '14,84,000.00',
      themeColor: Colors.green,
      initialDateRange: range,
    ),
  ),
  'Payment': (
    () => Get.put(PaymentRegisterViewModel()).selectedDateRange.value = range,
    () => PaymentDetailScreen(
      title: 'Payment',
      totalValue: '25,34,000.00',
      themeColor: Colors.green,
      initialDateRange: range,
    ),
  ),
  'Bank': (
    () => Get.put(BankViewModel()).selectedDateRange.value = range,
    () => BankDetailScreen(
      title: 'Bank',
      totalValue: '11,04,600.00',
      themeColor: Colors.green,
      initialDateRange: range,
    ),
  ),
  'Cash': (
    () => Get.put(CashViewModel()).selectedDateRange.value = range,
    () => CashDetailScreen(
      title: 'Cash',
      totalValue: '73,220.00',
      themeColor: Colors.green,
      initialDateRange: range,
    ),
  ),
  'Credit Note': (
    () =>
        Get.put(CreditNoteRegisterViewModel()).selectedDateRange.value = range,
    () => CreditNoteDetailScreen(
      title: 'Credit Note',
      totalValue: '1,20,960.00',
      themeColor: Colors.green,
      initialDateRange: range,
    ),
  ),
  'Debit Note': (
    () => Get.put(DebitNoteViewModel()).selectedDateRange.value = range,
    () => DebitNoteDetailScreen(
      title: 'Debit Note',
      totalValue: '44,520.00',
      themeColor: Colors.green,
      initialDateRange: range,
    ),
  ),
};

const tabNames = [
  'Summary',
  'Month',
  'Bill',
  'Ledger',
  'Stock Item',
  'Voucher Type',
  'Ledger Group',
  'Stock Group',
  'Stock Category',
];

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
    for (final e in screens.entries) {
      testWidgets('${e.key} ${size.width.toInt()}', (t) async {
        SharedPreferences.setMockInitialValues({});
        await PrefConfig.init();
        Get.testMode = true;
        Get.reset();
        Get.put(ThemeViewModel(), permanent: true);
        t.view.devicePixelRatio = 3;
        t.view.physicalSize = size * 3;
        addTearDown(t.view.reset);
        e.value.$1();
        await t.pumpWidget(
          GetMaterialApp(
            theme: ThemeViewModel.to.themeData,
            builder: appBuilder,
            home: e.value.$2(),
          ),
        );
        await t.pump(const Duration(seconds: 2));
        for (final tab in tabNames) {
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
}
