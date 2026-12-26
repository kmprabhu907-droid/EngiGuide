import 'package:flutter/material.dart';

/// ENGIGUIDE DESIGN SYSTEM 2.0
/// Semantic design tokens for colors, typography, spacing, radius, shadows, and motion.

class EGColors {
  // Brand Core Tokens
  static const Color primary = Color(0xFF2563EB); // Royal Blue 600
  static const Color primaryContainer = Color(0xFFDBEAFE); // Blue 100
  static const Color secondary = Color(0xFF06B6D4); // Electric Cyan
  static const Color tertiary = Color(0xFF8B5CF6); // Modern Violet
  static const Color accentAmber = Color(0xFFF59E0B); // Amber / Gold

  // Semantic Status Colors
  static const Color success = Color(0xFF10B981); // Emerald Green
  static const Color warning = Color(0xFFF97316); // Orange
  static const Color error = Color(0xFFEF4444); // Coral Red
  static const Color info = Color(0xFF3B82F6); // Info Blue

  // Light Theme Tokens (Warm ivory, deep forest & lime editorial palette)
  static const Color lightBg = Color(0xFFF8F6EF); // Warm ivory canvas
  static const Color lightSurface = Colors.white;
  static const Color lightSurfaceVariant = Color(0xFFF0EDE2); // Warm parchment tint
  static const Color lightBorder = Color(0xFFE4DFD1); // Warm hairline border
  static const Color lightTextPrimary = Color(0xFF131A18); // Deep ink
  static const Color lightTextSecondary = Color(0xFF535E59); // Muted slate-ink

  // Dark Theme Tokens (Deep Forest-Charcoal)
  static const Color darkBg = Color(0xFF0B1412); // Deep forest-charcoal
  static const Color darkSurface = Color(0xFF121E1B); // Pine-slate surface
  static const Color darkSurfaceVariant = Color(0xFF192824); // Subtle variant
  static const Color darkBorder = Color(0xFF273934); // Pine hairline border
  static const Color darkTextPrimary = Color(0xFFF4F1E8); // Warm ivory ink
  static const Color darkTextSecondary = Color(0xFFA7B5AF); // Muted sage ink
}

/// Editorial serif + readable sans-serif typography helpers.
class EGTypography {
  static const List<String> serifFallback = [
    'Georgia',
    'Noto Serif',
    'Times New Roman',
    'serif',
  ];

  static TextStyle serif({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w700,
    double? letterSpacing,
    double? height,
    Color? color,
    List<FontFeature>? fontFeatures,
  }) {
    return TextStyle(
      fontFamily: 'Georgia',
      fontFamilyFallback: serifFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
      color: color,
      fontFeatures: fontFeatures,
    );
  }
}

/// Adaptive brand palette for the Today workspace and top-level hubs.
/// Light mode pairs warm ivory (#F8F6EF), deep forest (#103C33), and lime (#DDF396).
class EngiPalette {
  final bool isDark;
  final Color background;
  final Color surface;
  final Color surfaceSubtle;
  final Color border;
  final Color ink;
  final Color inkMuted;
  final Color forest;
  final Color forestElevated;
  final Color forestBorder;
  final Color onForest;
  final Color onForestMuted;
  final Color lime;
  final Color onLime;
  final Color emerald;
  final Color emeraldOnForest;
  final Color emeraldSoft;
  final Color onEmeraldSoft;
  final Color amber;
  final Color amberOnForest;
  final Color amberSoft;
  final Color crimson;
  final Color crimsonSoft;

  const EngiPalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.surfaceSubtle,
    required this.border,
    required this.ink,
    required this.inkMuted,
    required this.forest,
    required this.forestElevated,
    required this.forestBorder,
    required this.onForest,
    required this.onForestMuted,
    required this.lime,
    required this.onLime,
    required this.emerald,
    required this.emeraldOnForest,
    required this.emeraldSoft,
    required this.onEmeraldSoft,
    required this.amber,
    required this.amberOnForest,
    required this.amberSoft,
    required this.crimson,
    required this.crimsonSoft,
  });

  static const light = EngiPalette(
    isDark: false,
    background: Color(0xFFF8F6EF),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF0EDE2),
    border: Color(0xFFE4DFD1),
    ink: Color(0xFF131A18),
    inkMuted: Color(0xFF535E59),
    forest: Color(0xFF103C33),
    forestElevated: Color(0xFF174C41),
    forestBorder: Color(0xFF286054),
    onForest: Color(0xFFF8F6EF),
    onForestMuted: Color(0xFFC3D6D0),
    lime: Color(0xFFDDF396),
    onLime: Color(0xFF103C33),
    emerald: Color(0xFF0E7A5F),
    emeraldOnForest: Color(0xFFDDF396),
    emeraldSoft: Color(0xFFE7F5B8),
    onEmeraldSoft: Color(0xFF103C33),
    amber: Color(0xFFB45309),
    amberOnForest: Color(0xFFFCD34D),
    amberSoft: Color(0xFFFEF3C7),
    crimson: Color(0xFFB91C1C),
    crimsonSoft: Color(0xFFFEE2E2),
  );

  static const dark = EngiPalette(
    isDark: true,
    background: Color(0xFF0B1412),
    surface: Color(0xFF121E1B),
    surfaceSubtle: Color(0xFF192824),
    border: Color(0xFF273934),
    ink: Color(0xFFF4F1E8),
    inkMuted: Color(0xFFA7B5AF),
    forest: Color(0xFF103C33),
    forestElevated: Color(0xFF164A3F),
    forestBorder: Color(0xFF2A6659),
    onForest: Color(0xFFF8F6EF),
    onForestMuted: Color(0xFFBAD0C9),
    lime: Color(0xFFDDF396),
    onLime: Color(0xFF103C33),
    emerald: Color(0xFF34D399),
    emeraldOnForest: Color(0xFFDDF396),
    emeraldSoft: Color(0xFF18382F),
    onEmeraldSoft: Color(0xFFDDF396),
    amber: Color(0xFFFBBF24),
    amberOnForest: Color(0xFFFCD34D),
    amberSoft: Color(0xFF362812),
    crimson: Color(0xFFF87171),
    crimsonSoft: Color(0xFF3B1818),
  );

  static EngiPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

class EGSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
}

class EGRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double button = 12.0;
  static const double card = 16.0;
  static const double xl = 24.0;
  static const double pill = 999.0;
}

class EGShadows {
  static List<BoxShadow> subtle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark ? Colors.black.withValues(alpha: 0.4) : Colors.black.withValues(alpha: 0.04),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ];
  }

  static List<BoxShadow> medium(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark ? Colors.black.withValues(alpha: 0.55) : Colors.black.withValues(alpha: 0.08),
        blurRadius: 20,
        offset: const Offset(0, 6),
      ),
    ];
  }
}

class EGMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Curve curveStandard = Curves.easeInOutCubic;
  static const Curve curveSpring = Curves.easeOutBack;
}

// Backward Compatibility aliases
class AppColors {
  static const Color primaryBlue = EGColors.primary;
  static const Color primaryNavy = Color(0xFF0F172A);
  static const Color accentCyan = EGColors.secondary;
  static const Color accentAmber = EGColors.accentAmber;
  static const Color accentViolet = EGColors.tertiary;
  static const Color successGreen = EGColors.success;
  static const Color dangerRed = EGColors.error;
  static const Color warningOrange = EGColors.warning;
  static const Color statusSuccess = EGColors.success;
  static const Color lightBackground = EGColors.lightBg;
  static const Color lightBg = EGColors.lightBg;
  static const Color lightSurface = EGColors.lightSurface;
  static const Color lightSurfaceBorder = EGColors.lightBorder;
  static const Color lightTextPrimary = EGColors.lightTextPrimary;
  static const Color lightTextSecondary = EGColors.lightTextSecondary;

  static const Color darkBg = EGColors.darkBg;
  static const Color darkSurface = EGColors.darkSurface;
  static const Color darkSurfaceVariant = EGColors.darkSurfaceVariant;
  static const Color darkSurfaceBorder = EGColors.darkBorder;
  static const Color darkTextPrimary = EGColors.darkTextPrimary;
  static const Color darkTextSecondary = EGColors.darkTextSecondary;
  static const Color accentTeal = Color(0xFF0D9488);
  static const Color lightBorder = EGColors.lightBorder;
  static const Color darkBorder = EGColors.darkBorder;
  static const Color darkDivider = Color(0xFF334155);
  static const Color lightDivider = Color(0xFFE2E8F0);
}

class AppSpacing {
  static const double xs = EGSpacing.xs;
  static const double sm = EGSpacing.sm;
  static const double md = EGSpacing.md;
  static const double lg = EGSpacing.lg;
  static const double xl = EGSpacing.xl;
  static const double xxl = EGSpacing.xxl;
}

class AppRadius {
  static const double sm = EGRadius.sm;
  static const double md = EGRadius.md;
  static const double button = EGRadius.button;
  static const double input = EGRadius.md;
  static const double card = EGRadius.card;
  static const double lg = EGRadius.card;
  static const double xl = EGRadius.xl;
  static const double pill = EGRadius.pill;
}

class AppShadows {
  static List<BoxShadow> subtle(BuildContext context) => EGShadows.subtle(context);
  static List<BoxShadow> medium(BuildContext context) => EGShadows.medium(context);
}

class AppAnimations {
  static const Duration fast = EGMotion.fast;
  static const Duration normal = EGMotion.normal;
  static const Duration slow = EGMotion.slow;
  static const Curve curveStandard = EGMotion.curveStandard;
}

class AppTheme {
  static const Color primaryBlue = EGColors.primary;
  static const Color accentCyan = EGColors.secondary;
  static const Color accentAmber = EGColors.accentAmber;
  static const Color successGreen = EGColors.success;
  static const Color dangerRed = EGColors.error;

  static ThemeData get lightTheme {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF103C33),
      brightness: Brightness.light,
      primary: const Color(0xFF103C33),
      onPrimary: const Color(0xFFF8F6EF),
      primaryContainer: const Color(0xFFDDF396),
      onPrimaryContainer: const Color(0xFF103C33),
      secondary: const Color(0xFF0E7A5F),
      tertiary: const Color(0xFFB45309),
      surface: EGColors.lightSurface,
      onSurface: EGColors.lightTextPrimary,
      onSurfaceVariant: EGColors.lightTextSecondary,
      outline: EGColors.lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: EGColors.lightBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: EGColors.lightBg,
        foregroundColor: EGColors.lightTextPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Georgia',
          fontFamilyFallback: EGTypography.serifFallback,
          fontSize: 21,
          fontWeight: FontWeight.bold,
          color: EGColors.lightTextPrimary,
          letterSpacing: -0.3,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: EGColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFFDDF396),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? const Color(0xFF103C33) : EGColors.lightTextSecondary,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? const Color(0xFF103C33) : EGColors.lightTextSecondary,
          );
        }),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: EGColors.lightSurface,
        indicatorColor: Color(0xFFDDF396),
        selectedIconTheme: IconThemeData(color: Color(0xFF103C33), size: 24),
        unselectedIconTheme: IconThemeData(color: EGColors.lightTextSecondary, size: 22),
        selectedLabelTextStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFF103C33),
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: EGColors.lightTextSecondary,
        ),
      ),
      cardTheme: CardThemeData(
        color: EGColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EGRadius.card),
          side: const BorderSide(color: EGColors.lightBorder, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF103C33),
          foregroundColor: const Color(0xFFF8F6EF),
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: EGSpacing.xl, vertical: EGSpacing.md),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(EGRadius.button),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: EGColors.lightSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: EGSpacing.lg, vertical: EGSpacing.md + 2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EGRadius.button),
          borderSide: const BorderSide(color: EGColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EGRadius.button),
          borderSide: const BorderSide(color: EGColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EGRadius.button),
          borderSide: const BorderSide(color: Color(0xFF103C33), width: 2),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFDDF396),
      brightness: Brightness.dark,
      primary: const Color(0xFFDDF396),
      onPrimary: const Color(0xFF103C33),
      primaryContainer: const Color(0xFF164A3F),
      onPrimaryContainer: const Color(0xFFDDF396),
      secondary: const Color(0xFF34D399),
      tertiary: const Color(0xFFFBBF24),
      surface: EGColors.darkSurface,
      onSurface: EGColors.darkTextPrimary,
      onSurfaceVariant: EGColors.darkTextSecondary,
      outline: EGColors.darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: EGColors.darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: EGColors.darkBg,
        foregroundColor: EGColors.darkTextPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Georgia',
          fontFamilyFallback: EGTypography.serifFallback,
          fontSize: 21,
          fontWeight: FontWeight.bold,
          color: EGColors.darkTextPrimary,
          letterSpacing: -0.3,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: EGColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFF164A3F),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? const Color(0xFFDDF396) : EGColors.darkTextSecondary,
            size: 22,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? const Color(0xFFDDF396) : EGColors.darkTextSecondary,
          );
        }),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: EGColors.darkSurface,
        indicatorColor: Color(0xFF164A3F),
        selectedIconTheme: IconThemeData(color: Color(0xFFDDF396), size: 24),
        unselectedIconTheme: IconThemeData(color: EGColors.darkTextSecondary, size: 22),
        selectedLabelTextStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFFDDF396),
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: EGColors.darkTextSecondary,
        ),
      ),
      cardTheme: CardThemeData(
        color: EGColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EGRadius.card),
          side: const BorderSide(color: EGColors.darkBorder, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFDDF396),
          foregroundColor: const Color(0xFF103C33),
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: EGSpacing.xl, vertical: EGSpacing.md),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(EGRadius.button),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: EGColors.darkSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: EGSpacing.lg, vertical: EGSpacing.md + 2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EGRadius.button),
          borderSide: const BorderSide(color: EGColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EGRadius.button),
          borderSide: const BorderSide(color: EGColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EGRadius.button),
          borderSide: const BorderSide(color: Color(0xFFDDF396), width: 2),
        ),
      ),
    );
  }
}
