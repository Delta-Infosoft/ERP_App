// The app's fonts must come from assets/google_fonts, never from the network at start-up.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('Inter and Nunito Sans load from the bundled files', (
    tester,
  ) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.runAsync(() async {
      for (final w in [
        FontWeight.w400,
        FontWeight.w500,
        FontWeight.w600,
        FontWeight.w700,
        FontWeight.w800,
      ]) {
        GoogleFonts.getFont('Inter', fontWeight: w);
        GoogleFonts.nunitoSans(fontWeight: w);
      }
      await GoogleFonts.pendingFonts(); // throws if a bundled file is missing
    });
    expect(tester.takeException(), isNull);
  });
}
