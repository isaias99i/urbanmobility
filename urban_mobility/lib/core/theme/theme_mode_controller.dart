import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Controla o ThemeMode do app e persiste a preferência localmente.
class ThemeModeController extends ChangeNotifier {
  ThemeModeController._();

  /// Instância única para facilitar o acesso sem DI por enquanto.
  static final ThemeModeController instance = ThemeModeController._();

  static const String _prefsKey = 'theme_mode';

  ThemeMode _themeMode = ThemeMode.system;

  /// Retorna o ThemeMode atual.
  ThemeMode get themeMode => _themeMode;

  /// Carrega a preferência salva (se existir).
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);

    _themeMode = switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    notifyListeners();
  }

  /// Define e persiste o ThemeMode.
  Future<void> setThemeMode(ThemeMode value) async {
    if (_themeMode == value) {
      return;
    }

    _themeMode = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      switch (value) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
    );
  }
}

