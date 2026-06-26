import 'package:flutter/material.dart';
import '../models/habitude.dart';
import '../theme/app_colors.dart';

class HabitudeCard extends StatelessWidget {
  final Habitude habitude;
  final Color couleurIconeParDefaut;
  final IconData iconeParDefaut;
  final Color couleurCarte;
  final Color couleurTexte;
  final Color couleurTexteAttenue;
  final VoidCallback onToggle;
  final VoidCallback onModifier;

  const HabitudeCard({
    super.key,
    required this.habitude,
    required this.couleurIconeParDefaut,
    required this.iconeParDefaut,
    this.couleurCarte = AppColors.carte,
    this.couleurTexte = AppColors.texteFonce,
    this.couleurTexteAttenue = AppColors.texteAttenue,
    required this.onToggle,
    required this.onModifier,
  });

  @override
  Widget build(BuildContext context) {
    final estCochee = habitude.estCocheAujourdhui();
    final streak = habitude.calculerStreak();

    // On utilise l'icône/couleur choisie par l'utilisateur si elle existe,
    // sinon on retombe sur celle attribuée par défaut (anciennes habitudes).
    final icone = habitude.icone ?? iconeParDefaut;
    final couleurIcone = habitude.couleur ?? couleurIconeParDefaut;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: couleurCarte,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: InkWell(
        onTap: onModifier,
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: [
            GestureDetector(
              onTap: onToggle,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: estCochee ? AppColors.accent : Colors.transparent,
                  border: Border.all(color: estCochee ? AppColors.accent : Colors.grey[300]!, width: 2),
                ),
                child: estCochee ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
              ),
            ),
            const SizedBox(width: 14),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: couleurIcone, borderRadius: BorderRadius.circular(14)),
              alignment: Alignment.center,
              child: Icon(icone, color: AppColors.brun, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(habitude.nom,
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: couleurTexte)),
                  const SizedBox(height: 4),
                  Text(
                    streak > 0 ? 'Série de $streak jour${streak > 1 ? 's' : ''}' : 'Pas encore de série',
                    style: TextStyle(fontSize: 12, color: couleurTexteAttenue),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
