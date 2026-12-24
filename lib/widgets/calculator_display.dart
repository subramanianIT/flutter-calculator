import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/calculator_theme.dart';

/// Modern calculator display card showing:
/// - Status badges (`M` when memory is stored, `DEG`/`RAD`, `INV`) and a
///   copy-to-clipboard button with snackbar confirmation.
/// - Full horizontally scrollable expression on the upper line.
/// - Large auto-fitting result / live preview on the lower line.
/// - Horizontal swipe-to-delete gesture anywhere on the display.
class CalculatorDisplay extends StatelessWidget {
  const CalculatorDisplay({
    super.key,
    required this.expression,
    required this.result,
    required this.hasError,
    required this.isResultFinal,
    required this.isShowingPreview,
    required this.hasMemory,
    required this.memoryValue,
    required this.isLandscape,
    required this.isScientific,
    required this.isDegrees,
    required this.isInverse,
    required this.availableHeight,
    required this.onSwipeDelete,
    required this.onToggleAngleMode,
  });

  final String expression;
  final String result;
  final bool hasError;
  final bool isResultFinal;
  final bool isShowingPreview;
  final bool hasMemory;
  final String memoryValue;
  final bool isLandscape;
  final bool isScientific;
  final bool isDegrees;
  final bool isInverse;
  final double availableHeight;
  final VoidCallback onSwipeDelete;
  final VoidCallback onToggleAngleMode;

  Future<void> _copyResult(BuildContext context) async {
    final textToCopy = result.trim();
    if (textToCopy.isEmpty || textToCopy == 'Error') return;
    await Clipboard.setData(ClipboardData(text: textToCopy));
    HapticFeedback.lightImpact();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1600),
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Copied "$textToCopy"',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final palette = CalculatorTheme.paletteOf(context);
    final hMargin = isLandscape ? 12.0 : 14.0;
    final hPad = isLandscape ? 16.0 : 18.0;
    final vPad = isLandscape ? 8.0 : 12.0;

    final expressionFontSize = isLandscape
        ? (availableHeight * 0.21).clamp(13.0, 20.0)
        : (availableHeight * 0.14).clamp(16.0, 24.0);
    final resultFontSize = isLandscape
        ? (availableHeight * 0.50).clamp(28.0, 52.0)
        : (availableHeight * 0.38).clamp(36.0, 68.0);

    final primaryColor = hasError
        ? palette.displayErrorText
        : isShowingPreview
            ? palette.displayPreviewText
            : palette.displayPrimaryText;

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
        margin: EdgeInsets.fromLTRB(hMargin, isLandscape ? 2 : 6, hMargin, 6),
        padding: EdgeInsets.fromLTRB(hPad, vPad, hPad, vPad),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(isLandscape ? 20 : 24),
          border: Border.all(
            color: palette.surfaceBorder.withValues(
              alpha: palette.isDark ? 0.7 : 0.9,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top bar: Memory badge, DEG/RAD pill, INV badge, Copy button.
            Row(
              children: [
                if (hasMemory)
                  Tooltip(
                    message: 'Memory: $memoryValue',
                    child: Container(
                      key: const Key('memory_badge'),
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.accent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'M',
                        style: TextStyle(
                          color: palette.onAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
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
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.accentSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isDegrees ? 'DEG' : 'RAD',
                        style: TextStyle(
                          color: palette.accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                if (isScientific && isInverse)
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surfaceElevated,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: palette.accent, width: 0.8),
                    ),
                    child: Text(
                      'INV',
                      style: TextStyle(
                        color: palette.accent,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                const Spacer(),
                IconButton(
                  key: const Key('copy_result_button'),
                  tooltip: 'Copy result',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  icon: Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: palette.displaySecondaryText,
                  ),
                  onPressed: () => _copyResult(context),
                ),
              ],
            ),
            // Full scrollable expression line above the large result.
            Flexible(
              flex: 2,
              child: Align(
                alignment: Alignment.bottomRight,
                child: expression.isEmpty
                    ? const Text('', key: Key('display_expression_text'))
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        physics: const BouncingScrollPhysics(),
                        child: Text(
                          expression,
                          key: const Key('display_expression_text'),
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: palette.displaySecondaryText,
                            fontSize: expressionFontSize,
                            fontWeight: FontWeight.w400,
                            height: 1.15,
                          ),
                        ),
                      ),
              ),
            ),
            // Large auto-fitting result / live preview line.
            Flexible(
              flex: 4,
              child: Align(
                alignment: Alignment.bottomRight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    if (isShowingPreview)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(
                          '=',
                          style: TextStyle(
                            color: palette.displaySecondaryText.withValues(
                              alpha: 0.7,
                            ),
                            fontSize: (resultFontSize * 0.52).clamp(18.0, 32.0),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          result,
                          key: const Key('display_result_text'),
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: resultFontSize,
                            fontWeight: isResultFinal
                                ? FontWeight.w700
                                : isShowingPreview
                                    ? FontWeight.w500
                                    : FontWeight.w400,
                            height: 1.05,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
