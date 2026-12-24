import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/calculator_button_config.dart';
import 'calculator_button.dart';

/// Landscape scientific layout pairing a 4×5 scientific & memory panel on the
/// left with the 4×5 standard keypad on the right.
class LandscapeKeypad extends StatelessWidget {
  const LandscapeKeypad({
    super.key,
    required this.clearLabel,
    required this.isDegrees,
    required this.isInverse,
    required this.activeOperator,
    required this.availableWidth,
    required this.availableHeight,
    required this.onButtonPressed,
  });

  final String clearLabel;
  final bool isDegrees;
  final bool isInverse;
  final String? activeOperator;
  final double availableWidth;
  final double availableHeight;
  final ValueChanged<CalculatorButtonConfig> onButtonPressed;

  @override
  Widget build(BuildContext context) {
    final sciRows = CalculatorLayouts.scientificRows(
      isDegrees: isDegrees,
      isInverse: isInverse,
    );
    final stdRows = CalculatorLayouts.standardRows(clearLabel: clearLabel);

    final hPadding = (availableWidth * 0.018).clamp(10.0, 20.0);
    final vPadding = (availableHeight * 0.025).clamp(4.0, 10.0);
    final gap = (availableHeight * 0.030).clamp(5.0, 9.0);
    final sectionGap = (availableWidth * 0.018).clamp(10.0, 18.0);

    final usableWidth = (availableWidth - hPadding * 2 - sectionGap).clamp(
      0.0,
      double.infinity,
    );
    final usableHeight = (availableHeight - vPadding * 2 - gap * 4).clamp(
      0.0,
      double.infinity,
    );
    final buttonHeight = usableHeight / 5.0;
    final approxButtonWidth = (usableWidth - gap * 6) / 8.0;
    final buttonMinSide = math.min(buttonHeight, approxButtonWidth);

    return Padding(
      padding: EdgeInsets.fromLTRB(hPadding, vPadding, hPadding, vPadding + 2),
      child: Row(
        children: [
          // Left side: 4×5 scientific & memory panel.
          Expanded(
            flex: 4,
            child: _buildPanel(
              rows: sciRows,
              gap: gap,
              buttonMinSide: buttonMinSide,
              isScientificPanel: true,
            ),
          ),
          SizedBox(width: sectionGap),
          // Right side: 4×5 standard keypad.
          Expanded(
            flex: 4,
            child: _buildPanel(
              rows: stdRows,
              gap: gap,
              buttonMinSide: buttonMinSide,
              isScientificPanel: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanel({
    required List<List<CalculatorButtonConfig>> rows,
    required double gap,
    required double buttonMinSide,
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
                      minSide: buttonMinSide,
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
