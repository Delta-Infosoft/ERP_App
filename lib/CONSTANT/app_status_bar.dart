// app_status_bar.dart
// Status bar styles used across the app (transparent bar, dark or light icons).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Transparent status bar, dark icons (white screens).
const kStatusBarDark = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark, // Android
  statusBarBrightness: Brightness.light, // iOS
  systemNavigationBarColor: Colors.white,
  systemNavigationBarIconBrightness: Brightness.dark,
);

/// Transparent status bar, light icons (coloured headers, e.g. login).
const kStatusBarLight = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Colors.white,
  systemNavigationBarIconBrightness: Brightness.dark,
);
