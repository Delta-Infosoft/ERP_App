// party_ledger_viewmodel.dart
// The ledger statement of one customer or vendor, for the party's second tab:
// the chosen financial year up to today, as on the web.

import 'package:erp_app/CONSTANT/api_client.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/model/lgr_report_model.dart';
import 'package:erp_app/common/repository/ledger_repository.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// One entry with the balance after it (debit positive).
typedef PartyLedgerLine = ({LgrReportModel entry, double balance});

class PartyLedgerViewModel extends GetxController {
  PartyLedgerViewModel({required this.partyId, LedgerRepository? repository})
    : _repository = repository ?? LedgerRepository();

  final String partyId;
  final LedgerRepository _repository;

  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;
  final RxList<PartyLedgerLine> lines = <PartyLedgerLine>[].obs;
  double opening = 0;
  double totalDebit = 0;
  double totalCredit = 0;

  double get closing => opening + totalDebit - totalCredit;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  /// The year's first day (1 April) to today, or to its last day when it is over.
  static (DateTime, DateTime) period(String yearName, DateTime today) {
    final start =
        int.tryParse(yearName.split('-').first.trim()) ??
        (today.month >= 4 ? today.year : today.year - 1);
    final from = DateTime(start, 4, 1);
    final end = DateTime(start + 1, 3, 31);
    final to = today.isAfter(end) || today.isBefore(from) ? end : today;
    return (from, to);
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = '';
    try {
      final (from, to) = period(PrefConfig.finYearName, DateTime.now());
      final format = DateFormat('dd-MMM-yyyy');
      final data = await _repository.fetchLgrReport(
        fromDt: format.format(from),
        toDt: format.format(to),
        lgrId: partyId,
      );
      // The first row is the opening balance.
      opening = data.isEmpty ? 0 : _net(data.first);
      var balance = opening;
      totalDebit = 0;
      totalCredit = 0;
      final out = <PartyLedgerLine>[];
      for (final entry in data.skip(1)) {
        totalDebit += _number(entry.drAmt);
        totalCredit += _number(entry.crAmt);
        balance += _net(entry);
        out.add((entry: entry, balance: balance));
      }
      lines.value = out;
    } catch (e, s) {
      if (e is! ApiException) {
        AppErrorReporter.report(e, s, reason: 'Party statement failed: $e');
      }
      error.value = e is ApiException
          ? e.message
          : 'Could not load the statement.';
    } finally {
      isLoading.value = false;
    }
  }

  static double _net(LgrReportModel e) => _number(e.drAmt) - _number(e.crAmt);

  static double _number(String value) => double.tryParse(value) ?? 0;
}
