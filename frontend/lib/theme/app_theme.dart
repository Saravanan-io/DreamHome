import 'package:flutter/material.dart';

// ─── PlanX Exact UI Theme ──────────────────────────────────────────────────────

class AppColors {
  // ── Backgrounds ───────────────────────────────────────────────────────────────
  static const bg        = Color(0xFFF7F5F0);   // The warm beige app background
  static const bgCard    = Color(0xFFFFFFFF);   // Pure white for content area
  static const bgSurface = Color(0xFFF8F6F2);   // Subtle surface color
  
  // ── Accents ───────────────────────────────────────────────────────────────────
  static const beige      = Color(0xFFCBAE82);   // Primary beige/gold
  static const beigeLight = Color(0xFFF3EFE9);   // Very light beige
  static const beigeDeep  = Color(0xFF8B7355);   // Darker beige
  static const goldAccent = Color(0xFFB3925F);   // Text gold

  // ── Text ─────────────────────────────────────────────────────────────────────
  static const textPrimary   = Color(0xFF18181B);   // Near black
  static const textSecondary = Color(0xFF71717A);   // Medium grey
  static const textHint      = Color(0xFFA1A1AA);   // Light grey

  // ── Borders ──────────────────────────────────────────────────────────────────
  static const border  = Color(0xFFE5E5E5);
  static const divider = Color(0xFFF4F4F5);

  // ── Shadows ──────────────────────────────────────────────────────────────────
  static const shadowColor = Color(0x0A000000);

  // ── Gradients ────────────────────────────────────────────────────────────────
  static const Gradient beigeGrad = LinearGradient(
    colors: [Color(0xFFE2CCAA), Color(0xFFBCA071)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const Gradient diamondGrad = LinearGradient(
    colors: [Color(0xFFFBF8F4), Color(0xFFEBE0D0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Re-exports for downstream screens to avoid errors
  static const primary      = beige;
  static const primaryLight = beigeLight;
  static const primarySoft  = beigeLight;
  static const primaryGrad  = beigeGrad;

  static const teal         = Color(0xFF2D9596);
  static const tealSoft     = Color(0xFFE8F5F5);
  static const sage         = Color(0xFF7B9E87);
  static const sageSoft     = Color(0xFFEFF5F0);
  static const slate        = Color(0xFF6E7F8D);
  static const slateSoft    = Color(0xFFECEFF3);
  static const terracotta   = Color(0xFFC87360);
  static const terracottaSoft= Color(0xFFFAEDE9);
  static const plum         = Color(0xFF8B6BA8);
  static const plumSoft     = Color(0xFFF3EEF8);
  static const gold         = Color(0xFFB89238);
  static const goldSoft     = Color(0xFFF8F3E3);

  static const cyan         = teal;
  static const cyanSoft     = tealSoft;
  static const purple       = plum;
  static const purpleSoft   = plumSoft;
  static const emerald      = sage;
  static const emeraldSoft  = sageSoft;
  static const amber        = gold;
  static const amberSoft    = goldSoft;
  static const rose         = terracotta;
  static const roseSoft     = terracottaSoft;
}

class AppRadius {
  static const double xs  = 8;
  static const double sm  = 12;
  static const double md  = 16;
  static const double lg  = 24;
  static const double xl  = 32;
  static const double xxl = 40;
}
