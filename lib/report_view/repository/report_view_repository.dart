// report_view_repository.dart
// Static report data in the API's shape (same figures as the prototype). Swap for the API later.

import 'package:erp_app/report_view/model/report_view_model.dart';
import 'package:intl/intl.dart';

class ReportViewRepository {
  static const _customers = [
    'Aadarsh Exotica',
    'Aaditya Poly Pipes',
    'Aagam Palace',
    'AB Esmer & Co.',
    'Rajubhai Gamda',
    'G T Traders',
    'Gurukrupa Pump',
    'Rimco Thermopack',
    'Ranchodbhai Karchhadiya',
    'Atulbhai Virdiya',
  ];
  static const _suppliers = [
    'Sunrise Steel Traders',
    'Gujarat Polymers',
    'Patel Hardware Co.',
    'Mahavir Packaging',
    'Kaveri Electricals',
    'Shakti Castings',
    'Om Copper Wires',
    'Bharat Bearings',
    'Navkar Paints',
    'Arihant Fasteners',
  ];
  static const _items = [
    'Self priming FH-520 0.5 HP',
    '0.50 HP SP 1440 RPM foot mounted motor',
    '0.50X10 V4 SP AR sub pump set silver',
    '0.50X10 V4 SP CR sub pump set regular',
    '0.50X9 V3 SP CR sub pump set regular',
    '0.6 mm golden wire',
    '0.6 mm white wire',
    'Cast iron impeller 4"',
  ];

  static Map<String, dynamic> _row(
    String label,
    double amount, {
    String sub = '',
    String tone = '',
  }) => {'label': label, 'amount': amount, 'sub': sub, 'tone': tone};

  static Map<String, dynamic> _section(
    String title,
    List<Map<String, dynamic>> rows, {
    String totalLabel = '',
    double totalAmount = 0,
    String totalTone = '',
  }) => {
    'title': title,
    'rows': rows,
    'totalLabel': totalLabel,
    'totalAmount': totalAmount,
    'totalTone': totalTone,
  };

  Future<List<ReportSectionModel>> getReport({
    required String id,
    required String title,
    required DateTime from,
    required DateTime to,
  }) async {
    // Figures scale with the period length (one month ≈ 0.14 of the year).
    final months = (to.year - from.year) * 12 + to.month - from.month + 1;
    final k = 0.14 * months;
    final List<Map<String, dynamic>> json;

    switch (id) {
      case 'pl':
        json = [
          _section(
            'Income',
            [
              _row('Sales accounts', 12800000 * k),
              _row('Direct incomes', 420000 * k),
              _row('Indirect incomes', 180000 * k),
            ],
            totalLabel: 'Total income',
            totalAmount: 13400000 * k,
            totalTone: 'cr',
          ),
          _section(
            'Expenses',
            [
              _row('Purchase accounts', 7645000 * k),
              _row('Direct expenses', 1920000 * k),
              _row('Indirect expenses', 1360000 * k),
            ],
            totalLabel: 'Total expenses',
            totalAmount: 10925000 * k,
            totalTone: 'dr',
          ),
          _section(
            'Result',
            [
              _row(
                'Gross profit',
                2655000 * k,
                sub: 'Sales − purchase − direct expenses',
              ),
            ],
            totalLabel: 'Net profit',
            totalAmount: 2475000 * k,
            totalTone: 'cr',
          ),
        ];
      case 'top10' || 'topsup':
        final names = id == 'top10' ? _customers : _suppliers;
        json = [
          _section(
            'Ranked by value',
            [
              for (var i = 0; i < 10; i++)
                _row(
                  '${i + 1}. ${names[i]}',
                  (3100000 - i * 260000) * k,
                  sub: '${(18 - i * 1.4).toStringAsFixed(1)}% share',
                ),
            ],
            totalLabel: 'Top 10 total',
            totalAmount: 19300000 * k,
          ),
        ];
      case 'daybook':
        final now = DateTime.now();
        final last = to.isAfter(now)
            ? DateTime(now.year, now.month, now.day)
            : to;
        String day(DateTime d) => DateFormat('dd MMM yyyy').format(d);
        json = [
          _section(day(last), [
            _row(
              'Sales · INV-1042',
              182400,
              sub: 'Aadarsh Exotica',
              tone: 'cr',
            ),
            _row('Receipt · RC-881', 95000, sub: 'G T Traders', tone: 'cr'),
            _row(
              'Payment · PY-512',
              64200,
              sub: 'Kaveri Electricals',
              tone: 'dr',
            ),
            _row(
              'Purchase · PB-339',
              141900,
              sub: 'Sunrise Steel Traders',
              tone: 'dr',
            ),
          ]),
          _section(day(last.subtract(const Duration(days: 1))), [
            _row('Sales · INV-1041', 76300, sub: 'Gurukrupa Pump', tone: 'cr'),
            _row('Journal · JV-77', 12000, sub: 'Depreciation', tone: 'dr'),
          ]),
        ];
      default:
        final names = switch (id) {
          'stock' || 'ageing' || 'reorder' => _items,
          'pendpo' || 'purreg' => _suppliers,
          _ => _customers,
        };
        json = [
          _section(
            title,
            [
              for (var i = 0; i < 8 && i < names.length; i++)
                _row(
                  names[i],
                  (900000 - i * 90000) * k,
                  sub: id == 'reorder'
                      ? 'Min ${40 + i * 5} · In stock ${12 + i * 3}'
                      : '',
                ),
            ],
            totalLabel: 'Total',
            totalAmount: 5680000 * k,
          ),
        ];
    }
    return json.map(ReportSectionModel.fromJson).toList();
  }
}
