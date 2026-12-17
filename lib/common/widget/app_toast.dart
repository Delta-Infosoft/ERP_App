// app_toast.dart
// Bottom toast: ok (green), bad (red), info (brand tint) — as in the prototype.

import 'package:erp_app/CONSTANT/app_color.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum ToastKind { ok, bad, info }

class AppToast {
  static void show(String message, {ToastKind kind = ToastKind.info}) {
    final b = AppTheme.brandFor(ThemeViewModel.to.theme.value);
    final (Color bg, Color fg, Color border, IconData icon) = switch (kind) {
      ToastKind.ok => (
        AppColors.toastOkBg,
        AppColors.toastOkText,
        AppColors.toastOkBorder,
        Icons.check_rounded,
      ),
      ToastKind.bad => (
        AppColors.toastBadBg,
        AppColors.toastBadText,
        AppColors.toastBadBorder,
        Icons.error_outline_rounded,
      ),
      ToastKind.info => (
        b.tint(0.10),
        Color.lerp(b.brand, Colors.black, 0.3)!,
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
