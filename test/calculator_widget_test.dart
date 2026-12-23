import 'package:classic_calculator/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpWithSize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(const CalculatorApp());
    await tester.pumpAndSettle();
  }

  testWidgets('Portrait renders standard 4x5 layout without overflow', (
    tester,
  ) async {
    await pumpWithSize(tester, const Size(375, 812));

    expect(find.text('AC'), findsOneWidget);
    expect(find.text('±'), findsOneWidget);
    expect(find.text('%'), findsOneWidget);
    expect(find.text('÷'), findsOneWidget);
    expect(find.text('×'), findsOneWidget);
    expect(find.text('−'), findsOneWidget);
    expect(find.text('+'), findsOneWidget);
    expect(find.text('='), findsOneWidget);
    expect(find.text('sin'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Small portrait phone (320x568) renders with no overflow', (
    tester,
  ) async {
    await pumpWithSize(tester, const Size(320, 568));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Landscape switches to full scientific layout with no overflow', (
    tester,
  ) async {
    await pumpWithSize(tester, const Size(812, 375));

    for (final label in [
      'sin',
      'cos',
      'tan',
      'ln',
      'log',
      'x²',
      'x³',
      '√',
      'π',
      'e',
      '(',
      ')',
      '^',
    ]) {
      expect(find.text(label), findsOneWidget, reason: 'Missing $label');
    }
    expect(find.text('DEG'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Small landscape phone (568x320) renders with no overflow', (
    tester,
  ) async {
    await pumpWithSize(tester, const Size(568, 320));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tap calculation and swipe-to-delete update the display', (
    tester,
  ) async {
    await pumpWithSize(tester, const Size(375, 812));

    await tester.tap(find.text('7'));
    await tester.pump();
    await tester.tap(find.text('8'));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('display_result_text'))).data,
      '78',
    );

    // Swipe horizontally on the display area to delete the last digit.
    await tester.fling(
      find.byKey(const Key('calculator_display_swipe_area')),
      const Offset(-180, 0),
      800,
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('display_result_text'))).data,
      '7',
    );

    await tester.tap(find.text('×'));
    await tester.pump();
    await tester.tap(find.text('6'));
    await tester.pump();
    await tester.tap(find.text('='));
    await tester.pump();

    expect(
      tester.widget<Text>(find.byKey(const Key('display_result_text'))).data,
      '42',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const Key('display_expression_text')))
          .data,
      '7 × 6 =',
    );
  });

  testWidgets('Landscape DEG/RAD toggle changes trig evaluation', (
    tester,
  ) async {
    await pumpWithSize(tester, const Size(812, 375));

    // Toggle from DEG -> RAD using the display badge.
    await tester.tap(find.byKey(const Key('display_angle_mode_toggle')));
    await tester.pump();
    expect(find.text('RAD'), findsWidgets);

    await tester.tap(find.text('sin'));
    await tester.pump();
    await tester.tap(find.text('π'));
    await tester.pump();
    await tester.tap(find.text('÷'));
    await tester.pump();
    await tester.tap(find.text('2'));
    await tester.pump();
    await tester.tap(find.text('='));
    await tester.pump();

    expect(
      tester.widget<Text>(find.byKey(const Key('display_result_text'))).data,
      '1',
    );
  });

  testWidgets('Switches dynamically between portrait and landscape with insets', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetPadding();
    });

    await tester.pumpWidget(const CalculatorApp());
    await tester.pumpAndSettle();
    expect(find.text('sin'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('9'));
    await tester.pump();

    // Rotate to landscape with side safe-area insets.
    tester.view.physicalSize = const Size(844, 390);
    tester.view.padding = const FakeViewPadding(left: 47, right: 47, bottom: 21);
    await tester.pumpAndSettle();
    expect(find.text('sin'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('display_result_text'))).data,
      '9',
    );
    expect(tester.takeException(), isNull);

    // Rotate back to portrait.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    await tester.pumpAndSettle();
    expect(find.text('sin'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Shows live preview above expression and bold result on equals', (
    tester,
  ) async {
    await pumpWithSize(tester, const Size(375, 812));

    await tester.tap(find.text('5'));
    await tester.pump();
    await tester.tap(find.text('6'));
    await tester.pump();
    await tester.tap(find.text('+'));
    await tester.pump();
    await tester.tap(find.text('5'));
    await tester.pump();
    await tester.tap(find.text('6'));
    await tester.pump();

    expect(
      tester.widget<Text>(find.byKey(const Key('display_result_text'))).data,
      '56 + 56',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const Key('display_expression_text')))
          .data,
      '112',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const Key('display_result_text')))
          .style
          ?.fontWeight,
      FontWeight.w300,
    );

    // Continue typing `+4` and verify the live preview updates to `116`.
    await tester.tap(find.text('+'));
    await tester.pump();
    await tester.tap(find.text('4'));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('display_result_text'))).data,
      '56 + 56 + 4',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const Key('display_expression_text')))
          .data,
      '116',
    );

    await tester.tap(find.text('='));
    await tester.pump();

    final finalResultWidget = tester.widget<Text>(
      find.byKey(const Key('display_result_text')),
    );
    expect(finalResultWidget.data, '116');
    expect(finalResultWidget.style?.fontWeight, FontWeight.w600);
    expect(
      tester
          .widget<Text>(find.byKey(const Key('display_expression_text')))
          .data,
      '56 + 56 + 4 =',
    );
  });

  testWidgets('Portrait Sci/Basic toggle switches layout and keeps state', (
    tester,
  ) async {
    await pumpWithSize(tester, const Size(375, 812));

    // Starts in Basic mode with Sci toggle button visible.
    expect(find.text('Sci'), findsOneWidget);
    expect(find.text('sin'), findsNothing);

    await tester.tap(find.text('5'));
    await tester.pump();
    await tester.tap(find.text('6'));
    await tester.pump();
    await tester.tap(find.text('+'));
    await tester.pump();

    // Switch to Scientific in portrait without rotating.
    await tester.tap(find.byKey(const Key('scientific_mode_toggle')));
    await tester.pumpAndSettle();

    expect(find.text('Basic'), findsOneWidget);
    for (final label in [
      'sin',
      'cos',
      'tan',
      'ln',
      'log',
      'x²',
      'x³',
      '√',
      'π',
      'e',
      '(',
      ')',
      '^',
    ]) {
      expect(find.text(label), findsOneWidget, reason: 'Missing $label');
    }
    // Current expression is preserved.
    expect(
      tester.widget<Text>(find.byKey(const Key('display_result_text'))).data,
      '56 + ',
    );
    expect(tester.takeException(), isNull);

    // Switch back to Basic and verify state is still preserved.
    await tester.tap(find.byKey(const Key('scientific_mode_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Sci'), findsOneWidget);
    expect(find.text('sin'), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const Key('display_result_text'))).data,
      '56 + ',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Small portrait phone (320x568) scientific mode has no overflow', (
    tester,
  ) async {
    await pumpWithSize(tester, const Size(320, 568));
    await tester.tap(find.byKey(const Key('scientific_mode_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('sin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
