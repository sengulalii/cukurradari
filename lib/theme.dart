import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Çukur Radarı paleti: koyu asfalt + radar mavisi.
class C {
  static const bg = Color(0xFF0A0E13);
  static const card = Color(0xFF141A22);
  static const inset = Color(0xFF0E141B);
  static const line = Color(0xFF232C38);
  static const cy = Color(0xFF19D3FF);
  static const red = Color(0xFFFF4B4B);
  static const orange = Color(0xFFFF9F2E);
  static const yellow = Color(0xFFFFD23F);
  static const tx = Color(0xFFEAF2F8);
  static const mt = Color(0xFF7C8C9C);
  static const dark = Color(0xFF04222C);
}

TextStyle poppins(double size,
        {FontWeight w = FontWeight.w700, Color color = C.tx, double? height}) =>
    GoogleFonts.poppins(
        fontSize: size, fontWeight: w, color: color, height: height);

TextStyle inter(double size,
        {FontWeight w = FontWeight.w500,
        Color color = C.tx,
        double? height,
        double? spacing}) =>
    GoogleFonts.inter(
        fontSize: size,
        fontWeight: w,
        color: color,
        height: height,
        letterSpacing: spacing);

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    canvasColor: C.bg,
    colorScheme: const ColorScheme.dark(
      primary: C.cy,
      onPrimary: C.dark,
      surface: C.card,
      onSurface: C.tx,
    ),
    textTheme: GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: C.tx, displayColor: C.tx),
    dividerColor: C.line,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: C.card,
      contentTextStyle: inter(14, w: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
