import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ShareDiary Brand Colors
  static const Color paperBackground = Color(0xFFFDFBF7);
  static const Color inkPrimary = Color(0xFF2C3E50);
  static const Color warmthSecondary = Color(0xFFE67E22);
  static const Color subtleGray = Color(0xFF95A5A6);

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.loraTextTheme();
    
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: paperBackground,
      colorScheme: const ColorScheme.light(
        primary: inkPrimary,
        secondary: warmthSecondary,
        surface: paperBackground,
        onSurface: inkPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: inkPrimary),
        titleTextStyle: TextStyle(
          color: inkPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          fontStyle: FontStyle.italic,
          fontFamily: 'Lora',
        ),
      ),
      textTheme: baseTextTheme.copyWith(
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          color: inkPrimary.withOpacity(0.9),
          height: 1.8,
          fontSize: 18,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: inkPrimary.withOpacity(0.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: inkPrimary,
          foregroundColor: paperBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inkPrimary.withOpacity(0.02),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: subtleGray.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: subtleGray.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: warmthSecondary),
        ),
        hintStyle: TextStyle(color: subtleGray.withOpacity(0.7)),
      ),
    );
  }
}
