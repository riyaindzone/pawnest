import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const primaryBlue = Color(0xFF1A73E8);
  static const accentAzure = Color(0xFFE3F2FD);
  static const softCream = Color(0xFFFDFCF9);
  static const textDark = Color(0xFF2D3142);
  static const textGrey = Color(0xFF9094A6); // Make sure 'static' is here!

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: softCream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryBlue,
      surface: softCream,
    ),
    textTheme: GoogleFonts.outfitTextTheme(),
    cardTheme: CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
  );
}