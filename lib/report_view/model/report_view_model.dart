// report_view_model.dart
// One report (P&L, Top 10, Day Book, …): sections of rows, each section with an optional total.

/// Amount colour: plain, credit (green) or debit (red).
enum AmountTone { plain, cr, dr }

AmountTone _tone(Object? v) => switch (v?.toString()) {
  'cr' => AmountTone.cr,
  'dr' => AmountTone.dr,
  _ => AmountTone.plain,
};

class ReportRowModel {
  final String label;
  final String sub;
  final double amount;
  final AmountTone tone;

  ReportRowModel({
    required this.label,
    required this.sub,
    required this.amount,
    required this.tone,
  });

  factory ReportRowModel.fromJson(Map<String, dynamic> json) => ReportRowModel(
    label: json['label']?.toString() ?? '',
    sub: json['sub']?.toString() ?? '',
    amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0,
    tone: _tone(json['tone']),
  );
}

class ReportSectionModel {
  final String title;
  final List<ReportRowModel> rows;
  final String totalLabel;
  final double totalAmount;
  final AmountTone totalTone;

  ReportSectionModel({
    required this.title,
    required this.rows,
    required this.totalLabel,
    required this.totalAmount,
    required this.totalTone,
  });

  bool get hasTotal => totalLabel.isNotEmpty;

  factory ReportSectionModel.fromJson(Map<String, dynamic> json) =>
      ReportSectionModel(
        title: json['title']?.toString() ?? '',
        rows: ((json['rows'] as List?) ?? const [])
            .map((e) => ReportRowModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        totalLabel: json['totalLabel']?.toString() ?? '',
        totalAmount:
            double.tryParse(json['totalAmount']?.toString() ?? '') ?? 0,
        totalTone: _tone(json['totalTone']),
      );
}
