import 'package:flutter/material.dart';

class AppTheme {
  // Paleta Azul Moderna
  static const Color primaryBlue = Color(0xFF1E3A8A);      // Azul escuro principal
  static const Color primaryLight = Color(0xFF3B82F6);     // Azul médio
  static const Color primaryLighter = Color(0xFF60A5FA);   // Azul claro
  static const Color primaryPale = Color(0xFFDBEAFE);      // Azul bem claro (background)
  
  static const Color secondaryTeal = Color(0xFF0D9488);    // Verde-azulado para receitas
  static const Color secondaryTealLight = Color(0xFF14B8A6);
  static const Color secondaryTealPale = Color(0xFFCCFBF1);
  
  static const Color accentOrange = Color(0xFFF97316);     // Laranja para alertas/gastos
  static const Color accentOrangeLight = Color(0xFFFB923C);
  static const Color accentOrangePale = Color(0xFFFFEDD5);
  
  static const Color accentRed = Color(0xFFDC2626);        // Vermelho para gastos excessivos
  static const Color accentRedLight = Color(0xFFEF4444);
  static const Color accentRedPale = Color(0xFFFEF2F2);
  
  static const Color accentPurple = Color(0xFF7C3AED);     // Roxo para investimentos
  static const Color accentPurpleLight = Color(0xFFA855F7);
  static const Color accentPurplePale = Color(0xFFF5F3FF);
  
  // Neutros
  static const Color neutral50 = Color(0xFFF8FAFC);
  static const Color neutral100 = Color(0xFFF1F5F9);
  static const Color neutral200 = Color(0xFFE2E8F0);
  static const Color neutral300 = Color(0xFFCBD5E1);
  static const Color neutral400 = Color(0xFF94A3B8);
  static const Color neutral500 = Color(0xFF64748B);
  static const Color neutral600 = Color(0xFF475569);
  static const Color neutral700 = Color(0xFF334155);
  static const Color neutral800 = Color(0xFF1E293B);
  static const Color neutral900 = Color(0xFF0F172A);
  
  static const Color white = Colors.white;
  static const Color black = Colors.black;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: primaryBlue,
        onPrimary: white,
        primaryContainer: primaryPale,
        onPrimaryContainer: primaryBlue,
        secondary: secondaryTeal,
        onSecondary: white,
        secondaryContainer: secondaryTealPale,
        onSecondaryContainer: secondaryTeal,
        tertiary: accentPurple,
        onTertiary: white,
        tertiaryContainer: accentPurplePale,
        onTertiaryContainer: accentPurple,
        error: accentRed,
        onError: white,
        errorContainer: accentRedPale,
        onErrorContainer: accentRed,
        surface: white,
        onSurface: neutral900,
        surfaceContainerHighest: neutral100,
        onSurfaceVariant: neutral600,
        outline: neutral300,
        outlineVariant: neutral200,
        shadow: neutral900,
        scrim: neutral900,
        inverseSurface: neutral900,
        onInverseSurface: white,
        inversePrimary: primaryLighter,
      ),
      scaffoldBackgroundColor: neutral50,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: primaryBlue,
        foregroundColor: white,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: white,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: neutral200, width: 1),
        ),
        color: white,
        surfaceTintColor: white,
        shadowColor: neutral900.withValues(alpha: 0.05),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: primaryBlue,
          foregroundColor: white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryBlue,
          side: const BorderSide(color: primaryBlue, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: neutral50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: neutral200, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accentRed, width: 1),
        ),
        labelStyle: TextStyle(color: neutral600, fontSize: 16),
        hintStyle: TextStyle(color: neutral400, fontSize: 16),
        floatingLabelStyle: const TextStyle(color: primaryBlue),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: primaryPale,
        selectedColor: primaryBlue,
        labelStyle: const TextStyle(color: primaryBlue, fontWeight: FontWeight.w500),
        secondaryLabelStyle: const TextStyle(color: white, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        elevation: 8,
        selectedItemColor: primaryBlue,
        unselectedItemColor: neutral500,
        type: BottomNavigationBarType.fixed,
        backgroundColor: white,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        backgroundColor: white,
        surfaceTintColor: white,
        elevation: 8,
        shadowColor: neutral900.withValues(alpha: 0.1),
        indicatorColor: primaryPale,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: primaryBlue,
            );
          }
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: neutral500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: primaryBlue, size: 24);
          }
          return IconThemeData(color: neutral500, size: 24);
        }),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryBlue,
        foregroundColor: white,
        elevation: 4,
        shape: CircleBorder(),
      ),
      dividerTheme: DividerThemeData(
        color: neutral200,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: Colors.transparent,
        selectedTileColor: primaryPale,
        iconColor: neutral600,
        textColor: neutral900,
        titleTextStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: neutral900),
        subtitleTextStyle: TextStyle(fontSize: 13, color: neutral500),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: white,
        surfaceTintColor: white,
        elevation: 16,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: neutral900),
        contentTextStyle: TextStyle(fontSize: 16, color: neutral700),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: white,
        surfaceTintColor: white,
        elevation: 16,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        modalBackgroundColor: white,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.w400, color: neutral900, letterSpacing: -0.25),
        displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.w400, color: neutral900),
        displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.w400, color: neutral900, letterSpacing: 0.15),
        headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w600, color: neutral900, letterSpacing: 0),
        headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: neutral900, letterSpacing: 0),
        headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: neutral900, letterSpacing: 0),
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: neutral900, letterSpacing: 0),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: neutral900, letterSpacing: 0.15),
        titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: neutral900, letterSpacing: 0.1),
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: neutral900, letterSpacing: 0.5),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: neutral700, letterSpacing: 0.25),
        bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: neutral500, letterSpacing: 0.4),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: neutral900, letterSpacing: 0.1),
        labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: neutral700, letterSpacing: 0.5),
        labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: neutral500, letterSpacing: 0.5),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: primaryLighter,
        onPrimary: neutral900,
        primaryContainer: primaryBlue,
        onPrimaryContainer: primaryPale,
        secondary: secondaryTealLight,
        onSecondary: neutral900,
        secondaryContainer: secondaryTeal,
        onSecondaryContainer: secondaryTealPale,
        tertiary: accentPurpleLight,
        onTertiary: neutral900,
        tertiaryContainer: accentPurple,
        onTertiaryContainer: accentPurplePale,
        error: accentRedLight,
        onError: neutral900,
        errorContainer: accentRed,
        onErrorContainer: accentRedPale,
        surface: neutral900,
        onSurface: neutral50,
        surfaceContainerHighest: neutral800,
        onSurfaceVariant: neutral400,
        outline: neutral700,
        outlineVariant: neutral800,
        shadow: black,
        scrim: black,
        inverseSurface: neutral50,
        onInverseSurface: neutral900,
        inversePrimary: primaryBlue,
      ),
      scaffoldBackgroundColor: neutral900,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: neutral900,
        foregroundColor: white,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: white,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: neutral800, width: 1),
        ),
        color: neutral800,
        surfaceTintColor: neutral800,
        shadowColor: black.withValues(alpha: 0.2),
      ),
      // ... resto dos temas similares ao light mas adaptados para dark
    );
  }
}

// Extensões para facilitar uso de cores
extension AppColors on BuildContext {
  Color get primaryBlue => AppTheme.primaryBlue;
  Color get primaryLight => AppTheme.primaryLight;
  Color get primaryPale => AppTheme.primaryPale;
  Color get secondaryTeal => AppTheme.secondaryTeal;
  Color get secondaryTealLight => AppTheme.secondaryTealLight;
  Color get secondaryTealPale => AppTheme.secondaryTealPale;
  Color get accentOrange => AppTheme.accentOrange;
  Color get accentOrangeLight => AppTheme.accentOrangeLight;
  Color get accentOrangePale => AppTheme.accentOrangePale;
  Color get accentRed => AppTheme.accentRed;
  Color get accentRedLight => AppTheme.accentRedLight;
  Color get accentRedPale => AppTheme.accentRedPale;
  Color get accentPurple => AppTheme.accentPurple;
  Color get accentPurplePale => AppTheme.accentPurplePale;
  Color get neutral50 => AppTheme.neutral50;
  Color get neutral100 => AppTheme.neutral100;
  Color get neutral200 => AppTheme.neutral200;
  Color get neutral300 => AppTheme.neutral300;
  Color get neutral400 => AppTheme.neutral400;
  Color get neutral500 => AppTheme.neutral500;
  Color get neutral600 => AppTheme.neutral600;
  Color get neutral700 => AppTheme.neutral700;
  Color get neutral800 => AppTheme.neutral800;
  Color get neutral900 => AppTheme.neutral900;
}