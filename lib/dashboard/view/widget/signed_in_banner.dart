// signed_in_banner.dart
// "Signed in as Administrator · My rights"

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/app_icon.dart';
import 'package:erp_app/common/widget/app_ui.dart';
import 'package:flutter/material.dart';

class SignedInBanner extends StatelessWidget {
  final String role;
  final VoidCallback onTap;

  const SignedInBanner({super.key, required this.role, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return AppCard(
      onTap: onTap,
      color: b.tint(0.05),
      borderColor: b.tint(0.2),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          AppIcon(AppIcons.shieldCheck, size: 18, color: b.brand),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: b.font(size: 13, color: b.textMuted),
                children: [
                  const TextSpan(text: 'Signed in as '),
                  TextSpan(
                    text: role,
                    style: b.font(
                      size: 13,
                      weight: FontWeight.w700,
                      color: b.text,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            constraints: const BoxConstraints(minHeight: 28),
            alignment: Alignment.center,
            child: Text(
              'My rights',
              style: b.font(size: 13, weight: FontWeight.w600, color: b.brand),
            ),
          ),
        ],
      ),
    );
  }
}
