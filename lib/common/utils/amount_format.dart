// amount_format.dart
// Indian short amounts: ₹1.30 Cr, ₹69.30 L, ₹-73.22 K.

import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:intl/intl.dart';

class AmountFormat {
  static String short(double value) {
    final sign = value < 0 ? '-' : '';
    final v = value.abs();
    if (v >= 10000000) return '₹$sign${(v / 10000000).toStringAsFixed(2)} Cr';
    if (v >= 100000) return '₹$sign${(v / 100000).toStringAsFixed(2)} L';
    if (v >= 1000) return '₹$sign${(v / 1000).toStringAsFixed(2)} K';
    return '₹$sign${v.toStringAsFixed(0)}';
  }

  /// Full amount with Indian grouping: ₹1,07,500
  static String inr(double value) => NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  ).format(value);

  static const List<String> amountFormats = [
    'Actual',
    'Thousands',
    'Lakhs',
    'Crores',
  ];
  static const List<String> dateFormats = [
    'dd-MMM-yyyy',
    'dd/MM/yyyy',
    'dd-MM-yyyy',
    'yyyy-MM-dd',
  ];

  /// Positive amount in the format chosen in Settings (Dr / Cr is added by the caller):
  /// Actual "₹ 12,34,567.89" · Thousands "₹ 1,234.57 K" · Lakhs "₹ 12.35 Lakh" · Crores "₹ 0.12 Crore".
  static String inrPaise(double value, {String? format}) =>
      '₹ ${amountIn(value.abs(), format ?? PrefConfig.amountFormat)}';

  static String amountIn(double v, String format) {
    final f = NumberFormat('#,##,##,##0.00', 'en_IN');
    return switch (format) {
      'Thousands' => '${f.format(v / 1000)} K',
      'Lakhs' => '${f.format(v / 100000)} Lakh',
      'Crores' => '${f.format(v / 10000000)} Crore',
      _ => f.format(v),
    };
  }

  /// A "dd-MM-yyyy" date from the API, shown in the format chosen in Settings.
  static String date(String ddMMyyyy, {String? format}) {
    try {
      final d = DateFormat('dd-MM-yyyy').parseStrict(ddMMyyyy);
      return DateFormat(format ?? PrefConfig.dateFormat).format(d);
    } catch (_) {
      return ddMMyyyy;
    }
  }

  /// "+12.5%" / "-3.0%"
  static String percent(double value) =>
      '${value >= 0 ? '+' : ''}${value.toStringAsFixed(1)}%';

  /// "01 Nov 26"
  static String shortDate(DateTime d) => DateFormat('dd MMM yy').format(d);
}
