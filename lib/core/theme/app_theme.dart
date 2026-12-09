import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static const navy = Color(0xFF142B4A);
  static const navyLight = Color(0xFF203D62);
  static const canvas = Color(0xFFF4F6F9);
  static const mutedText = Color(0xFF667085);

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: navy,
      primary: navy,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: navy,
      foregroundColor: Colors.white,
      centerTitle: false,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF8F9FB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCE2EA)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCE2EA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: navy, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFB42318)),
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: navy,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      bodyMedium: TextStyle(color: Color(0xFF344054)),
    ),
  );
}
