import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:math_expressions/math_expressions.dart';

import '../models/calculator_button_config.dart';

/// Custom evaluator that enforces safe integer bounds on postfix factorials.
class _SafeRealEvaluator extends RealEvaluator {
  _SafeRealEvaluator(super.context);

  @override
  void visitFactorial(Factorial func) {
    final (val,) = pop1();
    if (val.isNaN || val.isInfinite || val < 0 || val > 170) {
      throw ArgumentError.value(val, 'Factorial', 'Out of range');
    }
    if ((val - val.round()).abs() > 1e-10) {
      throw ArgumentError.value(val, 'Factorial', 'Integer required');
    }
    final n = val.round();
    var product = 1.0;
    for (var i = 2; i <= n; i++) {
      product *= i;
    }
    push1(product);
  }
}

/// Pure calculation and input-state engine powered by `math_expressions`.
///
/// Supports order of operations (BODMAS/PEMDAS), scientific and inverse trig
/// functions in `DEG`/`RAD`, factorial (`n!`), memory registers (`MC`/`MR`/
/// `M+`/`M-`), history callbacks, and graceful error handling.
class CalculatorEngine extends ChangeNotifier {
  CalculatorEngine({this.onCalculationCompleted}) {
    _configureParser();
  }

  /// Called whenever `=` completes a valid calculation so history can persist.
  final void Function(String expression, String result)? onCalculationCompleted;

  static const String errorText = 'Error';
  static const List<String> _binaryOperators = ['+', '−', '×', '÷', '^'];
  static const List<String> _functionTokens = [
    'sin⁻¹(',
    'cos⁻¹(',
    'tan⁻¹(',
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

  /// Last submitted expression displayed in the muted top line after `=`.
  String _historyExpression = '';

  /// Primary text shown in the large auto-fitting display line.
  String _displayValue = '0';

  /// Live running preview result computed while typing.
  String _livePreview = '';

  /// True after `=` succeeded until the user inputs the next token.
  bool _justEvaluated = false;

  /// True when the display currently shows `Error`.
  bool _hasError = false;

  /// Angle unit for trig and inverse trig functions.
  bool _isDegrees = true;

  /// Inverse trig toggle (`sin⁻¹`, `cos⁻¹`, `tan⁻¹`).
  bool _isInverse = false;

  /// Memory register value and presence flag.
  double _memory = 0.0;
  bool _hasMemory = false;

  /// Full scrollable expression shown on the upper line of the display.
  String get expressionText {
    if (_justEvaluated || _hasError) {
      return _historyExpression;
    }
    return _formatExpressionForDisplay(_expression);
  }

  /// Large auto-fitting bottom display value (live preview while typing, or
  /// bold final result after `=`).
  String get displayValue => _displayValue;

  /// Non-empty when a running live preview is currently being displayed.
  String get livePreview => _livePreview;

  /// True when the large display is showing a live preview (not plain input
  /// or finalized result).
  bool get isShowingPreview =>
      !_justEvaluated && !_hasError && _livePreview.isNotEmpty;

  /// True right after `=` succeeds so the final answer can be emphasized.
  bool get justEvaluated => _justEvaluated;

  /// Whether trig functions interpret angles in degrees (`true`) or radians.
  bool get isDegrees => _isDegrees;

  /// Whether inverse trig functions (`sin⁻¹`, `cos⁻¹`, `tan⁻¹`) are active.
  bool get isInverse => _isInverse;

  /// Whether the engine is currently displaying an error state.
  bool get hasError => _hasError;

  /// Whether a value is currently stored in memory (controls `M` badge).
  bool get hasMemory => _hasMemory;

  /// Formatted memory value for tooltips or accessibility.
  String get memoryValueDisplay => _formatNumber(_memory);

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
      ..addFunction('asin_d', (args) {
        final v = args[0];
        if (v < -1.0 || v > 1.0) return double.nan;
        return snapNearZero(math.asin(v) * 180.0 / math.pi);
      })
      ..addFunction('acos_d', (args) {
        final v = args[0];
        if (v < -1.0 || v > 1.0) return double.nan;
        return snapNearZero(math.acos(v) * 180.0 / math.pi);
      })
      ..addFunction('atan_d', (args) {
        return snapNearZero(math.atan(args[0]) * 180.0 / math.pi);
      })
      ..addFunction('asin_r', (args) {
        final v = args[0];
        if (v < -1.0 || v > 1.0) return double.nan;
        return snapNearZero(math.asin(v));
      })
      ..addFunction('acos_r', (args) {
        final v = args[0];
        if (v < -1.0 || v > 1.0) return double.nan;
        return snapNearZero(math.acos(v));
      })
      ..addFunction('atan_r', (args) => snapNearZero(math.atan(args[0])))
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
      case CalculatorAction.asin:
        inputFunction('sin⁻¹(');
      case CalculatorAction.acos:
        inputFunction('cos⁻¹(');
      case CalculatorAction.atan:
        inputFunction('tan⁻¹(');
      case CalculatorAction.ln:
        inputFunction('ln(');
      case CalculatorAction.log:
        inputFunction('log(');
      case CalculatorAction.factorial:
        inputFactorial();
      case CalculatorAction.pi:
        inputConstant('π');
      case CalculatorAction.e:
        inputConstant('e');
      case CalculatorAction.toggleAngleMode:
        toggleAngleMode();
      case CalculatorAction.toggleInverse:
        toggleInverse();
      case CalculatorAction.memoryClear:
        memoryClear();
      case CalculatorAction.memoryRecall:
        memoryRecall();
      case CalculatorAction.memoryAdd:
        memoryAdd();
      case CalculatorAction.memorySubtract:
        memorySubtract();
    }
  }

  /// Inserts a value (e.g., from calculation history) into the expression.
  void insertValue(String rawValue) {
    final sanitized = rawValue.trim().replaceAll('-', '−').replaceAll(',', '');
    if (sanitized.isEmpty || sanitized == errorText) return;

    if (_justEvaluated || _hasError) {
      _expression = '';
      _historyExpression = '';
      _livePreview = '';
      _justEvaluated = false;
      _hasError = false;
    }

    final token =
        sanitized.startsWith('−') &&
            _expression.isNotEmpty &&
            !_expression.endsWith('(')
        ? '($sanitized)'
        : sanitized;

    if (_expression.isEmpty) {
      _expression = sanitized;
    } else if (_endsWithValue()) {
      _expression += '×$token';
    } else {
      _expression += token;
    }

    _updateLiveDisplay();
    notifyListeners();
  }

  void inputDigit(String digit) {
    if (digit.isEmpty) return;
    _resetIfFinished();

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
    }

    if (_expression.isEmpty) {
      if (op == '−') {
        _expression = '−';
        _displayValue = '−';
        _livePreview = '';
        notifyListeners();
      } else {
        _expression = '0$op';
        _updateLiveDisplay();
        notifyListeners();
      }
      return;
    }

    final lastChar = _expression[_expression.length - 1];

    if (_expression == '−') {
      if (op == '−') return;
      _expression = '0$op';
      _updateLiveDisplay();
      notifyListeners();
      return;
    }

    if (lastChar == '(') {
      if (op == '−') {
        _expression += '−';
        _displayValue = '−';
        _livePreview = '';
        notifyListeners();
      }
      return;
    }

    if (_binaryOperators.contains(lastChar)) {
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
    if (_hasError || _expression.isEmpty || _justEvaluated) return;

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

  void inputFactorial() {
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
    _expression += '!';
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
      _livePreview = '';
      notifyListeners();
      return;
    }

    if (_expression == '−') {
      _expression = '';
      _displayValue = '0';
      _livePreview = '';
      notifyListeners();
      return;
    }

    final range = _trailingNumberRange();
    if (range != null) {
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
            range.start > 0 &&
            _binaryOperators.contains(_expression[range.start - 1]);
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

    final wrappedMatch = RegExp(r'\(−(\d+(?:\.\d*)?)\)$').firstMatch(_expression);
    if (wrappedMatch != null) {
      _expression =
          _expression.substring(0, wrappedMatch.start) + wrappedMatch.group(1)!;
      _updateLiveDisplay();
      notifyListeners();
      return;
    }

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

  void toggleInverse() {
    _isInverse = !_isInverse;
    notifyListeners();
  }

  void memoryClear() {
    _memory = 0.0;
    _hasMemory = false;
    notifyListeners();
  }

  void memoryRecall() {
    if (!_hasMemory) return;
    final rawMem = _formatRawNumber(_memory);
    insertValue(rawMem);
  }

  void memoryAdd() {
    final value = _currentEvaluableValue();
    if (value == null) return;
    _memory += value;
    _hasMemory = true;
    notifyListeners();
  }

  void memorySubtract() {
    final value = _currentEvaluableValue();
    if (value == null) return;
    _memory -= value;
    _hasMemory = true;
    notifyListeners();
  }

  double? _currentEvaluableValue() {
    if (_hasError) return null;
    if (_expression.isEmpty) return 0.0;
    final stripped = _expression.replaceFirst(RegExp(r'[+−×÷^]+$'), '');
    if (stripped.isEmpty) return null;
    return _tryEvaluate(_autoCloseParentheses(stripped));
  }

  void evaluate() {
    if (_hasError || _expression.isEmpty || _justEvaluated) return;

    final shownExpr = _formatExpressionForDisplay(_expression);
    final closedExpr = _autoCloseParentheses(_expression);

    final result = _tryEvaluate(closedExpr);
    if (result == null || result.isNaN || result.isInfinite) {
      _historyExpression = '$shownExpr =';
      _livePreview = '';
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
    onCalculationCompleted?.call(shownExpr, formatted);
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

    final strippedExpr = _expression.replaceFirst(RegExp(r'[+−×÷^]+$'), '');
    if (strippedExpr.isEmpty || _isPlainNumber(strippedExpr)) {
      _livePreview = '';
      _displayValue = _formatExpressionForDisplay(_expression);
      return;
    }

    final liveResult = _tryEvaluate(_autoCloseParentheses(strippedExpr));
    if (liveResult != null && !liveResult.isNaN && !liveResult.isInfinite) {
      final formatted = _formatNumber(liveResult);
      _livePreview = formatted;
      _displayValue = formatted;
    } else {
      _livePreview = '';
      final trailing = _trailingNumberRange();
      if (trailing != null) {
        _displayValue = _expression.substring(trailing.start, trailing.end);
      } else {
        _displayValue = _formatExpressionForDisplay(_expression);
      }
    }
  }

  bool _isPlainNumber(String expr) {
    return RegExp(r'^−?(?:\d+\.?\d*|\.\d+)$').hasMatch(expr);
  }

  double? _tryEvaluate(String rawExpr) {
    if (rawExpr.trim().isEmpty) return null;

    final trimmed = rawExpr.trim();
    if (_binaryOperators.contains(trimmed[trimmed.length - 1]) ||
        trimmed.endsWith('(') ||
        trimmed.contains('()')) {
      return null;
    }

    try {
      final prepared = _preprocessExpression(trimmed);
      final parsed = _parser.parse(prepared);
      final evaluator = _SafeRealEvaluator(ContextModel());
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

    // Map calculator functions (including inverse trig) to angle-aware names.
    // Avoid digits inside identifiers (e.g. `logTen`, not `log10`) so implicit
    // multiplication never splits a function name.
    final trigSuffix = _isDegrees ? '_d' : '_r';
    s = s.replaceAll('sin⁻¹(', 'asin$trigSuffix(');
    s = s.replaceAll('cos⁻¹(', 'acos$trigSuffix(');
    s = s.replaceAll('tan⁻¹(', 'atan$trigSuffix(');
    s = s.replaceAll('sin(', 'sin$trigSuffix(');
    s = s.replaceAll('cos(', 'cos$trigSuffix(');
    s = s.replaceAll('tan(', 'tan$trigSuffix(');
    s = s.replaceAll('log(', 'logTen(');
    s = s.replaceAll('√(', 'sqrt(');

    // Replace `π` with `pi`.
    s = s.replaceAll('π', 'pi');

    const fnPattern = r'pi|e|asin|acos|atan|sin|cos|tan|ln|logTen|sqrt|\(';
    s = s.replaceAllMapped(
      RegExp('(\\d)($fnPattern)'),
      (m) => '${m.group(1)}*${m.group(2)}',
    );
    s = s.replaceAllMapped(
      RegExp('(\\))($fnPattern|\\d)'),
      (m) => '${m.group(1)}*${m.group(2)}',
    );
    s = s.replaceAllMapped(
      RegExp('(!)($fnPattern|\\d)'),
      (m) => '${m.group(1)}*${m.group(2)}',
    );
    s = s.replaceAllMapped(
      RegExp('(pi)($fnPattern|\\d)'),
      (m) => '${m.group(1)}*${m.group(2)}',
    );
    s = s.replaceAllMapped(
      RegExp('(?<![a-zA-Z0-9_])e($fnPattern|\\d)'),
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
    return expr.replaceAllMapped(RegExp(r'([+−×÷])'), (m) {
      final start = m.start;
      final op = m.group(1)!;
      if (op == '−') {
        if (start == 0) return op;
        final prev = expr[start - 1];
        if (prev == '(' ||
            prev == 'e' ||
            prev == '^' ||
            _binaryOperators.contains(prev)) {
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

    if (absVal != 0 && (absVal >= 1e12 || absVal < 1e-7)) {
      var exp = normalized.toStringAsExponential(6);
      exp = exp.replaceAll(RegExp(r'\.?0+e'), 'e');
      return exp.replaceAll('-', '−');
    }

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
    return RegExp(r'[0-9.)πe²³!]').hasMatch(last);
  }

  bool _endsWithConstantOrPostfix() {
    if (_expression.isEmpty) return false;
    final last = _expression[_expression.length - 1];
    return RegExp(r'[)πe²³!]').hasMatch(last);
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
