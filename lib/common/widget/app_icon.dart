// app_icon.dart
// The prototype's line icons (24×24, stroke 1.8, round caps), drawn from their SVG paths.

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppIcons {
  static const home =
      'M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z';
  static const approvals =
      'M9 4h6v3H9zM9 4H6a1 1 0 0 0-1 1v15a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V5a1 1 0 0 0-1-1h-3M9 14l2 2 4-4';
  static const entry =
      'M6 3h12a3 3 0 0 1 3 3v12a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3V6a3 3 0 0 1 3-3zM12 8v8M8 12h8';
  static const box = 'M21 8l-9-5-9 5v8l9 5 9-5zM3 8l9 5 9-5M12 13v8';
  static const chart = 'M3 21h18M6 17v-6M11 17V6M16 17v-4M20 17V9';
  static const cart =
      'M3 4h2l2.4 11h11l2-8H6.2M9 20a1 1 0 1 0 0-2 1 1 0 0 0 0 2zM18 20a1 1 0 1 0 0-2 1 1 0 0 0 0 2z';
  static const tag = 'M3 12V4a1 1 0 0 1 1-1h8l9 9-9 9zM8 8h.01';
  static const users =
      'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM2 21a7 7 0 0 1 14 0M16 3.5a4 4 0 0 1 0 7M22 21a7 7 0 0 0-5-6.7';
  static const book =
      'M4 4h6a3 3 0 0 1 3 3v13a2 2 0 0 0-2-2H4zM20 4h-6a3 3 0 0 0-3 3v13a2 2 0 0 1 2-2h7z';
  static const truck =
      'M3 6h11v10H3zM14 9h4l3 3v4h-7M7 19a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM17 19a2 2 0 1 0 0-4 2 2 0 0 0 0 4z';
  static const indent =
      'M9 4h6v3H9zM9 4H6a1 1 0 0 0-1 1v15a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V5a1 1 0 0 0-1-1h-3M9 12h6M9 16h4';
  static const sign =
      'M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8zM14 3v5h5M8 17c1.5-2 2.5-2 3.5 0s2 2 4.5-1';
  static const file =
      'M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8zM14 3v5h5M9 13h6M9 17h4';
  static const pie = 'M12 3v9h9a9 9 0 1 1-9-9zM15 3.5A9 9 0 0 1 20.5 9H15z';
  static const factory = 'M3 21V10l6 4v-4l6 4V6l6 3v12zM3 21h18';
  static const alert = 'M12 3 2 20h20zM12 10v4M12 17v.5';
  static const info = 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 11v6M12 7.5v.5';
  static const ledger =
      'M5 3h12a2 2 0 0 1 2 2v16H7a2 2 0 0 1-2-2zM5 17a2 2 0 0 1 2-2h12M9 7h6M9 11h4';
  static const coins =
      'M9 8a6 3 0 1 0 0-.01M3 8v4c0 1.7 2.7 3 6 3s6-1.3 6-3V8M9 15v4c0 1.7 2.7 3 6 3s6-1.3 6-3v-4c0-1.7-2.7-3-6-3';
  static const calc =
      'M6 3h12a1 1 0 0 1 1 1v16a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1zM8 7h8M8 12h.01M12 12h.01M16 12h.01M8 16h.01M12 16h.01M16 16h.01';
  static const stock = 'M4 7l8-4 8 4-8 4zM4 12l8 4 8-4M4 17l8 4 8-4';
  static const search = 'M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14zM21 21l-5-5';
  static const clock = 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 7v5l3 2';
  static const rupee = 'M7 4h10M7 8h10M9 4c4 0 6 2 6 4s-2 4-6 4H7l8 8';
  static const calendar =
      'M7 3v3M17 3v3M4 9h16M5 5h14a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1z';
  static const chevronRight = 'M9 6l6 6-6 6';
  static const chevronLeft = 'M15 6l-6 6 6 6';
  static const back = 'M15 18l-6-6 6-6';
  static const user = 'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21a8 8 0 0 1 16 0';
  static const phone =
      'M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2';
  static const logout =
      'M9 4H6a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h3M16 16l4-4-4-4M20 12H10';
  static const check = 'M20 6 9 17l-5-5';
  static const cross = 'M18 6 6 18M6 6l12 12';
  static const dash = 'M6 12h12';
  static const trash = 'M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3';
  static const lockKeyhole =
      'M7 11V8a5 5 0 0 1 10 0v3M6 11h12a1 1 0 0 1 1 1v8a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1v-8a1 1 0 0 1 1-1zM12 15v2';
  static const eye =
      'M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12zM12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6z';
  static const selectAll = 'M4 6l2 2 4-4M4 14l2 2 4-4M13 6h7M13 14h7M13 19h7';
  static const download =
      'M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8zM14 3v5h5M12 11v6M9.5 14.5 12 17l2.5-2.5';
  static const chevronDown = 'M6 9l6 6 6-6';
  static const arrowUpRight = 'M7 17 17 7M9 7h8v8';
  static const menu = 'M4 7h16M4 12h16M4 17h16';
  static const sync =
      'M20 11a8 8 0 0 0-14.9-3M4 4v4h4M4 13a8 8 0 0 0 14.9 3M20 20v-4h-4';
  static const shieldCheck =
      'M12 3l8 3v6c0 4.5-3.4 8.3-8 9-4.6-.7-8-4.5-8-9V6zM9 12l2 2 4-4';
  static const receive = 'M12 3v12M7 10l5 5 5-5M4 20h16';
  static const pay = 'M12 21V9M7 14l5-5 5 5M4 4h16';
  static const bank = 'M3 10h18L12 4zM5 10v8M10 10v8M14 10v8M19 10v8M3 21h18';
  static const cash =
      'M3 7h16a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2zM3 7l12-3v3M16 13h2';
  static const creditNote = 'M6 3h9l4 4v14H6zM9 13h6M12 10v6';
  static const debitNote = 'M6 3h9l4 4v14H6zM9 13h6';
  static const plus = 'M12 5v14M5 12h14';
  static const sliders =
      'M4 21v-7M4 10V3M12 21v-9M12 8V3M20 21v-5M20 12V3M1 14h6M9 8h6M17 16h6';
  static const lock =
      'M7 11V8a5 5 0 0 1 10 0v3M6 11h12a1 1 0 0 1 1 1v8a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1v-8a1 1 0 0 1 1-1z';
}

class AppIcon extends StatelessWidget {
  final String path;
  final double size;
  final Color color;
  final double strokeWidth;

  const AppIcon(
    this.path, {
    super.key,
    this.size = 22,
    required this.color,
    this.strokeWidth = 1.8,
  });

  @override
  Widget build(BuildContext context) {
    final hex =
        '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final opacity = color.a;
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path d="$path" fill="none" '
      'stroke="$hex" stroke-opacity="$opacity" stroke-width="$strokeWidth" '
      'stroke-linecap="round" stroke-linejoin="round"/></svg>',
      width: size,
      height: size,
    );
  }
}
