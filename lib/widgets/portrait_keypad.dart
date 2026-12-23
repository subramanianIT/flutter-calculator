import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/calculator_button_config.dart';
import 'calculator_button.dart';

/// Portrait calculator keypad supporting both the standard 4×5 layout and
/// an expanded scientific layout (3×5 scientific strip above the 4×5 keypad).
class PortraitKeypad extends StatelessWidget {
  const PortraitKeypad({
    super.key,
    required this.clearLabel,
    required this.activeOperator,
    required this.availableWidth,
    required this.availableHeight,
    required this.showScientific,
    required this.isDegrees,
    required this.onButtonPressed,
  });

  final String clearLabel;
  final String? activeOperator;
  final double availableWidth;
  final double availableHeight;
  final bool showScientific;
  final bool isDegrees;
  final ValueChanged<CalculatorButtonConfig> onButtonPressed;

  @override
  Widget build(BuildContext context) {
    final stdRows = CalculatorLayouts.standardRows(clearLabel: clearLabel);

    if (!showScientific) {
      return _buildBasicKeypad(stdRows);
    }
    return _buildScientificKeypad(stdRows);
  }

  Widget _buildBasicKeypad(List<List<CalculatorButtonConfig>> rows) {
    const columns = 4;
    const rowCount = 5;

    final horizontalPadding = (availableWidth * 0.04).clamp(10.0, 22.0);
    final verticalPadding = (availableHeight * 0.025).clamp(6.0, 18.0);
    final usableWidth = (availableWidth - horizontalPadding * 2).clamp(
      0.0,
      double.infinity,
    );
    final usableHeight = (availableHeight - verticalPadding * 2).clamp(
      0.0,
      double.infinity,
    );

    final spacing = (math.min(usableWidth, usableHeight) * 0.036).clamp(
      8.0,
      16.0,
    );
    final cellWidth = ((usableWidth - spacing * (columns - 1)) / columns).clamp(
      0.0,
      double.infinity,
    );
    final cellHeight =
        ((usableHeight - spacing * (rowCount - 1)) / rowCount).clamp(
          0.0,
          double.infinity,
        );
    final diameter = math.min(cellWidth, cellHeight);

    final totalGridWidth = diameter * columns + spacing * (columns - 1);
    final totalGridHeight = diameter * rowCount + spacing * (rowCount - 1);

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: totalGridWidth,
          height: totalGridHeight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final row in rows)
                SizedBox(
                  height: diameter,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final button in row)
                        SizedBox(
                          width: button.flex > 1
                              ? diameter * button.flex +
                                    spacing * (button.flex - 1)
                              : diameter,
                          height: diameter,
                          child: CalculatorButton(
                            config: button,
                            minSide: diameter,
                            isPill: button.flex > 1,
                            alignLabelStart: button.flex > 1,
                            isActiveOperator:
                                button.action == CalculatorAction.operator &&
                                button.value == activeOperator,
                            onPressed: () => onButtonPressed(button),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScientificKeypad(List<List<CalculatorButtonConfig>> stdRows) {
    final sciRows = CalculatorLayouts.portraitScientificRows(
      isDegrees: isDegrees,
    );

    final hPadding = (availableWidth * 0.032).clamp(8.0, 18.0);
    final vPadding = (availableHeight * 0.015).clamp(4.0, 12.0);
    final gap = (math.min(availableWidth, availableHeight) * 0.022).clamp(
      5.0,
      10.0,
    );
    final sectionGap = (availableHeight * 0.02).clamp(6.0, 14.0);

    final usableWidth = (availableWidth - hPadding * 2).clamp(
      0.0,
      double.infinity,
    );
    final usableHeight = (availableHeight - vPadding * 2 - sectionGap).clamp(
      0.0,
      double.infinity,
    );

    // Allocate 31% of keypad height to the 3 scientific rows and 69% to the 5 standard rows.
    final sciHeight = usableHeight * 0.31;
    final stdHeight = usableHeight * 0.69;

    final sciButtonHeight = ((sciHeight - gap * 2) / 3.0).clamp(
      0.0,
      double.infinity,
    );
    final sciButtonWidth = ((usableWidth - gap * 4) / 5.0).clamp(
      0.0,
      double.infinity,
    );
    final sciMinSide = math.min(sciButtonHeight, sciButtonWidth);

    final stdButtonHeight = ((stdHeight - gap * 4) / 5.0).clamp(
      0.0,
      double.infinity,
    );
    final stdButtonWidth = ((usableWidth - gap * 3) / 4.0).clamp(
      0.0,
      double.infinity,
    );
    final stdMinSide = math.min(stdButtonHeight, stdButtonWidth);

    return Padding(
      padding: EdgeInsets.fromLTRB(hPadding, vPadding, hPadding, vPadding),
      child: Column(
        children: [
          // Compact 3×5 scientific strip.
          Expanded(
            flex: 31,
            child: Column(
              children: [
                for (var r = 0; r < sciRows.length; r++) ...[
                  if (r > 0) SizedBox(height: gap),
                  Expanded(
                    child: Row(
                      children: [
                        for (var c = 0; c < sciRows[r].length; c++) ...[
                          if (c > 0) SizedBox(width: gap),
                          Expanded(
                            child: CalculatorButton(
                              config: sciRows[r][c],
                              minSide: sciMinSide,
                              isPill: true,
                              onPressed: () => onButtonPressed(sciRows[r][c]),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: sectionGap),
          // Standard 4×5 keypad directly below.
          Expanded(
            flex: 69,
            child: Column(
              children: [
                for (var r = 0; r < stdRows.length; r++) ...[
                  if (r > 0) SizedBox(height: gap),
                  Expanded(
                    child: Row(
                      children: [
                        for (var c = 0; c < stdRows[r].length; c++) ...[
                          if (c > 0) SizedBox(width: gap),
                          Expanded(
                            flex: stdRows[r][c].flex,
                            child: CalculatorButton(
                              config: stdRows[r][c],
                              minSide: stdMinSide,
                              isPill: true,
                              alignLabelStart: stdRows[r][c].flex > 1,
                              isActiveOperator:
                                  stdRows[r][c].action ==
                                      CalculatorAction.operator &&
                                  stdRows[r][c].value == activeOperator,
                              onPressed: () => onButtonPressed(stdRows[r][c]),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
