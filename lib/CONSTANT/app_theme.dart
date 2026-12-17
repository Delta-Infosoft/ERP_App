// app_theme.dart
// Builds the app's ThemeData from the company theme.
// Screens read colours and fonts ONLY through AppBrand.of(context) — never hard-code a brand colour or font.

import 'package:erp_app/common/widget/denim_scale.dart';
import 'package:erp_app/theme/model/company_theme_model.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

@immutable
class AppBrand extends ThemeExtension<AppBrand> {
  /// Buttons, links, active tab, icons.
  final Color brand;

  /// Sign-in header background.
  final Color header;

  /// Text / icons on [brand] and [header].
  final Color onBrand;

  final Color accent;
  final Color background;
  final Color surface;
  final Color text;
  final Color textMuted;
  final Color border;

  final Color approved;
  final Color rejected;
  final Color pending;
  final Color info;

  /// Google Fonts family name (from the theme API).
  final String fontFamily;

  const AppBrand({
    required this.brand,
    required this.header,
    required this.onBrand,
    required this.accent,
    required this.background,
    required this.surface,
    required this.text,
    required this.textMuted,
    required this.border,
    required this.approved,
    required this.rejected,
    required this.pending,
    required this.info,
    required this.fontFamily,
  });

  static AppBrand of(BuildContext context) =>
      Theme.of(context).extension<AppBrand>() ??
      AppTheme.brandFor(CompanyTheme.app);

  /// [brand] mixed into white: 0.05 = banner fill, 0.10 = selected tab, 0.20 = soft border.
  Color tint(double alpha) =>
      Color.alphaBlend(brand.withValues(alpha: alpha), Colors.white);

  /// "Can approve" chip.
  Color get approvedBg =>
      Color.alphaBlend(approved.withValues(alpha: 0.12), Colors.white);
  Color get approvedBorder =>
      Color.alphaBlend(approved.withValues(alpha: 0.32), Colors.white);
  Color get approvedText => Color.lerp(approved, Colors.black, 0.45)!;

  /// Text in the theme font. Use this for every Text in the app.
  TextStyle font({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) => _safeFont(
    fontFamily,
    TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color ?? text,
      height: height,
      letterSpacing: letterSpacing,
    ),
  );

  /// Tests only: a font family already loaded in the test, used instead of downloading Google Fonts.
  @visibleForTesting
  static String? testFontFamily;

  static TextStyle _safeFont(String family, TextStyle style) {
    if (testFontFamily != null) {
      return style.copyWith(fontFamily: testFontFamily);
    }
    try {
      return GoogleFonts.getFont(family, textStyle: style);
    } catch (_) {
      return style; // unknown family from the API → system font
    }
  }

  @override
  AppBrand copyWith() => this;

  @override
  AppBrand lerp(ThemeExtension<AppBrand>? other, double t) {
    if (other is! AppBrand) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppBrand(
      brand: l(brand, other.brand),
      header: l(header, other.header),
      onBrand: l(onBrand, other.onBrand),
      accent: l(accent, other.accent),
      background: l(background, other.background),
      surface: l(surface, other.surface),
      text: l(text, other.text),
      textMuted: l(textMuted, other.textMuted),
      border: l(border, other.border),
      approved: l(approved, other.approved),
      rejected: l(rejected, other.rejected),
      pending: l(pending, other.pending),
      info: l(info, other.info),
      fontFamily: t < 0.5 ? fontFamily : other.fontFamily,
    );
  }
}

class AppTheme {
  AppTheme._();

  static AppBrand brandFor(CompanyTheme t) {
    final p = t.light;
    return AppBrand(
      brand: t.primary,
      header: t.primaryDark,
      onBrand: t.onPrimary,
      accent: t.accent,
      background: p.background,
      surface: p.surface,
      text: p.text,
      textMuted: p.textMuted,
      border: p.border,
      approved: t.status.approved,
      rejected: t.status.rejected,
      pending: t.status.pending,
      info: t.status.info,
      fontFamily: t.font.family,
    );
  }

  static TextTheme _textTheme(String family) {
    if (AppBrand.testFontFamily != null) return const TextTheme();
    try {
      return GoogleFonts.getTextTheme(family);
    } catch (_) {
      return const TextTheme();
    }
  }

  static ThemeData build(CompanyTheme t) {
    final brand = brandFor(t);
    final scheme = ColorScheme.fromSeed(seedColor: brand.brand).copyWith(
      primary: brand.brand,
      onPrimary: brand.onBrand,
      secondary: brand.accent,
      surface: brand.surface,
      onSurface: brand.text,
      onSurfaceVariant: brand.textMuted,
      outlineVariant: brand.border,
      error: brand.rejected,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: brand.background,
      textTheme: _textTheme(t.font.family)
          .apply(bodyColor: brand.text, displayColor: brand.text),
      dividerColor: brand.border,
      splashFactory: InkRipple.splashFactory,
      extensions: [brand],
      appBarTheme: const AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: brand.brand),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: brand.brand,
        selectionHandleColor: brand.brand,
        selectionColor: brand.tint(0.25),
      ),
    );
  }
}

// ── For screens ported from the Denim app ──
// Denim colours were fixed purple / teal; here they follow the company theme.

/// Denim's #7A6BFF / #8583E9 → the theme's brand colour.
Color get kBrandColor => AppTheme.brandFor(ThemeViewModel.to.theme.value).brand;

/// Denim's #48D1D6 (gradient end) → the theme's accent colour.
Color get kAccentColor =>
    AppTheme.brandFor(ThemeViewModel.to.theme.value).accent;

/// Denim's `TextStyle(...)` in Denim's font: the Denim app's theme is Nunito Sans
/// (`GoogleFonts.nunitoSansTextTheme()`), and its screens inherit it. Same family, so same look.
TextStyle appTextStyle({
  Color? color,
  double? fontSize,
  FontWeight? fontWeight,
  FontStyle? fontStyle,
  double? letterSpacing,
  double? height,
  TextDecoration? decoration,
  Color? decorationColor,
}) {
  final style = TextStyle(
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    fontStyle: fontStyle,
    letterSpacing: letterSpacing,
    height: height,
    decoration: decoration,
    decorationColor: decorationColor,
  );
  if (AppBrand.testFontFamily != null) {
    return style.copyWith(fontFamily: AppBrand.testFontFamily);
  }
  try {
    // Picks the Nunito Sans file for this weight (bold text uses the real bold font).
    return GoogleFonts.nunitoSans(textStyle: style);
  } catch (_) {
    return style;
  }
}

/// Loads the fonts the app uses before the first screen, so text never draws in a
/// fallback font and then jumps. Never throws; gives up after [timeout] (offline).
Future<void> preloadAppFonts(
  String family, {
  Duration timeout = const Duration(seconds: 3),
}) async {
  if (AppBrand.testFontFamily != null) return;
  const weights = [
    FontWeight.w400,
    FontWeight.w500,
    FontWeight.w600,
    FontWeight.w700,
    FontWeight.w800,
  ];
  try {
    for (final w in weights) {
      GoogleFonts.getFont(family, fontWeight: w);
      GoogleFonts.nunitoSans(fontWeight: w);
    }
    await GoogleFonts.pendingFonts().timeout(timeout);
  } catch (_) {
    // Offline or unknown family: the system font is used, the app keeps working.
  }
}

/// Family name Denim's text resolves to (Nunito Sans, as its app theme sets it).
String? get denimFontFamily {
  try {
    return GoogleFonts.nunitoSans().fontFamily;
  } catch (_) {
    return null;
  }
}

/// Wraps a ported Denim screen in Denim's text theme (Nunito Sans), so every text and field
/// on it, styled or not, renders as on the Denim app. Colours still come from the company theme.
Widget denimTextTheme(BuildContext context, Widget child) {
  // Denim's 480 px layout, scaled to the phone (as its ResponsiveWrapper does).
  child = DenimScale(child: child);
  if (AppBrand.testFontFamily != null) return child;
  final theme = Theme.of(context);
  TextTheme text;
  try {
    text = GoogleFonts.nunitoSansTextTheme(theme.textTheme);
  } catch (_) {
    text = theme.textTheme;
  }
  return Theme(
    data: theme.copyWith(textTheme: text),
    child: child,
  );
}
