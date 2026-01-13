// lib/core/theme/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // ========================================
  // COULEURS PRINCIPALES - IDENTIQUES WEB
  // ========================================
  
  // Rose/Pink Primary (comme le web)
  static const Color primary = Color(0xFFEF4444); // rose-600
  static const Color primaryLight = Color(0xFFF87171); // rose-500
  static const Color primaryDark = Color(0xFFDC2626); // rose-700
  
  // Bleu pour accents
  static const Color blue = Color(0xFF3B82F6); // blue-600
  static const Color blueLight = Color(0xFF60A5FA); // blue-500
  static const Color blueDark = Color(0xFF2563EB); // blue-700
  
  // Cyan pour highlights
  static const Color cyan = Color(0xFF06B6D4); // cyan-600
  static const Color cyanLight = Color(0xFF22D3EE); // cyan-500
  
  // Orange pour warnings
  static const Color orange = Color(0xFFF97316); // orange-600
  static const Color amber = Color(0xFFF59E0B); // amber-600
  
  // ========================================
  // COULEURS NEUTRES - THÈME CLAIR
  // ========================================
  static const Color background = Color(0xFFF8FAFC); // slate-50
  static const Color surface = Color(0xFFFFFFFF); // white
  static const Color card = Color(0xFFFFFFFF);
  
  static const Color textPrimary = Color(0xFF1E293B); // slate-800
  static const Color textSecondary = Color(0xFF64748B); // slate-500
  static const Color textHint = Color(0xFF94A3B8); // slate-400
  
  static const Color border = Color(0xFFE2E8F0); // slate-200
  static const Color divider = Color(0xFFF1F5F9); // slate-100
  
  // ========================================
  // COULEURS NEUTRES - THÈME SOMBRE
  // ========================================
  static const Color backgroundDark = Color(0xFF0F172A); // slate-950
  static const Color surfaceDark = Color(0xFF1E293B); // slate-800
  static const Color cardDark = Color(0xFF1E293B); // slate-800
  
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFCBD5E0);
  static const Color textHintDark = Color(0xFF94A3B8);
  
  static const Color borderDark = Color(0xFF334155); // slate-700
  static const Color dividerDark = Color(0xFF1E293B);
  
  // ========================================
  // ÉTATS & FEEDBACK
  // ========================================
  static const Color success = Color(0xFF10B981); // emerald-500
  static const Color successDark = Color(0xFF059669); // emerald-600
  
  static const Color warning = Color(0xFFF59E0B); // amber-500
  static const Color error = Color(0xFFEF4444); // red-500
  static const Color info = Color(0xFF3B82F6); // blue-500
  
  // ========================================
  // GRADIENTS - IDENTIQUES WEB
  // ========================================
  static const LinearGradient gradientPremium = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)], // blue-600 to blue-700
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient gradientPrimary = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFDC2626)], // rose-600 to rose-700
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient gradientOcean = LinearGradient(
    colors: [Color(0xFF06B6D4), Color(0xFF0891B2)], // cyan-600 to cyan-700
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient gradientSunset = LinearGradient(
    colors: [Color(0xFFF97316), Color(0xFFEF4444)], // orange to rose
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient gradientSuccess = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF14B8A6)], // emerald to teal
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // ========================================
  // GLASS MORPHISM - COMME WEB
  // ========================================
  static BoxDecoration glassLight = BoxDecoration(
    color: Colors.white.withValues(alpha: 0.8),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 20,
        offset: const Offset(0, 10),
      ),
    ],
  );
  
  static BoxDecoration glassDark = BoxDecoration(
    color: const Color(0xFF1E293B).withValues(alpha: 0.9),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.5),
        blurRadius: 20,
        offset: const Offset(0, 10),
      ),
    ],
  );
  
  // ========================================
  // SHADOWS - COMME WEB
  // ========================================
  static List<BoxShadow> shadowSm = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 10,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> shadowMd = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.1),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> shadowLg = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.15),
      blurRadius: 30,
      offset: const Offset(0, 10),
    ),
  ];
  
  static List<BoxShadow> shadowXl = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.2),
      blurRadius: 40,
      offset: const Offset(0, 20),
    ),
  ];
  
  // Shadow avec glow (pour boutons)
  static List<BoxShadow> shadowGlow = [
    BoxShadow(
      color: primary.withValues(alpha: 0.3),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
  
  static List<BoxShadow> shadowGlowBlue = [
    BoxShadow(
      color: blue.withValues(alpha: 0.3),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
}