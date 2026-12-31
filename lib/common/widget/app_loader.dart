// app_loader.dart
// The loading circle for a screen or a list, and the one laid over the screen
// while the server does something the user asked for (approve, save, print).

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppLoader extends StatelessWidget {
  /// Room around the circle, for a loader inside a list.
  final EdgeInsetsGeometry padding;

  /// A small circle of this size, to stand where an icon would; null = full size, centred.
  final double? size;

  const AppLoader({super.key, this.padding = EdgeInsets.zero, this.size});

  @override
  Widget build(BuildContext context) {
    final color = AppBrand.of(context).brand;
    if (size != null) {
      return SizedBox.square(
        dimension: size,
        child: CircularProgressIndicator(strokeWidth: 2, color: color),
      );
    }
    return Padding(
      padding: padding,
      child: Center(child: CircularProgressIndicator(color: color)),
    );
  }
}

/// Runs [work] with a loader over the whole screen, which also stops a second
/// tap. It is not a route, so it never gets in the way of `Get.back()`.
Future<T> withLoader<T>(
  Future<T> Function() work, {
  String text = 'Please wait…',
}) async {
  final overlay = Get.key.currentState?.overlay;
  if (overlay == null) return work();
  final entry = OverlayEntry(builder: (_) => _LoaderOverlay(text: text));
  overlay.insert(entry);
  try {
    return await work();
  } finally {
    entry.remove();
    entry.dispose();
  }
}

class _LoaderOverlay extends StatelessWidget {
  final String text;

  const _LoaderOverlay({required this.text});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    // Fades in, so a quick answer does not flash.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeIn,
      builder: (_, opacity, child) => Opacity(opacity: opacity, child: child),
      child: Stack(
        children: [
          const ModalBarrier(dismissible: false, color: Color(0x40000000)),
          Center(
            child: Material(
              color: b.surface,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: b.brand),
                    const SizedBox(height: 14),
                    Text(
                      text,
                      style: b.font(size: 13, weight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
