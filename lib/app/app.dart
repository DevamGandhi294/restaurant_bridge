import 'package:cafebridge/app/routes/app_pages.dart';
import 'package:cafebridge/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class CafeBridgeApp extends StatelessWidget {
  const CafeBridgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Cafe Bridge',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}

// ─── App Theme ────────────────────────────────────────────────────────────────

class AppTheme {
  AppTheme._();

  // ── Brand palette (from mockups) ──────────────────────────────────────────
  static const Color primary       = Color(0xFFB94A1A); // deep burnt orange (buttons/title)
  static const Color primaryDark   = Color(0xFF8B2E0E);
  static const Color primaryLight  = Color(0xFFE8662A);
  static const Color accent        = Color(0xFFE65100); // splash gradient
  static const Color background    = Color(0xFFFDF6F0); // warm off-white
  static const Color cardBg        = Color(0xFFFFFFFF);
  static const Color inputFill     = Color(0xFFFBF3EC); // very light warm fill
  static const Color inputBorder   = Color(0xFFE8D5C4);
  static const Color onPrimary     = Color(0xFFFFFFFF);
  static const Color textDark      = Color(0xFF1A1A1A);
  static const Color textMedium    = Color(0xFF5A5A5A);
  static const Color textLight     = Color(0xFF9E9E9E);
  static const Color dividerColor  = Color(0xFFEEEEEE);
  static const Color error         = Color(0xFFD32F2F);

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        onPrimary: onPrimary,
        background: background,
        surface: cardBg,
        error: error,
      ),
      scaffoldBackgroundColor: background,
    );

    var child = CardTheme(
          color: cardBg,
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.08),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        );
    return base.copyWith(
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: textDark,
        displayColor: textDark,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textDark,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
          elevation: 2,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: inputBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: inputBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: error, width: 1.6),
        ),
        labelStyle: GoogleFonts.poppins(fontSize: 13, color: textMedium),
        hintStyle: GoogleFonts.poppins(fontSize: 14, color: textLight),
        errorStyle: GoogleFonts.poppins(fontSize: 11, color: error),
        prefixIconColor: textMedium,
        suffixIconColor: textMedium,
      ),
      dividerTheme: const DividerThemeData(
        color: dividerColor,
        thickness: 1,
        space: 1,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: const BorderSide(color: inputBorder, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    );
  }
  
  static CardTheme widget({required CardTheme child}) => child;
}