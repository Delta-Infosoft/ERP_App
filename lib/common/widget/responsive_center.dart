// responsive_center.dart
// Keeps content at a readable width on wide screens (Galaxy Z Fold inner screen, tablets),
// and full width on phones.

import 'package:flutter/material.dart';

class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final AlignmentGeometry alignment;

  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 520,
    this.alignment = Alignment.topCenter,
  });

  /// Breakpoints used across the app.
  static const double narrow = 340; // Z Fold cover / Z Flip cover screen
  static const double wide = 600; // Z Fold inner / tablets

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
