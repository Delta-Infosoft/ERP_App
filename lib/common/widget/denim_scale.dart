// denim_scale.dart
// The Denim app runs inside ResponsiveWrapper(minWidth: 480, defaultScale: true): on a phone
// narrower than 480 px it lays the screen out 480 px wide and scales it down to fit (≈0.82× on a
// 393 px phone). Screens ported from Denim are wrapped in this so they look the same size.

import 'package:flutter/material.dart';

class DenimScale extends StatelessWidget {
  static const double designWidth = 480;

  final Widget child;

  const DenimScale({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= designWidth || !box.hasBoundedHeight) return child;
        final scale = box.maxWidth / designWidth;
        final height = box.maxHeight / scale;
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            size: Size(designWidth, height),
            padding: mq.padding / scale,
            viewPadding: mq.viewPadding / scale,
            viewInsets: mq.viewInsets / scale,
          ),
          child: FittedBox(
            fit: BoxFit.fill,
            alignment: Alignment.topLeft,
            child: SizedBox(width: designWidth, height: height, child: child),
          ),
        );
      },
    );
  }
}
