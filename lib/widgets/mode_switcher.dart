import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/calculator_button_config.dart';
import '../theme/calculator_theme.dart';

/// Clean segmented pill toggle at the top of portrait mode switching between
/// Calculator, GST & Discount, and Unit Converter.
class ModeSwitcher extends StatelessWidget {
  const ModeSwitcher({
    super.key,
    required this.selectedMode,
    required this.onModeChanged,
  });

  final CalculatorToolMode selectedMode;
  final ValueChanged<CalculatorToolMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final palette = CalculatorTheme.paletteOf(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 2, 14, 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.segmentedBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: palette.surfaceBorder.withValues(alpha: 0.6),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          for (final mode in CalculatorToolMode.values)
            Expanded(
              child: GestureDetector(
                key: Key('mode_tab_${mode.name}'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (mode != selectedMode) {
                    HapticFeedback.lightImpact();
                    onModeChanged(mode);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    vertical: 7,
                    horizontal: 6,
                  ),
                  decoration: BoxDecoration(
                    color: mode == selectedMode
                        ? palette.segmentedActive
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: mode == selectedMode && !palette.isDark
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        mode.icon,
                        size: 15,
                        color: mode == selectedMode
                            ? palette.accent
                            : palette.displaySecondaryText,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          mode.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: mode == selectedMode
                                ? palette.displayPrimaryText
                                : palette.displaySecondaryText,
                            fontSize: 12.5,
                            fontWeight: mode == selectedMode
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
