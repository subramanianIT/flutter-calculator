import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:math_expressions/math_expressions.dart';

import '../models/calculator_button_config.dart';

/// Pure calculation and input-state engine powered by `math_expressions`.
///
/// Tracks the live expression, angle mode (degrees/radians), evaluation errors,
/// and enforces input invariants (no double decimals, no invalid consecutive
/// operators, balanced parentheses, and graceful error reporting).
class CalculatorEngine extends ChangeNotifier {
  CalculatorEngine() {
    _configureParser();
  }

  static const String errorText = 'Error';
  static const List<String> _binaryOperators = ['+', '−', '×', '÷', '^'];
  static const List<String> _functionTokens = [
    'sin(',
    'cos(',
    'tan(',
    'ln(',
    'log(',
    '√(',
  ];

  late final GrammarParser _parser;

  /// Current raw expression string using display symbols (e.g. `12+sin(30)×2`).
  String _expression = '';

  /// Last submitted expression displayed in the muted history line after `=`.
  String _historyExpression = '';

  /// Primary text shown in the large display line.
  String _displayValue = '0';

  /// Live running preview shown above the expression while typing (e.g. `112`).
  String _livePreview = '';

  /// True after `=` succeeded until the user inputs the next token.
  bool _justEvaluated = false;

  /// True when the display currently shows `Error`.
  bool _hasError = false;

  /// Angle unit for `sin`, `cos`, and `tan`.
  bool _isDegrees = true;

  /// Current smaller muted text above the main display line.
  ///
  /// While typing, shows the running live preview (e.g. `112` above `56 + 56`).
  /// After `=` (or error), shows the completed expression (e.g. `56 + 56 =`).
  String get expressionText {
    if (_justEvaluated || _hasError) {
      return _historyExpression;
    }
    return _livePreview;
  }

  /// True right after `=` succeeds so the final answer can be emphasized.
  bool get justEvaluated => _justEvaluated;

  /// Current large display result or active input.
  String get displayValue => _displayValue;

  /// Whether trig functions interpret angles in degrees (`true`) or radians.
  bool get isDegrees => _isDegrees;

  /// Whether the engine is currently displaying an error state.
  bool get hasError => _hasError;

  /// Shows `AC` when empty/reset/just evaluated, or `C` while editing input.
  String get clearLabel =>
      (_expression.isEmpty || _justEvaluated || _hasError) ? 'AC' : 'C';

  /// Returns the trailing binary operator when waiting for the next operand.
  String? get activeOperator {
    if (_expression.isEmpty || _justEvaluated || _hasError) return null;
    final lastChar = _expression[_expression.length - 1];
    return _binaryOperators.contains(lastChar) ? lastChar : null;
  }

  void _configureParser() {
    _parser = GrammarParser(const ParserOptions(implicitMultiplication: true));

    double snapNearZero(double value) => value.abs() < 1e-12 ? 0.0 : value;

    _parser
      ..addFunction('sin_d', (args) {
        final deg = args[0];
        return snapNearZero(math.sin(deg * math.pi / 180.0));
      })
      ..addFunction('cos_d', (args) {
        final deg = args[0];
        return snapNearZero(math.cos(deg * math.pi / 180.0));
      })
      ..addFunction('tan_d', (args) {
        final deg = args[0];
        final mod = ((deg % 180.0) + 180.0) % 180.0;
        if ((mod - 90.0).abs() < 1e-9) return double.nan;
        return snapNearZero(math.tan(deg * math.pi / 180.0));
      })
      ..addFunction('sin_r', (args) => snapNearZero(math.sin(args[0])))
      ..addFunction('cos_r', (args) => snapNearZero(math.cos(args[0])))
      ..addFunction('tan_r', (args) {
        final rad = args[0];
        final cosVal = math.cos(rad);
        if (cosVal.abs() < 1e-12) return double.nan;
        return snapNearZero(math.tan(rad));
      })
      ..addFunction('logTen', (args) {
        final value = args[0];
        if (value <= 0) return double.nan;
        return math.log(value) / math.ln10;
      });
  }

  /// Dispatches a button press from either portrait or landscape layout.
  void handleButton(CalculatorButtonConfig button) {
    switch (button.action) {
      case CalculatorAction.digit:
        inputDigit(button.value ?? button.label);
      case CalculatorAction.decimal:
        inputDecimal();
      case CalculatorAction.operator:
        inputOperator(button.value ?? button.label);
      case CalculatorAction.equals:
        evaluate();
      case CalculatorAction.allClear:
        clear();
      case CalculatorAction.toggleSign:
        toggleSign();
      case CalculatorAction.percent:
        applyPercent();
      case CalculatorAction.backspace:
        backspace();
      case CalculatorAction.openParen:
        inputOpenParen();
      case CalculatorAction.closeParen:
        inputCloseParen();
      case CalculatorAction.square:
        inputPowerSuffix('²');
      case CalculatorAction.cube:
        inputPowerSuffix('³');
      case CalculatorAction.power:
        inputOperator('^');
      case CalculatorAction.sqrt:
        inputFunction('√(');
      case CalculatorAction.sin:
        inputFunction('sin(');
      case CalculatorAction.cos:
        inputFunction('cos(');
      case CalculatorAction.tan:
        inputFunction('tan(');
      case CalculatorAction.ln:
        inputFunction('ln(');
      case CalculatorAction.log:
        inputFunction('log(');
      case CalculatorAction.pi:
        inputConstant('π');
      case CalculatorAction.e:
        inputConstant('e');
      case CalculatorAction.toggleAngleMode:
        toggleAngleMode();
    }
  }

  void inputDigit(String digit) {
    if (digit.isEmpty) return;
    _resetIfFinished();

    // Prevent leading redundant zeros like `00` or `5+00`.
    final currentNum = _trailingNumberRange();
    if (currentNum != null) {
      final token = _expression.substring(currentNum.start, currentNum.end);
      if (token == '0') {
        if (digit == '0') {
          notifyListeners();
          return;
        }
        _expression = _expression.substring(0, currentNum.start) + digit;
        _updateLiveDisplay();
        notifyListeners();
        return;
      }
    }

    // If preceded by postfix value (`π`, `e`, `)`, `²`, `³`), start implicit multiply.
    if (_endsWithConstantOrPostfix()) {
      _expression += '×$digit';
    } else {
      _expression += digit;
    }

    _updateLiveDisplay();
    notifyListeners();
  }

  void inputDecimal() {
    _resetIfFinished();

    final currentNum = _trailingNumberRange();
    if (currentNum != null) {
      final token = _expression.substring(currentNum.start, currentNum.end);
      // Prevent multiple decimal points inside the same numeric literal.
      if (token.contains('.')) {
        return;
      }
      _expression += '.';
    } else if (_endsWithConstantOrPostfix()) {
      _expression += '×0.';
    } else {
      _expression += '0.';
    }

    _updateLiveDisplay();
    notifyListeners();
  }

  void inputOperator(String op) {
    if (!_binaryOperators.contains(op)) return;

    if (_hasError) {
      clear();
      return;
    }

    if (_justEvaluated) {
      _justEvaluated = false;
      _historyExpression = '';
      // Continue from the evaluated result stored in `_expression`.
    }

    if (_expression.isEmpty) {
      if (op == '−') {
        _expression = '−';
        _displayValue = '−';
        notifyListeners();
      } else {
        // Seed with `0` so tapping `5` isn't required before `+`.
        _expression = '0$op';
        _updateLiveDisplay();
        notifyListeners();
      }
      return;
    }

    final lastChar = _expression[_expression.length - 1];

    // If only a leading unary minus is present, ignore non-minus operators.
    if (_expression == '−') {
      if (op == '−') return;
      _expression = '0$op';
      _updateLiveDisplay();
      notifyListeners();
      return;
    }

    // After `(`, only allow unary minus.
    if (lastChar == '(') {
      if (op == '−') {
        _expression += '−';
        _displayValue = '−';
        notifyListeners();
      }
      return;
    }

    // Replace consecutive binary operators instead of stacking invalid ones.
    if (_binaryOperators.contains(lastChar)) {
      // Allow negative exponent or negative factor after ×/÷/^ when pressing −
      // Wait: to keep consecutive-operator replacement predictable, replace directly.
      _expression = _expression.substring(0, _expression.length - 1) + op;
    } else if (lastChar == '.') {
      _expression = '${_expression}0$op';
    } else {
      _expression += op;
    }

    _updateLiveDisplay();
    notifyListeners();
  }

  void inputFunction(String fnToken) {
    _resetIfFinished();
    if (_endsWithValue()) {
      _expression += '×$fnToken';
    } else {
      _expression += fnToken;
    }
    _updateLiveDisplay();
    notifyListeners();
  }

  void inputConstant(String constant) {
    _resetIfFinished();
    if (_endsWithValue()) {
      _expression += '×$constant';
    } else {
      _expression += constant;
    }
    _updateLiveDisplay();
    notifyListeners();
  }

  void inputOpenParen() {
    _resetIfFinished();
    if (_endsWithValue()) {
      _expression += '×(';
    } else {
      _expression += '(';
    }
    _updateLiveDisplay();
    notifyListeners();
  }

  void inputCloseParen() {
    if (_hasError || _expression.isEmpty) return;
    if (_justEvaluated) return;

    final openCount = '('.allMatches(_expression).length;
    final closeCount = ')'.allMatches(_expression).length;
    if (openCount <= closeCount) return;

    final lastChar = _expression[_expression.length - 1];
    if (_binaryOperators.contains(lastChar) || lastChar == '(') return;

    if (lastChar == '.') {
      _expression += '0';
    }
    _expression += ')';
    _updateLiveDisplay();
    notifyListeners();
  }

  void inputPowerSuffix(String suffix) {
    if (_hasError || _expression.isEmpty) return;
    if (_justEvaluated) {
      _justEvaluated = false;
      _historyExpression = '';
    }
    if (!_endsWithValue()) return;
    final lastChar = _expression[_expression.length - 1];
    if (lastChar == '.') {
      _expression = _expression.substring(0, _expression.length - 1);
    }
    _expression += suffix;
    _updateLiveDisplay();
    notifyListeners();
  }

  void toggleSign() {
    if (_hasError) {
      clear();
      return;
    }
    if (_justEvaluated) {
      _justEvaluated = false;
      _historyExpression = '';
    }

    if (_expression.isEmpty) {
      _expression = '−';
      _displayValue = '−';
      notifyListeners();
      return;
    }

    if (_expression == '−') {
      _expression = '';
      _displayValue = '0';
      notifyListeners();
      return;
    }

    final range = _trailingNumberRange();
    if (range != null) {
      // Check whether the number already has a unary leading minus.
      final hasUnaryMinus =
          range.start > 0 &&
          _expression[range.start - 1] == '−' &&
          (range.start == 1 ||
              _expression[range.start - 2] == '(' ||
              _binaryOperators.contains(_expression[range.start - 2]));

      if (hasUnaryMinus) {
        _expression =
            _expression.substring(0, range.start - 1) +
            _expression.substring(range.start);
      } else {
        final needsParens =
            range.start > 0 && _binaryOperators.contains(_expression[range.start - 1]);
        final numberPart = _expression.substring(range.start, range.end);
        final replacement = needsParens ? '(−$numberPart)' : '−$numberPart';
        _expression =
            _expression.substring(0, range.start) +
            replacement +
            _expression.substring(range.end);
      }
      _updateLiveDisplay();
      notifyListeners();
      return;
    }

    // Check if the expression ends with a wrapped negative number `(-123)`.
    final wrappedMatch = RegExp(r'\(−(\d+(?:\.\d*)?)\)$').firstMatch(_expression);
    if (wrappedMatch != null) {
      _expression =
          _expression.substring(0, wrappedMatch.start) + wrappedMatch.group(1)!;
      _updateLiveDisplay();
      notifyListeners();
      return;
    }

    // Otherwise negate the entire current expression when possible.
    if (_endsWithValue()) {
      final result = _tryEvaluate(_expression);
      if (result != null) {
        final negated = result == 0 ? 0.0 : -result;
        _expression = _formatRawNumber(negated);
        _livePreview = '';
        _displayValue = _formatNumber(negated);
        notifyListeners();
      }
    }
  }

  void applyPercent() {
    if (_hasError || _expression.isEmpty) return;
    if (_justEvaluated) {
      _justEvaluated = false;
      _historyExpression = '';
    }

    final range = _trailingNumberRange();
    if (range != null) {
      final numberText = _expression.substring(range.start, range.end);
      final parsed = double.tryParse(numberText);
      if (parsed == null) return;
      final divided = parsed / 100.0;
      _expression =
          _expression.substring(0, range.start) +
          _formatRawNumber(divided) +
          _expression.substring(range.end);
      _updateLiveDisplay();
      notifyListeners();
      return;
    }

    if (_endsWithValue()) {
      final result = _tryEvaluate(_expression);
      if (result != null) {
        final divided = result / 100.0;
        _expression = _formatRawNumber(divided);
        _livePreview = '';
        _displayValue = _formatNumber(divided);
        notifyListeners();
      }
    }
  }

  void backspace() {
    if (_hasError || _justEvaluated) {
      clear();
      return;
    }
    if (_expression.isEmpty) return;

    // Delete full function call token (e.g., `sin(`, `cos(`, `log(`, `ln(`, `√(`).
    for (final fn in _functionTokens) {
      if (_expression.endsWith(fn)) {
        _expression = _expression.substring(0, _expression.length - fn.length);
        _updateLiveDisplay();
        notifyListeners();
        return;
      }
    }

    _expression = _expression.substring(0, _expression.length - 1);
    _updateLiveDisplay();
    notifyListeners();
  }

  void clear() {
    _expression = '';
    _historyExpression = '';
    _livePreview = '';
    _displayValue = '0';
    _justEvaluated = false;
    _hasError = false;
    notifyListeners();
  }

  void toggleAngleMode() {
    _isDegrees = !_isDegrees;
    if (!_hasError && !_justEvaluated && _expression.isNotEmpty) {
      _updateLiveDisplay();
    }
    notifyListeners();
  }

  void evaluate() {
    if (_hasError) return;
    if (_expression.isEmpty) return;
    if (_justEvaluated) return;

    final shownExpr = _formatExpressionForDisplay(_expression);
    final closedExpr = _autoCloseParentheses(_expression);

    final result = _tryEvaluate(closedExpr);
    if (result == null || result.isNaN || result.isInfinite) {
      _historyExpression = '$shownExpr =';
      _displayValue = errorText;
      _expression = '';
      _hasError = true;
      _justEvaluated = false;
      notifyListeners();
      return;
    }

    final formatted = _formatNumber(result);
    _historyExpression = '$shownExpr =';
    _livePreview = '';
    _displayValue = formatted;
    _expression = _formatRawNumber(result);
    _justEvaluated = true;
    _hasError = false;
    notifyListeners();
  }

  void _resetIfFinished() {
    if (_justEvaluated || _hasError) {
      _expression = '';
      _historyExpression = '';
      _livePreview = '';
      _justEvaluated = false;
      _hasError = false;
    }
  }

  void _updateLiveDisplay() {
    if (_expression.isEmpty) {
      _displayValue = '0';
      _livePreview = '';
      return;
    }

    // Keep the full expression on the main bottom line while typing.
    _displayValue = _formatExpressionForDisplay(_expression);

    // Show a running live preview above when the expression has something to
    // evaluate (avoid duplicating a standalone numeric literal above itself).
    final strippedExpr = _expression.replaceFirst(RegExp(r'[+−×÷^]+$'), '');
    if (strippedExpr.isEmpty || _isPlainNumber(strippedExpr)) {
      _livePreview = '';
      return;
    }

    final liveResult = _tryEvaluate(_autoCloseParentheses(strippedExpr));
    if (liveResult != null && !liveResult.isNaN && !liveResult.isInfinite) {
      _livePreview = _formatNumber(liveResult);
    } else {
      _livePreview = '';
    }
  }

  bool _isPlainNumber(String expr) {
    return RegExp(r'^−?(?:\d+\.?\d*|\.\d+)$').hasMatch(expr);
  }

  double? _tryEvaluate(String rawExpr) {
    if (rawExpr.trim().isEmpty) return null;

    // Reject trailing binary operators or empty parentheses `()`.
    final trimmed = rawExpr.trim();
    if (_binaryOperators.contains(trimmed[trimmed.length - 1]) ||
        trimmed.endsWith('(') ||
        trimmed.contains('()')) {
      return null;
    }

    try {
      final prepared = _preprocessExpression(trimmed);
      final parsed = _parser.parse(prepared);
      final evaluator = RealEvaluator(ContextModel());
      final evaluated = evaluator.evaluate(parsed);
      final doubleValue = evaluated.toDouble();
      if (doubleValue.isNaN || doubleValue.isInfinite) {
        return null;
      }
      return doubleValue == 0 ? 0.0 : doubleValue;
    } on Object {
      return null;
    }
  }

  String _preprocessExpression(String expr) {
    var s = expr;

    // Replace display symbols with parser-compatible syntax.
    s = s.replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-');

    // Expand scientific power suffixes `²` and `³`.
    s = s.replaceAll('²', '^2').replaceAll('³', '^3');

    // Normalize leading decimals like `.5` -> `0.5`.
    s = s.replaceAllMapped(
      RegExp(r'(^|[^0-9.])\.(\d)'),
      (m) => '${m.group(1)}0.${m.group(2)}',
    );

    // Strip dangling trailing decimal dots like `5.` -> `5`.
    s = s.replaceAllMapped(
      RegExp(r'(\d+)\.(?![0-9])'),
      (m) => m.group(1)!,
    );

    // Expand Dart scientific notation (e.g. `1.5e-7`) before replacing `e`.
    s = s.replaceAllMapped(
      RegExp(r'(\d+(?:\.\d+)?)[eE]([+-]?\d+)'),
      (m) => '(${m.group(1)}*10^(${m.group(2)}))',
    );

    // Map calculator functions to angle-aware / base-10 functions.
    // Note: avoid digits inside function names (e.g. `logTen`, not `log10`) so
    // the implicit-multiplication rule for `<digit>(` never splits the name.
    final trigSuffix = _isDegrees ? '_d' : '_r';
    s = s.replaceAll('sin(', 'sin$trigSuffix(');
    s = s.replaceAll('cos(', 'cos$trigSuffix(');
    s = s.replaceAll('tan(', 'tan$trigSuffix(');
    s = s.replaceAll('log(', 'logTen(');
    s = s.replaceAll('√(', 'sqrt(');

    // Replace `π` with `pi`.
    s = s.replaceAll('π', 'pi');

    // Insert explicit `*` for common implicit multiplications that the parser
    // might treat awkwardly around identifiers or minus signs.
    s = s.replaceAllMapped(
      RegExp(r'(\d)(pi|e|sin|cos|tan|ln|logTen|sqrt|\()'),
      (m) => '${m.group(1)}*${m.group(2)}',
    );
    s = s.replaceAllMapped(
      RegExp(r'(\))(pi|e|sin|cos|tan|ln|logTen|sqrt|\d|\()'),
      (m) => '${m.group(1)}*${m.group(2)}',
    );
    s = s.replaceAllMapped(
      RegExp(r'(pi)(pi|e|sin|cos|tan|ln|logTen|sqrt|\d|\()'),
      (m) => '${m.group(1)}*${m.group(2)}',
    );
    s = s.replaceAllMapped(
      RegExp(r'(?<![a-zA-Z0-9_])e(pi|e|sin|cos|tan|ln|logTen|sqrt|\d|\()'),
      (m) => 'e*${m.group(1)}',
    );

    return s;
  }

  String _autoCloseParentheses(String expr) {
    if (expr.isEmpty) return expr;
    final last = expr[expr.length - 1];
    if (_binaryOperators.contains(last) || last == '(') {
      return expr;
    }
    final openCount = '('.allMatches(expr).length;
    final closeCount = ')'.allMatches(expr).length;
    if (openCount > closeCount) {
      return expr + (')' * (openCount - closeCount));
    }
    return expr;
  }

  String _formatExpressionForDisplay(String expr) {
    if (expr.isEmpty) return '';
    // Add thin spacing around binary operators while keeping unary minus and
    // scientific notation exponents (e.g. `1.5e−7`) attached.
    return expr.replaceAllMapped(RegExp(r'([+−×÷])'), (m) {
      final start = m.start;
      final op = m.group(1)!;
      if (op == '−') {
        if (start == 0) return op;
        final prev = expr[start - 1];
        if (prev == '(' || prev == 'e' || prev == '^' || _binaryOperators.contains(prev)) {
          return op;
        }
      }
      return ' $op ';
    });
  }

  String _formatNumber(double value) {
    if (value.isNaN || value.isInfinite) return errorText;
    final normalized = value.abs() < 1e-12 ? 0.0 : value;
    final absVal = normalized.abs();

    // Use scientific notation for very large or very small magnitudes.
    if (absVal != 0 && (absVal >= 1e12 || absVal < 1e-7)) {
      var exp = normalized.toStringAsExponential(6);
      exp = exp.replaceAll(RegExp(r'\.?0+e'), 'e');
      return exp.replaceAll('-', '−');
    }

    // Limit precision to avoid binary floating-point artifacts like `0.30000000000000004`.
    var text = normalized.toStringAsPrecision(10);
    if (text.contains('e')) {
      text = text.replaceAll(RegExp(r'\.?0+e'), 'e');
      return text.replaceAll('-', '−');
    }
    if (text.contains('.')) {
      text = text.replaceAll(RegExp(r'0+$'), '');
      text = text.replaceAll(RegExp(r'\.$'), '');
    }
    if (text == '-0') return '0';
    return text.replaceAll('-', '−');
  }

  String _formatRawNumber(double value) {
    if (value.isNaN || value.isInfinite) return '0';
    final normalized = value.abs() < 1e-12 ? 0.0 : value;
    var text = normalized.toStringAsPrecision(12);
    if (!text.contains('e') && text.contains('.')) {
      text = text.replaceAll(RegExp(r'0+$'), '');
      text = text.replaceAll(RegExp(r'\.$'), '');
    }
    return text.replaceAll('-', '−');
  }

  bool _endsWithValue() {
    if (_expression.isEmpty) return false;
    final last = _expression[_expression.length - 1];
    return RegExp(r'[0-9.)πe²³]').hasMatch(last);
  }

  bool _endsWithConstantOrPostfix() {
    if (_expression.isEmpty) return false;
    final last = _expression[_expression.length - 1];
    return RegExp(r'[)πe²³]').hasMatch(last);
  }

  _TextRange? _trailingNumberRange() {
    if (_expression.isEmpty) return null;
    final match = RegExp(r'(\d+\.?\d*|\.\d+)$').firstMatch(_expression);
    if (match == null) return null;
    return _TextRange(match.start, match.end);
  }
}

class _TextRange {
  const _TextRange(this.start, this.end);
  final int start;
  final int end;
}
