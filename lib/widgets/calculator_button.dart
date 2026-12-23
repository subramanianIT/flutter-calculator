import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/calculator_button_config.dart';
import '../theme/calculator_theme.dart';

/// Classic tactile calculator key with haptic feedback and smooth press states.
///
/// Renders as a circle for single-column portrait keys and a stadium pill for
/// wide keys (`0` in portrait or compact landscape scientific keys).
class CalculatorButton extends StatefulWidget {
  const CalculatorButton({
    super.key,
    required this.config,
    required this.onPressed,
    this.isActiveOperator = false,
    this.isPill = false,
    this.minSide = 56.0,
    this.fontSize,
    this.alignLabelStart = false,
  });

  final CalculatorButtonConfig config;
  final VoidCallback onPressed;
  final bool isActiveOperator;
  final bool isPill;

  /// Shortest button dimension supplied by the parent keypad for proportional sizing.
  final double minSide;
  final double? fontSize;
  final bool alignLabelStart;

  @override
  State<CalculatorButton> createState() => _CalculatorButtonState();
}

class _CalculatorButtonState extends State<CalculatorButton> {
  bool _isPressed = false;

  Color get _backgroundColor {
    if (widget.isActiveOperator) {
      return _isPressed
          ? CalculatorTheme.operatorButtonPressed
          : CalculatorTheme.operatorButtonActive;
    }

    switch (widget.config.type) {
      case CalculatorButtonType.number:
        return _isPressed
            ? CalculatorTheme.numberButtonPressed
            : CalculatorTheme.numberButton;
      case CalculatorButtonType.utility:
        return _isPressed
            ? CalculatorTheme.utilityButtonPressed
            : CalculatorTheme.utilityButton;
      case CalculatorButtonType.operator:
      case CalculatorButtonType.equals:
        return _isPressed
            ? CalculatorTheme.operatorButtonPressed
            : CalculatorTheme.operatorButton;
      case CalculatorButtonType.scientific:
        return _isPressed
            ? CalculatorTheme.scientificButtonPressed
            : CalculatorTheme.scientificButton;
      case CalculatorButtonType.modeToggle:
        return _isPressed
            ? CalculatorTheme.scientificButtonPressed
            : CalculatorTheme.modeToggleActive;
    }
  }

  Color get _foregroundColor {
    if (widget.isActiveOperator) {
      return CalculatorTheme.onOperatorButtonActive;
    }

    switch (widget.config.type) {
      case CalculatorButtonType.number:
        return CalculatorTheme.onNumberButton;
      case CalculatorButtonType.utility:
        return CalculatorTheme.onUtilityButton;
      case CalculatorButtonType.operator:
      case CalculatorButtonType.equals:
        return CalculatorTheme.onOperatorButton;
      case CalculatorButtonType.scientific:
        return CalculatorTheme.onScientificButton;
      case CalculatorButtonType.modeToggle:
        return CalculatorTheme.onModeToggleActive;
    }
  }

  FontWeight get _fontWeight {
    switch (widget.config.type) {
      case CalculatorButtonType.operator:
      case CalculatorButtonType.equals:
      case CalculatorButtonType.utility:
      case CalculatorButtonType.modeToggle:
        return FontWeight.w500;
      case CalculatorButtonType.number:
      case CalculatorButtonType.scientific:
        return FontWeight.w400;
    }
  }

  void _handleTapDown(TapDownDetails _) {
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails _) {
    setState(() => _isPressed = false);
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final shape = widget.isPill ? const StadiumBorder() : const CircleBorder();
    final minSide = widget.minSide.clamp(24.0, 200.0);
    final effectiveFontSize = widget.fontSize ?? _defaultFontSize(minSide);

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
          scale: _isPressed ? 0.94 : 1.0,
          duration: CalculatorTheme.buttonPressDuration,
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: CalculatorTheme.buttonPressDuration,
            curve: Curves.easeOut,
            decoration: ShapeDecoration(
              color: _backgroundColor,
              shape: shape,
            ),
            alignment: widget.alignLabelStart
                ? Alignment.centerLeft
                : Alignment.center,
            padding: widget.alignLabelStart
                ? EdgeInsets.only(left: minSide * 0.42, right: 8)
                : EdgeInsets.symmetric(horizontal: minSide * 0.14),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.config.label,
                maxLines: 1,
                style: TextStyle(
                  color: _foregroundColor,
                  fontSize: effectiveFontSize,
                  fontWeight: _fontWeight,
                  height: 1.0,
                  letterSpacing:
                      widget.config.type == CalculatorButtonType.modeToggle
                      ? 0.6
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
        return (minSide * 0.48).clamp(18.0, 42.0);
      case CalculatorButtonType.utility:
        return (minSide * 0.36).clamp(14.0, 32.0);
      case CalculatorButtonType.scientific:
        return widget.config.label.length > 1
            ? (minSide * 0.34).clamp(13.0, 22.0)
            : (minSide * 0.40).clamp(15.0, 26.0);
      case CalculatorButtonType.modeToggle:
        return (minSide * 0.30).clamp(11.0, 17.0);
      case CalculatorButtonType.number:
        return (minSide * 0.42).clamp(18.0, 38.0);
    }
  }
}
