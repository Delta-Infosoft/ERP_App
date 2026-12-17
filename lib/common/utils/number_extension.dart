// number_extension.dart — ported from the Denim app (amount format from Settings).

import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';

extension NumberExtention on int {
  Widget get heightGap => SizedBox(height: toDouble());
  Widget get widthGap => SizedBox(width: toDouble());
}

extension DoubleExtension on double {
  String toFormattedCurrency() {
    final absValue = this < 0 ? this * -1 : this;
    final formatSetting = PrefConfig.amountFormat;
    if (formatSetting == 'Thousands') {
      double value = absValue / 1000.0;
      return '${NumberFormat('#,##,##,##0.00', 'en_IN').format(value)} K';
    } else if (formatSetting == 'Lakhs') {
      double value = absValue / 100000.0;
      return '${NumberFormat('#,##,##,##0.00', 'en_IN').format(value)} Lakh';
    } else if (formatSetting == 'Crores') {
      double value = absValue / 10000000.0;
      return '${NumberFormat('#,##,##,##0.00', 'en_IN').format(value)} Crore';
    } else {
      final format = NumberFormat.currency(
        locale: 'en_IN',
        symbol: '',
        decimalDigits: 2,
      );
      return format.format(absValue).trim();
    }
  }
}
