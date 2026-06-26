import 'package:flutter/material.dart';

class Habitude {
  final String id;
  String nom;
  List<DateTime> joursCoches;

  // Icône et couleur choisies par l'utilisateur.
  // Restent à `null` pour les habitudes créées avant cette fonctionnalité
  // (l'écran d'accueil leur attribue alors une icône par défaut selon leur position).
  int? iconCodePoint;
  int? couleurValue;

  Habitude({
    required this.id,
    required this.nom,
    List<DateTime>? joursCoches,
    this.iconCodePoint,
    this.couleurValue,
  }) : joursCoches = joursCoches ?? [];

  bool get aUneIconePersonnalisee => iconCodePoint != null && couleurValue != null;

  IconData? get icone =>
      iconCodePoint != null ? IconData(iconCodePoint!, fontFamily: 'MaterialIcons') : null;

  Color? get couleur => couleurValue != null ? Color(couleurValue!) : null;

  void definirIconeEtCouleur(IconData icone, Color couleur) {
    iconCodePoint = icone.codePoint;
    couleurValue = couleur.value;
  }

  bool estCocheLe(DateTime date) {
    return joursCoches.any((d) =>
        d.year == date.year && d.month == date.month && d.day == date.day);
  }

  bool estCocheAujourdhui() => estCocheLe(DateTime.now());

  void toggleJour(DateTime date) {
    if (estCocheLe(date)) {
      joursCoches.removeWhere((d) =>
          d.year == date.year && d.month == date.month && d.day == date.day);
    } else {
      joursCoches.add(date);
    }
  }

  int calculerStreak() {
    int streak = 0;
    DateTime jour = DateTime.now();
    while (joursCoches.any((d) =>
        d.year == jour.year && d.month == jour.month && d.day == jour.day)) {
      streak++;
      jour = jour.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// La plus longue série de jours consécutifs jamais atteinte (pas seulement la série en cours).
  int meilleureSerie() {
    if (joursCoches.isEmpty) return 0;

    // On normalise et trie toutes les dates cochées (sans l'heure) pour pouvoir
    // détecter facilement les suites de jours consécutifs.
    final joursTries = joursCoches
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet()
        .toList()
      ..sort();

    int meilleure = 1;
    int actuelle = 1;
    for (int i = 1; i < joursTries.length; i++) {
      final diff = joursTries[i].difference(joursTries[i - 1]).inDays;
      if (diff == 1) {
        actuelle++;
        if (actuelle > meilleure) meilleure = actuelle;
      } else {
        actuelle = 1;
      }
    }
    return meilleure;
  }

  /// Pourcentage de jours cochés sur les 30 derniers jours (aujourd'hui inclus).
  int tauxReussite30Jours() {
    final aujourdhui = DateTime.now();
    int joursReussis = 0;
    for (int i = 0; i < 30; i++) {
      final jour = aujourdhui.subtract(Duration(days: i));
      if (estCocheLe(jour)) joursReussis++;
    }
    return ((joursReussis / 30) * 100).round();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'joursCoches': joursCoches.map((d) => d.toIso8601String()).toList(),
        'iconCodePoint': iconCodePoint,
        'couleurValue': couleurValue,
      };

  factory Habitude.fromJson(Map<String, dynamic> json) {
    return Habitude(
      id: json['id'],
      nom: json['nom'],
      joursCoches: (json['joursCoches'] as List)
          .map((s) => DateTime.parse(s))
          .toList(),
      iconCodePoint: json['iconCodePoint'],
      couleurValue: json['couleurValue'],
    );
  }
}
