import 'package:classic_calculator/logic/history_controller.dart';
import 'package:classic_calculator/logic/settings_controller.dart';
import 'package:classic_calculator/main.dart';
import 'package:classic_calculator/theme/calculator_theme.dart';
import 'package:classic_calculator/widgets/calculator_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpApp(
    WidgetTester tester,
    Size size, {
    SettingsController? settings,
    HistoryController? history,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      CalculatorApp(settings: settings, history: history),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Portrait renders modern calculator with memory row and no overflow', (
    tester,
  ) async {
    await pumpApp(tester, const Size(390, 844));
    expect(find.text('MC'), findsOneWidget);
    expect(find.text('MR'), findsOneWidget);
    expect(find.text('M+'), findsOneWidget);
    expect(find.text('M-'), findsOneWidget);
    expect(find.text('Sci'), findsOneWidget);
    expect(find.text('GST'), findsOneWidget);
    expect(find.text('Units'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Small portrait phone (320x568) renders Basic and Sci cleanly', (
    tester,
  ) async {
    await pumpApp(tester, const Size(320, 568));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('scientific_mode_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('sin'), findsOneWidget);
    expect(find.text('n!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Landscape switches to scientific + memory layout with INV toggle', (
    tester,
  ) async {
    await pumpApp(tester, const Size(844, 390));

    for (final label in [
      'DEG',
      'INV',
      '(',
      ')',
      'sin',
      'cos',
      'tan',
      '√',
      'ln',
      'log',
      'x²',
      'xʸ',
      'n!',
      'π',
      'e',
      'MC',
      'MR',
      'M+',
      'M-',
    ]) {
      expect(find.text(label), findsWidgets, reason: 'Missing $label');
    }
    expect(tester.takeException(), isNull);

    // Toggle INV and verify inverse trig labels appear.
    await tester.tap(find.text('INV'));
    await tester.pump();
    expect(find.text('sin⁻¹'), findsOneWidget);
    expect(find.text('cos⁻¹'), findsOneWidget);
    expect(find.text('tan⁻¹'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Small landscape phone (568x320) renders with no overflow', (
    tester,
  ) async {
    await pumpApp(tester, const Size(568, 320));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Theme & Accent selector updates and persists choice', (
    tester,
  ) async {
    final settings = SettingsController();
    await settings.load();
    await pumpApp(tester, const Size(390, 844), settings: settings);

    await tester.tap(find.byKey(const Key('open_theme_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('theme_mode_amoled')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('accent_emerald')));
    await tester.pumpAndSettle();

    expect(settings.themeMode, AppThemeMode.amoled);
    expect(settings.accentColor, AppAccentColor.emerald);

    final reloaded = SettingsController();
    await reloaded.load();
    expect(reloaded.themeMode, AppThemeMode.amoled);
    expect(reloaded.accentColor, AppAccentColor.emerald);
    settings.dispose();
    reloaded.dispose();
  });

  testWidgets('History saves calculation, inserts result, and clears all', (
    tester,
  ) async {
    final history = HistoryController();
    await history.load();
    await pumpApp(tester, const Size(390, 844), history: history);

    await tester.tap(find.text('7'));
    await tester.pump();
    await tester.tap(find.text('×'));
    await tester.pump();
    await tester.tap(find.text('6'));
    await tester.pump();
    await tester.tap(find.widgetWithText(CalculatorButton, '='));
    await tester.pump();

    expect(history.items.length, 1);
    expect(history.items.first.result, '42');

    // Open history bottom sheet and tap item to insert result.
    await tester.tap(find.byKey(const Key('open_history_button')));
    await tester.pumpAndSettle();
    expect(find.text('7 × 6'), findsOneWidget);
    await tester.tap(find.text('7 × 6'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('display_result_text'))).data,
      '42',
    );

    // Clear all history.
    await tester.tap(find.byKey(const Key('open_history_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('clear_history_button')));
    await tester.pumpAndSettle();
    expect(find.text('No calculations yet'), findsOneWidget);
    history.dispose();
  });

  testWidgets('Memory badge appears when value stored via M+ and hides on MC', (
    tester,
  ) async {
    await pumpApp(tester, const Size(390, 844));
    expect(find.byKey(const Key('memory_badge')), findsNothing);

    await tester.tap(find.text('9'));
    await tester.pump();
    await tester.tap(find.text('M+'));
    await tester.pump();
    expect(find.byKey(const Key('memory_badge')), findsOneWidget);

    await tester.tap(find.text('MC'));
    await tester.pump();
    expect(find.byKey(const Key('memory_badge')), findsNothing);
  });

  testWidgets('GST & Discount and Unit Converter tools work cleanly', (
    tester,
  ) async {
    await pumpApp(tester, const Size(390, 844));

    // Switch to GST tool.
    await tester.tap(find.byKey(const Key('mode_tab_gst')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('gst_amount_input')), '1000');
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('gst_total_value'))).data,
      '1,180.00',
    );

    // Switch to Unit Converter tool.
    await tester.tap(find.byKey(const Key('mode_tab_converter')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('converter_from_input')),
      '2',
    );
    await tester.pump();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('converter_to_input')))
          .controller
          ?.text,
      '2000',
    );
    expect(tester.takeException(), isNull);
  });
}
