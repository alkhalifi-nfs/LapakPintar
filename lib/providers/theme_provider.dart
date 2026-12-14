import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tema terang/gelap, disimpan agar tetap setelah aplikasi ditutup.
class ThemeProvider extends ChangeNotifier {
  static const _kunci = 'tema_gelap';
  bool _gelap = false;

  bool get gelap => _gelap;
  ThemeMode get mode => _gelap ? ThemeMode.dark : ThemeMode.light;

  Future<void> load() async {
    final pref = await SharedPreferences.getInstance();
    _gelap = pref.getBool(_kunci) ?? false;
    notifyListeners();
  }

  Future<void> toggle() async {
    _gelap = !_gelap;
    notifyListeners();
    final pref = await SharedPreferences.getInstance();
    await pref.setBool(_kunci, _gelap);
  }
}
