import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'logic/history_controller.dart';
import 'logic/settings_controller.dart';
import 'screens/calculator_screen.dart';
import 'theme/calculator_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsController();
  final history = HistoryController();
  await Future.wait([settings.load(), history.load()]);

  runApp(CalculatorApp(settings: settings, history: history));
}

/// Root widget wiring persisted themes, accent colors, and calculation history.
class CalculatorApp extends StatefulWidget {
  const CalculatorApp({
    super.key,
    this.settings,
    this.history,
  });

  final SettingsController? settings;
  final HistoryController? history;

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  late final SettingsController _settings;
  late final HistoryController _history;
  late final bool _ownsSettings;
  late final bool _ownsHistory;

  @override
  void initState() {
    super.initState();
    _ownsSettings = widget.settings == null;
    _ownsHistory = widget.history == null;
    _settings = widget.settings ?? SettingsController();
    _history = widget.history ?? HistoryController();
    if (_ownsSettings) _settings.load();
    if (_ownsHistory) _history.load();
  }

  @override
  void dispose() {
    if (_ownsSettings) _settings.dispose();
    if (_ownsHistory) _history.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _settings,
      builder: (context, _) {
        final mode = _settings.themeMode;
        final accent = _settings.accentColor;
        final theme = CalculatorTheme.buildThemeData(mode, accent);
        final palette = CalculatorTheme.buildPalette(mode, accent);
        final iconBrightness =
            palette.isDark ? Brightness.light : Brightness.dark;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: iconBrightness,
            statusBarBrightness:
                palette.isDark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: palette.background,
            systemNavigationBarIconBrightness: iconBrightness,
          ),
          child: MaterialApp(
            title: 'Calculator',
            debugShowCheckedModeBanner: false,
            theme: theme,
            home: CalculatorScreen(
              settings: _settings,
              history: _history,
            ),
          ),
        );
      },
    );
  }
}
