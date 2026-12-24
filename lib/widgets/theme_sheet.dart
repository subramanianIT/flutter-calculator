import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/settings_controller.dart';
import '../theme/calculator_theme.dart';

/// Opens a modal bottom sheet for choosing Light / Dark / AMOLED mode and one
/// of the 4 persisted accent colors.
Future<void> showThemeBottomSheet({
  required BuildContext context,
  required SettingsController settings,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return AnimatedBuilder(
        animation: settings,
        builder: (context, _) {
          final palette = CalculatorTheme.paletteOf(context);

          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.palette_rounded,
                        color: palette.accent,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Appearance',
                        style: TextStyle(
                          color: palette.displayPrimaryText,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Theme Mode',
                    style: TextStyle(
                      color: palette.displaySecondaryText,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (var i = 0; i < AppThemeMode.values.length; i++) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(
                          child: _ThemeModeCard(
                            mode: AppThemeMode.values[i],
                            selected:
                                settings.themeMode == AppThemeMode.values[i],
                            palette: palette,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              settings.setThemeMode(AppThemeMode.values[i]);
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Accent Color',
                    style: TextStyle(
                      color: palette.displaySecondaryText,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final accent in AppAccentColor.values)
                        Expanded(
                          child: _AccentSwatch(
                            accent: accent,
                            mode: settings.themeMode,
                            selected: settings.accentColor == accent,
                            palette: palette,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              settings.setAccentColor(accent);
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _ThemeModeCard extends StatelessWidget {
  const _ThemeModeCard({
    required this.mode,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final AppThemeMode mode;
  final bool selected;
  final CalculatorPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('theme_mode_${mode.name}'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? palette.accentSoft : palette.surfaceElevated,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? palette.accent : palette.surfaceBorder,
            width: selected ? 1.6 : 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              mode.icon,
              size: 22,
              color: selected ? palette.accent : palette.displaySecondaryText,
            ),
            const SizedBox(height: 6),
            Text(
              mode.label,
              style: TextStyle(
                color: selected ? palette.accent : palette.displayPrimaryText,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.accent,
    required this.mode,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final AppAccentColor accent;
  final AppThemeMode mode;
  final bool selected;
  final CalculatorPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = accent.colorFor(mode);
    final checkColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : const Color(0xFF0F172A);

    return GestureDetector(
      key: Key('accent_${accent.name}'),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? palette.displayPrimaryText : Colors.transparent,
                width: 2.5,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.45),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: selected
                ? Icon(Icons.check_rounded, color: checkColor, size: 22)
                : null,
          ),
          const SizedBox(height: 6),
          Text(
            accent.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected
                  ? palette.displayPrimaryText
                  : palette.displaySecondaryText,
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
