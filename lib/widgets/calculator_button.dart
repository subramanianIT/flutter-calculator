import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/calculator_button_config.dart';
import '../theme/calculator_theme.dart';

/// Modern rounded squircle calculator button with press scale animation and
/// subtle haptic feedback.
class CalculatorButton extends StatefulWidget {
  const CalculatorButton({
    super.key,
    required this.config,
    required this.onPressed,
    this.isActiveOperator = false,
    this.minSide = 56.0,
    this.fontSize,
    this.alignLabelStart = false,
  });

  final CalculatorButtonConfig config;
  final VoidCallback onPressed;
  final bool isActiveOperator;

  /// Shortest button dimension supplied by the parent keypad for proportional sizing.
  final double minSide;
  final double? fontSize;
  final bool alignLabelStart;

  @override
  State<CalculatorButton> createState() => _CalculatorButtonState();
}

class _CalculatorButtonState extends State<CalculatorButton> {
  bool _isPressed = false;

  Color _backgroundColor(CalculatorPalette palette) {
    if (widget.isActiveOperator || widget.config.isToggled) {
      return _isPressed
          ? palette.equalsButtonPressed
          : palette.accent;
    }

    switch (widget.config.type) {
      case CalculatorButtonType.number:
        return _isPressed
            ? palette.numberButtonPressed
            : palette.numberButton;
      case CalculatorButtonType.utility:
        return _isPressed
            ? palette.utilityButtonPressed
            : palette.utilityButton;
      case CalculatorButtonType.operator:
        return _isPressed
            ? palette.operatorButtonPressed
            : palette.operatorButton;
      case CalculatorButtonType.equals:
        return _isPressed
            ? palette.equalsButtonPressed
            : palette.equalsButton;
      case CalculatorButtonType.scientific:
        return _isPressed
            ? palette.scientificButtonPressed
            : palette.scientificButton;
      case CalculatorButtonType.memory:
        return _isPressed
            ? palette.memoryButtonPressed
            : palette.memoryButton;
      case CalculatorButtonType.modeToggle:
        return _isPressed
            ? palette.operatorButtonPressed
            : palette.accentSoft;
    }
  }

  Color _foregroundColor(CalculatorPalette palette) {
    if (widget.isActiveOperator || widget.config.isToggled) {
      return palette.onAccent;
    }

    switch (widget.config.type) {
      case CalculatorButtonType.number:
        return palette.onNumberButton;
      case CalculatorButtonType.utility:
        return palette.onUtilityButton;
      case CalculatorButtonType.operator:
        return palette.onOperatorButton;
      case CalculatorButtonType.equals:
        return palette.onEqualsButton;
      case CalculatorButtonType.scientific:
        return palette.onScientificButton;
      case CalculatorButtonType.memory:
        return palette.onMemoryButton;
      case CalculatorButtonType.modeToggle:
        return palette.accent;
    }
  }

  BorderSide _borderSide(CalculatorPalette palette) {
    if (widget.config.type == CalculatorButtonType.equals ||
        widget.isActiveOperator ||
        widget.config.isToggled) {
      return BorderSide.none;
    }
    if (palette.isAmoled) {
      return BorderSide(
        color: palette.surfaceBorder.withValues(alpha: 0.75),
        width: 0.8,
      );
    }
    if (!palette.isDark &&
        widget.config.type == CalculatorButtonType.number) {
      return BorderSide(
        color: palette.surfaceBorder.withValues(alpha: 0.9),
        width: 0.9,
      );
    }
    return BorderSide.none;
  }

  FontWeight get _fontWeight {
    switch (widget.config.type) {
      case CalculatorButtonType.operator:
      case CalculatorButtonType.equals:
      case CalculatorButtonType.modeToggle:
        return FontWeight.w600;
      case CalculatorButtonType.utility:
      case CalculatorButtonType.memory:
        return FontWeight.w500;
      case CalculatorButtonType.number:
      case CalculatorButtonType.scientific:
        return FontWeight.w500;
    }
  }

  void _handleTapDown(TapDownDetails _) => setState(() => _isPressed = true);
  void _handleTapUp(TapUpDetails _) => setState(() => _isPressed = false);
  void _handleTapCancel() => setState(() => _isPressed = false);

  void _handleTap() {
    HapticFeedback.lightImpact();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final palette = CalculatorTheme.paletteOf(context);
    final minSide = widget.minSide.clamp(24.0, 200.0);
    final effectiveFontSize = widget.fontSize ?? _defaultFontSize(minSide);
    final squircleRadius = (minSide * 0.42).clamp(12.0, 32.0);

    return Semantics(
      button: true,
      label: widget.config.semanticLabel ?? widget.config.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: _handleTap,
        child: AnimatedScale(
          scale: _isPressed ? 0.92 : 1.0,
          duration: CalculatorTheme.buttonPressDuration,
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: CalculatorTheme.buttonPressDuration,
            curve: Curves.easeOutCubic,
            decoration: ShapeDecoration(
              color: _backgroundColor(palette),
              shape: ContinuousRectangleBorder(
                borderRadius: BorderRadius.circular(squircleRadius * 1.4),
                side: _borderSide(palette),
              ),
              shadows: widget.config.type == CalculatorButtonType.equals
                  ? [
                      BoxShadow(
                        color: palette.accent.withValues(
                          alpha: palette.isDark ? 0.28 : 0.22,
                        ),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : (!palette.isDark &&
                          widget.config.type == CalculatorButtonType.number)
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
            ),
            alignment: widget.alignLabelStart
                ? Alignment.centerLeft
                : Alignment.center,
            padding: widget.alignLabelStart
                ? EdgeInsets.only(left: minSide * 0.42, right: 10)
                : EdgeInsets.symmetric(horizontal: minSide * 0.12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.config.label,
                maxLines: 1,
                style: TextStyle(
                  color: _foregroundColor(palette),
                  fontSize: effectiveFontSize,
                  fontWeight: _fontWeight,
                  height: 1.0,
                  letterSpacing:
                      widget.config.type == CalculatorButtonType.modeToggle ||
                              widget.config.type == CalculatorButtonType.memory
                          ? 0.4
                          : 0.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _defaultFontSize(double minSide) {
    switch (widget.config.type) {
      case CalculatorButtonType.operator:
      case CalculatorButtonType.equals:
        return (minSide * 0.44).clamp(18.0, 36.0);
      case CalculatorButtonType.utility:
        return (minSide * 0.34).clamp(14.0, 26.0);
      case CalculatorButtonType.scientific:
        return widget.config.label.length > 2
            ? (minSide * 0.28).clamp(11.0, 18.0)
            : (minSide * 0.34).clamp(13.0, 22.0);
      case CalculatorButtonType.memory:
        return (minSide * 0.30).clamp(11.0, 16.0);
      case CalculatorButtonType.modeToggle:
        return (minSide * 0.28).clamp(10.5, 15.0);
      case CalculatorButtonType.number:
        return (minSide * 0.38).clamp(18.0, 32.0);
    }
  }
}
