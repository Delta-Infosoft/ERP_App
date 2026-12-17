// reports_repository.dart
// Only fetches and parses analytics and the report list.
// STATIC for now: returns the JSON the reports API will send.

import 'package:erp_app/reports/model/analytics_model.dart';
import 'package:erp_app/reports/model/report_group_model.dart';

class ReportsRepository {
  Future<AnalyticsModel> getAnalytics({
    required DateTime from,
    required DateTime to,
  }) async {
    return AnalyticsModel.fromJson(_analytics);
  }

  Future<List<ReportGroupModel>> getReportGroups() async {
    return _groups.map(ReportGroupModel.fromJson).toList();
  }

  static const Map<String, dynamic> _analytics = {
    'kpis': [
      {
        'label': 'Net sales',
        'amount': 1792000,
        'delta': '+12.4%',
        'trend': 'up',
      },
      {
        'label': 'Gross margin',
        'text': '18.6%',
        'delta': '+1.2 pts',
        'trend': 'up',
      },
      {
        'label': 'Collections',
        'amount': 1484000,
        'delta': '+6.8%',
        'trend': 'up',
      },
      {
        'label': 'Overdue receivables',
        'amount': 2996000,
        'delta': '-3.1%',
        'trend': 'up',
      },
    ],
    'trendTitle': 'Sales trend',
    'finYear': 'FY 26-27',
    'trend': [
      {'label': 'Apr', 'value': 1720000},
      {'label': 'May', 'value': 1020000},
      {'label': 'Jun', 'value': 1110000},
      {'label': 'Jul', 'value': 1792000},
      {'label': 'Aug', 'value': 1250000},
      {'label': 'Sep', 'value': 860000},
      {'label': 'Oct', 'value': 1270000},
      {'label': 'Nov', 'value': 1670000},
      {'label': 'Dec', 'value': null},
      {'label': 'Jan', 'value': null},
      {'label': 'Feb', 'value': null},
      {'label': 'Mar', 'value': null},
    ],
    'topTitle': 'Top customers',
    'top': [
      {'name': 'Aadarsh Exotica', 'value': 336000, 'percent': 100},
      {'name': 'Aaditya Poly Pipes', 'value': 282800, 'percent': 84},
      {'name': 'Aagam Palace', 'value': 229600, 'percent': 68},
      {'name': 'AB Esmer & Co.', 'value': 176400, 'percent': 52},
      {'name': 'Rajubhai Gamda', 'value': 123200, 'percent': 36},
    ],
    'splitTitle': 'Sales by category',
    'split': [
      {'name': 'Pumps', 'percent': 42},
      {'name': 'Motors', 'percent': 28},
      {'name': 'Wires', 'percent': 18},
      {'name': 'Spares', 'percent': 12},
    ],
  };

  static const List<Map<String, dynamic>> _groups = [
    {
      'title': 'FINANCIAL',
      'locked': false,
      'items': [
        {
          'id': 'pl',
          'name': 'Profit & Loss',
          'desc': 'Income, expenses and net profit',
        },
        {'id': 'bs', 'name': 'Balance Sheet', 'desc': 'Assets and liabilities'},
        {
          'id': 'tb',
          'name': 'Trial Balance',
          'desc': 'Ledger-wise closing balances',
        },
        {'id': 'daybook', 'name': 'Day Book', 'desc': 'All vouchers by date'},
      ],
    },
    {
      'title': 'SALES',
      'locked': false,
      'items': [
        {
          'id': 'top10',
          'name': 'Top 10 Customers',
          'desc': 'Highest billing customers',
        },
        {
          'id': 'outst',
          'name': 'Receivables Outstanding',
          'desc': 'Bill-wise ageing',
        },
        {
          'id': 'salesreg',
          'name': 'Sales Register',
          'desc': 'Invoice-wise sales',
        },
      ],
    },
    {
      'title': 'PURCHASE',
      'locked': false,
      'items': [
        {
          'id': 'topsup',
          'name': 'Top 10 Suppliers',
          'desc': 'Highest purchase value',
        },
        {
          'id': 'pendpo',
          'name': 'Pending Purchase Orders',
          'desc': 'Open quantity by PO',
        },
        {
          'id': 'purreg',
          'name': 'Purchase Register',
          'desc': 'Bill-wise purchases',
        },
      ],
    },
    {
      'title': 'INVENTORY',
      'locked': false,
      'items': [
        {
          'id': 'stock',
          'name': 'Stock Summary',
          'desc': 'Closing stock by group',
        },
        {
          'id': 'ageing',
          'name': 'Stock Ageing',
          'desc': 'Slow and non-moving items',
        },
        {
          'id': 'reorder',
          'name': 'Reorder Level',
          'desc': 'Items below minimum',
        },
      ],
    },
  ];
}
