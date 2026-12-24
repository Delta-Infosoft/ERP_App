// main.dart
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/CONSTANT/app_routes.dart';
import 'package:erp_app/CONSTANT/app_status_bar.dart';
import 'package:erp_app/CONSTANT/prefConfig.dart';
import 'package:erp_app/common/utils/error_reporter.dart';
import 'package:erp_app/credential/Login/viewmodel/session_viewmodel.dart';
import 'package:erp_app/theme/viewmodel/theme_viewmodel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:upgrader/upgrader.dart';
import 'package:erp_app/common/upgrade/force_update_gate.dart';
import 'package:erp_app/common/upgrade/upgrade_stores.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Every uncaught error goes to one place (Crashlytics plugs in there later).
  AppErrorReporter.init();

  // Transparent status bar with dark icons on every screen (no grey band).
  SystemChrome.setSystemUIOverlayStyle(kStatusBarDark);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize SharedPreferences session storage
  await AppErrorReporter.guard(PrefConfig.init, reason: 'Prefs init');

  // Company theme: paint the last-used colours and font from the very first frame.
  Get.put(ThemeViewModel(), permanent: true).loadInitial();

  // Watches the session: renews the token, and signs out when the server ends it.
  SessionViewModel.to;

  runApp(const MyApp());
}

// Top-level so it lives for the whole app run.
final Upgrader _upgrader = Upgrader(
  countryCode: 'IN',
  debugLogging: kDebugMode,
  durationUntilAlertAgain: Duration.zero,
  storeController: UpgraderStoreController(
    onAndroid: PlayStoreUpgraderStore.new,
    oniOS: AppStoreUpgraderStore.new,
  ),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themes = ThemeViewModel.to;
    // Rebuilt when the company theme changes; the colours cross-fade.
    return Obx(
      () => GetMaterialApp(
        title: 'ERP App',
        debugShowCheckedModeBanner: false,
        theme: themes.themeData,
        darkTheme: themes.darkThemeData,
        themeMode: themes.mode.value,
        builder: (context, child) => ForceUpdateGate(
          upgrader: _upgrader,
          child: appBuilder(context, child),
        ),
        initialRoute: AppRoutes.splash,
        getPages: AppRoutes.pages,
      ),
    );
  }
}

/// Every phone: keep the user's font-size setting, but within a range the layouts
/// fit, and keep every screen above the system's navigation buttons. Android draws
/// the app behind them, so screens were showing through underneath.
Widget appBuilder(BuildContext context, Widget? child) {
  final mq = MediaQuery.of(context);
  final theme = Theme.of(context);
  final dark = theme.brightness == Brightness.dark;
  final strip =
      theme.extension<AppBrand>()?.surface ?? theme.colorScheme.surface;
  return MediaQuery(
    data: mq.copyWith(
      textScaler: mq.textScaler.clamp(
        minScaleFactor: 0.9,
        maxScaleFactor: 1.15,
      ),
    ),
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: strip,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: ColoredBox(
        color: strip,
        child: SafeArea(top: false, left: false, right: false, child: child!),
      ),
    ),
  );
}
