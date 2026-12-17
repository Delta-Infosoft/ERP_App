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
      child: Material(
        color: b.surface,
        shape: const CircleBorder(),
        elevation: 0,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: b.brand, size: 20),
          ),
        ),
      ),
    );
  }
}
