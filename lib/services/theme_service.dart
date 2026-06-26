import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gère le thème clair/sombre de l'application.
/// Notifie automatiquement tous les écrans qui l'écoutent quand le thème change,
/// et sauvegarde le choix de l'utilisateur pour qu'il soit conservé au redémarrage.
class ThemeService extends ChangeNotifier {
  static const _cleStockage = 'theme_sombre_active';

  bool _themeSombreActive = false;

  bool get themeSombreActive => _themeSombreActive;

  ThemeMode get themeMode => _themeSombreActive ? ThemeMode.dark : ThemeMode.light;

  /// Charge la préférence sauvegardée. À appeler une fois au démarrage de l'app.
  Future<void> charger() async {
    final prefs = await SharedPreferences.getInstance();
    _themeSombreActive = prefs.getBool(_cleStockage) ?? false;
    notifyListeners();
  }

  Future<void> definirThemeSombre(bool actif) async {
    _themeSombreActive = actif;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_cleStockage, actif);
  }
}