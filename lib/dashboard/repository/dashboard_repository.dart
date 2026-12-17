// dashboard_repository.dart
// Only fetches and parses dashboard data.
// STATIC for now: returns the JSON the dashboard API will send.

import 'package:erp_app/dashboard/model/dashboard_model.dart';

class DashboardRepository {
  Future<DashboardModel> getDashboard({
    required DateTime from,
    required DateTime to,
  }) async {
    return DashboardModel.fromJson(_static);
  }

  static const Map<String, dynamic> _static = {
    'hero': [
      {
        'key': 'receivables',
        'amount': 13006000,
        'delta': '+12.5% vs last period',
      },
      {'key': 'payables', 'amount': 6930000, 'delta': '+8.3% vs last period'},
    ],
    'overview': [
      {'key': 'sales', 'amount': 1792000},
      {'key': 'purchase', 'amount': 1070300},
      {'key': 'so', 'amount': 646800},
      {'key': 'receipt', 'amount': 1484000},
      {'key': 'payment', 'amount': 2534000},
      {'key': 'bank', 'amount': 1104600},
      {'key': 'cash', 'amount': -73220},
      {'key': 'credit', 'amount': 120960},
      {'key': 'debit', 'amount': 44520},
    ],
    'pendingApprovals': 9,
    'pendingAmount': 794000,
    'approvals': [
      {'code': 'PO', 'pending': 2, 'canApprove': true},
      {'code': 'SO', 'pending': 2, 'canApprove': true},
      {'code': 'GRN', 'pending': 3, 'canApprove': true},
      {'code': 'RC', 'pending': 2, 'canApprove': true},
    ],
    'entries': [
      {'code': 'IND', 'canCreate': true},
      {'code': 'PO', 'canCreate': true},
      {'code': 'SO', 'canCreate': true},
      {'code': 'GRN', 'canCreate': true},
      {'code': 'RC', 'canCreate': true},
    ],
    'analyticsKpis': [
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
    ],
    'reportsText': '13 reports available · sales trend, top customers and more',
  };
}
