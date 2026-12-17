// bank_cash_repository.dart
// Same method as the Denim app's BankCashRepository (shared by Bank and Cash).
// STATIC for now: returns the balances the Denim API sends, with the same keys.

import 'package:erp_app/bank/model/bank_cash_model.dart';

class BankCashRepository {
  Future<List<BankCashModel>> fetchBankCashData({
    required String type,
    required String fromDate,
    required String toDate,
  }) async {
    final rows = type == 'Cash' ? _cash : _bank;
    return rows.map((e) => BankCashModel.fromJson(e, type)).toList();
  }

  static const List<Map<String, dynamic>> _bank = [
    {"BankName": "HDFC Bank CC A/c", "LgrId": "901", "Amount": "620400"},
    {"BankName": "State Bank of India", "LgrId": "902", "Amount": "318700"},
    {"BankName": "ICICI Bank Current A/c", "LgrId": "903", "Amount": "165500"},
  ];

  static const List<Map<String, dynamic>> _cash = [
    {"CashName": "Cash in Hand", "LgrId": "951", "Amount": "-81420"},
    {"CashName": "Petty Cash", "LgrId": "952", "Amount": "8200"},
  ];
}
