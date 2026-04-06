import 'package:flutter/material.dart';

class AppTheme {
  // Brand colours
  static const Color primary = Color(0xFF1565C0);   // deep blue – trustworthy
  static const Color accent  = Color(0xFF0288D1);   // lighter blue
  static const Color success = Color(0xFF2E7D32);   // green for positive actions
  static const Color danger  = Color(0xFFC62828);   // red for delete / call
  static const Color surface = Color(0xFFF5F7FA);
  static const Color card    = Colors.white;

  // WhatsApp green
  static const Color whatsapp = Color(0xFF25D366);
  // Grab green
  static const Color grab     = Color(0xFF00B14F);
  // Google blue
  static const Color google   = Color(0xFF4285F4);

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        letterSpacing: 0.5,
      ),
      elevation: 4,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(70),
        textStyle: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        elevation: 3,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      labelStyle: const TextStyle(fontSize: 20, color: Colors.black87),
      hintStyle: const TextStyle(fontSize: 18, color: Colors.grey),
    ),
    textTheme: const TextTheme(
      displayLarge : TextStyle(fontSize: 32, fontWeight: FontWeight.bold,  color: Colors.black87),
      displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold,  color: Colors.black87),
      displaySmall : TextStyle(fontSize: 24, fontWeight: FontWeight.bold,  color: Colors.black87),
      headlineMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.black87),
      bodyLarge    : TextStyle(fontSize: 20, color: Colors.black87),
      bodyMedium   : TextStyle(fontSize: 18, color: Colors.black87),
      labelLarge   : TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    ),
    cardTheme: CardTheme(
      color: card,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
    ),
    iconTheme: const IconThemeData(size: 32),
    snackBarTheme: const SnackBarThemeData(
      contentTextStyle: TextStyle(fontSize: 18),
    ),
  );
}
