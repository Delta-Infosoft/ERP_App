// light_scope.dart
// Screens drawn only with light colours. LightScope gives them the light colours of
// the company theme; with [followDark] it also turns what they paint dark when the
// app is in dark mode.

import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class LightScope extends StatelessWidget {
  final Widget child;
  final bool followDark;

  const LightScope({super.key, required this.child, this.followDark = false});

  @override
  Widget build(BuildContext context) {
    final dark = followDark && Theme.of(context).brightness == Brightness.dark;
    final light = Theme(data: ThemeViewModel.to.themeData, child: child);
    if (!dark) return light;
    final brand = ThemeViewModel.to.darkThemeData.extension<AppBrand>()!;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColorFiltered(
          colorFilter: _toDark(brand.surface, brand.text),
          child: light,
        ),
        // The screen below asks for dark status bar icons; these stay visible.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: MediaQuery.paddingOf(context).top,
          child: const AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
            ),
            child: SizedBox.expand(),
          ),
        ),
      ],
    );
  }

  /// Flips lightness and keeps the hue (red stays red): white becomes [card]
  /// and black becomes [ink].
  static ColorFilter _toDark(Color card, Color ink) {
    List<double> row(int channel, double from, double to) {
      final span = to - from;
      const weights = [0.2126, 0.7152, 0.0722];
      return [
        for (var i = 0; i < 3; i++)
          span * ((i == channel ? 1 : 0) - 2 * weights[i]),
        0,
        to * 255,
      ];
    }

    return ColorFilter.matrix([
      ...row(0, card.r, ink.r),
      ...row(1, card.g, ink.g),
      ...row(2, card.b, ink.b),
      0, 0, 0, 1, 0, //
    ]);
  }
}

/// `Get.to` for a screen drawn only with light colours.
Future<T?>? toLight<T>(Widget Function() page) => Get.to<T>(
  () => LightScope(followDark: true, child: page()),
  // Without its own name every screen here is called "LightScope", and GetX
  // ignores a move to the name already on top (list → bill did nothing).
  // The builder's type names the screen: "() => BillDetailScreen".
  routeName: '/${page.runtimeType}',
);
