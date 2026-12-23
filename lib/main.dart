import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/calculator_screen.dart';
import 'theme/calculator_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: CalculatorTheme.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const CalculatorApp());
}

/// Root widget for the classic responsive Flutter calculator app.
class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: CalculatorTheme.background,
        colorScheme: const ColorScheme.dark(
          surface: CalculatorTheme.background,
          primary: CalculatorTheme.operatorButton,
        ),
      ),
      home: const CalculatorScreen(),
    );
  }
}
