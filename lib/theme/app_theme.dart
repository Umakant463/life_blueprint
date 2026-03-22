import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF1B2D24),
      onPrimary: Colors.white,
      secondary: Color(0xFF4CAF82),
      onSecondary: Colors.white,
      tertiary: AppColors.amber,
      onTertiary: Colors.white,
      error: AppColors.red,
      onError: Colors.white,
      surface: Color(0xFFF5F7F2),
      onSurface: Color(0xFF1B2D24),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF5F7F2),
      textTheme: GoogleFonts.dmSansTextTheme()
          .copyWith(
            displayLarge: GoogleFonts.plusJakartaSans(
              fontSize: 57,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: const Color(0xFF1B2D24),
            ),
            displayMedium: GoogleFonts.plusJakartaSans(
              fontSize: 45,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: const Color(0xFF1B2D24),
            ),
            displaySmall: GoogleFonts.plusJakartaSans(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: const Color(0xFF1B2D24),
            ),
            headlineLarge: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
              color: const Color(0xFF1B2D24),
            ),
            headlineMedium: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
              color: const Color(0xFF1B2D24),
            ),
            headlineSmall: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
              color: const Color(0xFF1B2D24),
            ),
          )
          .apply(
            bodyColor: const Color(0xFF1B2D24),
            displayColor: const Color(0xFF1B2D24),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.navy,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          color: AppColors.navy,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.navy,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? Colors.white : AppColors.textMuted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textMuted,
          );
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF1B2D24);
          }
          return null;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF4CAF82);
          }
          return null;
        }),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF1B2D24),
      textTheme: GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme),
    );
  }
}
