import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';

/// CampusPulse design tokens.
class AppColors {
  AppColors._();
  static const ink = Color(0xFF2B1B17);
  static const muted = Color(0xFF7A6A64);
  static const bg = Color(0xFFFFF8F3);
  static const brand = Color(0xFFFF6B4A);
  static const brandLight = Color(0xFFFF8A3D);
  static const brandTint = Color(0xFFFFEDE3);
  static const hackathon = Color(0xFF7C4DFF);
  static const workshop = Color(0xFF0FA3A3);
  static const internship = Color(0xFFF59E0B);
  static const success = Color(0xFF16A34A);
  static const danger = Color(0xFFD92D20);
  static const plum = Color(0xFF5B2A86);
  static const brandDeep = Color(0xFFF2453D);
  static const gold = Color(0xFFC9951A);

  static const brandGradient = LinearGradient(
    colors: [Color(0xFFFF5A5F), brandLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Color forCategory(String category) => switch (category) {
        'Hackathon' => hackathon,
        'Workshop' => workshop,
        'Internship' => internship,
        _ => brand,
      };

  static IconData iconForCategory(String category) => switch (category) {
        'Hackathon' => Icons.code_rounded,
        'Workshop' => Icons.brush_rounded,
        'Internship' => Icons.work_outline_rounded,
        _ => Icons.event_rounded,
      };
}

class AppTheme {
  AppTheme._();
  static const fontFamily = 'PlusJakartaSans';

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      surface: AppColors.bg,
      primary: AppColors.brand,
    );
    const ink = AppColors.ink;
    TextStyle t(double size, FontWeight w, {double ls = 0, Color c = ink, double? h}) =>
        TextStyle(fontFamily: fontFamily, fontSize: size, fontWeight: w, letterSpacing: ls, color: c, height: h);
    final textTheme = TextTheme(
      displayLarge: t(40, FontWeight.w800, ls: -1.2),
      displayMedium: t(34, FontWeight.w800, ls: -1),
      displaySmall: t(28, FontWeight.w800, ls: -0.8),
      headlineLarge: t(28, FontWeight.w800, ls: -0.8),
      headlineMedium: t(24, FontWeight.w800, ls: -0.6),
      headlineSmall: t(20, FontWeight.w800, ls: -0.4),
      titleLarge: t(18, FontWeight.w800, ls: -0.3),
      titleMedium: t(16, FontWeight.w700, ls: -0.2),
      titleSmall: t(14, FontWeight.w700, ls: -0.1),
      bodyLarge: t(16, FontWeight.w500, h: 1.45),
      bodyMedium: t(14, FontWeight.w500, h: 1.45),
      bodySmall: t(12, FontWeight.w500, c: AppColors.muted, h: 1.4),
      labelLarge: t(14, FontWeight.w700),
      labelMedium: t(12, FontWeight.w600),
      labelSmall: t(11, FontWeight.w600, c: AppColors.muted),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: t(22, FontWeight.w800, ls: -0.6),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.brand,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 52),
          textStyle: t(15, FontWeight.w700, c: Colors.white),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brand,
          minimumSize: const Size(64, 52),
          textStyle: t(15, FontWeight.w700),
          side: const BorderSide(color: Color(0xFFF3DCD0)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.brand,
          textStyle: t(14, FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: AppColors.brand,
        side: BorderSide.none,
        showCheckmark: false,
        labelStyle: t(13, FontWeight.w600, c: AppColors.muted),
        secondaryLabelStyle: t(13, FontWeight.w700, c: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: t(14, FontWeight.w500, c: const Color(0xFFA8978F)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFF1E3DA))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFF1E3DA))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.brand, width: 1.6)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: Color(0xFFEBD5C8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: t(18, FontWeight.w800, ls: -0.3),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: t(13, FontWeight.w600, c: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.brand),
      dividerTheme: const DividerThemeData(color: Color(0xFFF3E6DD), space: 1, thickness: 1),
    );
  }
}
