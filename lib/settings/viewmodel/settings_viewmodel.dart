// settings_viewmodel.dart
// Amount and date display formats (as Denim). Saved on the phone and applied across the app.

import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/amount_format.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class SettingsViewModel extends GetxController {
  static const double previewAmount = 1234567.89;

  final RxString amountFormat = PrefConfig.amountFormat.obs;
  final RxString dateFormat = PrefConfig.dateFormat.obs;

  String get previewAmountText =>
      AmountFormat.inrPaise(previewAmount, format: amountFormat.value);
  String get previewDateText =>
      DateFormat(dateFormat.value).format(DateTime.now());

  /// "(₹ 12.35 Lakh)" next to each choice.
  String amountExample(String format) =>
      '(${AmountFormat.inrPaise(previewAmount, format: format)})';
  String dateExample(String format) =>
      '(${DateFormat(format).format(DateTime.now())})';

  Future<void> setAmountFormat(String f) async {
    amountFormat.value = f;
    await AppErrorReporter.guard(
      () => PrefConfig.setAmountFormat(f),
      reason: 'Save amount format',
      toast: 'Could not save the setting',
    );
    Get.forceAppUpdate();
  }

  Future<void> setDateFormat(String f) async {
    dateFormat.value = f;
    await AppErrorReporter.guard(
      () => PrefConfig.setDateFormat(f),
      reason: 'Save date format',
      toast: 'Could not save the setting',
    );
    Get.forceAppUpdate();
  }
}
