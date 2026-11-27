import 'package:flutter/material.dart';

/// Design Tokens centralizados - Base para ThemeData e uso direto
/// Segue escala 4px (space-1 = 4px) e princípios WCAG 2.2 AA

class AppTokens {
  // ========== CORES PRIMÁRIAS (Azul Moderno) ==========
  static const Color primary50 = Color(0xFFEFF6FF);
  static const Color primary100 = Color(0xFFDBEAFE);
  static const Color primary200 = Color(0xFFBFDBFE);
  static const Color primary300 = Color(0xFF93C5FD);
  static const Color primary400 = Color(0xFF60A5FA);
  static const Color primary500 = Color(0xFF3B82F6);  // Principal
  static const Color primary600 = Color(0xFF2563EB);
  static const Color primary700 = Color(0xFF1D4ED8);
  static const Color primary800 = Color(0xFF1E40AF);
  static const Color primary900 = Color(0xFF1E3A8A);
  static const Color primary950 = Color(0xFF172554);

  // ========== SEMÂNTICAS (Status) ==========
  // Success - Verde para receitas, confirmações
  static const Color success50 = Color(0xFFF0FDF4);
  static const Color success100 = Color(0xFFDCFCE7);
  static const Color success200 = Color(0xFFBBF7D0);
  static const Color success300 = Color(0xFF86EFAC);
  static const Color success400 = Color(0xFF4ADE80);
  static const Color success500 = Color(0xFF22C55E);
  static const Color success600 = Color(0xFF16A34A);
  static const Color success700 = Color(0xFF15803D);
  static const Color success800 = Color(0xFF166534);
  static const Color success900 = Color(0xFF14532D);

  // Warning - Laranja/Amarelo para alertas, meta
  static const Color warning50 = Color(0xFFFFFBE6);
  static const Color warning100 = Color(0xFFFEF3C7);
  static const Color warning200 = Color(0xFFFDE68A);
  static const Color warning300 = Color(0xFFFCD34D);
  static const Color warning400 = Color(0xFFFBBF24);
  static const Color warning500 = Color(0xFFF59E0B);
  static const Color warning600 = Color(0xFFD97706);
  static const Color warning700 = Color(0xFFB45309);
  static const Color warning800 = Color(0xFF92400E);
  static const Color warning900 = Color(0xFF78350F);

  // Error - Vermelho para despesas, erros, excedente
  static const Color error50 = Color(0xFFFEF2F2);
  static const Color error100 = Color(0xFFFEE2E2);
  static const Color error200 = Color(0xFFFECDD3);
  static const Color error300 = Color(0xFFFCA5A5);
  static const Color error400 = Color(0xFFF87171);
  static const Color error500 = Color(0xFFEF4444);
  static const Color error600 = Color(0xFFDC2626);
  static const Color error700 = Color(0xFFB91C1C);
  static const Color error800 = Color(0xFF991B1B);
  static const Color error900 = Color(0xFF7F1D1D);

  // Info - Roxo para investimentos
  static const Color info50 = Color(0xFFFAF5FF);
  static const Color info100 = Color(0xFFF5F3FF);
  static const Color info200 = Color(0xFFE9D5FF);
  static const Color info300 = Color(0xFFD8B4FE);
  static const Color info400 = Color(0xFFC084FC);
  static const Color info500 = Color(0xFFA855F7);
  static const Color info600 = Color(0xFF9333EA);
  static const Color info700 = Color(0xFF7C3AED);
  static const Color info800 = Color(0xFF6B21A8);
  static const Color info900 = Color(0xFF581C87);

  // ========== NEUTROS ==========
  static const Color neutral0 = Color(0xFFFFFFFF);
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
  static const Color neutral950 = Color(0xFF020617);

  // ========== ESPAÇAMENTO (Escala 4px) ==========
  static const double space0 = 0;
  static const double space1 = 4;   // 4px
  static const double space2 = 8;   // 8px
  static const double space3 = 12;  // 12px
  static const double space4 = 16;  // 16px
  static const double space5 = 20;  // 20px
  static const double space6 = 24;  // 24px
  static const double space8 = 32;  // 32px
  static const double space10 = 40; // 40px
  static const double space12 = 48; // 48px
  static const double space16 = 64; // 64px

  // ========== BORDER RADIUS ==========
  static const double radiusNone = 0;
  static const double radiusSm = 4;
  static const double radiusMd = 8;
  static const double radiusLg = 12;
  static const double radiusXl = 16;
  static const double radius2xl = 24;
  static const double radiusFull = 9999;

  // ========== BORDAS ==========
  static const double borderWidthThin = 1;
  static const double borderWidthThick = 2;

  // ========== SOMBRAS (Elevação Material 3) ==========
  static const List<BoxShadow> shadowLevel0 = [];
  static const List<BoxShadow> shadowLevel1 = [
    BoxShadow(
      color: Color(0x0D000000), // 5% opacity
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];
  static const List<BoxShadow> shadowLevel2 = [
    BoxShadow(
      color: Color(0x14000000), // 8% opacity
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
    BoxShadow(
      color: Color(0x0D000000),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];
  static const List<BoxShadow> shadowLevel3 = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x0D000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];
  static const List<BoxShadow> shadowLevel4 = [
    BoxShadow(
      color: Color(0x1A000000), // 10% opacity
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  // ========== TIPOGRAFIA ==========
  static const String fontFamily = 'Inter'; // Será fallback para system fonts
  
  // Display
  static const TextStyle displayLarge = TextStyle(
    fontSize: 57, fontWeight: FontWeight.w400, letterSpacing: -0.25, height: 1.12);
  static const TextStyle displayMedium = TextStyle(
    fontSize: 45, fontWeight: FontWeight.w400, letterSpacing: 0, height: 1.16);
  static const TextStyle displaySmall = TextStyle(
    fontSize: 36, fontWeight: FontWeight.w400, letterSpacing: 0, height: 1.22);

  // Headline
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 32, fontWeight: FontWeight.w600, letterSpacing: 0, height: 1.25);
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: 0, height: 1.29);
  static const TextStyle headlineSmall = TextStyle(
    fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: 0, height: 1.33);

  // Title
  static const TextStyle titleLarge = TextStyle(
    fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: 0, height: 1.27);
  static const TextStyle titleMedium = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15, height: 1.50);
  static const TextStyle titleSmall = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1, height: 1.43);

  // Body
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.5, height: 1.50);
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25, height: 1.43);
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.4, height: 1.33);

  // Label
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1, height: 1.43);
  static const TextStyle labelMedium = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5, height: 1.33);
  static const TextStyle labelSmall = TextStyle(
    fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5, height: 1.45);

  // ========== ANIMAÇÃO ==========
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 250);
  static const Duration durationSlow = Duration(milliseconds: 350);
  static const Duration durationPage = Duration(milliseconds: 400);
  
  static const Curve curveEaseOut = Curves.easeOutCubic;
  static const Curve curveEaseIn = Curves.easeInCubic;
  static const Curve curveEaseInOut = Curves.easeInOutCubic;
  static const Curve curveStandard = Curves.easeInOutCubic;
  static const Curve curveEmphasized = Curves.easeOutCubic;
  static const Curve curveDecelerated = Curves.decelerate;

  // ========== BREAKPOINTS (para responsive) ==========
  static const double bpMobile = 0;
  static const double bpTablet = 600;
  static const double bpDesktop = 1024;
  static const double bpWide = 1440;

  // ========== TOQUE TARGETS (Acessibilidade) ==========
  static const double minTouchTarget = 48; // Material 3: 48x48dp
  static const double minTouchTargetSmall = 44; // iOS: 44x44pt

  // ========== OPACIDADES ==========
  static const double opacityDisabled = 0.38;
  static const double opacityHover = 0.08;
  static const double opacityFocus = 0.12;
  static const double opacityPressed = 0.16;
  static const double opacityDragged = 0.24;

  // ========== Z-INDEX (Camadas) ==========
  static const int zLevel0 = 0;   // Base
  static const int zLevel1 = 10;  // Dropdown, tooltip
  static const int zLevel2 = 100; // Modal bottom sheet
  static const int zLevel3 = 1000; // Modal dialog
  static const int zLevel4 = 2000; // Toast, snackbar
}

/// Extensão para acesso rápido aos tokens no BuildContext
extension AppTokensContext on BuildContext {
  // Cores Primárias
  Color get primary50 => AppTokens.primary50;
  Color get primary100 => AppTokens.primary100;
  Color get primary200 => AppTokens.primary200;
  Color get primary300 => AppTokens.primary300;
  Color get primary400 => AppTokens.primary400;
  Color get primary500 => AppTokens.primary500;
  Color get primary600 => AppTokens.primary600;
  Color get primary700 => AppTokens.primary700;
  Color get primary800 => AppTokens.primary800;
  Color get primary900 => AppTokens.primary900;

  // Semânticas
  Color get success50 => AppTokens.success50;
  Color get success100 => AppTokens.success100;
  Color get success200 => AppTokens.success200;
  Color get success300 => AppTokens.success300;
  Color get success400 => AppTokens.success400;
  Color get success500 => AppTokens.success500;
  Color get success600 => AppTokens.success600;
  Color get success700 => AppTokens.success700;
  Color get success800 => AppTokens.success800;
  Color get success900 => AppTokens.success900;

  Color get warning50 => AppTokens.warning50;
  Color get warning100 => AppTokens.warning100;
  Color get warning200 => AppTokens.warning200;
  Color get warning300 => AppTokens.warning300;
  Color get warning400 => AppTokens.warning400;
  Color get warning500 => AppTokens.warning500;
  Color get warning600 => AppTokens.warning600;
  Color get warning700 => AppTokens.warning700;
  Color get warning800 => AppTokens.warning800;
  Color get warning900 => AppTokens.warning900;

  Color get error50 => AppTokens.error50;
  Color get error100 => AppTokens.error100;
  Color get error200 => AppTokens.error200;
  Color get error300 => AppTokens.error300;
  Color get error400 => AppTokens.error400;
  Color get error500 => AppTokens.error500;
  Color get error600 => AppTokens.error600;
  Color get error700 => AppTokens.error700;
  Color get error800 => AppTokens.error800;
  Color get error900 => AppTokens.error900;

  Color get info50 => AppTokens.info50;
  Color get info100 => AppTokens.info100;
  Color get info200 => AppTokens.info200;
  Color get info300 => AppTokens.info300;
  Color get info400 => AppTokens.info400;
  Color get info500 => AppTokens.info500;
  Color get info600 => AppTokens.info600;
  Color get info700 => AppTokens.info700;
  Color get info800 => AppTokens.info800;
  Color get info900 => AppTokens.info900;

  // Neutros
  Color get neutral0 => AppTokens.neutral0;
  Color get neutral50 => AppTokens.neutral50;
  Color get neutral100 => AppTokens.neutral100;
  Color get neutral200 => AppTokens.neutral200;
  Color get neutral300 => AppTokens.neutral300;
  Color get neutral400 => AppTokens.neutral400;
  Color get neutral500 => AppTokens.neutral500;
  Color get neutral600 => AppTokens.neutral600;
  Color get neutral700 => AppTokens.neutral700;
  Color get neutral800 => AppTokens.neutral800;
  Color get neutral900 => AppTokens.neutral900;

  // Espaçamento
  double get sp1 => AppTokens.space1;
  double get sp2 => AppTokens.space2;
  double get sp3 => AppTokens.space3;
  double get sp4 => AppTokens.space4;
  double get sp5 => AppTokens.space5;
  double get sp6 => AppTokens.space6;
  double get sp8 => AppTokens.space8;
  double get sp10 => AppTokens.space10;
  double get sp12 => AppTokens.space12;

  // Border Radius
  double get rSm => AppTokens.radiusSm;
  double get rMd => AppTokens.radiusMd;
  double get rLg => AppTokens.radiusLg;
  double get rXl => AppTokens.radiusXl;
  double get r2xl => AppTokens.radius2xl;
  double get rFull => AppTokens.radiusFull;

  // Sombras
  List<BoxShadow> get shadow1 => AppTokens.shadowLevel1;
  List<BoxShadow> get shadow2 => AppTokens.shadowLevel2;
  List<BoxShadow> get shadow3 => AppTokens.shadowLevel3;
  List<BoxShadow> get shadow4 => AppTokens.shadowLevel4;

  // Tipografia
  TextStyle get displayLarge => AppTokens.displayLarge;
  TextStyle get displayMedium => AppTokens.displayMedium;
  TextStyle get displaySmall => AppTokens.displaySmall;
  TextStyle get headlineLarge => AppTokens.headlineLarge;
  TextStyle get headlineMedium => AppTokens.headlineMedium;
  TextStyle get headlineSmall => AppTokens.headlineSmall;
  TextStyle get titleLarge => AppTokens.titleLarge;
  TextStyle get titleMedium => AppTokens.titleMedium;
  TextStyle get titleSmall => AppTokens.titleSmall;
  TextStyle get bodyLarge => AppTokens.bodyLarge;
  TextStyle get bodyMedium => AppTokens.bodyMedium;
  TextStyle get bodySmall => AppTokens.bodySmall;
  TextStyle get labelLarge => AppTokens.labelLarge;
  TextStyle get labelMedium => AppTokens.labelMedium;
  TextStyle get labelSmall => AppTokens.labelSmall;

  // Animação
  Duration get durFast => AppTokens.durationFast;
  Duration get durNormal => AppTokens.durationNormal;
  Duration get durSlow => AppTokens.durationSlow;
  Duration get durPage => AppTokens.durationPage;
  Curve get curveStandard => AppTokens.curveStandard;
  Curve get curveEmphasized => AppTokens.curveEmphasized;

  // Breakpoints
  double get bpTablet => AppTokens.bpTablet;
  double get bpDesktop => AppTokens.bpDesktop;

  // Touch targets
  double get minTouchTarget => AppTokens.minTouchTarget;
}