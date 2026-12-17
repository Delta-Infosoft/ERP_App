// delta_logo.dart
// Delta Infosoft logo: tent mark + "Delta / Infosoft Pvt. Ltd."

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:flutter/material.dart';

class DeltaLogo extends StatelessWidget {
  /// Mark width; the mark is 40×32 at 1×.
  final double markWidth;

  const DeltaLogo({super.key, this.markWidth = 40});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: markWidth,
          height: markWidth * 0.8,
          child: const CustomPaint(painter: _DeltaMarkPainter()),
        ),
        const SizedBox(width: 8),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Delta',
              style: b.font(
                size: 25,
                weight: FontWeight.w700,
                color: AppColors.deltaTeal,
                height: 1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Infosoft Pvt. Ltd.',
              style: b.font(size: 10, color: b.textMuted, letterSpacing: 0.6),
            ),
          ],
        ),
      ],
    );
  }
}

/// Drawn on a 40×32 grid, scaled to the box.
class _DeltaMarkPainter extends CustomPainter {
  const _DeltaMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40, size.height / 32);
    final tent = Path()
      ..moveTo(4, 28)
      ..lineTo(20, 4)
      ..lineTo(36, 28)
      ..close();
    canvas.drawPath(tent, Paint()..color = AppColors.deltaTealLight);
    canvas.drawPath(
      tent,
      Paint()
        ..color = AppColors.deltaTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
    final inner = Paint()
      ..color = AppColors.deltaTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawLine(const Offset(20, 4), const Offset(14, 28), inner);
    canvas.drawLine(const Offset(20, 4), const Offset(26, 28), inner);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
