import 'package:material_ui/material_ui.dart';

/// Color palette and visual constants for the classic dark mobile calculator.
class CalculatorTheme {
  CalculatorTheme._();

  // Surfaces
  static const Color background = Color(0xFF000000);
  static const Color displayBackground = Color(0xFF000000);

  // Button fills
  static const Color numberButton = Color(0xFF333333);
  static const Color numberButtonPressed = Color(0xFF737373);

  static const Color utilityButton = Color(0xFFA5A5A5);
  static const Color utilityButtonPressed = Color(0xFFD9D9D9);

  static const Color operatorButton = Color(0xFFFF9F0A);
  static const Color operatorButtonPressed = Color(0xFFFCC875);
  static const Color operatorButtonActive = Color(0xFFFFFFFF);

  static const Color scientificButton = Color(0xFF1F1F1F);
  static const Color scientificButtonPressed = Color(0xFF4D4D4D);

  static const Color modeToggleActive = Color(0xFF3A2A10);

  // Typography colors
  static const Color displayPrimaryText = Color(0xFFFFFFFF);
  static const Color displaySecondaryText = Color(0xFF8E8E93);
  static const Color displayErrorText = Color(0xFFFF6961);

  static const Color onNumberButton = Color(0xFFFFFFFF);
  static const Color onUtilityButton = Color(0xFF000000);
  static const Color onOperatorButton = Color(0xFFFFFFFF);
  static const Color onOperatorButtonActive = Color(0xFFFF9F0A);
  static const Color onScientificButton = Color(0xFFFFFFFF);
  static const Color onModeToggleActive = Color(0xFFFF9F0A);

  // Animation
  static const Duration buttonPressDuration = Duration(milliseconds: 90);
}
