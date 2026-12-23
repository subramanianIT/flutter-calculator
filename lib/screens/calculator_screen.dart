import 'package:material_ui/material_ui.dart';

import '../logic/calculator_engine.dart';
import '../theme/calculator_theme.dart';
import '../widgets/calculator_display.dart';
import '../widgets/landscape_keypad.dart';
import '../widgets/portrait_keypad.dart';

/// Main calculator screen that adapts automatically between portrait (basic or
/// manually toggled scientific) and landscape (scientific) within [SafeArea].
///
/// Uses [MediaQuery] instead of nested `LayoutBuilder`/`OrientationBuilder`
/// widgets to avoid layout-callback assertion failures during startup,
/// orientation changes, or animated button updates.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorEngine _engine = CalculatorEngine();

  /// Manual portrait scientific toggle; preserves calculation state when changed.
  bool _isPortraitScientific = false;

  @override
  void dispose() {
    _engine.dispose();
    super.dispose();
  }

  void _togglePortraitScientific() {
    setState(() => _isPortraitScientific = !_isPortraitScientific);
  }

  @override
  Widget build(BuildContext context) {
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

    final displayFlex = isLandscape
        ? 27
        : (_isPortraitScientific ? 25 : 32);
    final keypadFlex = 100 - displayFlex;
    final displayHeight = safeHeight * (displayFlex / 100.0);
    final keypadHeight = safeHeight * (keypadFlex / 100.0);

    return Scaffold(
      backgroundColor: CalculatorTheme.background,
      body: SafeArea(
        child: AnimatedBuilder(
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
                    isLandscape: isLandscape,
                    isScientific: showScientific,
                    isDegrees: _engine.isDegrees,
                    availableHeight: displayHeight,
                    onSwipeDelete: _engine.backspace,
                    onToggleAngleMode: _engine.toggleAngleMode,
                    onToggleScientificMode:
                        isLandscape ? null : _togglePortraitScientific,
                  ),
                ),
                Expanded(
                  flex: keypadFlex,
                  child: isLandscape
                      ? LandscapeKeypad(
                          clearLabel: _engine.clearLabel,
                          isDegrees: _engine.isDegrees,
                          activeOperator: _engine.activeOperator,
                          availableWidth: safeWidth,
                          availableHeight: keypadHeight,
                          onButtonPressed: _engine.handleButton,
                        )
                      : PortraitKeypad(
                          clearLabel: _engine.clearLabel,
                          activeOperator: _engine.activeOperator,
                          availableWidth: safeWidth,
                          availableHeight: keypadHeight,
                          showScientific: _isPortraitScientific,
                          isDegrees: _engine.isDegrees,
                          onButtonPressed: _engine.handleButton,
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
