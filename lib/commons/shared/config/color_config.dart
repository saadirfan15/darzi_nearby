import 'package:darzi_nearby/commons/commons.dart';

class ColorConfig {
  // ── Brand Colors ─────────────────────────────────────────────────
  static const primary = Color(0xFF2563EB); // Deep Blue
  static const primaryDark = Color(0xFF1D4ED8); // Darker Blue
  static const primaryLight = Color(0xFF3B82F6); // Lighter Blue
  static const accent = Color(0xFF60A5FA); // Sky Blue accent

  // ── Dark Theme Backgrounds ────────────────────────────────────────
  static const bgDark = Color(0xFF0A0E1A); // Almost black
  static const bgCard = Color(0xFF111827); // Dark card
  static const bgSurface = Color(0xFF1F2937); // Surface/elevated
  static const bgInput = Color(0xFF1A2235); // Input field bg

  // ── Text Colors ───────────────────────────────────────────────────
  static const textPrimary = Color(0xFFFFFFFF); // White
  static const textSecondary = Color(0xFFCBD5E1); // Light gray
  static const textHint = Color(0xFF64748B); // Hint gray
  static const textDark = Color(0xFF0F172A); // For light bg
  static const textColor = Color(0xFFE2E8F0); // Body text

  // ── UI Colors ─────────────────────────────────────────────────────
  static const divider = Color(0xFF1E293B);
  static const grayLight = Color(0xFF1F2937);
  static const grayDark = Color(0xFF94A3B8);
  static const gray = Color(0xFF64748B);
  static const gray1 = Color(0xFF475569);

  // ── Semantic Colors ───────────────────────────────────────────────
  static const success = Color(0xFF10B981);
  static const error = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);
  static const red = Color(0xFFEF4444);

  // ── Legacy (keep for compatibility) ──────────────────────────────
  static const blue = Color(0xFF2563EB);
  static const black = Colors.black;
  static const lightBlack = Color(0xFF0A0E1A);
  static const brownDark = Color(0xFF2563EB); // mapped to primary
  static const brownLight = Color(0xFF3B82F6); // mapped to primaryLight
  static const brown = Color(0xFF2563EB); // mapped to primary
  static const errorSelected = Color(0xFFDC2626);
  static const textLight = Color(0xFF94A3B8);
  static const textHeadingDark = Color(0xFFFFFFFF);
  static const textBrownDark = Color(0xFF2563EB);
  static const textBrown = Color(0xFF3B82F6);
  static const textBrownLight = Color(0xFF60A5FA);

  // ── Gradients ────────────────────────────────────────────────────
  static const gradientColor = Color(0xFF60A5FA);

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1D4ED8),
      Color(0xFF2563EB),
      Color(0xFF0EA5E9),
    ],
  );

  static const heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0A0E1A),
      Color(0xFF111827),
    ],
  );

  static final gradient5 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFF2563EB).withValues(alpha: 0.08),
      const Color(0xFF0EA5E9).withValues(alpha: 0.08),
    ],
  );

  static const disableGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF374151),
      Color(0xFF4B5563),
    ],
  );

  static LinearGradient getGradient(List<Color> colors) {
    final l = colors.length;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: l == 0
          ? [Colors.grey]
          : l == 1
              ? [colors[0], colors[0]]
              : colors,
    );
  }
}
