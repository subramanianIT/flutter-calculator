import 'package:material_ui/material_ui.dart';

/// Supported visual appearance modes persisted via `shared_preferences`.
enum AppThemeMode {
  light('Light', Icons.light_mode_rounded),
  dark('Dark', Icons.dark_mode_rounded),
  amoled('AMOLED', Icons.contrast_rounded);

  const AppThemeMode(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Selectable accent colors persisted via `shared_preferences`.
enum AppAccentColor {
  indigo('Indigo', Color(0xFF6366F1), Color(0xFF818CF8)),
  cyan('Cyan', Color(0xFF06B6D4), Color(0xFF22D3EE)),
  emerald('Emerald', Color(0xFF10B981), Color(0xFF34D399)),
  sunsetOrange('Sunset', Color(0xFFF97316), Color(0xFFFB923C));

  const AppAccentColor(this.label, this.lightTone, this.darkTone);

  final String label;

  /// Slightly deeper tone for crisp contrast on light surfaces.
  final Color lightTone;

  /// Vibrant tone for dark and AMOLED surfaces.
  final Color darkTone;

  Color colorFor(AppThemeMode mode) =>
      mode == AppThemeMode.light ? lightTone : darkTone;
}

/// Semantic color tokens used across the calculator, tools, and modal sheets.
@immutable
class CalculatorPalette extends ThemeExtension<CalculatorPalette> {
  const CalculatorPalette({
    required this.isDark,
    required this.isAmoled,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceBorder,
    required this.displayPrimaryText,
    required this.displaySecondaryText,
    required this.displayPreviewText,
    required this.displayErrorText,
    required this.numberButton,
    required this.numberButtonPressed,
    required this.onNumberButton,
    required this.utilityButton,
    required this.utilityButtonPressed,
    required this.onUtilityButton,
    required this.operatorButton,
    required this.operatorButtonPressed,
    required this.onOperatorButton,
    required this.scientificButton,
    required this.scientificButtonPressed,
    required this.onScientificButton,
    required this.memoryButton,
    required this.memoryButtonPressed,
    required this.onMemoryButton,
    required this.equalsButton,
    required this.equalsButtonPressed,
    required this.onEqualsButton,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.segmentedBg,
    required this.segmentedActive,
  });

  final bool isDark;
  final bool isAmoled;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceBorder;
  final Color displayPrimaryText;
  final Color displaySecondaryText;
  final Color displayPreviewText;
  final Color displayErrorText;
  final Color numberButton;
  final Color numberButtonPressed;
  final Color onNumberButton;
  final Color utilityButton;
  final Color utilityButtonPressed;
  final Color onUtilityButton;
  final Color operatorButton;
  final Color operatorButtonPressed;
  final Color onOperatorButton;
  final Color scientificButton;
  final Color scientificButtonPressed;
  final Color onScientificButton;
  final Color memoryButton;
  final Color memoryButtonPressed;
  final Color onMemoryButton;
  final Color equalsButton;
  final Color equalsButtonPressed;
  final Color onEqualsButton;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color segmentedBg;
  final Color segmentedActive;

  @override
  CalculatorPalette copyWith({
    bool? isDark,
    bool? isAmoled,
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceBorder,
    Color? displayPrimaryText,
    Color? displaySecondaryText,
    Color? displayPreviewText,
    Color? displayErrorText,
    Color? numberButton,
    Color? numberButtonPressed,
    Color? onNumberButton,
    Color? utilityButton,
    Color? utilityButtonPressed,
    Color? onUtilityButton,
    Color? operatorButton,
    Color? operatorButtonPressed,
    Color? onOperatorButton,
    Color? scientificButton,
    Color? scientificButtonPressed,
    Color? onScientificButton,
    Color? memoryButton,
    Color? memoryButtonPressed,
    Color? onMemoryButton,
    Color? equalsButton,
    Color? equalsButtonPressed,
    Color? onEqualsButton,
    Color? accent,
    Color? accentSoft,
    Color? onAccent,
    Color? segmentedBg,
    Color? segmentedActive,
  }) {
    return CalculatorPalette(
      isDark: isDark ?? this.isDark,
      isAmoled: isAmoled ?? this.isAmoled,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceBorder: surfaceBorder ?? this.surfaceBorder,
      displayPrimaryText: displayPrimaryText ?? this.displayPrimaryText,
      displaySecondaryText: displaySecondaryText ?? this.displaySecondaryText,
      displayPreviewText: displayPreviewText ?? this.displayPreviewText,
      displayErrorText: displayErrorText ?? this.displayErrorText,
      numberButton: numberButton ?? this.numberButton,
      numberButtonPressed: numberButtonPressed ?? this.numberButtonPressed,
      onNumberButton: onNumberButton ?? this.onNumberButton,
      utilityButton: utilityButton ?? this.utilityButton,
      utilityButtonPressed: utilityButtonPressed ?? this.utilityButtonPressed,
      onUtilityButton: onUtilityButton ?? this.onUtilityButton,
      operatorButton: operatorButton ?? this.operatorButton,
      operatorButtonPressed:
          operatorButtonPressed ?? this.operatorButtonPressed,
      onOperatorButton: onOperatorButton ?? this.onOperatorButton,
      scientificButton: scientificButton ?? this.scientificButton,
      scientificButtonPressed:
          scientificButtonPressed ?? this.scientificButtonPressed,
      onScientificButton: onScientificButton ?? this.onScientificButton,
      memoryButton: memoryButton ?? this.memoryButton,
      memoryButtonPressed: memoryButtonPressed ?? this.memoryButtonPressed,
      onMemoryButton: onMemoryButton ?? this.onMemoryButton,
      equalsButton: equalsButton ?? this.equalsButton,
      equalsButtonPressed: equalsButtonPressed ?? this.equalsButtonPressed,
      onEqualsButton: onEqualsButton ?? this.onEqualsButton,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccent: onAccent ?? this.onAccent,
      segmentedBg: segmentedBg ?? this.segmentedBg,
      segmentedActive: segmentedActive ?? this.segmentedActive,
    );
  }

  @override
  CalculatorPalette lerp(covariant ThemeExtension<CalculatorPalette>? other, double t) {
    if (other is! CalculatorPalette) return this;
    return CalculatorPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      isAmoled: t < 0.5 ? isAmoled : other.isAmoled,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceBorder: Color.lerp(surfaceBorder, other.surfaceBorder, t)!,
      displayPrimaryText:
          Color.lerp(displayPrimaryText, other.displayPrimaryText, t)!,
      displaySecondaryText:
          Color.lerp(displaySecondaryText, other.displaySecondaryText, t)!,
      displayPreviewText:
          Color.lerp(displayPreviewText, other.displayPreviewText, t)!,
      displayErrorText: Color.lerp(displayErrorText, other.displayErrorText, t)!,
      numberButton: Color.lerp(numberButton, other.numberButton, t)!,
      numberButtonPressed:
          Color.lerp(numberButtonPressed, other.numberButtonPressed, t)!,
      onNumberButton: Color.lerp(onNumberButton, other.onNumberButton, t)!,
      utilityButton: Color.lerp(utilityButton, other.utilityButton, t)!,
      utilityButtonPressed:
          Color.lerp(utilityButtonPressed, other.utilityButtonPressed, t)!,
      onUtilityButton: Color.lerp(onUtilityButton, other.onUtilityButton, t)!,
      operatorButton: Color.lerp(operatorButton, other.operatorButton, t)!,
      operatorButtonPressed:
          Color.lerp(operatorButtonPressed, other.operatorButtonPressed, t)!,
      onOperatorButton:
          Color.lerp(onOperatorButton, other.onOperatorButton, t)!,
      scientificButton:
          Color.lerp(scientificButton, other.scientificButton, t)!,
      scientificButtonPressed: Color.lerp(
        scientificButtonPressed,
        other.scientificButtonPressed,
        t,
      )!,
      onScientificButton:
          Color.lerp(onScientificButton, other.onScientificButton, t)!,
      memoryButton: Color.lerp(memoryButton, other.memoryButton, t)!,
      memoryButtonPressed:
          Color.lerp(memoryButtonPressed, other.memoryButtonPressed, t)!,
      onMemoryButton: Color.lerp(onMemoryButton, other.onMemoryButton, t)!,
      equalsButton: Color.lerp(equalsButton, other.equalsButton, t)!,
      equalsButtonPressed:
          Color.lerp(equalsButtonPressed, other.equalsButtonPressed, t)!,
      onEqualsButton: Color.lerp(onEqualsButton, other.onEqualsButton, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      segmentedBg: Color.lerp(segmentedBg, other.segmentedBg, t)!,
      segmentedActive: Color.lerp(segmentedActive, other.segmentedActive, t)!,
    );
  }
}

/// Factory and helper accessors for the modern adaptive theme system.
class CalculatorTheme {
  CalculatorTheme._();

  static const Duration buttonPressDuration = Duration(milliseconds: 90);

  static CalculatorPalette paletteOf(BuildContext context) {
    final ext = Theme.of(context).extension<CalculatorPalette>();
    return ext ?? buildPalette(AppThemeMode.dark, AppAccentColor.indigo);
  }

  static CalculatorPalette buildPalette(
    AppThemeMode mode,
    AppAccentColor accentChoice,
  ) {
    final accent = accentChoice.colorFor(mode);
    final isDark = mode != AppThemeMode.light;
    final isAmoled = mode == AppThemeMode.amoled;
    final onAccent =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
            ? Colors.white
            : const Color(0xFF0A0F14);

    if (mode == AppThemeMode.light) {
      final accentSoft = accent.withValues(alpha: 0.14);
      final operatorFill = Color.alphaBlend(
        accent.withValues(alpha: 0.16),
        const Color(0xFFFFFFFF),
      );
      return CalculatorPalette(
        isDark: false,
        isAmoled: false,
        background: const Color(0xFFF4F6FA),
        surface: const Color(0xFFFFFFFF),
        surfaceElevated: const Color(0xFFECEFF6),
        surfaceBorder: const Color(0xFFE0E5EF),
        displayPrimaryText: const Color(0xFF111827),
        displaySecondaryText: const Color(0xFF64748B),
        displayPreviewText: const Color(0xFF475569),
        displayErrorText: const Color(0xFFDC2626),
        numberButton: const Color(0xFFFFFFFF),
        numberButtonPressed: const Color(0xFFE2E8F0),
        onNumberButton: const Color(0xFF0F172A),
        utilityButton: const Color(0xFFE2E8F0),
        utilityButtonPressed: const Color(0xFFCBD5E1),
        onUtilityButton: const Color(0xFF0F172A),
        operatorButton: operatorFill,
        operatorButtonPressed: accent.withValues(alpha: 0.28),
        onOperatorButton: accent,
        scientificButton: const Color(0xFFEAF0F7),
        scientificButtonPressed: const Color(0xFFD5DFEC),
        onScientificButton: const Color(0xFF1E293B),
        memoryButton: const Color(0xFFE9EDF4),
        memoryButtonPressed: const Color(0xFFD4DCE8),
        onMemoryButton: const Color(0xFF334155),
        equalsButton: accent,
        equalsButtonPressed: Color.lerp(accent, Colors.black, 0.15)!,
        onEqualsButton: onAccent,
        accent: accent,
        accentSoft: accentSoft,
        onAccent: onAccent,
        segmentedBg: const Color(0xFFE4E8F1),
        segmentedActive: const Color(0xFFFFFFFF),
      );
    }

    if (isAmoled) {
      final accentSoft = accent.withValues(alpha: 0.20);
      final operatorFill = Color.alphaBlend(
        accent.withValues(alpha: 0.22),
        const Color(0xFF0B0B0D),
      );
      return CalculatorPalette(
        isDark: true,
        isAmoled: true,
        background: const Color(0xFF000000),
        surface: const Color(0xFF0C0C0E),
        surfaceElevated: const Color(0xFF16161A),
        surfaceBorder: const Color(0xFF232329),
        displayPrimaryText: const Color(0xFFFFFFFF),
        displaySecondaryText: const Color(0xFF94A3B8),
        displayPreviewText: const Color(0xFFCBD5E1),
        displayErrorText: const Color(0xFFF87171),
        numberButton: const Color(0xFF141417),
        numberButtonPressed: const Color(0xFF2A2A32),
        onNumberButton: const Color(0xFFF8FAFC),
        utilityButton: const Color(0xFF232329),
        utilityButtonPressed: const Color(0xFF3B3B45),
        onUtilityButton: const Color(0xFFF8FAFC),
        operatorButton: operatorFill,
        operatorButtonPressed: accent.withValues(alpha: 0.36),
        onOperatorButton: accent,
        scientificButton: const Color(0xFF0F0F13),
        scientificButtonPressed: const Color(0xFF26262E),
        onScientificButton: const Color(0xFFE2E8F0),
        memoryButton: const Color(0xFF0D0D10),
        memoryButtonPressed: const Color(0xFF23232A),
        onMemoryButton: const Color(0xFFCBD5E1),
        equalsButton: accent,
        equalsButtonPressed: Color.lerp(accent, Colors.white, 0.22)!,
        onEqualsButton: onAccent,
        accent: accent,
        accentSoft: accentSoft,
        onAccent: onAccent,
        segmentedBg: const Color(0xFF121216),
        segmentedActive: const Color(0xFF24242C),
      );
    }

    // Standard modern dark slate theme.
    final accentSoft = accent.withValues(alpha: 0.20);
    final operatorFill = Color.alphaBlend(
      accent.withValues(alpha: 0.22),
      const Color(0xFF1E2532),
    );
    return CalculatorPalette(
      isDark: isDark,
      isAmoled: false,
      background: const Color(0xFF0F141D),
      surface: const Color(0xFF171E2B),
      surfaceElevated: const Color(0xFF212A3B),
      surfaceBorder: const Color(0xFF2C364A),
      displayPrimaryText: const Color(0xFFF8FAFC),
      displaySecondaryText: const Color(0xFF94A3B8),
      displayPreviewText: const Color(0xFFCBD5E1),
      displayErrorText: const Color(0xFFFCA5A5),
      numberButton: const Color(0xFF1E2636),
      numberButtonPressed: const Color(0xFF323E54),
      onNumberButton: const Color(0xFFF8FAFC),
      utilityButton: const Color(0xFF2A3549),
      utilityButtonPressed: const Color(0xFF3F4E69),
      onUtilityButton: const Color(0xFFF1F5F9),
      operatorButton: operatorFill,
      operatorButtonPressed: accent.withValues(alpha: 0.36),
      onOperatorButton: accent,
      scientificButton: const Color(0xFF19202D),
      scientificButtonPressed: const Color(0xFF2C374C),
      onScientificButton: const Color(0xFFE2E8F0),
      memoryButton: const Color(0xFF161D29),
      memoryButtonPressed: const Color(0xFF293447),
      onMemoryButton: const Color(0xFFCBD5E1),
      equalsButton: accent,
      equalsButtonPressed: Color.lerp(accent, Colors.white, 0.22)!,
      onEqualsButton: onAccent,
      accent: accent,
      accentSoft: accentSoft,
      onAccent: onAccent,
      segmentedBg: const Color(0xFF18202E),
      segmentedActive: const Color(0xFF2A3549),
    );
  }

  static ThemeData buildThemeData(
    AppThemeMode mode,
    AppAccentColor accentChoice,
  ) {
    final palette = buildPalette(mode, accentChoice);
    final brightness = palette.isDark ? Brightness.dark : Brightness.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
      surface: palette.surface,
      primary: palette.accent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: palette.background,
      colorScheme: colorScheme,
      extensions: [palette],
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.isDark
            ? const Color(0xFF263042)
            : const Color(0xFF1E293B),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        modalBackgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.surfaceBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.surfaceBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.accent, width: 1.5),
        ),
      ),
    );
  }
}
