// company_logo.dart
// The company's logo on a white rounded tile; the company's initials on the brand
// colour when there is no logo or it cannot be loaded.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CompanyLogo extends StatelessWidget {
  final String initials;
  final double size;

  const CompanyLogo({super.key, required this.initials, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: b.tint(0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: b.font(size: 14, weight: FontWeight.w800, color: b.brand),
      ),
    );
    return Obx(() {
      final url = ThemeViewModel.to.logoUrl.value ?? '';
      // https only.
      if (!url.startsWith('https://')) return fallback;
      return Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: b.border),
        ),
        child: Image.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => fallback,
        ),
      );
    });
  }
}

/// A closable banner on Home: a newer app is available.
class UpdateBanner extends StatelessWidget {
  final VoidCallback onClose;

  const UpdateBanner({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: b.tint(0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: b.tint(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'A newer version of the app is available. Update it from the store.',
              style: b.font(size: 12, weight: FontWeight.w600),
            ),
          ),
          IconButton(
            tooltip: 'Close',
            visualDensity: VisualDensity.compact,
            onPressed: onClose,
            icon: Icon(Icons.close, size: 18, color: b.textMuted),
          ),
        ],
      ),
    );
  }
}
