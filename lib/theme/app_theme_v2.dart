import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'app_tokens.dart';

/// Tema Material 3 completo baseado em Design Tokens
/// Conforme WCAG 2.2 AA e heurísticas de usabilidade (Nielsen, Material 3)

class AppThemeV2 {
  // ========== CORES DA MARCA (Light) ==========
  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    // Primary - Azul principal
    primary: AppTokens.primary600,
    onPrimary: AppTokens.neutral0,
    primaryContainer: AppTokens.primary100,
    onPrimaryContainer: AppTokens.primary700,
    // Secondary - Verde para receitas/sucesso
    secondary: AppTokens.success600,
    onSecondary: AppTokens.neutral0,
    secondaryContainer: AppTokens.success100,
    onSecondaryContainer: AppTokens.success700,
    // Tertiary - Roxo para investimentos
    tertiary: AppTokens.info600,
    onTertiary: AppTokens.neutral0,
    tertiaryContainer: AppTokens.info100,
    onTertiaryContainer: AppTokens.info700,
    // Error - Vermelho para despesas/erros
    error: AppTokens.error600,
    onError: AppTokens.neutral0,
    errorContainer: AppTokens.error100,
    onErrorContainer: AppTokens.error700,
    // Surface
    surface: AppTokens.neutral0,
    onSurface: AppTokens.neutral900,
    surfaceContainerHighest: AppTokens.neutral100,
    onSurfaceVariant: AppTokens.neutral600,
    // Outline
    outline: AppTokens.neutral300,
    outlineVariant: AppTokens.neutral200,
    // Shadow/Scrim
    shadow: AppTokens.neutral900,
    scrim: AppTokens.neutral900,
    inverseSurface: AppTokens.neutral900,
    onInverseSurface: AppTokens.neutral0,
    inversePrimary: AppTokens.primary400,
  );

  // ========== CORES DA MARCA (Dark) ==========
  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppTokens.primary400,
    onPrimary: AppTokens.neutral900,
    primaryContainer: AppTokens.primary800,
    onPrimaryContainer: AppTokens.primary100,
    secondary: AppTokens.success400,
    onSecondary: AppTokens.neutral900,
    secondaryContainer: AppTokens.success800,
    onSecondaryContainer: AppTokens.success100,
    tertiary: AppTokens.info400,
    onTertiary: AppTokens.neutral900,
    tertiaryContainer: AppTokens.info800,
    onTertiaryContainer: AppTokens.info100,
    error: AppTokens.error400,
    onError: AppTokens.neutral900,
    errorContainer: AppTokens.error800,
    onErrorContainer: AppTokens.error100,
    surface: AppTokens.neutral900,
    onSurface: AppTokens.neutral50,
    surfaceContainerHighest: AppTokens.neutral800,
    onSurfaceVariant: AppTokens.neutral400,
    outline: AppTokens.neutral600,
    outlineVariant: AppTokens.neutral700,
    shadow: AppTokens.neutral0,
    scrim: AppTokens.neutral0,
    inverseSurface: AppTokens.neutral50,
    onInverseSurface: AppTokens.neutral900,
    inversePrimary: AppTokens.primary600,
  );

  // ========== TEMA LIGHT ==========
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _lightColorScheme,
      // Scaffold
      scaffoldBackgroundColor: AppTokens.neutral50,
      
      // AppBar
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: _lightColorScheme.primary,
        foregroundColor: _lightColorScheme.onPrimary,
        surfaceTintColor: _lightColorScheme.primary,
        titleTextStyle: AppTokens.headlineSmall.copyWith(
          color: _lightColorScheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
        toolbarTextStyle: AppTokens.titleMedium.copyWith(
          color: _lightColorScheme.onPrimary,
        ),
      ),

      // Card
      cardTheme: CardThemeData(
        elevation: 0,
        surfaceTintColor: _lightColorScheme.surface,
        color: _lightColorScheme.surface,
        shadowColor: _lightColorScheme.shadow.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusXl),
          side: BorderSide(
            color: _lightColorScheme.outlineVariant,
            width: AppTokens.borderWidthThin,
          ),
        ),
        margin: EdgeInsets.zero,
      ),

      // Botões - Hierarquia clara
      // 1. FilledButton = Ação primária (Preenchido)
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _lightColorScheme.primary,
          foregroundColor: _lightColorScheme.onPrimary,
          padding: EdgeInsets.symmetric(
            horizontal: AppTokens.space6,
            vertical: AppTokens.space4,
          ),
          minimumSize: Size(0, AppTokens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
          textStyle: AppTokens.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return _lightColorScheme.onPrimary.withValues(alpha: AppTokens.opacityPressed);
            }
            if (states.contains(WidgetState.hovered)) {
              return _lightColorScheme.onPrimary.withValues(alpha: AppTokens.opacityHover);
            }
            if (states.contains(WidgetState.focused)) {
              return _lightColorScheme.onPrimary.withValues(alpha: AppTokens.opacityFocus);
            }
            return null;
          }),
        ),
      ),

      // 2. FilledButton.tonal = Ação secundária de destaque
      // 3. OutlinedButton = Ação terciária/alternativa
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _lightColorScheme.primary,
          side: BorderSide(
            color: _lightColorScheme.primary,
            width: 1.5,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: AppTokens.space6,
            vertical: AppTokens.space4,
          ),
          minimumSize: Size(0, AppTokens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
          textStyle: AppTokens.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return _lightColorScheme.primary.withValues(alpha: AppTokens.opacityPressed);
            }
            if (states.contains(WidgetState.hovered)) {
              return _lightColorScheme.primary.withValues(alpha: AppTokens.opacityHover);
            }
            return null;
          }),
        ),
      ),

      // 4. TextButton = Ação de baixo destaque (links, cancelar)
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _lightColorScheme.primary,
          padding: EdgeInsets.symmetric(
            horizontal: AppTokens.space4,
            vertical: AppTokens.space3,
          ),
          minimumSize: Size(0, AppTokens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
          textStyle: AppTokens.labelLarge.copyWith(
            fontWeight: FontWeight.w500,
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return _lightColorScheme.primary.withValues(alpha: AppTokens.opacityPressed);
            }
            if (states.contains(WidgetState.hovered)) {
              return _lightColorScheme.primary.withValues(alpha: AppTokens.opacityHover);
            }
            return null;
          }),
        ),
      ),

      // 5. ElevatedButton = Ação com elevação (usa em FAB, etc)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _lightColorScheme.primary,
          foregroundColor: _lightColorScheme.onPrimary,
          elevation: 0,
          shadowColor: _lightColorScheme.shadow.withValues(alpha: 0.15),
          padding: EdgeInsets.symmetric(
            horizontal: AppTokens.space6,
            vertical: AppTokens.space4,
          ),
          minimumSize: Size(0, AppTokens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
          textStyle: AppTokens.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Input Fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _lightColorScheme.surfaceContainerHighest,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppTokens.space4,
          vertical: AppTokens.space4,
        ),
        // Bordas
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          borderSide: BorderSide(
            color: _lightColorScheme.outline,
            width: AppTokens.borderWidthThin,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          borderSide: BorderSide(
            color: _lightColorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          borderSide: BorderSide(
            color: _lightColorScheme.error,
            width: AppTokens.borderWidthThin,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          borderSide: BorderSide(
            color: _lightColorScheme.error,
            width: 2,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          borderSide: BorderSide(
            color: _lightColorScheme.outlineVariant,
            width: AppTokens.borderWidthThin,
          ),
        ),
        // Textos
        labelStyle: AppTokens.bodyMedium.copyWith(
          color: _lightColorScheme.onSurfaceVariant,
        ),
        hintStyle: AppTokens.bodyMedium.copyWith(
          color: _lightColorScheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
        floatingLabelStyle: AppTokens.labelMedium.copyWith(
          color: _lightColorScheme.primary,
        ),
        errorStyle: AppTokens.bodySmall.copyWith(
          color: _lightColorScheme.error,
        ),
        helperStyle: AppTokens.bodySmall.copyWith(
          color: _lightColorScheme.onSurfaceVariant,
        ),
        // Ícones
        prefixIconColor: _lightColorScheme.onSurfaceVariant,
        suffixIconColor: _lightColorScheme.onSurfaceVariant,
        // Alinhamento
        alignLabelWithHint: true,
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: _lightColorScheme.primaryContainer,
        selectedColor: _lightColorScheme.primary,
        disabledColor: _lightColorScheme.surfaceContainerHighest.withValues(
          alpha: AppTokens.opacityDisabled,
        ),
        labelStyle: AppTokens.labelMedium.copyWith(
          color: _lightColorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: AppTokens.labelMedium.copyWith(
          color: _lightColorScheme.onPrimary,
          fontWeight: FontWeight.w500,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: AppTokens.space3,
          vertical: AppTokens.space1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
        ),
        side: BorderSide.none,
        showCheckmark: false,
      ),

      // Bottom Navigation Bar
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        elevation: 8,
        selectedItemColor: _lightColorScheme.primary,
        unselectedItemColor: _lightColorScheme.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        backgroundColor: _lightColorScheme.surface,
        selectedLabelStyle: AppTokens.labelSmall.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTokens.labelSmall.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),

      // NavigationBar (Material 3)
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: _lightColorScheme.surface,
        surfaceTintColor: _lightColorScheme.surface,
        elevation: 8,
        shadowColor: _lightColorScheme.shadow.withValues(alpha: 0.1),
        indicatorColor: _lightColorScheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTokens.labelSmall.copyWith(
              fontWeight: FontWeight.w600,
              color: _lightColorScheme.primary,
            );
          }
          return AppTokens.labelSmall.copyWith(
            fontWeight: FontWeight.w500,
            color: _lightColorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: _lightColorScheme.primary,
              size: 24,
            );
          }
          return IconThemeData(
            color: _lightColorScheme.onSurfaceVariant,
            size: 24,
          );
        }),
      ),

      // FAB
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _lightColorScheme.primary,
        foregroundColor: _lightColorScheme.onPrimary,
        elevation: 6,
        focusElevation: 8,
        hoverElevation: 8,
        highlightElevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
        ),
        extendedPadding: EdgeInsets.symmetric(
          horizontal: AppTokens.space6,
          vertical: AppTokens.space3,
        ),
        extendedTextStyle: AppTokens.labelLarge.copyWith(
          fontWeight: FontWeight.w600,
        ),
        extendedIconLabelSpacing: AppTokens.space2,
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: _lightColorScheme.outlineVariant,
        thickness: 1,
        space: 1,
        indent: 0,
        endIndent: 0,
      ),

      // ListTile
      listTileTheme: ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppTokens.space4,
          vertical: AppTokens.space1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        tileColor: Colors.transparent,
        selectedTileColor: _lightColorScheme.primaryContainer,
        iconColor: _lightColorScheme.onSurfaceVariant,
        textColor: _lightColorScheme.onSurface,
        titleTextStyle: AppTokens.titleMedium.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        subtitleTextStyle: AppTokens.bodySmall.copyWith(
          color: _lightColorScheme.onSurfaceVariant,
        ),
        minLeadingWidth: AppTokens.minTouchTarget,
        minVerticalPadding: AppTokens.space2,
      ),

      // Dialog
      dialogTheme: DialogThemeData(
        backgroundColor: _lightColorScheme.surface,
        surfaceTintColor: _lightColorScheme.surface,
        elevation: 8,
        shadowColor: _lightColorScheme.shadow.withValues(alpha: 0.15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius2xl),
        ),
        titleTextStyle: AppTokens.headlineSmall.copyWith(
          color: _lightColorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: AppTokens.bodyMedium.copyWith(
          color: _lightColorScheme.onSurfaceVariant,
        ),
        actionsPadding: EdgeInsets.fromLTRB(
          AppTokens.space4,
          0,
          AppTokens.space4,
          AppTokens.space4,
        ),
      ),

      // Bottom Sheet
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: _lightColorScheme.surface,
        surfaceTintColor: _lightColorScheme.surface,
        elevation: 8,
        shadowColor: _lightColorScheme.shadow.withValues(alpha: 0.15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radius2xl),
          ),
        ),
        modalBackgroundColor: _lightColorScheme.surface,
        constraints: BoxConstraints(
          minHeight: AppTokens.minTouchTarget * 3,
        ),
      ),

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _lightColorScheme.inverseSurface,
        contentTextStyle: AppTokens.bodyMedium.copyWith(
          color: _lightColorScheme.onInverseSurface,
        ),
        actionTextColor: _lightColorScheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 6,
      ),

      // TabBar
      tabBarTheme: TabBarThemeData(
        labelColor: _lightColorScheme.primary,
        unselectedLabelColor: _lightColorScheme.onSurfaceVariant,
        indicatorColor: _lightColorScheme.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelStyle: AppTokens.labelLarge.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTokens.labelLarge.copyWith(
          fontWeight: FontWeight.w500,
        ),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return _lightColorScheme.primary.withValues(alpha: AppTokens.opacityPressed);
            }
          if (states.contains(WidgetState.hovered)) {
            return _lightColorScheme.primary.withValues(alpha: AppTokens.opacityHover);
          }
          return null;
        }),
      ),

      // Tooltip
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: _lightColorScheme.inverseSurface,
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          boxShadow: AppTokens.shadowLevel2,
        ),
        textStyle: AppTokens.bodySmall.copyWith(
          color: _lightColorScheme.onInverseSurface,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: AppTokens.space3,
          vertical: AppTokens.space2,
        ),
        verticalOffset: AppTokens.space2,
        preferBelow: true,
        waitDuration: Duration(milliseconds: 500),
        showDuration: Duration(seconds: 3),
      ),

      // TextTheme - Sistema tipográfico completo
      textTheme: TextTheme(
        displayLarge: AppTokens.displayLarge.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        displayMedium: AppTokens.displayMedium.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        displaySmall: AppTokens.displaySmall.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        headlineLarge: AppTokens.headlineLarge.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        headlineMedium: AppTokens.headlineMedium.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        headlineSmall: AppTokens.headlineSmall.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        titleLarge: AppTokens.titleLarge.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        titleMedium: AppTokens.titleMedium.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        titleSmall: AppTokens.titleSmall.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        bodyLarge: AppTokens.bodyLarge.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        bodyMedium: AppTokens.bodyMedium.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        bodySmall: AppTokens.bodySmall.copyWith(
          color: _lightColorScheme.onSurfaceVariant,
        ),
        labelLarge: AppTokens.labelLarge.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        labelMedium: AppTokens.labelMedium.copyWith(
          color: _lightColorScheme.onSurface,
        ),
        labelSmall: AppTokens.labelSmall.copyWith(
          color: _lightColorScheme.onSurfaceVariant,
        ),
      ),

      // Page Transitions - Transições suaves nativas
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeUpwardsPageTransitionsBuilder(),
        },
      ),

      // Visual Density - Confortável para toque
      visualDensity: VisualDensity.comfortable,

      // Focus - Importante para acessibilidade
      focusColor: _lightColorScheme.primary.withValues(alpha: AppTokens.opacityFocus),
      hoverColor: _lightColorScheme.primary.withValues(alpha: AppTokens.opacityHover),
      highlightColor: _lightColorScheme.primary.withValues(alpha: AppTokens.opacityPressed),
      splashColor: _lightColorScheme.primary.withValues(alpha: AppTokens.opacityPressed),
    );
  }

  // ========== TEMA DARK ==========
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _darkColorScheme,
      scaffoldBackgroundColor: _darkColorScheme.surface,
      
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: _darkColorScheme.surface,
        foregroundColor: _darkColorScheme.onSurface,
        surfaceTintColor: _darkColorScheme.surface,
        titleTextStyle: AppTokens.headlineSmall.copyWith(
          color: _darkColorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        toolbarTextStyle: AppTokens.titleMedium.copyWith(
          color: _darkColorScheme.onSurface,
        ),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        surfaceTintColor: _darkColorScheme.surface,
        color: _darkColorScheme.surfaceContainerHighest,
        shadowColor: _darkColorScheme.shadow.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusXl),
          side: BorderSide(
            color: _darkColorScheme.outline,
            width: AppTokens.borderWidthThin,
          ),
        ),
        margin: EdgeInsets.zero,
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _darkColorScheme.primary,
          foregroundColor: _darkColorScheme.onPrimary,
          padding: EdgeInsets.symmetric(
            horizontal: AppTokens.space6,
            vertical: AppTokens.space4,
          ),
          minimumSize: Size(0, AppTokens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
          textStyle: AppTokens.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return _darkColorScheme.onPrimary.withValues(alpha: AppTokens.opacityPressed);
            }
            if (states.contains(WidgetState.hovered)) {
              return _darkColorScheme.onPrimary.withValues(alpha: AppTokens.opacityHover);
            }
            if (states.contains(WidgetState.focused)) {
              return _darkColorScheme.onPrimary.withValues(alpha: AppTokens.opacityFocus);
            }
            return null;
          }),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _darkColorScheme.primary,
          side: BorderSide(
            color: _darkColorScheme.primary,
            width: 1.5,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: AppTokens.space6,
            vertical: AppTokens.space4,
          ),
          minimumSize: Size(0, AppTokens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
          textStyle: AppTokens.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return _darkColorScheme.primary.withValues(alpha: AppTokens.opacityPressed);
            }
            if (states.contains(WidgetState.hovered)) {
              return _darkColorScheme.primary.withValues(alpha: AppTokens.opacityHover);
            }
            return null;
          }),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _darkColorScheme.primary,
          padding: EdgeInsets.symmetric(
            horizontal: AppTokens.space4,
            vertical: AppTokens.space3,
          ),
          minimumSize: Size(0, AppTokens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
          textStyle: AppTokens.labelLarge.copyWith(
            fontWeight: FontWeight.w500,
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return _darkColorScheme.primary.withValues(alpha: AppTokens.opacityPressed);
            }
            if (states.contains(WidgetState.hovered)) {
              return _darkColorScheme.primary.withValues(alpha: AppTokens.opacityHover);
            }
            return null;
          }),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _darkColorScheme.primary,
          foregroundColor: _darkColorScheme.onPrimary,
          elevation: 0,
          shadowColor: _darkColorScheme.shadow.withValues(alpha: 0.2),
          padding: EdgeInsets.symmetric(
            horizontal: AppTokens.space6,
            vertical: AppTokens.space4,
          ),
          minimumSize: Size(0, AppTokens.minTouchTarget),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
          textStyle: AppTokens.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _darkColorScheme.surfaceContainerHighest,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppTokens.space4,
          vertical: AppTokens.space4,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          borderSide: BorderSide(
            color: _darkColorScheme.outline,
            width: AppTokens.borderWidthThin,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          borderSide: BorderSide(
            color: _darkColorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          borderSide: BorderSide(
            color: _darkColorScheme.error,
            width: AppTokens.borderWidthThin,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          borderSide: BorderSide(
            color: _darkColorScheme.error,
            width: 2,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          borderSide: BorderSide(
            color: _darkColorScheme.outlineVariant,
            width: AppTokens.borderWidthThin,
          ),
        ),
        labelStyle: AppTokens.bodyMedium.copyWith(
          color: _darkColorScheme.onSurfaceVariant,
        ),
        hintStyle: AppTokens.bodyMedium.copyWith(
          color: _darkColorScheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
        floatingLabelStyle: AppTokens.labelMedium.copyWith(
          color: _darkColorScheme.primary,
        ),
        errorStyle: AppTokens.bodySmall.copyWith(
          color: _darkColorScheme.error,
        ),
        helperStyle: AppTokens.bodySmall.copyWith(
          color: _darkColorScheme.onSurfaceVariant,
        ),
        prefixIconColor: _darkColorScheme.onSurfaceVariant,
        suffixIconColor: _darkColorScheme.onSurfaceVariant,
        alignLabelWithHint: true,
      ),

      chipTheme: ChipThemeData(
        backgroundColor: _darkColorScheme.surfaceContainerHighest,
        selectedColor: _darkColorScheme.primary,
        disabledColor: _darkColorScheme.surfaceContainerHighest.withValues(
          alpha: AppTokens.opacityDisabled,
        ),
        labelStyle: AppTokens.labelMedium.copyWith(
          color: _darkColorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: AppTokens.labelMedium.copyWith(
          color: _darkColorScheme.onPrimary,
          fontWeight: FontWeight.w500,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: AppTokens.space3,
          vertical: AppTokens.space1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
        ),
        side: BorderSide.none,
        showCheckmark: false,
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        elevation: 8,
        selectedItemColor: _darkColorScheme.primary,
        unselectedItemColor: _darkColorScheme.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        backgroundColor: _darkColorScheme.surface,
        selectedLabelStyle: AppTokens.labelSmall.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTokens.labelSmall.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: _darkColorScheme.surface,
        surfaceTintColor: _darkColorScheme.surface,
        elevation: 8,
        shadowColor: _darkColorScheme.shadow.withValues(alpha: 0.2),
        indicatorColor: _darkColorScheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTokens.labelSmall.copyWith(
              fontWeight: FontWeight.w600,
              color: _darkColorScheme.primary,
            );
          }
          return AppTokens.labelSmall.copyWith(
            fontWeight: FontWeight.w500,
            color: _darkColorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: _darkColorScheme.primary,
              size: 24,
            );
          }
          return IconThemeData(
            color: _darkColorScheme.onSurfaceVariant,
            size: 24,
          );
        }),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _darkColorScheme.primary,
        foregroundColor: _darkColorScheme.onPrimary,
        elevation: 6,
        focusElevation: 8,
        hoverElevation: 8,
        highlightElevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusFull),
        ),
        extendedPadding: EdgeInsets.symmetric(
          horizontal: AppTokens.space6,
          vertical: AppTokens.space3,
        ),
        extendedTextStyle: AppTokens.labelLarge.copyWith(
          fontWeight: FontWeight.w600,
        ),
        extendedIconLabelSpacing: AppTokens.space2,
      ),

      dividerTheme: DividerThemeData(
        color: _darkColorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      listTileTheme: ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppTokens.space4,
          vertical: AppTokens.space1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        tileColor: Colors.transparent,
        selectedTileColor: _darkColorScheme.primaryContainer,
        iconColor: _darkColorScheme.onSurfaceVariant,
        textColor: _darkColorScheme.onSurface,
        titleTextStyle: AppTokens.titleMedium.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        subtitleTextStyle: AppTokens.bodySmall.copyWith(
          color: _darkColorScheme.onSurfaceVariant,
        ),
        minLeadingWidth: AppTokens.minTouchTarget,
        minVerticalPadding: AppTokens.space2,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: _darkColorScheme.surface,
        surfaceTintColor: _darkColorScheme.surface,
        elevation: 8,
        shadowColor: _darkColorScheme.shadow.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius2xl),
        ),
        titleTextStyle: AppTokens.headlineSmall.copyWith(
          color: _darkColorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: AppTokens.bodyMedium.copyWith(
          color: _darkColorScheme.onSurfaceVariant,
        ),
        actionsPadding: EdgeInsets.fromLTRB(
          AppTokens.space4,
          0,
          AppTokens.space4,
          AppTokens.space4,
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: _darkColorScheme.surface,
        surfaceTintColor: _darkColorScheme.surface,
        elevation: 8,
        shadowColor: _darkColorScheme.shadow.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radius2xl),
          ),
        ),
        modalBackgroundColor: _darkColorScheme.surface,
        constraints: BoxConstraints(
          minHeight: AppTokens.minTouchTarget * 3,
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: _darkColorScheme.inverseSurface,
        contentTextStyle: AppTokens.bodyMedium.copyWith(
          color: _darkColorScheme.onInverseSurface,
        ),
        actionTextColor: _darkColorScheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 6,
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: _darkColorScheme.primary,
        unselectedLabelColor: _darkColorScheme.onSurfaceVariant,
        indicatorColor: _darkColorScheme.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelStyle: AppTokens.labelLarge.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTokens.labelLarge.copyWith(
          fontWeight: FontWeight.w500,
        ),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return _darkColorScheme.primary.withValues(alpha: AppTokens.opacityPressed);
          }
          if (states.contains(WidgetState.hovered)) {
            return _darkColorScheme.primary.withValues(alpha: AppTokens.opacityHover);
          }
          return null;
        }),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: _darkColorScheme.inverseSurface,
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          boxShadow: AppTokens.shadowLevel2,
        ),
        textStyle: AppTokens.bodySmall.copyWith(
          color: _darkColorScheme.onInverseSurface,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: AppTokens.space3,
          vertical: AppTokens.space2,
        ),
        verticalOffset: AppTokens.space2,
        preferBelow: true,
        waitDuration: Duration(milliseconds: 500),
        showDuration: Duration(seconds: 3),
      ),

      textTheme: TextTheme(
        displayLarge: AppTokens.displayLarge.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        displayMedium: AppTokens.displayMedium.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        displaySmall: AppTokens.displaySmall.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        headlineLarge: AppTokens.headlineLarge.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        headlineMedium: AppTokens.headlineMedium.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        headlineSmall: AppTokens.headlineSmall.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        titleLarge: AppTokens.titleLarge.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        titleMedium: AppTokens.titleMedium.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        titleSmall: AppTokens.titleSmall.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        bodyLarge: AppTokens.bodyLarge.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        bodyMedium: AppTokens.bodyMedium.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        bodySmall: AppTokens.bodySmall.copyWith(
          color: _darkColorScheme.onSurfaceVariant,
        ),
        labelLarge: AppTokens.labelLarge.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        labelMedium: AppTokens.labelMedium.copyWith(
          color: _darkColorScheme.onSurface,
        ),
        labelSmall: AppTokens.labelSmall.copyWith(
          color: _darkColorScheme.onSurfaceVariant,
        ),
      ),

      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeUpwardsPageTransitionsBuilder(),
        },
      ),

      visualDensity: VisualDensity.comfortable,
      focusColor: _darkColorScheme.primary.withValues(alpha: AppTokens.opacityFocus),
      hoverColor: _darkColorScheme.primary.withValues(alpha: AppTokens.opacityHover),
      highlightColor: _darkColorScheme.primary.withValues(alpha: AppTokens.opacityPressed),
      splashColor: _darkColorScheme.primary.withValues(alpha: AppTokens.opacityPressed),
    );
  }
}