import 'package:flutter/material.dart';

// imagine a card with a text field and a button
// primary color (dark): all text
// secondary color (dark): AppBar background
// scaffoldBackgroundColor (light): page background
// secondaryBackgroundColor (light): card background

class ThemeCreator {
  Color primaryColor;
  Color surfaceColor = Colors.white;
  Color textColor = Colors.black;

  ThemeCreator({required this.primaryColor});

  ThemeData create() {
    return ThemeData(
      // General Colors
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: Colors.grey[100],
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        primaryContainer: Color.lerp(primaryColor, Colors.white, 0.9)!,
        onPrimary: Colors.white, // Light text color for dark primary
        secondary: Color.lerp(primaryColor, Colors.white, 0.95)!,
        onSecondary: primaryColor,
        surface: surfaceColor,
        onSurface: Colors.black,
      ),

      // Text Styles
      textTheme: TextTheme(
        bodyLarge: TextStyle(fontSize: 18.0),
        bodyMedium: TextStyle(fontSize: 14.0),
        bodySmall: TextStyle(fontSize: 12.0),
        headlineLarge: TextStyle(
          fontFamily: 'Inter',
          fontSize: 24.0,

          color: textColor,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Inter',
          fontSize: 18.0,

          color: textColor,
          fontWeight: FontWeight.bold,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Inter',
          fontSize: 14.0,

          color: textColor,
          fontWeight: FontWeight.bold,
        ),
      ),

      // appbar theme
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: surfaceColor,
        iconTheme: IconThemeData(color: surfaceColor, size: 32.0),
        elevation: 2.0,
        shadowColor: primaryColor,
      ),

      // list tile theme
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 0.0,
          vertical: 0.0,
        ),
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',

          color: textColor,
          fontWeight: FontWeight.bold,
        ),
        dense: true,
        minVerticalPadding: 0,
      ),

      // Input Fields
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.grey),
        floatingLabelStyle: TextStyle(
          color: primaryColor,
          fontWeight: FontWeight.bold,
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
      ),

      // icon Theme
      iconTheme: IconThemeData(color: primaryColor, size: 24.0),

      // Checkboxes, Radios, Switches
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.all(Colors.transparent),
        checkColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? primaryColor
                  : Colors.transparent,
        ),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color:
                states.contains(WidgetState.selected)
                    ? primaryColor
                    : Colors.grey,
          ),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? primaryColor
                  : Colors.transparent,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(primaryColor),
        trackColor: WidgetStateProperty.all(
          primaryColor.withValues(alpha: 0.5),
        ),
      ),

      // Divider
      dividerTheme: DividerThemeData(color: Colors.grey[300]),

      // tabbed bar
      tabBarTheme: TabBarThemeData(
        labelColor: surfaceColor,
        unselectedLabelColor: textColor,
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: surfaceColor,
          backgroundColor: primaryColor,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: primaryColor, width: 2.0),
          foregroundColor: primaryColor,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          textStyle: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}

ThemeData themeGaruda =
    ThemeCreator(primaryColor: Color.fromARGB(255, 38, 134, 125)).create();

ThemeData themeSangeetSeva =
    ThemeCreator(primaryColor: Color.fromARGB(255, 107, 15, 26)).create();
