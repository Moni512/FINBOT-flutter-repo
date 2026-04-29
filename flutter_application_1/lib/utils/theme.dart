import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme({double fontSize = 16.0}) {
    return ThemeData(
      primaryColor: const Color(0xFF230B11),
      scaffoldBackgroundColor: const Color.fromARGB(255, 48, 141, 202),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF230B11),
        titleTextStyle: TextStyle(
          color: Color.fromARGB(255, 14, 12, 12),
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: Colors.black87, fontSize: fontSize),
        bodyMedium: TextStyle(color: Colors.black54, fontSize: fontSize * 0.875),
      ),
      cardColor: Colors.blue[50],
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF230B11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          foregroundColor: Colors.white,
        ),
      ),
      colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.blue)
          .copyWith(secondary: Colors.redAccent),
    );
  }

  static ThemeData darkTheme({double fontSize = 16.0}) {
    return ThemeData(
      primaryColor: const Color(0xFF4EEEEC),
      scaffoldBackgroundColor: const Color(0xFF121212),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFE5CB0B),
        titleTextStyle: TextStyle(
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.black),
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: Colors.white, fontSize: fontSize),
        bodyMedium: TextStyle(color: Colors.white70, fontSize: fontSize * 0.875),
      ),
      cardColor: Colors.grey[850],
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF7EE781),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          foregroundColor: Colors.black,
        ),
      ),
      colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.amber)
          .copyWith(secondary: Colors.redAccent),
    );
  }
}