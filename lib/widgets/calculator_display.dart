import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/calculator_theme.dart';

/// Top display area showing a two-line layout: a smaller lighter live preview
/// (or completed expression after `=`) above the main expression / final result.
///
/// Includes a manual `Sci` / `Basic` mode toggle in portrait orientation,
/// a `DEG` / `RAD` badge whenever scientific functions are visible, and
/// horizontal swipe-to-delete (backspace) anywhere on the display.
class CalculatorDisplay extends StatelessWidget {
  const CalculatorDisplay({
    super.key,
    required this.expression,
    required this.result,
    required this.hasError,
    required this.isResultFinal,
    required this.isLandscape,
    required this.isScientific,
    required this.isDegrees,
    required this.availableHeight,
    required this.onSwipeDelete,
    required this.onToggleAngleMode,
    this.onToggleScientificMode,
  });

  final String expression;
  final String result;
  final bool hasError;
  final bool isResultFinal;
  final bool isLandscape;
  final bool isScientific;
  final bool isDegrees;
  final double availableHeight;
  final VoidCallback onSwipeDelete;
  final VoidCallback onToggleAngleMode;
  final VoidCallback? onToggleScientificMode;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = isLandscape ? 20.0 : 24.0;
    final verticalPadding = isLandscape ? 6.0 : 12.0;

    final expressionFontSize = isLandscape
        ? (availableHeight * 0.21).clamp(12.0, 18.0)
        : (availableHeight * 0.13).clamp(15.0, 24.0);
    final resultFontSize = isLandscape
        ? (availableHeight * 0.56).clamp(28.0, 56.0)
        : (availableHeight * 0.40).clamp(38.0, 80.0);

    return GestureDetector(
      key: const Key('calculator_display_swipe_area'),
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity.abs() > 100) {
          HapticFeedback.lightImpact();
          onSwipeDelete();
        }
      },
      child: Container(
        width: double.infinity,
        color: CalculatorTheme.displayBackground,
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          verticalPadding,
          horizontalPadding,
          verticalPadding * 0.8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Top controls row: portrait Sci/Basic toggle + DEG/RAD badge.
            if (!isLandscape || isScientific)
              Row(
                children: [
                  if (!isLandscape && onToggleScientificMode != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        key: const Key('scientific_mode_toggle'),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          onToggleScientificMode!();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isScientific
                                ? CalculatorTheme.modeToggleActive
                                : CalculatorTheme.scientificButton,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isScientific
                                    ? Icons.calculate_outlined
                                    : Icons.functions,
                                size: 15,
                                color: isScientific
                                    ? CalculatorTheme.onModeToggleActive
                                    : CalculatorTheme.displaySecondaryText,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isScientific ? 'Basic' : 'Sci',
                                style: TextStyle(
                                  color: isScientific
                                      ? CalculatorTheme.onModeToggleActive
                                      : CalculatorTheme.displayPrimaryText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (isScientific)
                    GestureDetector(
                      key: const Key('display_angle_mode_toggle'),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onToggleAngleMode();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: CalculatorTheme.modeToggleActive,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isDegrees ? 'DEG' : 'RAD',
                          style: const TextStyle(
                            color: CalculatorTheme.onModeToggleActive,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                  const Spacer(),
                  if (isLandscape)
                    Flexible(
                      flex: 4,
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: _buildExpressionText(expressionFontSize),
                      ),
                    ),
                ],
              ),
            if (!isLandscape) const Spacer(),
            if (!isLandscape)
              Align(
                alignment: Alignment.bottomRight,
                child: _buildExpressionText(expressionFontSize),
              ),
            SizedBox(height: isLandscape ? 2 : 6),
            // Main result/input line — auto-scales down so long numbers never clip.
            // Uses bold weight once `=` is pressed so the final answer stands out.
            Flexible(
              flex: 4,
              child: Align(
                alignment: Alignment.bottomRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    result,
                    key: const Key('display_result_text'),
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: hasError
                          ? CalculatorTheme.displayErrorText
                          : CalculatorTheme.displayPrimaryText,
                      fontSize: resultFontSize,
                      fontWeight: isResultFinal
                          ? FontWeight.w600
                          : FontWeight.w300,
                      height: 1.05,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpressionText(double fontSize) {
    if (expression.isEmpty) {
      return const Text('', key: Key('display_expression_text'));
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      physics: const BouncingScrollPhysics(),
      child: Text(
        expression,
        key: const Key('display_expression_text'),
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          color: CalculatorTheme.displaySecondaryText,
          fontSize: fontSize,
          fontWeight: FontWeight.w300,
          height: 1.15,
        ),
      ),
    );
  }
}
