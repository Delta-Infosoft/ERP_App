// app_toast.dart
// Bottom toast: ok (company brand), bad (red), info (brand tint).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum ToastKind { ok, bad, info }

class AppToast {
  static Color _readableFg(Color brand, Color bg, AppBrand b) {
    double contrast(Color a, Color c) {
      final la = a.computeLuminance();
      final lc = c.computeLuminance();
      return la > lc ? (la + 0.05) / (lc + 0.05) : (lc + 0.05) / (la + 0.05);
    }

    if (b.isDark) {
      if (contrast(b.text, bg) >= 4.5) return b.text;
      return bg.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    }

    for (final step in [0.3, 0.45, 0.6, 0.75, 0.9]) {
      final candidate = Color.lerp(brand, Colors.black, step)!;
      if (contrast(candidate, bg) >= 4.5) return candidate;
    }
    return contrast(b.text, bg) >= 4.5 ? b.text : Colors.black;
  }

  static void show(String message, {ToastKind kind = ToastKind.info}) {
    final b = AppTheme.brandFor(
      ThemeViewModel.to.theme.value,
      dark: ThemeViewModel.to.isDark,
    );
    final brandBg = b.tint(0.10);
    final (Color bg, Color fg, Color border, IconData icon) = switch (kind) {
      ToastKind.ok => (
        brandBg,
        _readableFg(b.brand, brandBg, b),
        b.tint(0.24),
        Icons.check_rounded,
      ),
      ToastKind.bad => (
        b.toastBadBg,
        b.toastBadText,
        b.toastBadBorder,
        Icons.error_outline_rounded,
      ),
      ToastKind.info => (
        brandBg,
        _readableFg(b.brand, brandBg, b),
        b.tint(0.24),
        Icons.info_outline_rounded,
      ),
    };

    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.showSnackbar(
      GetSnackBar(
        messageText: Row(
          children: [
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: b.font(size: 13, weight: FontWeight.w600, color: fg),
              ),
            ),
          ],
        ),
        backgroundColor: bg,
        borderColor: border,
        borderWidth: 1,
        borderRadius: 12,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(milliseconds: 2400),
        animationDuration: const Duration(milliseconds: 250),
      ),
    );
  }
}
