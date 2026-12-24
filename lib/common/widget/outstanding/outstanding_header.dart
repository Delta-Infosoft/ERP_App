// outstanding_header.dart
// Denim-style header: soft brand panel with rounded bottom, round back button, title + subtitle
// (or a search box), and round action buttons on the right.

import 'dart:math' as math;

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/widget/outstanding/round_icon_button.dart';
import 'package:erp_app/common/widget/scrolling_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class OutstandingHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> actions;

  /// When set, the title is replaced by this search field.
  final Widget? searchField;

  const OutstandingHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.actions = const [],
    this.searchField,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: b.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Container(
        // Denim: 110 px panel, buttons row 45 px from the top, 25 px below it.
        padding: EdgeInsets.fromLTRB(
          16,
          math.max(45.0, MediaQuery.paddingOf(context).top + 8),
          16,
          25,
        ),
        decoration: BoxDecoration(
          color: b.tint(0.10),
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(40),
            bottomRight: Radius.circular(40),
          ),
        ),
        child: Row(
          children: [
            RoundIconButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => Get.back(),
              tooltip: 'Back',
            ),
            const SizedBox(width: 12),
            Expanded(
              child:
                  searchField ??
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScrollingText(
                        title,
                        style: b.font(
                          size: 18,
                          weight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: b.font(
                          size: 12,
                          weight: FontWeight.w500,
                          color: b.textMuted,
                        ),
                      ),
                    ],
                  ),
            ),
            for (final a in actions) ...[const SizedBox(width: 8), a],
          ],
        ),
      ),
    );
  }
}

/// Rounded white search box for the header.
class HeaderSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  const HeaderSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    return Container(
      height: 44,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: b.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        autofocus: true,
        style: b.font(size: 15, weight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: b.font(size: 15, color: b.textMuted),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }
}
