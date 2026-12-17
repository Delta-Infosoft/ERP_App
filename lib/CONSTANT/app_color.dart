// app_color.dart
// Colours that do NOT change with the company theme.
// Brand colours (green buttons, header, links…) come from the theme: use AppBrand.of(context).

import 'package:flutter/material.dart';

class AppColors {
  // Neutrals
  static const Color white = Colors.white;
  static const Color transparent = Colors.transparent;
  static const Color labelText = Color(0xFF4E5866); // RECEIVABLES / PAYABLES
  static const Color borderSoft = Color(
    0xFFECEEF1,
  ); // overview tiles, bottom nav top line
  static const Color inputBorder = Color(0xFFDCE1E6); // text fields
  static const Color chipBorder = Color(0xFFDCE1E6); // demo chips, mobile field
  static const Color fieldFill = Color(0xFFF0F1F5); // +91 IN box
  static const Color chipText = Color(0xFF3D4360);
  static const Color hintText = Color(0xFF8A8F98);
  static const Color navInactive = Color(0xFF666C82);

  // Delta Infosoft logo
  static const Color deltaTeal = Color(0xFF12808E);
  static const Color deltaTealLight = Color(0xFFD9F1F4);
  static const Color deltaInk = Color(0xFF293139);

  // Small status badges ("Role: …", "4 approval types")
  static const Color badgeMuteBg = Color(0xFFF0F1F5);
  static const Color badgeMuteText = Color(0xFF4A5068);
  static const Color chevron = Color(0xFF8A90A6);

  // Toasts
  static const Color toastOkBg = Color(0xFFE3F4E8);
  static const Color toastOkText = Color(0xFF14532D);
  static const Color toastOkBorder = Color(0xFFBFE3CB);
  static const Color toastBadBg = Color(0xFFFDECEC);
  static const Color toastBadText = Color(0xFF991B1B);
  static const Color toastBadBorder = Color(0xFFF6C9C9);

  // Badge (bottom nav count)
  static const Color badge = Color(0xFF991B1B);
  static const Color badgeBg = Color(0xFFFDECEC);

  // Status badges
  static const Color badgeOkBg = Color(0xFFE8F6EE);
  static const Color badgeOkText = Color(0xFF14532D);
  static const Color badgeOkBorder = Color(0xFFBFE3CB);
  static const Color badgeNoBg = Color(0xFFFDEEEE);
  static const Color badgeNoText = Color(0xFF991B1B);
  static const Color badgeNoBorder = Color(0xFFF3C4C4);
  static const Color badgeWaitBg = Color(0xFFFFF6E5);
  static const Color badgeWaitText = Color(0xFF8A4B06);
  static const Color badgeWaitBorder = Color(0xFFF1CF92);

  // Segmented control, progress, charts
  static const Color segmentBg = Color(0xFFEEF1F4);
  static const Color track = Color(0xFFF0F1F5);
  static const Color chartBar = Color(0xFF6CC49B);
  static const Color chartEmpty = Color(0xFFE4E8EC);
  static const Color progress = Color(0xFF5CB88E);
  static const List<Color> split = [
    Color(0xFF5CB88E),
    Color(0xFF6CC7B8),
    Color(0xFFF2B96E),
    Color(0xFFEE97BC),
  ];

  // Amounts: credit (in) / debit (out)
  static const Color amountCr = Color(0xFF166534);
  static const Color amountDr = Color(0xFFB42318);

  // KPI left-edge accents
  static const Color kpiGreen = Color(0xFF16A34A);
  static const Color kpiOrange = Color(0xFFE8890C);
  static const Color kpiBlue = Color(0xFF2F6FEB);
  static const Color kpiRed = Color(0xFFE5484D);

  // "View only" note
  static const Color noteBg = Color(0xFFFFF9EC);
  static const Color noteBorder = Color(0xFFF6E3B5);
  static const Color noteText = Color(0xFF6B3A05);
}
