import 'package:material_ui/material_ui.dart';

const gold = Color(0xffd6a13a);
final companionTheme = ThemeData(
  brightness: Brightness.dark,
  fontFamily: 'Roboto',
  scaffoldBackgroundColor: const Color(0xff05080d),
  colorScheme: ColorScheme.fromSeed(
    seedColor: gold,
    brightness: Brightness.dark,
    primary: gold,
    surface: const Color(0xff0c1620),
    surfaceContainer: const Color(0xff111d29),
    surfaceContainerLow: const Color(0xff0c1620),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xff05080d),
    foregroundColor: gold,
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
  navigationBarTheme: const NavigationBarThemeData(
    height: 68,
    labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 11)),
  ),
);
