import 'dart:math' as math;

import 'package:classic_calculator/logic/calculator_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CalculatorEngine engine;

  setUp(() {
    engine = CalculatorEngine();
  });

  tearDown(() {
    engine.dispose();
  });

  void enterDigits(String text) {
    for (final ch in text.split('')) {
      if (ch == '.') {
        engine.inputDecimal();
      } else {
        engine.inputDigit(ch);
      }
    }
  }

  group('Basic arithmetic & BODMAS', () {
    test('respects order of operations (2 + 3 × 4 = 14)', () {
      enterDigits('2');
      engine.inputOperator('+');
      enterDigits('3');
      engine.inputOperator('×');
      enterDigits('4');
      engine.evaluate();

      expect(engine.displayValue, '14');
      expect(engine.expressionText, '2 + 3 × 4 =');
    });

    test('evaluates parentheses before multiplication ((2 + 3) × 4 = 20)', () {
      engine.inputOpenParen();
      enterDigits('2');
      engine.inputOperator('+');
      enterDigits('3');
      engine.inputCloseParen();
      engine.inputOperator('×');
      enterDigits('4');
      engine.evaluate();

      expect(engine.displayValue, '20');
    });

    test('supports chaining after equals with an operator', () {
      enterDigits('10');
      engine.inputOperator('÷');
      enterDigits('4');
      engine.evaluate();
      expect(engine.displayValue, '2.5');

      engine.inputOperator('+');
      enterDigits('1.5');
      engine.evaluate();
      expect(engine.displayValue, '4');
    });

    test('shows running live preview above expression and finalizes on equals', () {
      enterDigits('56');
      expect(engine.displayValue, '56');
      expect(engine.expressionText, isEmpty);

      engine.inputOperator('+');
      expect(engine.displayValue, '56 + ');
      expect(engine.expressionText, isEmpty);

      enterDigits('56');
      expect(engine.displayValue, '56 + 56');
      expect(engine.expressionText, '112');
      expect(engine.justEvaluated, isFalse);

      engine.inputOperator('+');
      enterDigits('4');
      expect(engine.displayValue, '56 + 56 + 4');
      expect(engine.expressionText, '116');
      expect(engine.justEvaluated, isFalse);

      engine.evaluate();
      expect(engine.displayValue, '116');
      expect(engine.expressionText, '56 + 56 + 4 =');
      expect(engine.justEvaluated, isTrue);
    });

    test('starts fresh when typing a digit after equals', () {
      enterDigits('5');
      engine.inputOperator('+');
      enterDigits('5');
      engine.evaluate();
      expect(engine.displayValue, '10');

      enterDigits('7');
      expect(engine.displayValue, '7');
      expect(engine.expressionText, isEmpty);
    });
  });

  group('Scientific functions & DEG/RAD', () {
    test('evaluates trig functions in degrees by default', () {
      engine.inputFunction('sin(');
      enterDigits('30');
      engine.inputCloseParen();
      engine.evaluate();
      expect(engine.displayValue, '0.5');

      engine.inputFunction('cos(');
      enterDigits('90');
      engine.inputCloseParen();
      engine.evaluate();
      expect(engine.displayValue, '0');
    });

    test('evaluates trig functions in radians when toggled', () {
      engine.toggleAngleMode();
      expect(engine.isDegrees, isFalse);

      engine.inputFunction('sin(');
      engine.inputConstant('π');
      engine.inputOperator('÷');
      enterDigits('2');
      engine.inputCloseParen();
      engine.evaluate();
      expect(engine.displayValue, '1');
    });

    test('reports Error for undefined tan(90°) in degrees', () {
      engine.inputFunction('tan(');
      enterDigits('90');
      engine.evaluate();
      expect(engine.displayValue, 'Error');
      expect(engine.hasError, isTrue);
    });

    test('evaluates ln, log, x², x³, √, π, e, and ^', () {
      engine.inputFunction('log(');
      enterDigits('100');
      engine.evaluate();
      expect(engine.displayValue, '2');

      engine.inputFunction('ln(');
      engine.inputConstant('e');
      engine.evaluate();
      expect(engine.displayValue, '1');

      enterDigits('3');
      engine.inputPowerSuffix('²');
      engine.inputOperator('+');
      enterDigits('2');
      engine.inputPowerSuffix('³');
      engine.evaluate();
      expect(engine.displayValue, '17');

      engine.inputFunction('√(');
      enterDigits('81');
      engine.evaluate();
      expect(engine.displayValue, '9');

      enterDigits('2');
      engine.inputOperator('^');
      enterDigits('5');
      engine.evaluate();
      expect(engine.displayValue, '32');

      engine.inputConstant('π');
      engine.evaluate();
      expect(double.parse(engine.displayValue), closeTo(math.pi, 1e-8));
    });

    test('supports implicit multiplication (2π, 2(3+4), 2sin(30))', () {
      enterDigits('2');
      engine.inputOpenParen();
      enterDigits('3');
      engine.inputOperator('+');
      enterDigits('4');
      engine.inputCloseParen();
      engine.evaluate();
      expect(engine.displayValue, '14');

      enterDigits('2');
      engine.inputFunction('sin(');
      enterDigits('30');
      engine.inputCloseParen();
      engine.evaluate();
      expect(engine.displayValue, '1');

      enterDigits('2');
      engine.inputFunction('log(');
      enterDigits('1000');
      engine.inputCloseParen();
      engine.evaluate();
      expect(engine.displayValue, '6');

      engine.inputConstant('e');
      engine.inputOperator('^');
      enterDigits('2');
      engine.evaluate();
      expect(double.parse(engine.displayValue), closeTo(math.exp(2), 1e-8));
    });
  });

  group('Edge cases & input validation', () {
    test('prevents multiple decimal points in a single number', () {
      enterDigits('3.14.15');
      expect(engine.displayValue, '3.1415');
    });

    test('prefixes decimal at start with 0', () {
      engine.inputDecimal();
      enterDigits('5');
      expect(engine.displayValue, '0.5');
    });

    test('replaces consecutive binary operators', () {
      enterDigits('8');
      engine.inputOperator('+');
      engine.inputOperator('×');
      enterDigits('3');
      engine.evaluate();
      expect(engine.displayValue, '24');
    });

    test('shows Error on division by zero without crashing', () {
      enterDigits('9');
      engine.inputOperator('÷');
      enterDigits('0');
      engine.evaluate();
      expect(engine.displayValue, 'Error');
      expect(engine.hasError, isTrue);
    });

    test('shows Error on square root of negative number and ln(0)', () {
      engine.inputFunction('√(');
      engine.inputOperator('−');
      enterDigits('4');
      engine.inputCloseParen();
      engine.evaluate();
      expect(engine.displayValue, 'Error');

      engine.inputFunction('ln(');
      enterDigits('0');
      engine.evaluate();
      expect(engine.displayValue, 'Error');
    });

    test('percent and toggle sign work cleanly', () {
      enterDigits('50');
      engine.applyPercent();
      expect(engine.displayValue, '0.5');

      engine.clear();
      enterDigits('12');
      engine.toggleSign();
      expect(engine.displayValue, '−12');
      engine.toggleSign();
      expect(engine.displayValue, '12');
    });

    test('backspace deletes digits and entire function tokens', () {
      enterDigits('123');
      engine.backspace();
      expect(engine.displayValue, '12');

      engine.clear();
      engine.inputFunction('sin(');
      engine.backspace();
      expect(engine.displayValue, '0');
      expect(engine.expressionText, isEmpty);
    });

    test('auto-resets leading zeros cleanly', () {
      enterDigits('0005');
      expect(engine.displayValue, '5');
    });
  });
}
