import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Palette d'icônes proposées à l'utilisateur, avec une couleur de fond associée.
/// Couvre les habitudes les plus courantes (eau, sport, lecture, sommeil...)
/// et quelques icônes neutres pour les cas plus originaux.
class OptionIcone {
  final IconData icone;
  final Color couleur;
  const OptionIcone(this.icone, this.couleur);
}

const List<OptionIcone> optionsIcones = [
  OptionIcone(Icons.local_drink, Color(0xFFDCEEF0)), // boire de l'eau
  OptionIcone(Icons.directions_run, Color(0xFFDCEAC4)), // sport / course
  OptionIcone(Icons.fitness_center, Color(0xFFDCEAC4)), // sport / muscu
  OptionIcone(Icons.directions_bike, Color(0xFFDCEAC4)), // vélo
  OptionIcone(Icons.menu_book, Color(0xFFF6D9BD)), // lecture
  OptionIcone(Icons.self_improvement, Color(0xFFEAD9F0)), // méditation
  OptionIcone(Icons.bedtime, Color(0xFFEAD9F0)), // sommeil
  OptionIcone(Icons.restaurant, Color(0xFFF6E2BE)), // repas / nutrition
  OptionIcone(Icons.pool, Color(0xFFDCEEF0)), // natation
  OptionIcone(Icons.directions_walk, Color(0xFFF6D9BD)), // marche
  OptionIcone(Icons.brush, Color(0xFFEAD9F0)), // dessin / créativité
  OptionIcone(Icons.music_note, Color(0xFFF6E2BE)), // musique
  OptionIcone(Icons.school, Color(0xFFDCEAC4)), // étude
  OptionIcone(Icons.savings, Color(0xFFF6D9BD)), // économies
  OptionIcone(Icons.spa, Color(0xFFEAD9F0)), // bien-être
  OptionIcone(Icons.favorite, Color(0xFFF6E2BE)), // santé / coeur
  OptionIcone(Icons.cleaning_services, Color(0xFFDCEEF0)), // ménage
  OptionIcone(Icons.star_outline_rounded, Color(0xFFDCEAC4)), // générique
  OptionIcone(Icons.hexagon_outlined, Color(0xFFF6D9BD)), // générique
  OptionIcone(Icons.diamond_outlined, Color(0xFFEAD9F0)), // générique
];

/// Grille de sélection d'icône + couleur. L'icône sélectionnée est mise en
/// évidence par une bordure. Utilisé dans les dialogues d'ajout/modification.
class SelecteurIcone extends StatelessWidget {
  final IconData? iconeSelectionnee;
  final Color? couleurSelectionnee;
  final void Function(IconData icone, Color couleur) onSelection;

  const SelecteurIcone({
    super.key,
    required this.iconeSelectionnee,
    required this.couleurSelectionnee,
    required this.onSelection,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: optionsIcones.map((option) {
        final estSelectionnee = iconeSelectionnee?.codePoint == option.icone.codePoint;

        return GestureDetector(
          onTap: () => onSelection(option.icone, option.couleur),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: option.couleur,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: estSelectionnee ? AppColors.accent : Colors.transparent,
                width: 2.5,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(option.icone, color: AppColors.brun, size: 22),
          ),
        );
      }).toList(),
    );
  }
}
