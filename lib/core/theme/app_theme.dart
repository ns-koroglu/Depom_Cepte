

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AppTheme {
  
  static const Color primaryIndigo = Color(0xFF6366F1); 
  static const Color primaryIndigoDark = Color(0xFF4F46E5); 
  static const Color primaryIndigoLight =
      Color(0xFF8B5CF6); 

  static const Color accentEmerald = Color(0xFF10B981); 
  static const Color accentAmber = Color(0xFFF59E0B); 
  static const Color accentRose = Color(0xFFF43F5E); 
  static const Color accentCyan = Color(0xFF06B6D4); 
  static const Color accentViolet = Color(0xFF8B5CF6); 

  
  static const Color neutral50 = Color(0xFFFAFAFA);
  static const Color neutral100 = Color(0xFFF5F5F5);
  static const Color neutral200 = Color(0xFFE5E5E5);
  static const Color neutral300 = Color(0xFFD4D4D4);
  static const Color neutral400 = Color(0xFFA3A3A3);
  static const Color neutral500 = Color(0xFF737373);
  static const Color neutral600 = Color(0xFF525252);
  static const Color neutral700 = Color(0xFF404040);
  static const Color neutral800 = Color(0xFF262626);
  static const Color neutral900 = Color(0xFF171717);
  static const Color neutral950 = Color(0xFF0A0A0A);

  
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1A1A1A);
  static const Color surfaceContainer = Color(0xFFF8FAFC);
  static const Color surfaceContainerDark = Color(0xFF262626);

  
  static const double spacing2xs = 2.0;
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 12.0;
  static const double spacingLg = 16.0;
  static const double spacingXl = 20.0;
  static const double spacing2xl = 24.0;
  static const double spacing3xl = 32.0;
  static const double spacing4xl = 40.0;
  static const double spacing5xl = 48.0;
  static const double spacing6xl = 64.0;

  
  static const double radiusXs = 4.0;
  static const double radiusSm = 6.0;
  static const double radiusMd = 8.0;
  static const double radiusLg = 12.0;
  static const double radiusXl = 16.0;
  static const double radius2xl = 20.0;
  static const double radius3xl = 24.0;
  static const double radiusFull = 9999.0;

  
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryIndigo, primaryIndigoDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentViolet, primaryIndigo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emeraldGradient = LinearGradient(
    colors: [accentEmerald, Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient amberGradient = LinearGradient(
    colors: [accentAmber, Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient roseGradient = LinearGradient(
    colors: [accentRose, Color(0xFFE11D48)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cyanGradient = LinearGradient(
    colors: [accentCyan, Color(0xFF0891B2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  
  static BoxDecoration glassmorphism({
    Color? color,
    double blur = 10.0,
    double opacity = 0.1,
    BorderRadius? borderRadius,
  }) {
    return BoxDecoration(
      color: (color ?? Colors.white).withValues(alpha: opacity),
      borderRadius: borderRadius ?? BorderRadius.circular(radiusXl),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.2),
        width: 1.0,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: blur,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  
  static List<BoxShadow> get shadowSm => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get shadowMd => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get shadowLg => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 15,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get shadowXl => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 25,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];

  
  static const TextStyle displayLarge = TextStyle(
    fontSize: 57,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.25,
    height: 1.12,
  );

  static const TextStyle displayMedium = TextStyle(
    fontSize: 45,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.16,
  );

  static const TextStyle displaySmall = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.22,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.25,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.29,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.33,
  );

  static const TextStyle titleLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.27,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
    height: 1.50,
  );

  static const TextStyle titleSmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.43,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.5,
    height: 1.50,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.43,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.33,
  );

  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.43,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.33,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.45,
  );

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        primaryColor: primaryIndigo,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryIndigo,
          brightness: Brightness.light,
        ).copyWith(
          primary: primaryIndigo,
          secondary: accentViolet,
          tertiary: accentEmerald,
          surface: surfaceLight,
          surfaceContainerHighest: surfaceContainer,
          outline: neutral300,
          outlineVariant: neutral200,
        ),
        scaffoldBackgroundColor: neutral50,
        appBarTheme: AppBarTheme(
          backgroundColor: surfaceLight,
          foregroundColor: neutral800,
          elevation: 0,
          shadowColor: Colors.black.withValues(alpha: 0.05),
          surfaceTintColor: Colors.transparent,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          titleTextStyle: headlineSmall.copyWith(
            color: neutral900,
            fontWeight: FontWeight.w700,
          ),
          toolbarHeight: 64,
        ),
        cardTheme: CardThemeData(
          elevation: kIsWeb ? 1 : 2,
          shadowColor: Colors.black.withValues(alpha: 0.08),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius2xl),
            side: const BorderSide(
              color: neutral200,
              width: 1.0,
            ),
          ),
          color: surfaceLight,
          surfaceTintColor: Colors.transparent,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            shadowColor: Colors.transparent,
            backgroundColor: primaryIndigo,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusLg),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: spacing2xl,
              vertical: spacingLg,
            ),
            textStyle: titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: primaryIndigo,
            side: const BorderSide(color: neutral300, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusLg),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: spacing2xl,
              vertical: spacingLg,
            ),
            textStyle: titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: primaryIndigo,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusLg),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: spacing2xl,
              vertical: spacingLg,
            ),
            textStyle: titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusLg),
            borderSide: const BorderSide(color: neutral300, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusLg),
            borderSide: const BorderSide(color: neutral300, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusLg),
            borderSide: const BorderSide(color: primaryIndigo, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusLg),
            borderSide: const BorderSide(color: accentRose, width: 1.5),
          ),
          filled: true,
          fillColor: neutral100,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: spacingLg,
            vertical: spacingLg,
          ),
          hintStyle: bodyMedium.copyWith(
            color: neutral500,
          ),
          labelStyle: bodyMedium.copyWith(
            color: neutral600,
          ),
        ),
        textTheme: TextTheme(
          displayLarge: displayLarge.copyWith(color: neutral900),
          displayMedium: displayMedium.copyWith(color: neutral900),
          displaySmall: displaySmall.copyWith(color: neutral900),
          headlineLarge: headlineLarge.copyWith(color: neutral900),
          headlineMedium: headlineMedium.copyWith(color: neutral900),
          headlineSmall: headlineSmall.copyWith(color: neutral900),
          titleLarge: titleLarge.copyWith(color: neutral900),
          titleMedium: titleMedium.copyWith(color: neutral800),
          titleSmall: titleSmall.copyWith(color: neutral800),
          bodyLarge: bodyLarge.copyWith(color: neutral700),
          bodyMedium: bodyMedium.copyWith(color: neutral600),
          bodySmall: bodySmall.copyWith(color: neutral600),
          labelLarge: labelLarge.copyWith(color: neutral700),
          labelMedium: labelMedium.copyWith(color: neutral600),
          labelSmall: labelSmall.copyWith(color: neutral500),
        ),
      );

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        primaryColor: primaryIndigo,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryIndigo,
          brightness: Brightness.dark,
        ).copyWith(
          primary: primaryIndigo,
          secondary: accentViolet,
          tertiary: accentEmerald,
          surface: surfaceDark,
          surfaceContainerHighest: surfaceContainerDark,
          outline: neutral700,
          outlineVariant: neutral800,
        ),
        scaffoldBackgroundColor: neutral950,
        appBarTheme: AppBarTheme(
          backgroundColor: surfaceDark,
          foregroundColor: neutral100,
          elevation: 0,
          shadowColor: Colors.black.withValues(alpha: 0.2),
          surfaceTintColor: Colors.transparent,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          titleTextStyle: headlineSmall.copyWith(
            color: neutral100,
            fontWeight: FontWeight.w700,
          ),
          toolbarHeight: 64,
        ),
        cardTheme: CardThemeData(
          elevation: kIsWeb ? 2 : 4,
          shadowColor: Colors.black.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius2xl),
            side: const BorderSide(
              color: neutral800,
              width: 1.0,
            ),
          ),
          color: surfaceDark,
          surfaceTintColor: Colors.transparent,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            shadowColor: Colors.transparent,
            backgroundColor: primaryIndigo,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusLg),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: spacing2xl,
              vertical: spacingLg,
            ),
            textStyle: titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: primaryIndigo,
            side: const BorderSide(color: neutral700, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusLg),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: spacing2xl,
              vertical: spacingLg,
            ),
            textStyle: titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: primaryIndigo,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusLg),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: spacing2xl,
              vertical: spacingLg,
            ),
            textStyle: titleMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusLg),
            borderSide: const BorderSide(color: neutral700, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusLg),
            borderSide: const BorderSide(color: neutral700, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusLg),
            borderSide: const BorderSide(color: primaryIndigo, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radiusLg),
            borderSide: const BorderSide(color: accentRose, width: 1.5),
          ),
          filled: true,
          fillColor: neutral900,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: spacingLg,
            vertical: spacingLg,
          ),
          hintStyle: bodyMedium.copyWith(
            color: neutral400,
          ),
          labelStyle: bodyMedium.copyWith(
            color: neutral300,
          ),
        ),
        textTheme: TextTheme(
          displayLarge: displayLarge.copyWith(color: neutral100),
          displayMedium: displayMedium.copyWith(color: neutral100),
          displaySmall: displaySmall.copyWith(color: neutral100),
          headlineLarge: headlineLarge.copyWith(color: neutral100),
          headlineMedium: headlineMedium.copyWith(color: neutral100),
          headlineSmall: headlineSmall.copyWith(color: neutral100),
          titleLarge: titleLarge.copyWith(color: neutral100),
          titleMedium: titleMedium.copyWith(color: neutral200),
          titleSmall: titleSmall.copyWith(color: neutral200),
          bodyLarge: bodyLarge.copyWith(color: neutral300),
          bodyMedium: bodyMedium.copyWith(color: neutral400),
          bodySmall: bodySmall.copyWith(color: neutral400),
          labelLarge: labelLarge.copyWith(color: neutral300),
          labelMedium: labelMedium.copyWith(color: neutral400),
          labelSmall: labelSmall.copyWith(color: neutral500),
        ),
      );

  
  static Color get primaryBlue => primaryIndigo;
  static Color get primaryBlueDark => primaryIndigoDark;
  static Color get accentPurple => accentViolet;
  static Color get accentGreen => accentEmerald;
  static Color get accentOrange => accentAmber;
  static Color get accentRed => accentRose;
}
