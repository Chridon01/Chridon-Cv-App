import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Obsidian Glass Color System ───────────────────────────────────────────
  static const Color background        = Color(0xFF10131A);
  static const Color surfaceDim        = Color(0xFF10131A);
  static const Color surfaceContLow    = Color(0xFF191B23);
  static const Color surfaceCont       = Color(0xFF1D2027);
  static const Color surfaceContHigh   = Color(0xFF272A31);
  static const Color surfaceContHighest= Color(0xFF32353C);
  static const Color surface           = Color(0xFF1D2027);

  // Primary – Electric Blue
  static const Color primary           = Color(0xFF4D8EFF);
  static const Color primaryDim        = Color(0xFFADC6FF);
  static const Color onPrimary         = Color(0xFF002E6A);

  // Secondary – Neon Cyan
  static const Color secondary         = Color(0xFF4CD7F6);
  static const Color secondaryCont     = Color(0xFF03B5D3);
  static const Color onSecondary       = Color(0xFF003640);

  // Tertiary – Warm Amber
  static const Color tertiary          = Color(0xFFFFB786);

  // Text
  static const Color onSurface        = Color(0xFFE1E2EC);
  static const Color onSurfaceVariant = Color(0xFFC2C6D6);
  static const Color outline          = Color(0xFF8C909F);
  static const Color outlineVariant   = Color(0xFF424754);

  // Aliases used across widgets
  static const Color accentCyan    = secondary;          // #4CD7F6
  static const Color accentBlue    = primary;            // #4D8EFF
  static const Color accentOrange  = tertiary;           // #FFB786
  static const Color textPrimary   = onSurface;          // #E1E2EC
  static const Color textSecondary = onSurfaceVariant;   // #C2C6D6
  static const Color textMuted     = outline;            // #8C909F

  // Glass surface spec (Level 1)
  static const Color glassFill   = Color(0x801E293B); // rgba(30,41,59,0.5)
  static const Color glassBorder = Color(0x1AFFFFFF); // rgba(255,255,255,0.1)

  // Glass active surface spec (Level 2)
  static const Color glassActiveFill   = Color(0x1A3B82F6);
  static const Color glassActiveBorder = Color(0x663B82F6);

  // Gradient Presets
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary], // Electric Blue → Neon Cyan
  );

  /// Legacy alias kept for widgets that reference accentGradient
  static const LinearGradient accentGradient = primaryGradient;

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x1AFFFFFF), Color(0x05FFFFFF)],
  );

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          secondary: secondary,
          surface: surface,
          // ignore: deprecated_member_use
          background: background,
          onSurface: onSurface,
        ),
        textTheme: TextTheme(
          // H1 – Sora 32 / 700
          displayLarge: GoogleFonts.sora(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: onSurface,
            letterSpacing: -0.64,
            height: 1.2,
          ),
          // H2 – Sora 24 / 600
          displayMedium: GoogleFonts.sora(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: onSurface,
            letterSpacing: -0.24,
            height: 1.3,
          ),
          // H3 – Sora 20 / 600
          headlineLarge: GoogleFonts.sora(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: onSurface,
            letterSpacing: 0,
            height: 1.4,
          ),
          // body-lg – Inter 18 / 400
          headlineMedium: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w400,
            color: onSurfaceVariant,
            height: 1.6,
          ),
          // title – Inter 16 / 400
          titleLarge: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: onSurfaceVariant,
            height: 1.5,
          ),
          // label-md – Inter 14 / 600
          titleMedium: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: onSurface,
            letterSpacing: 0.7,
            height: 1,
          ),
          // body-md
          bodyLarge: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: onSurfaceVariant,
            height: 1.5,
          ),
          // caption – Inter 12 / 400
          bodyMedium: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: outline,
            height: 1.4,
          ),
          // label
          labelLarge: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: secondary,
            letterSpacing: 0.7,
          ),
        ),
      );
}
