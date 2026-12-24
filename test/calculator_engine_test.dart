import 'dart:math' as math;

import 'package:classic_calculator/logic/calculator_engine.dart';
import 'package:classic_calculator/logic/gst_discount_logic.dart';
import 'package:classic_calculator/logic/unit_converter_logic.dart';
import 'package:classic_calculator/models/unit_conversion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CalculatorEngine engine;
  final recorded = <(String, String)>[];

  setUp(() {
    recorded.clear();
    engine = CalculatorEngine(
      onCalculationCompleted: (expr, res) => recorded.add((expr, res)),
    );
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

  group('Basic arithmetic, BODMAS & live preview', () {
    test('respects order of operations (2 + 3 × 4 = 14)', () {
      enterDigits('2');
      engine.inputOperator('+');
      enterDigits('3');
      engine.inputOperator('×');
      enterDigits('4');
      expect(engine.expressionText, '2 + 3 × 4');
      expect(engine.displayValue, '14');
      expect(engine.isShowingPreview, isTrue);

      engine.evaluate();
      expect(engine.displayValue, '14');
      expect(engine.expressionText, '2 + 3 × 4 =');
      expect(engine.justEvaluated, isTrue);
      expect(recorded, [('2 + 3 × 4', '14')]);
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

    test('updates running live preview as expression grows', () {
      enterDigits('56');
      expect(engine.displayValue, '56');
      expect(engine.isShowingPreview, isFalse);

      engine.inputOperator('+');
      enterDigits('56');
      expect(engine.expressionText, '56 + 56');
      expect(engine.displayValue, '112');
      expect(engine.isShowingPreview, isTrue);

      engine.inputOperator('+');
      enterDigits('4');
      expect(engine.expressionText, '56 + 56 + 4');
      expect(engine.displayValue, '116');
      expect(engine.isShowingPreview, isTrue);

      engine.evaluate();
      expect(engine.displayValue, '116');
      expect(engine.expressionText, '56 + 56 + 4 =');
      expect(engine.justEvaluated, isTrue);
    });

    test('supports chaining after equals and starting fresh on digit', () {
      enterDigits('10');
      engine.inputOperator('÷');
      enterDigits('4');
      engine.evaluate();
      expect(engine.displayValue, '2.5');

      engine.inputOperator('+');
      enterDigits('1.5');
      engine.evaluate();
      expect(engine.displayValue, '4');

      enterDigits('7');
      expect(engine.displayValue, '7');
      expect(engine.expressionText, '7');
    });
  });

  group('Scientific, inverse trig & factorial', () {
    test('evaluates trig and inverse trig in DEG and RAD', () {
      engine.inputFunction('sin(');
      enterDigits('30');
      engine.inputCloseParen();
      engine.evaluate();
      expect(engine.displayValue, '0.5');

      engine.inputFunction('sin⁻¹(');
      enterDigits('0.5');
      engine.inputCloseParen();
      engine.evaluate();
      expect(engine.displayValue, '30');

      engine.inputFunction('cos⁻¹(');
      enterDigits('0');
      engine.inputCloseParen();
      engine.evaluate();
      expect(engine.displayValue, '90');

      engine.inputFunction('tan⁻¹(');
      enterDigits('1');
      engine.inputCloseParen();
      engine.evaluate();
      expect(engine.displayValue, '45');

      // Switch to RAD
      engine.toggleAngleMode();
      engine.inputFunction('sin⁻¹(');
      enterDigits('1');
      engine.evaluate();
      expect(double.parse(engine.displayValue), closeTo(math.pi / 2, 1e-8));
    });

    test('handles inverse trig domain errors gracefully', () {
      engine.inputFunction('sin⁻¹(');
      enterDigits('2');
      engine.evaluate();
      expect(engine.displayValue, 'Error');
      expect(engine.hasError, isTrue);
    });

    test('evaluates factorials and guards invalid factorials', () {
      enterDigits('5');
      engine.inputFactorial();
      engine.evaluate();
      expect(engine.displayValue, '120');

      enterDigits('0');
      engine.inputFactorial();
      engine.evaluate();
      expect(engine.displayValue, '1');

      enterDigits('2.5');
      engine.inputFactorial();
      engine.evaluate();
      expect(engine.displayValue, 'Error');

      enterDigits('200');
      engine.inputFactorial();
      engine.evaluate();
      expect(engine.displayValue, 'Error');
    });

    test('evaluates ln, log, x², √, π, e, and ^', () {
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
      engine.inputFunction('√(');
      enterDigits('81');
      engine.inputCloseParen();
      engine.evaluate();
      expect(engine.displayValue, '18');

      enterDigits('2');
      engine.inputOperator('^');
      enterDigits('5');
      engine.evaluate();
      expect(engine.displayValue, '32');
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
    });
  });

  group('Memory & edge cases', () {
    test('MC, MR, M+, M- manage stored value and badge flag', () {
      expect(engine.hasMemory, isFalse);

      enterDigits('25');
      engine.memoryAdd();
      expect(engine.hasMemory, isTrue);
      expect(engine.memoryValueDisplay, '25');

      engine.clear();
      enterDigits('5');
      engine.memorySubtract();
      expect(engine.memoryValueDisplay, '20');

      engine.clear();
      engine.memoryRecall();
      expect(engine.displayValue, '20');

      engine.memoryClear();
      expect(engine.hasMemory, isFalse);
    });

    test('insertValue inserts history result cleanly', () {
      enterDigits('10');
      engine.inputOperator('+');
      engine.insertValue('25');
      engine.evaluate();
      expect(engine.displayValue, '35');
    });

    test('prevents multiple decimals, replaces operators, handles /0', () {
      enterDigits('3.14.15');
      expect(engine.displayValue, '3.1415');

      engine.clear();
      enterDigits('8');
      engine.inputOperator('+');
      engine.inputOperator('×');
      enterDigits('3');
      engine.evaluate();
      expect(engine.displayValue, '24');

      engine.clear();
      enterDigits('9');
      engine.inputOperator('÷');
      enterDigits('0');
      engine.evaluate();
      expect(engine.displayValue, 'Error');
    });

    test('backspace removes full inverse trig token', () {
      engine.inputFunction('sin⁻¹(');
      engine.backspace();
      expect(engine.expressionText, isEmpty);
      expect(engine.displayValue, '0');
    });
  });

  group('GST & Discount and Unit Converter logic', () {
    test('calculates Add GST, Remove GST, and Discount accurately', () {
      final add = calculateGstOrDiscount(
        amount: 1000,
        ratePercent: 18,
        mode: GstToolMode.addGst,
      );
      expect(add.netAmount, 1000);
      expect(add.adjustmentAmount, 180);
      expect(add.totalAmount, 1180);

      final remove = calculateGstOrDiscount(
        amount: 1180,
        ratePercent: 18,
        mode: GstToolMode.removeGst,
      );
      expect(remove.netAmount, closeTo(1000, 1e-6));
      expect(remove.adjustmentAmount, closeTo(180, 1e-6));

      final discount = calculateGstOrDiscount(
        amount: 500,
        ratePercent: 20,
        mode: GstToolMode.discount,
      );
      expect(discount.adjustmentAmount, 100);
      expect(discount.totalAmount, 400);
    });

    test('converts length, weight, temperature, and digital storage', () {
      final km = UnitCatalog.lengthUnits.firstWhere((u) => u.id == 'km');
      final m = UnitCatalog.lengthUnits.firstWhere((u) => u.id == 'm');
      expect(convertUnit(value: 2.5, from: km, to: m), 2500);

      final kg = UnitCatalog.weightUnits.firstWhere((u) => u.id == 'kg');
      final g = UnitCatalog.weightUnits.firstWhere((u) => u.id == 'g');
      expect(convertUnit(value: 1.5, from: kg, to: g), 1500);

      final c = UnitCatalog.temperatureUnits.firstWhere((u) => u.id == 'c');
      final f = UnitCatalog.temperatureUnits.firstWhere((u) => u.id == 'f');
      final k = UnitCatalog.temperatureUnits.firstWhere((u) => u.id == 'k');
      expect(convertUnit(value: 100, from: c, to: f), closeTo(212, 1e-9));
      expect(convertUnit(value: 0, from: c, to: k), closeTo(273.15, 1e-9));

      final gb = UnitCatalog.storageUnits.firstWhere((u) => u.id == 'gb');
      final mb = UnitCatalog.storageUnits.firstWhere((u) => u.id == 'mb');
      expect(convertUnit(value: 2, from: gb, to: mb), 2048);
    });
  });
}
