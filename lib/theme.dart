import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// "Paper habit grid" look: cool mint-grey paper, deep green ink,
/// one leaf-green accent. Personality lives in the type and the day grid.
class AppColors {
  final Color paper, surface, ink, muted, line, accent;
  const AppColors({
    required this.paper,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.accent,
  });

  static const light = AppColors(
    paper: Color(0xFFEEF3F0),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF17231E),
    muted: Color(0xFF5F6F68),
    line: Color(0xFFD5DFDA),
    accent: Color(0xFF2F9E6E),
  );

  static const dark = AppColors(
    paper: Color(0xFF121A17),
    surface: Color(0xFF1B2521),
    ink: Color(0xFFE6EEEA),
    muted: Color(0xFF93A39C),
    line: Color(0xFF2C3833),
    accent: Color(0xFF4CC08D),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Muted habit colours that sit well on both paper tones.
const habitPalette = <Color>[
  Color(0xFF2F9E6E), // leaf
  Color(0xFF3D7EA6), // lake
  Color(0xFFD08A2E), // turmeric
  Color(0xFFC2546B), // rose
  Color(0xFF7A62B8), // plum
  Color(0xFF5B6B3A), // olive
];

class AppTheme {
  static ThemeData light() => _build(Brightness.light, AppColors.light);
  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness b, AppColors c) {
    final scheme = ColorScheme.fromSeed(
      seedColor: c.accent,
      brightness: b,
      primary: c.accent,
      surface: c.paper,
      onSurface: c.ink,
      onSurfaceVariant: c.muted,
      outlineVariant: c.line,
    );
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final body = GoogleFonts.manropeTextTheme(base.textTheme)
        .apply(bodyColor: c.ink, displayColor: c.ink);
    TextStyle? display(TextStyle? s, FontWeight w) =>
        GoogleFonts.bricolageGrotesque(textStyle: s, fontWeight: w);

    return base.copyWith(
      scaffoldBackgroundColor: c.paper,
      textTheme: body.copyWith(
        displaySmall: display(body.displaySmall, FontWeight.w700)
            ?.copyWith(letterSpacing: -1, height: 1.05),
        headlineSmall: display(body.headlineSmall, FontWeight.w700),
        titleLarge: display(body.titleLarge, FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.paper,
        foregroundColor: c.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.ink,
        foregroundColor: c.paper,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.paper,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c.line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.ink,
          foregroundColor: c.paper,
          minimumSize: const Size.fromHeight(52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
