import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF7A4FFF);
  static const Color primaryLight = Color(0xFF9B7BFF);
  static const Color primaryDark = Color(0xFF5D34DB);

  // Dark palette (Deep navy + dark blue-gray surfaces)
  static const Color darkBackground = Color(0xFF0B1020);
  static const Color darkSurface = Color(0xFF141C33);
  static const Color darkSurfaceElevated = Color(0xFF1C2745);
  static const Color darkBorder = Color(0xFF27345A);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);

  // Light palette
  static const Color lightBackground = Color(0xFFF4F6FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFEEF2FF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // Semantic colors
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF38BDF8);
}

@immutable
class TempoThemeExtension extends ThemeExtension<TempoThemeExtension> {
  const TempoThemeExtension({
    required this.surfaceElevated,
    required this.border,
    required this.textSecondary,
    required this.textMuted,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.heroGradient,
  });

  final Color surfaceElevated;
  final Color border;
  final Color textSecondary;
  final Color textMuted;
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;
  final LinearGradient heroGradient;

  static const TempoThemeExtension dark = TempoThemeExtension(
    surfaceElevated: AppColors.darkSurfaceElevated,
    border: AppColors.darkBorder,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    success: AppColors.success,
    warning: AppColors.warning,
    danger: AppColors.danger,
    info: AppColors.info,
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[Color(0xFF1E1B4B), Color(0xFF312168), Color(0xFF161F38)],
    ),
  );

  static const TempoThemeExtension light = TempoThemeExtension(
    surfaceElevated: AppColors.lightSurfaceElevated,
    border: AppColors.lightBorder,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    success: AppColors.success,
    warning: AppColors.warning,
    danger: AppColors.danger,
    info: AppColors.info,
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[Color(0xFF7A4FFF), Color(0xFF6338EC), Color(0xFF4F28C8)],
    ),
  );

  @override
  TempoThemeExtension copyWith({
    Color? surfaceElevated,
    Color? border,
    Color? textSecondary,
    Color? textMuted,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
    LinearGradient? heroGradient,
  }) {
    return TempoThemeExtension(
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      heroGradient: heroGradient ?? this.heroGradient,
    );
  }

  @override
  TempoThemeExtension lerp(ThemeExtension<TempoThemeExtension>? other, double t) {
    if (other is! TempoThemeExtension) return this;
    return TempoThemeExtension(
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
    );
  }
}

extension TempoThemeBuildContext on BuildContext {
  TempoThemeExtension get tempoTheme =>
      Theme.of(this).extension<TempoThemeExtension>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? TempoThemeExtension.dark
          : TempoThemeExtension.light);
}
