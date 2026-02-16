import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PawNestTheme {
  // Primary Brand Colors
  static const Color blueDogIcon = Color(0xFF1A73E8);
  static const Color orangeWarning = Color(0xFFFF9800); // For WaitingApprovalScreen
  static const Color neutralGrey = Color(0xFF5F6368);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: blueDogIcon,
      textTheme: GoogleFonts.poppinsTextTheme(), // Modern, clean font
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: blueDogIcon,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50), // 50px height as requested
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}