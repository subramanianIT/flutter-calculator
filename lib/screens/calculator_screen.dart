import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/calculator_engine.dart';
import '../logic/history_controller.dart';
import '../logic/settings_controller.dart';
import '../models/calculator_button_config.dart';
import '../theme/calculator_theme.dart';
import '../widgets/calculator_display.dart';
import '../widgets/gst_discount_view.dart';
import '../widgets/history_sheet.dart';
import '../widgets/landscape_keypad.dart';
import '../widgets/mode_switcher.dart';
import '../widgets/portrait_keypad.dart';
import '../widgets/theme_sheet.dart';
import '../widgets/unit_converter_view.dart';

/// Main calculator shell hosting:
/// - Modern top app bar with History & Theme/Accent selector actions.
/// - Portrait segmented switcher (`Calculator` / `GST` / `Units`).
/// - Automatic landscape switch to full scientific & memory calculator.
///
/// Uses [MediaQuery] instead of nested `LayoutBuilder`/`OrientationBuilder`
/// widgets to avoid layout-callback assertion errors on Flutter 3.50.4.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    super.key,
    required this.settings,
    required this.history,
  });

  final SettingsController settings;
  final HistoryController history;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final CalculatorEngine _engine;
  CalculatorToolMode _toolMode = CalculatorToolMode.calculator;
  bool _isPortraitScientific = false;

  @override
  void initState() {
    super.initState();
    _engine = CalculatorEngine(
      onCalculationCompleted: (expression, result) {
        widget.history.addEntry(expression: expression, result: result);
      },
    );
  }

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }

  void _togglePortraitScientific() {
    setState(() => _isPortraitScientific = !_isPortraitScientific);
  }

  void _openHistorySheet() {
    HapticFeedback.lightImpact();
    showHistoryBottomSheet(
      context: context,
      history: widget.history,
      onSelectResult: (result) {
        setState(() => _toolMode = CalculatorToolMode.calculator);
        _engine.insertValue(result);
      },
    );
  }

  void _openThemeSheet() {
    HapticFeedback.lightImpact();
    showThemeBottomSheet(context: context, settings: widget.settings);
  }

  @override
  Widget build(BuildContext context) {
    final palette = CalculatorTheme.paletteOf(context);
    final mediaSize = MediaQuery.sizeOf(context);
    final mediaPadding = MediaQuery.paddingOf(context);
    final safeWidth = (mediaSize.width - mediaPadding.horizontal).clamp(
      0.0,
      double.infinity,
    );
    final safeHeight = (mediaSize.height - mediaPadding.vertical).clamp(
      0.0,
      double.infinity,
    );
    final isLandscape = safeWidth > safeHeight;
    final showScientific = isLandscape || _isPortraitScientific;

    // Reserve compact heights for top app bar and portrait segmented switcher.
    final appBarHeight = isLandscape ? 38.0 : 48.0;
    final switcherHeight = isLandscape ? 0.0 : 46.0;
    final bodyHeight = (safeHeight - appBarHeight - switcherHeight).clamp(
      0.0,
      double.infinity,
    );

    final displayFlex = isLandscape ? 27 : (_isPortraitScientific ? 23 : 28);
    final keypadFlex = 100 - displayFlex;
    final displayHeight = bodyHeight * (displayFlex / 100.0);
    final keypadHeight = bodyHeight * (keypadFlex / 100.0);

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: [
            // Compact modern top app bar.
            SizedBox(
              height: appBarHeight,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isLandscape ? 12 : 14),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: palette.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isLandscape ? 'Scientific Calculator' : 'Calculator',
                      style: TextStyle(
                        color: palette.displayPrimaryText,
                        fontSize: isLandscape ? 15 : 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      key: const Key('open_history_button'),
                      tooltip: 'History',
                      visualDensity: VisualDensity.compact,
                      onPressed: _openHistorySheet,
                      icon: Icon(
                        Icons.history_rounded,
                        color: palette.displaySecondaryText,
                        size: isLandscape ? 20 : 22,
                      ),
                    ),
                    IconButton(
                      key: const Key('open_theme_button'),
                      tooltip: 'Theme & accent color',
                      visualDensity: VisualDensity.compact,
                      onPressed: _openThemeSheet,
                      icon: Icon(
                        Icons.palette_outlined,
                        color: palette.accent,
                        size: isLandscape ? 20 : 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Portrait top segmented mode switcher.
            if (!isLandscape)
              SizedBox(
                height: switcherHeight,
                child: ModeSwitcher(
                  selectedMode: _toolMode,
                  onModeChanged: (mode) => setState(() => _toolMode = mode),
                ),
              ),

            // Main content area.
            Expanded(
              child: !isLandscape && _toolMode == CalculatorToolMode.gst
                  ? const GstDiscountView()
                  : !isLandscape && _toolMode == CalculatorToolMode.converter
                      ? const UnitConverterView()
                      : AnimatedBuilder(
                          animation: _engine,
                          builder: (context, _) {
                            return Column(
                              children: [
                                Expanded(
                                  flex: displayFlex,
                                  child: CalculatorDisplay(
                                    expression: _engine.expressionText,
                                    result: _engine.displayValue,
                                    hasError: _engine.hasError,
                                    isResultFinal: _engine.justEvaluated,
                                    isShowingPreview: _engine.isShowingPreview,
                                    hasMemory: _engine.hasMemory,
                                    memoryValue: _engine.memoryValueDisplay,
                                    isLandscape: isLandscape,
                                    isScientific: showScientific,
                                    isDegrees: _engine.isDegrees,
                                    isInverse: _engine.isInverse,
                                    availableHeight: displayHeight,
                                    onSwipeDelete: _engine.backspace,
                                    onToggleAngleMode: _engine.toggleAngleMode,
                                  ),
                                ),
                                Expanded(
                                  flex: keypadFlex,
                                  child: isLandscape
                                      ? LandscapeKeypad(
                                          clearLabel: _engine.clearLabel,
                                          isDegrees: _engine.isDegrees,
                                          isInverse: _engine.isInverse,
                                          activeOperator:
                                              _engine.activeOperator,
                                          availableWidth: safeWidth,
                                          availableHeight: keypadHeight,
                                          onButtonPressed: _engine.handleButton,
                                        )
                                      : PortraitKeypad(
                                          clearLabel: _engine.clearLabel,
                                          activeOperator:
                                              _engine.activeOperator,
                                          availableWidth: safeWidth,
                                          availableHeight: keypadHeight,
                                          showScientific: _isPortraitScientific,
                                          isDegrees: _engine.isDegrees,
                                          isInverse: _engine.isInverse,
                                          onToggleScientific:
                                              _togglePortraitScientific,
                                          onButtonPressed: _engine.handleButton,
                                        ),
                                ),
                              ],
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
