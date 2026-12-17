// company_theme_model.dart
// One company's theme, in the same shape the web / theme API sends it.
// Colours are hex strings ("#397757"); anything missing falls back to the app's own theme.

import 'package:flutter/material.dart';

/// "#397757" → Color. Falls back to [fallback] when the value is not #RRGGBB.
Color hexColor(dynamic value, Color fallback) {
  final s = value?.toString().trim() ?? '';
  final m = RegExp(r'^#?([0-9a-fA-F]{6})$').firstMatch(s);
  if (m == null) return fallback;
  return Color(0xFF000000 | int.parse(m.group(1)!, radix: 16));
}

String colorHex(Color c) {
  final v = c.toARGB32() & 0xFFFFFF;
  return '#${v.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// `light` / `dark` palette of a theme.
class ThemePalette {
  final Color background;
  final Color surface;
  final Color text;
  final Color textMuted;
  final Color border;

  const ThemePalette({
    required this.background,
    required this.surface,
    required this.text,
    required this.textMuted,
    required this.border,
  });

  factory ThemePalette.fromJson(dynamic json, ThemePalette fb) {
    final j = json is Map ? json : const {};
    return ThemePalette(
      background: hexColor(j['background'], fb.background),
      surface: hexColor(j['surface'], fb.surface),
      text: hexColor(j['text'], fb.text),
      textMuted: hexColor(j['textMuted'], fb.textMuted),
      border: hexColor(j['border'], fb.border),
    );
  }

  Map<String, dynamic> toJson() => {
    'background': colorHex(background),
    'surface': colorHex(surface),
    'text': colorHex(text),
    'textMuted': colorHex(textMuted),
    'border': colorHex(border),
  };
}

/// `status` colours (approved / pending chips, receivable / payable bars).
class StatusColors {
  final Color approved;
  final Color rejected;
  final Color pending;
  final Color info;

  const StatusColors({
    required this.approved,
    required this.rejected,
    required this.pending,
    required this.info,
  });

  factory StatusColors.fromJson(dynamic json, StatusColors fb) {
    final j = json is Map ? json : const {};
    return StatusColors(
      approved: hexColor(j['approved'], fb.approved),
      rejected: hexColor(j['rejected'], fb.rejected),
      pending: hexColor(j['pending'], fb.pending),
      info: hexColor(j['info'], fb.info),
    );
  }

  Map<String, dynamic> toJson() => {
    'approved': colorHex(approved),
    'rejected': colorHex(rejected),
    'pending': colorHex(pending),
    'info': colorHex(info),
  };
}

/// Font of a theme: a Google Fonts family name and the base size.
class ThemeFont {
  final String family;
  final double baseSize;

  const ThemeFont({required this.family, required this.baseSize});

  factory ThemeFont.fromJson(dynamic json, ThemeFont fb) {
    final j = json is Map ? json : const {};
    final family = j['family']?.toString().trim() ?? '';
    return ThemeFont(
      family: family.isEmpty ? fb.family : family,
      baseSize: double.tryParse(j['baseSize']?.toString() ?? '') ?? fb.baseSize,
    );
  }

  Map<String, dynamic> toJson() => {'family': family, 'baseSize': baseSize};
}

class CompanyTheme {
  final String source; // company | default | app
  final String name;
  final Color primary; // buttons, links, active tab, icons
  final Color primaryLight;
  final Color primaryDark; // sign-in header
  final Color accent;
  final Color gradientFrom;
  final Color gradientTo;
  final Color onPrimary;
  final ThemePalette light;
  final ThemePalette dark;
  final StatusColors status;
  final ThemeFont font;

  const CompanyTheme({
    required this.source,
    required this.name,
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.accent,
    required this.gradientFrom,
    required this.gradientTo,
    required this.onPrimary,
    required this.light,
    required this.dark,
    required this.status,
    required this.font,
  });

  /// The app's own theme (Delta green), used before any company theme is known.
  static const CompanyTheme app = CompanyTheme(
    source: 'app',
    name: 'Delta Green',
    primary: Color(0xFF0B7A54),
    primaryLight: Color(0xFF16A34A),
    primaryDark: Color(0xFF0B5E45),
    accent: Color(0xFF16A34A),
    gradientFrom: Color(0xFF0B5E45),
    gradientTo: Color(0xFF0B5E45),
    onPrimary: Color(0xFFFFFFFF),
    light: ThemePalette(
      background: Color(0xFFF4F6F8),
      surface: Color(0xFFFFFFFF),
      text: Color(0xFF17212B),
      textMuted: Color(0xFF5B6472),
      border: Color(0xFFE4E8EC),
    ),
    dark: ThemePalette(
      background: Color(0xFF0B1220),
      surface: Color(0xFF111827),
      text: Color(0xFFF1F5F9),
      textMuted: Color(0xFF94A3B8),
      border: Color(0xFF1F2937),
    ),
    status: StatusColors(
      approved: Color(0xFF16A34A),
      rejected: Color(0xFFB42318),
      pending: Color(0xFFE8890C),
      info: Color(0xFF2F6FEB),
    ),
    font: ThemeFont(family: 'Inter', baseSize: 14),
  );

  factory CompanyTheme.fromJson(
    dynamic json, {
    CompanyTheme fallback = CompanyTheme.app,
  }) {
    final j = json is Map ? json : const {};
    final primary = hexColor(j['primary'], fallback.primary);
    return CompanyTheme(
      source: j['source']?.toString() ?? fallback.source,
      name: j['name']?.toString() ?? '',
      primary: primary,
      primaryLight: hexColor(j['primaryLight'], primary),
      primaryDark: hexColor(j['primaryDark'], primary),
      accent: hexColor(j['accent'], fallback.accent),
      gradientFrom: hexColor(j['gradientFrom'], primary),
      gradientTo: hexColor(j['gradientTo'], primary),
      onPrimary: hexColor(j['onPrimary'], fallback.onPrimary),
      light: ThemePalette.fromJson(j['light'], fallback.light),
      dark: ThemePalette.fromJson(j['dark'], fallback.dark),
      status: StatusColors.fromJson(j['status'], fallback.status),
      font: ThemeFont.fromJson(j['font'], fallback.font),
    );
  }

  Map<String, dynamic> toJson() => {
    'source': source,
    'name': name,
    'primary': colorHex(primary),
    'primaryLight': colorHex(primaryLight),
    'primaryDark': colorHex(primaryDark),
    'accent': colorHex(accent),
    'gradientFrom': colorHex(gradientFrom),
    'gradientTo': colorHex(gradientTo),
    'onPrimary': colorHex(onPrimary),
    'light': light.toJson(),
    'dark': dark.toJson(),
    'status': status.toJson(),
    'font': font.toJson(),
  };
}

/// Theme API response: `{ "theme": {...}, "logoUrl": "..." }` — the app's one company.
class ThemeResponse {
  final CompanyTheme theme;
  final String? logoUrl;

  const ThemeResponse({required this.theme, this.logoUrl});

  factory ThemeResponse.fromJson(Map<String, dynamic> json) {
    final logo = json['logoUrl']?.toString().trim();
    return ThemeResponse(
      theme: CompanyTheme.fromJson(json['theme']),
      logoUrl: (logo == null || logo.isEmpty) ? null : logo,
    );
  }
}
