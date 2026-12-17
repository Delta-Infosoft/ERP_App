// number_currency_extension.dart — ported from the Denim app (toCurrency, follows the Settings amount format).

import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:intl/intl.dart';

extension NumberFormatting on num {
  String toCurrency() {
    final formatSetting = PrefConfig.amountFormat;
    if (formatSetting == 'Thousands') {
      double value = this / 1000.0;
      return '${NumberFormat('#,##,##,##0.00', 'en_IN').format(value)} K';
    } else if (formatSetting == 'Lakhs') {
      double value = this / 100000.0;
      return '${NumberFormat('#,##,##,##0.00', 'en_IN').format(value)} Lakh';
    } else if (formatSetting == 'Crores') {
      double value = this / 10000000.0;
      return '${NumberFormat('#,##,##,##0.00', 'en_IN').format(value)} Crore';
    } else {
      final formatter = NumberFormat('#,##,##,##0.00', 'en_IN');
      return formatter.format(this);
    }
  }
}

extension StringFormatting on String {
  String toCurrency() {
    String cleanString = replaceAll(',', '')
        .replaceAll(' Thousand', '')
        .replaceAll(' Lakh', '')
        .replaceAll(' Crore', '')
        .replaceAll(' K', '')
        .replaceAll(' L', '')
        .replaceAll(' Cr', '')
        .trim();
    double value = double.tryParse(cleanString) ?? 0;
    return value.toCurrency();
  }
}
