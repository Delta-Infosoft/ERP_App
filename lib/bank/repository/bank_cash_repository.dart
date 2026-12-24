// bank_cash_repository.dart
// The accounts on the Bank and Cash screens, with their balance on the end date.
// `cash_bank_position` names the accounts of each book; `trial_balance` gives the
// balance of each ledger (the first report has combined figures only).

import 'package:erp_app/CONSTANT/API_URL.dart';
import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/bank/model/bank_cash_model.dart';
import 'package:erp_app/scope/repository/scope_repository.dart';
import 'package:intl/intl.dart';

class BankCashRepository {
  BankCashRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  /// [type] is 'Bank' or 'Cash'; dates are dd-MMM-yyyy.
  Future<List<BankCashModel>> fetchBankCashData({
    required String type,
    required String fromDate,
    required String toDate,
  }) async {
    final scope = await ScopeRepository.ids(_api);
    Future<Map<String, dynamic>> run(
      String report,
      Map<String, dynamic> filters,
    ) => _api.post(
      ApiUrl.reportsRun,
      {
        'companyId': scope.companyId,
        'fiscalYearId': scope.fiscalYearId,
        'report': report,
        'filters': filters,
      },
      auth: true,
      timeout: const Duration(seconds: 60),
    );

    final answers = await Future.wait([
      run('cash_bank_position', {
        'book': type.toLowerCase(),
        'fromDate': _apiDate(fromDate),
        'toDate': _apiDate(toDate),
      }),
      run('trial_balance', {'asOnDate': _apiDate(toDate), 'top': 500}),
    ]);

    // The book's account names end its subtitle: "1 Apr to 22 Dec · A, B".
    final subtitle = answers[0]['subtitle']?.toString() ?? '';
    final names = ', ${subtitle.split(' · ').last}, ';

    return [
      for (final row in answers[1]['rows'] as List? ?? const [])
        if (row is Map && _belongs(row, type, names))
          BankCashModel(
            name: row['ledger']?.toString().trim() ?? '',
            // The reports give no ledger id; the statement looks it up by name.
            lgrId: '',
            // Debit balance is money there; credit is money owed.
            amount: (_number(row['closingDr']) - _number(row['closingCr']))
                .toStringAsFixed(2),
          ),
    ];
  }

  static bool _belongs(Map<dynamic, dynamic> row, String type, String names) {
    final group = row['group']?.toString().toLowerCase() ?? '';
    final name = row['ledger']?.toString().trim() ?? '';
    final inGroup = type == 'Cash'
        ? group.contains('cash')
        : group.contains('bank') && !group.contains('charge');
    return inGroup || (name.isNotEmpty && names.contains(', $name, '));
  }

  static double _number(Object? value) =>
      double.tryParse(value?.toString() ?? '') ?? 0;

  static String _apiDate(String ddMmmYyyy) {
    // The screens send the month in capitals ("01-DEC-2026").
    final parts = ddMmmYyyy.split('-');
    if (parts.length != 3 || parts[1].length < 3) return ddMmmYyyy;
    final month =
        parts[1][0].toUpperCase() + parts[1].substring(1).toLowerCase();
    return DateFormat(
      'yyyy-MM-dd',
    ).format(DateFormat('dd-MMM-yyyy').parse('${parts[0]}-$month-${parts[2]}'));
  }
}
