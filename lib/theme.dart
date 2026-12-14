import 'package:material_ui/material_ui.dart';

/// Warna utama hijau (kesan laris dan uang masuk).
const Color kHijau = Color(0xFF2E7D32);
const Color kOranye = Color(0xFFEF6C00);
const Color kMerah = Color(0xFFC62828);

ThemeData _tema(Brightness b) {
  final skema = ColorScheme.fromSeed(seedColor: kHijau, brightness: b);
  final terang = b == Brightness.light;
  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: terang ? const Color(0xFFF3F5F4) : skema.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: terang ? const Color(0xFFF3F5F4) : skema.surface,
      centerTitle: false,
      titleTextStyle: TextStyle(
          fontSize: 22, fontWeight: FontWeight.w700, color: skema.onSurface),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: terang ? Colors.white : skema.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: terang ? Colors.white : skema.surfaceContainerHigh,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: kHijau,
      foregroundColor: Colors.white,
      extendedTextStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
    ),
  );
}

final ThemeData temaTerang = _tema(Brightness.light);
final ThemeData temaGelap = _tema(Brightness.dark);
