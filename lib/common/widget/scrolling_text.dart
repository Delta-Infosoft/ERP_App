// scrolling_text.dart
// One-line text that scrolls sideways when it is too long to fit (as Denim's party names).

import 'package:flutter/material.dart';
import 'package:text_scroll/text_scroll.dart';

class ScrollingText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const ScrollingText(this.text, {super.key, required this.style});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: 1,
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: Directionality.of(context),
        )..layout();
        final fits = painter.width <= box.maxWidth;
        painter.dispose();
        if (fits) return Text(text, maxLines: 1, style: style);
        return TextScroll(
          '$text      ',
          style: style,
          mode: TextScrollMode.endless,
          velocity: const Velocity(pixelsPerSecond: Offset(30, 0)),
          delayBefore: const Duration(milliseconds: 500),
          pauseBetween: const Duration(milliseconds: 1000),
        );
      },
    );
  }
}
