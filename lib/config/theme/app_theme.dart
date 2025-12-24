import 'package:flutter/material.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppPalette { blueOcean, greenNature, purpleRoyalty, orangeSunset }

class AppTheme {
  final AppPalette palette;

  AppTheme({this.palette = AppPalette.blueOcean});

  ThemeData getTheme() {
    FlexScheme scheme;

    switch (palette) {
      case AppPalette.blueOcean:
        scheme = FlexScheme.deepBlue;
        break;
      case AppPalette.greenNature:
        scheme = FlexScheme.money; // Verde profesional
        break;
      case AppPalette.purpleRoyalty:
        scheme = FlexScheme.deepPurple;
        break;
      case AppPalette.orangeSunset:
        scheme = FlexScheme.damask; // Tonos terracota/naranja
        break;
    }

    return FlexThemeData.dark(
      scheme: scheme,
      useMaterial3: true,
      fontFamily: GoogleFonts.outfit().fontFamily, // Fuente moderna
      subThemesData: const FlexSubThemesData(
        inputDecoratorBorderType: FlexInputBorderType.outline,
        inputDecoratorRadius: 12.0,
      ),
    );
  }
}