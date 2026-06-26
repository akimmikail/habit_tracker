import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/habitude.dart';
import '../services/theme_service.dart';
import '../theme/app_colors.dart';

class HistoriqueScreen extends StatefulWidget {
  final List<Habitude> habitudes;
  final ThemeService themeService;
  final VoidCallback onChangement;

  const HistoriqueScreen({
    super.key,
    required this.habitudes,
    required this.themeService,
    required this.onChangement,
  });

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  late Habitude _habitudeSelectionnee;
  late DateTime _moisAffiche;

  @override
  void initState() {
    super.initState();
    _habitudeSelectionnee = widget.habitudes.first;
    final maintenant = DateTime.now();
    _moisAffiche = DateTime(maintenant.year, maintenant.month);
  }

  void _moisPrecedent() {
    setState(() => _moisAffiche = DateTime(_moisAffiche.year, _moisAffiche.month - 1));
  }

  void _moisSuivant() {
    setState(() => _moisAffiche = DateTime(_moisAffiche.year, _moisAffiche.month + 1));
  }

  static const _nomsMois = [
    'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.themeService,
      builder: (context, _) {
        final estSombre = widget.themeService.themeSombreActive;
        final fondHaut = estSombre ? AppColorsSombre.fondHaut : AppColors.fondHaut;
        final carte = estSombre ? AppColorsSombre.carte : AppColors.carte;
        final texteFonce = estSombre ? AppColorsSombre.texteFonce : AppColors.texteFonce;
        final texteAttenue = estSombre ? AppColorsSombre.texteAttenue : AppColors.texteAttenue;
        final accent = estSombre ? AppColorsSombre.accent : AppColors.accent;
        final brun = estSombre ? AppColorsSombre.brun : AppColors.brun;

        return Scaffold(
          backgroundColor: fondHaut,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: texteFonce,
            title: Text('Historique',
                style: GoogleFonts.poppins(
                    fontSize: 20, fontWeight: FontWeight.w700, color: texteFonce)),
          ),
          body: Column(
            children: [
              // Sélecteur d'habitude
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: widget.habitudes.map((habitude) {
                    final estSelectionnee = habitude.id == _habitudeSelectionnee.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _habitudeSelectionnee = habitude),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: estSelectionnee ? accent : carte,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            habitude.nom,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: estSelectionnee ? Colors.white : texteFonce,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Navigation mois précédent / suivant
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: _moisPrecedent,
                      icon: Icon(Icons.chevron_left, color: texteFonce),
                    ),
                    Text(
                      '${_nomsMois[_moisAffiche.month - 1]} ${_moisAffiche.year}',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: texteFonce),
                    ),
                    IconButton(
                      onPressed: _moisSuivant,
                      icon: Icon(Icons.chevron_right, color: texteFonce),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Carte statistiques pour l'habitude sélectionnée
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(color: carte, borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatItem(
                          icone: Icons.local_fire_department,
                          valeur: '${_habitudeSelectionnee.calculerStreak()}',
                          label: 'Série actuelle',
                          couleurIcone: brun,
                          texteFonce: texteFonce,
                          texteAttenue: texteAttenue,
                        ),
                      ),
                      _buildSeparateur(texteAttenue),
                      Expanded(
                        child: _buildStatItem(
                          icone: Icons.emoji_events_outlined,
                          valeur: '${_habitudeSelectionnee.meilleureSerie()}',
                          label: 'Meilleure série',
                          couleurIcone: brun,
                          texteFonce: texteFonce,
                          texteAttenue: texteAttenue,
                        ),
                      ),
                      _buildSeparateur(texteAttenue),
                      Expanded(
                        child: _buildStatItem(
                          icone: Icons.bar_chart_rounded,
                          valeur: '${_habitudeSelectionnee.tauxReussite30Jours()}%',
                          label: 'Sur 30 jours',
                          couleurIcone: brun,
                          texteFonce: texteFonce,
                          texteAttenue: texteAttenue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Grille calendrier du mois
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: carte, borderRadius: BorderRadius.circular(20)),
                    child: _buildGrilleCalendrier(texteFonce, texteAttenue, accent),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem({
    required IconData icone,
    required String valeur,
    required String label,
    required Color couleurIcone,
    required Color texteFonce,
    required Color texteAttenue,
  }) {
    return Column(
      children: [
        Icon(icone, color: couleurIcone, size: 20),
        const SizedBox(height: 6),
        Text(valeur, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: texteFonce)),
        const SizedBox(height: 2),
        Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: texteAttenue)),
      ],
    );
  }

  Widget _buildSeparateur(Color texteAttenue) {
    return Container(width: 1, height: 44, color: texteAttenue.withOpacity(0.2));
  }

  Widget _buildGrilleCalendrier(Color texteFonce, Color texteAttenue, Color accent) {
    const labelsJours = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    final premierJourDuMois = DateTime(_moisAffiche.year, _moisAffiche.month, 1);
    final nbJoursDansLeMois = DateTime(_moisAffiche.year, _moisAffiche.month + 1, 0).day;
    // weekday : 1 = lundi ... 7 = dimanche. On veut le nombre de cases vides avant le 1er.
    final decalage = premierJourDuMois.weekday - 1;
    final aujourdhui = DateTime.now();

    return Column(
      children: [
        Row(
          children: labelsJours
              .map((label) => Expanded(
                    child: Center(
                      child: Text(label,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: texteAttenue)),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
          itemCount: decalage + nbJoursDansLeMois,
          itemBuilder: (context, index) {
            if (index < decalage) return const SizedBox();

            final jour = index - decalage + 1;
            final date = DateTime(_moisAffiche.year, _moisAffiche.month, jour);
            final estCoche = _habitudeSelectionnee.estCocheLe(date);
            final estAujourdhui = date.year == aujourdhui.year &&
                date.month == aujourdhui.month &&
                date.day == aujourdhui.day;
            final estFutur = date.isAfter(aujourdhui);

            return GestureDetector(
              onTap: estFutur
                  ? null
                  : () {
                      setState(() => _habitudeSelectionnee.toggleJour(date));
                      widget.onChangement();
                    },
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: estCoche ? accent : Colors.transparent,
                    border: estAujourdhui && !estCoche
                        ? Border.all(color: accent, width: 1.5)
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$jour',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: estCoche
                          ? Colors.white
                          : (estFutur ? texteAttenue.withOpacity(0.4) : texteFonce),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
