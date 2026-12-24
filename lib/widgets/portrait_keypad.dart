import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/calculator_button_config.dart';
import '../theme/calculator_theme.dart';
import 'calculator_button.dart';

/// Portrait calculator keypad containing:
/// - Compact utility strip (`MC`, `MR`, `M+`, `M-`, and `Sci`/`Basic` toggle).
/// - Optional 3×5 scientific function strip when `showScientific` is enabled.
/// - Modern 4×5 squircle standard keypad.
class PortraitKeypad extends StatelessWidget {
  const PortraitKeypad({
    super.key,
    required this.clearLabel,
    required this.activeOperator,
    required this.availableWidth,
    required this.availableHeight,
    required this.showScientific,
    required this.isDegrees,
    required this.isInverse,
    required this.onToggleScientific,
    required this.onButtonPressed,
  });

  final String clearLabel;
  final String? activeOperator;
  final double availableWidth;
  final double availableHeight;
  final bool showScientific;
  final bool isDegrees;
  final bool isInverse;
  final VoidCallback onToggleScientific;
  final ValueChanged<CalculatorButtonConfig> onButtonPressed;

  @override
  Widget build(BuildContext context) {
    final palette = CalculatorTheme.paletteOf(context);
    final stdRows = CalculatorLayouts.standardRows(clearLabel: clearLabel);
    final hPadding = (availableWidth * 0.035).clamp(10.0, 18.0);
    final vPadding = (availableHeight * 0.015).clamp(4.0, 12.0);
    final gap = (math.min(availableWidth, availableHeight) * 0.022).clamp(
      6.0,
      11.0,
    );
    final usableWidth = (availableWidth - hPadding * 2).clamp(
      0.0,
      double.infinity,
    );
    final usableHeight = (availableHeight - vPadding * 2).clamp(
      0.0,
      double.infinity,
    );

    final memRowHeight = (usableHeight * (showScientific ? 0.085 : 0.095)).clamp(
      34.0,
      44.0,
    );
    final remainingHeight = (usableHeight - memRowHeight - gap).clamp(
      0.0,
      double.infinity,
    );

    final sciHeight = showScientific ? remainingHeight * 0.30 : 0.0;
    final stdHeight = showScientific
        ? (remainingHeight - sciHeight - gap).clamp(0.0, double.infinity)
        : remainingHeight;

    final stdBtnHeight = ((stdHeight - gap * 4) / 5.0).clamp(
      0.0,
      double.infinity,
    );
    final stdBtnWidth = ((usableWidth - gap * 3) / 4.0).clamp(
      0.0,
      double.infinity,
    );
    final stdMinSide = math.min(stdBtnHeight, stdBtnWidth);

    final sciBtnHeight = showScientific
        ? ((sciHeight - gap * 2) / 3.0).clamp(0.0, double.infinity)
        : 0.0;
    final sciBtnWidth = ((usableWidth - gap * 4) / 5.0).clamp(
      0.0,
      double.infinity,
    );
    final sciMinSide = math.min(sciBtnHeight, sciBtnWidth);

    return Padding(
      padding: EdgeInsets.fromLTRB(hPadding, vPadding, hPadding, vPadding + 4),
      child: Column(
        children: [
          // Memory row + Sci/Basic toggle button.
          SizedBox(
            height: memRowHeight,
            child: Row(
              children: [
                for (var i = 0; i < CalculatorLayouts.memoryRow.length; i++) ...[
                  if (i > 0) SizedBox(width: gap * 0.8),
                  Expanded(
                    child: CalculatorButton(
                      config: CalculatorLayouts.memoryRow[i],
                      minSide: memRowHeight,
                      onPressed: () =>
                          onButtonPressed(CalculatorLayouts.memoryRow[i]),
                    ),
                  ),
                ],
                SizedBox(width: gap * 0.8),
                Expanded(
                  flex: 1,
                  child: GestureDetector(
                    key: const Key('scientific_mode_toggle'),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onToggleScientific();
                    },
                    child: AnimatedContainer(
                      duration: CalculatorTheme.buttonPressDuration,
                      decoration: ShapeDecoration(
                        color: showScientific
                            ? palette.accent
                            : palette.accentSoft,
                        shape: ContinuousRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            (memRowHeight * 0.58).clamp(14.0, 24.0),
                          ),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            showScientific ? 'Basic' : 'Sci',
                            style: TextStyle(
                              color: showScientific
                                  ? palette.onAccent
                                  : palette.accent,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: gap),
          // Optional portrait 3×5 scientific strip.
          if (showScientific) ...[
            Expanded(
              flex: 30,
              child: _buildGrid(
                rows: CalculatorLayouts.portraitScientificRows(
                  isInverse: isInverse,
                ),
                gap: gap,
                minSide: sciMinSide,
                isScientificPanel: true,
              ),
            ),
            SizedBox(height: gap),
          ],
          // Standard 4×5 squircle keypad.
          Expanded(
            flex: showScientific ? 70 : 100,
            child: _buildGrid(
              rows: stdRows,
              gap: gap,
              minSide: stdMinSide,
              isScientificPanel: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid({
    required List<List<CalculatorButtonConfig>> rows,
    required double gap,
    required double minSide,
    required bool isScientificPanel,
  }) {
    return Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) SizedBox(height: gap),
          Expanded(
            child: Row(
              children: [
                for (var c = 0; c < rows[r].length; c++) ...[
                  if (c > 0) SizedBox(width: gap),
                  Expanded(
                    flex: rows[r][c].flex,
                    child: CalculatorButton(
                      config: rows[r][c],
                      minSide: minSide,
                      alignLabelStart:
                          !isScientificPanel && rows[r][c].flex > 1,
                      isActiveOperator:
                          rows[r][c].action == CalculatorAction.operator &&
                          rows[r][c].value == activeOperator,
                      onPressed: () => onButtonPressed(rows[r][c]),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
