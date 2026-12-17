// login_header.dart
// Brand panel of sign-in, as on the web: headline, text and the Purchase / Sales → Accounts diagram.
// Colour = theme header colour (changes with the company theme).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/responsive_center.dart';
import 'package:flutter/material.dart';

/// Width of the column that holds the dots and lines.
const double _gutter = 14;
const double _columnGap = 12;

typedef _Step = ({String name, String? note, IconData? icon});

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  static const List<_Step> _purchase = [
    (name: 'Indent', note: null, icon: null),
    (name: 'Purchase Order', note: null, icon: null),
    (
      name: 'Goods Receipt (GRN)',
      note: 'Stock in',
      icon: Icons.file_download_outlined,
    ),
    (name: 'Purchase Invoice', note: null, icon: null),
  ];
  static const List<_Step> _sales = [
    (name: 'Sales Order', note: null, icon: null),
    (
      name: 'Dispatch Slip',
      note: 'Stock out',
      icon: Icons.file_upload_outlined,
    ),
    (name: 'Sales Invoice', note: null, icon: null),
  ];

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final line = b.onBrand.withValues(alpha: 0.32);
    final soft = b.onBrand.withValues(alpha: 0.72);
    return Container(
      width: double.infinity,
      color: b.header,
      padding: EdgeInsets.fromLTRB(22, top + 26, 22, 20),
      child: ResponsiveCenter(
        maxWidth: 476,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Purchase, stock, sales and accounts in one system',
              style: b.font(
                size: 20,
                weight: FontWeight.w700,
                color: b.onBrand,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Orders, receipts and invoices share the same items, parties and '
              'ledgers, so the bill matches what the store received.',
              style: b.font(
                size: 13,
                color: b.onBrand.withValues(alpha: 0.82),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              decoration: BoxDecoration(
                color: b.onBrand.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: b.onBrand.withValues(alpha: 0.16)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Both columns get the same height, so the Sales line reaches the joint.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _column(b, 'Purchase', _purchase)),
                        const SizedBox(width: _columnGap),
                        Expanded(child: _column(b, 'Sales', _sales)),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 22,
                    child: CustomPaint(painter: _JoinPainter(line)),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: _gutter,
                        child: Center(
                          child: Container(
                            width: 12,
                            height: 12,
                            margin: const EdgeInsets.only(top: 3),
                            decoration: BoxDecoration(
                              color: b.onBrand,
                              shape: BoxShape.circle,
                              border: Border.all(color: line, width: 2),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Accounts',
                              style: b.font(
                                size: 14,
                                weight: FontWeight.w700,
                                color: b.onBrand,
                              ),
                            ),
                            Text(
                              'Ledgers, registers and financial reports',
                              style: b.font(size: 11, color: soft),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _column(AppBrand b, String title, List<_Step> steps) {
    final line = b.onBrand.withValues(alpha: 0.32);
    final soft = b.onBrand.withValues(alpha: 0.72);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: b.font(size: 11, weight: FontWeight.w600, color: soft),
        ),
        const SizedBox(height: 4),
        for (var i = 0; i < steps.length; i++)
          CustomPaint(
            painter: _StepPainter(line: line, dot: b.onBrand, first: i == 0),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(_gutter + 6, 4, 0, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    steps[i].name,
                    style: b.font(
                      size: 12,
                      weight: FontWeight.w600,
                      color: b.onBrand,
                    ),
                  ),
                  if (steps[i].note != null)
                    Row(
                      children: [
                        Icon(steps[i].icon, size: 12, color: soft),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            steps[i].note!,
                            style: b.font(size: 11, color: soft),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        // The line carries on down to the joint.
        Expanded(
          child: CustomPaint(painter: _StepPainter(line: line)),
        ),
      ],
    );
  }
}

/// One step's dot and the line through it; without [dot] only the line.
class _StepPainter extends CustomPainter {
  final Color line;
  final Color? dot;
  final bool first;

  const _StepPainter({required this.line, this.dot, this.first = false});

  @override
  void paint(Canvas canvas, Size size) {
    const x = _gutter / 2;
    // The dot sits beside the first line of text.
    final y = dot == null
        ? 0.0
        : (size.height < 24 ? size.height / 2 : 12).toDouble();
    canvas.drawLine(
      Offset(x, first ? y : 0),
      Offset(x, size.height),
      Paint()
        ..color = line
        ..strokeWidth = 1,
    );
    if (dot != null) {
      canvas.drawCircle(Offset(x, y), 3.5, Paint()..color = dot!);
    }
  }

  @override
  bool shouldRepaint(_StepPainter old) =>
      old.line != line || old.dot != dot || old.first != first;
}

/// The Purchase line goes on down to Accounts; the Sales line turns left into it.
class _JoinPainter extends CustomPainter {
  final Color line;

  const _JoinPainter(this.line);

  @override
  void paint(Canvas canvas, Size size) {
    const x = _gutter / 2;
    final salesX = (size.width - _columnGap) / 2 + _columnGap + x;
    const bend = 10.0;
    const y = 13.0;
    final paint = Paint()
      ..color = line
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(x, 0), Offset(x, size.height), paint);
    canvas.drawPath(
      Path()
        ..moveTo(salesX, 0)
        ..lineTo(salesX, y - bend)
        ..quadraticBezierTo(salesX, y, salesX - bend, y)
        ..lineTo(x, y),
      paint,
    );
  }

  @override
  bool shouldRepaint(_JoinPainter old) => old.line != line;
}
