import 'package:flutter/material.dart';

/// Palette du thème clair (existante, inchangée).
class AppColors {
  static const fondHaut = Color(0xFFF3E9E2);
  static const fondBas = Color(0xFFF0D7C4);
  static const peche = Color(0xFFF6D2AE);
  static const brun = Color(0xFF4A2F23);
  static const accent = Color(0xFFE8763A);
  static const texteFonce = Color(0xFF2B2118);
  static const texteAttenue = Color(0xFF8C7B6E);
  static const carte = Color(0xFFFFFFFF);
}

/// Palette du thème sombre, avec les mêmes rôles de couleur que AppColors
/// (mêmes noms côté usage, valeurs adaptées à un fond sombre).
class AppColorsSombre {
  static const fondHaut = Color(0xFF1E1812);
  static const fondBas = Color(0xFF15110D);
  static const peche = Color(0xFF4A3A2C);
  static const brun = Color(0xFFE8D9C8);
  static const accent = Color(0xFFE8763A);
  static const texteFonce = Color(0xFFF3E9E2);
  static const texteAttenue = Color(0xFFA8998A);
  static const carte = Color(0xFF2A231C);
}