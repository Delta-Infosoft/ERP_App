// round_icon_button.dart
// 40×40 white round button with a soft shadow (Denim header buttons: back, PDF, search).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:flutter/material.dart';

class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Tooltip(
      message: tooltip,
      // The shadow sits behind a filled circle: on an empty box it showed
      // through as a grey smudge.
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: b.surface,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(icon, color: b.brand, size: 20),
            ),
          ),
        ),
      ),
    );
  }
}
