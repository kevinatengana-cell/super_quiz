// lib/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palette neo-brutaliste joviale de Super Quiz.
/// Chaque mode a sa propre couleur d'accent.
class AppColors {
  // Fond global
  static const cream = Color(0xFFFFF8ED);

  // Modes
  static const superQuiz = Color(0xFFFFD600); // Jaune soleil
  static const escale = Color(0xFFFF6B6B); // Corail vif
  static const specialiste = Color(0xFF06D6A0); // Menthe électrique

  // Neutres
  static const black = Color(0xFF0D0D0D);
  static const white = Color(0xFFFFFFFF);
  static const navy = Color(0xFF1A1A2E);
  static const greyLight = Color(0xFFF0EBE0);

  // Feedback
  static const correct = Color(0xFF3DDC84);
  static const wrong = Color(0xFFFF4D4D);

  // Divers
  static const purple = Color(0xFF9B5DE5);
  static const blue = Color(0xFF4361EE);
}

class AppTheme {
  // Épaisseur du trait neo-brutalist
  static const double strokeWidth = 3.0;
  static const double shadowOffset = 5.0;
  static const double borderRadius = 20.0;

  static ThemeData get theme {
    return ThemeData(
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: const ColorScheme.light(
        primary: AppColors.navy,
        secondary: AppColors.superQuiz,
        surface: AppColors.white,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(),
      appBarTheme: AppBarTheme(
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          color: AppColors.black,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
        iconTheme: const IconThemeData(color: AppColors.black),
      ),
      useMaterial3: true,
    );
  }
}
