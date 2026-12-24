import 'package:material_ui/material_ui.dart';

/// Top-level portrait modes accessible from the segmented switcher.
enum CalculatorToolMode {
  calculator('Calculator', Icons.calculate_rounded),
  gst('GST', Icons.receipt_long_rounded),
  converter('Units', Icons.swap_horiz_rounded);

  const CalculatorToolMode(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Visual category for calculator keypad buttons.
enum CalculatorButtonType {
  number,
  utility,
  operator,
  equals,
  scientific,
  memory,
  modeToggle,
}

/// Logical action identifiers emitted when a calculator button is pressed.
enum CalculatorAction {
  digit,
  decimal,
  operator,
  equals,
  allClear,
  toggleSign,
  percent,
  backspace,
  openParen,
  closeParen,
  square,
  cube,
  power,
  sqrt,
  sin,
  cos,
  tan,
  asin,
  acos,
  atan,
  ln,
  log,
  factorial,
  pi,
  e,
  toggleAngleMode,
  toggleInverse,
  memoryClear,
  memoryRecall,
  memoryAdd,
  memorySubtract,
}

/// Configuration for a single calculator button cell.
class CalculatorButtonConfig {
  const CalculatorButtonConfig({
    required this.label,
    required this.type,
    required this.action,
    this.value,
    this.flex = 1,
    this.semanticLabel,
    this.isToggled = false,
  });

  final String label;
  final CalculatorButtonType type;
  final CalculatorAction action;

  /// Optional payload (e.g., digit `'7'` or operator `'+'`).
  final String? value;

  /// Relative horizontal span within a row (`2` for the portrait `0` button).
  final int flex;

  /// Optional accessibility label for symbols.
  final String? semanticLabel;

  /// Whether a toggle key (e.g., `INV`) is currently active.
  final bool isToggled;
}

/// Predefined keypad layouts for portrait and landscape orientations.
class CalculatorLayouts {
  CalculatorLayouts._();

  /// Memory action row (`MC`, `MR`, `M+`, `M-`).
  static const List<CalculatorButtonConfig> memoryRow = [
    CalculatorButtonConfig(
      label: 'MC',
      type: CalculatorButtonType.memory,
      action: CalculatorAction.memoryClear,
      semanticLabel: 'Memory clear',
    ),
    CalculatorButtonConfig(
      label: 'MR',
      type: CalculatorButtonType.memory,
      action: CalculatorAction.memoryRecall,
      semanticLabel: 'Memory recall',
    ),
    CalculatorButtonConfig(
      label: 'M+',
      type: CalculatorButtonType.memory,
      action: CalculatorAction.memoryAdd,
      semanticLabel: 'Memory add',
    ),
    CalculatorButtonConfig(
      label: 'M-',
      type: CalculatorButtonType.memory,
      action: CalculatorAction.memorySubtract,
      semanticLabel: 'Memory subtract',
    ),
  ];

  /// Standard 4×5 keypad rows shared by portrait mode and the right side of landscape.
  static List<List<CalculatorButtonConfig>> standardRows({
    required String clearLabel,
  }) => [
    [
      CalculatorButtonConfig(
        label: clearLabel,
        type: CalculatorButtonType.utility,
        action: CalculatorAction.allClear,
        semanticLabel: clearLabel == 'AC' ? 'All clear' : 'Clear',
      ),
      const CalculatorButtonConfig(
        label: '±',
        type: CalculatorButtonType.utility,
        action: CalculatorAction.toggleSign,
        semanticLabel: 'Toggle sign',
      ),
      const CalculatorButtonConfig(
        label: '%',
        type: CalculatorButtonType.utility,
        action: CalculatorAction.percent,
        semanticLabel: 'Percent',
      ),
      const CalculatorButtonConfig(
        label: '÷',
        type: CalculatorButtonType.operator,
        action: CalculatorAction.operator,
        value: '÷',
        semanticLabel: 'Divide',
      ),
    ],
    const [
      CalculatorButtonConfig(
        label: '7',
        type: CalculatorButtonType.number,
        action: CalculatorAction.digit,
        value: '7',
      ),
      CalculatorButtonConfig(
        label: '8',
        type: CalculatorButtonType.number,
        action: CalculatorAction.digit,
        value: '8',
      ),
      CalculatorButtonConfig(
        label: '9',
        type: CalculatorButtonType.number,
        action: CalculatorAction.digit,
        value: '9',
      ),
      CalculatorButtonConfig(
        label: '×',
        type: CalculatorButtonType.operator,
        action: CalculatorAction.operator,
        value: '×',
        semanticLabel: 'Multiply',
      ),
    ],
    const [
      CalculatorButtonConfig(
        label: '4',
        type: CalculatorButtonType.number,
        action: CalculatorAction.digit,
        value: '4',
      ),
      CalculatorButtonConfig(
        label: '5',
        type: CalculatorButtonType.number,
        action: CalculatorAction.digit,
        value: '5',
      ),
      CalculatorButtonConfig(
        label: '6',
        type: CalculatorButtonType.number,
        action: CalculatorAction.digit,
        value: '6',
      ),
      CalculatorButtonConfig(
        label: '−',
        type: CalculatorButtonType.operator,
        action: CalculatorAction.operator,
        value: '−',
        semanticLabel: 'Subtract',
      ),
    ],
    const [
      CalculatorButtonConfig(
        label: '1',
        type: CalculatorButtonType.number,
        action: CalculatorAction.digit,
        value: '1',
      ),
      CalculatorButtonConfig(
        label: '2',
        type: CalculatorButtonType.number,
        action: CalculatorAction.digit,
        value: '2',
      ),
      CalculatorButtonConfig(
        label: '3',
        type: CalculatorButtonType.number,
        action: CalculatorAction.digit,
        value: '3',
      ),
      CalculatorButtonConfig(
        label: '+',
        type: CalculatorButtonType.operator,
        action: CalculatorAction.operator,
        value: '+',
        semanticLabel: 'Add',
      ),
    ],
    const [
      CalculatorButtonConfig(
        label: '0',
        type: CalculatorButtonType.number,
        action: CalculatorAction.digit,
        value: '0',
        flex: 2,
      ),
      CalculatorButtonConfig(
        label: '.',
        type: CalculatorButtonType.number,
        action: CalculatorAction.decimal,
        semanticLabel: 'Decimal point',
      ),
      CalculatorButtonConfig(
        label: '=',
        type: CalculatorButtonType.equals,
        action: CalculatorAction.equals,
        semanticLabel: 'Equals',
      ),
    ],
  ];

  /// 4×5 scientific and memory panel displayed on the left side in landscape mode.
  static List<List<CalculatorButtonConfig>> scientificRows({
    required bool isDegrees,
    required bool isInverse,
  }) => [
    [
      CalculatorButtonConfig(
        label: isDegrees ? 'DEG' : 'RAD',
        type: CalculatorButtonType.modeToggle,
        action: CalculatorAction.toggleAngleMode,
        semanticLabel: isDegrees
            ? 'Degrees mode, tap to switch to radians'
            : 'Radians mode, tap to switch to degrees',
      ),
      CalculatorButtonConfig(
        label: 'INV',
        type: CalculatorButtonType.modeToggle,
        action: CalculatorAction.toggleInverse,
        isToggled: isInverse,
        semanticLabel: isInverse
            ? 'Inverse trigonometry enabled'
            : 'Enable inverse trigonometry',
      ),
      const CalculatorButtonConfig(
        label: '(',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.openParen,
        semanticLabel: 'Open parenthesis',
      ),
      const CalculatorButtonConfig(
        label: ')',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.closeParen,
        semanticLabel: 'Close parenthesis',
      ),
    ],
    [
      CalculatorButtonConfig(
        label: isInverse ? 'sin⁻¹' : 'sin',
        type: CalculatorButtonType.scientific,
        action: isInverse ? CalculatorAction.asin : CalculatorAction.sin,
        semanticLabel: isInverse ? 'Inverse sine' : 'Sine',
      ),
      CalculatorButtonConfig(
        label: isInverse ? 'cos⁻¹' : 'cos',
        type: CalculatorButtonType.scientific,
        action: isInverse ? CalculatorAction.acos : CalculatorAction.cos,
        semanticLabel: isInverse ? 'Inverse cosine' : 'Cosine',
      ),
      CalculatorButtonConfig(
        label: isInverse ? 'tan⁻¹' : 'tan',
        type: CalculatorButtonType.scientific,
        action: isInverse ? CalculatorAction.atan : CalculatorAction.tan,
        semanticLabel: isInverse ? 'Inverse tangent' : 'Tangent',
      ),
      const CalculatorButtonConfig(
        label: '√',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.sqrt,
        semanticLabel: 'Square root',
      ),
    ],
    const [
      CalculatorButtonConfig(
        label: 'ln',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.ln,
        semanticLabel: 'Natural logarithm',
      ),
      CalculatorButtonConfig(
        label: 'log',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.log,
        semanticLabel: 'Base 10 logarithm',
      ),
      CalculatorButtonConfig(
        label: 'x²',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.square,
        semanticLabel: 'Square',
      ),
      CalculatorButtonConfig(
        label: 'xʸ',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.power,
        semanticLabel: 'Power',
      ),
    ],
    const [
      CalculatorButtonConfig(
        label: 'n!',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.factorial,
        semanticLabel: 'Factorial',
      ),
      CalculatorButtonConfig(
        label: 'π',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.pi,
        semanticLabel: 'Pi',
      ),
      CalculatorButtonConfig(
        label: 'e',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.e,
        semanticLabel: 'Euler constant e',
      ),
      CalculatorButtonConfig(
        label: '⌫',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.backspace,
        semanticLabel: 'Backspace',
      ),
    ],
    memoryRow,
  ];

  /// 5×3 compact scientific rows shown above the standard keypad in portrait
  /// scientific mode.
  static List<List<CalculatorButtonConfig>> portraitScientificRows({
    required bool isInverse,
  }) => [
    const [
      CalculatorButtonConfig(
        label: '(',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.openParen,
        semanticLabel: 'Open parenthesis',
      ),
      CalculatorButtonConfig(
        label: ')',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.closeParen,
        semanticLabel: 'Close parenthesis',
      ),
      CalculatorButtonConfig(
        label: 'π',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.pi,
        semanticLabel: 'Pi',
      ),
      CalculatorButtonConfig(
        label: 'e',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.e,
        semanticLabel: 'Euler constant e',
      ),
      CalculatorButtonConfig(
        label: '⌫',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.backspace,
        semanticLabel: 'Backspace',
      ),
    ],
    [
      CalculatorButtonConfig(
        label: isInverse ? 'sin⁻¹' : 'sin',
        type: CalculatorButtonType.scientific,
        action: isInverse ? CalculatorAction.asin : CalculatorAction.sin,
        semanticLabel: isInverse ? 'Inverse sine' : 'Sine',
      ),
      CalculatorButtonConfig(
        label: isInverse ? 'cos⁻¹' : 'cos',
        type: CalculatorButtonType.scientific,
        action: isInverse ? CalculatorAction.acos : CalculatorAction.cos,
        semanticLabel: isInverse ? 'Inverse cosine' : 'Cosine',
      ),
      CalculatorButtonConfig(
        label: isInverse ? 'tan⁻¹' : 'tan',
        type: CalculatorButtonType.scientific,
        action: isInverse ? CalculatorAction.atan : CalculatorAction.tan,
        semanticLabel: isInverse ? 'Inverse tangent' : 'Tangent',
      ),
      const CalculatorButtonConfig(
        label: '√',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.sqrt,
        semanticLabel: 'Square root',
      ),
      const CalculatorButtonConfig(
        label: 'xʸ',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.power,
        semanticLabel: 'Power',
      ),
    ],
    [
      const CalculatorButtonConfig(
        label: 'ln',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.ln,
        semanticLabel: 'Natural logarithm',
      ),
      const CalculatorButtonConfig(
        label: 'log',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.log,
        semanticLabel: 'Base 10 logarithm',
      ),
      const CalculatorButtonConfig(
        label: 'x²',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.square,
        semanticLabel: 'Square',
      ),
      const CalculatorButtonConfig(
        label: 'n!',
        type: CalculatorButtonType.scientific,
        action: CalculatorAction.factorial,
        semanticLabel: 'Factorial',
      ),
      CalculatorButtonConfig(
        label: 'INV',
        type: CalculatorButtonType.modeToggle,
        action: CalculatorAction.toggleInverse,
        isToggled: isInverse,
        semanticLabel: isInverse
            ? 'Inverse trigonometry enabled'
            : 'Enable inverse trigonometry',
      ),
    ],
  ];
}
