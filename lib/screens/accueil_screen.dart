import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habitude.dart';
import '../widgets/habitude_card.dart';
import '../widgets/selecteur_icone.dart';
import '../services/theme_service.dart';
import '../theme/app_colors.dart';
import 'profil_screen.dart';
import 'parametres_screen.dart';
import 'historique_screen.dart';

class AccueilScreen extends StatefulWidget {
  final ThemeService themeService;

  const AccueilScreen({super.key, required this.themeService});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  List<Habitude> _habitudes = [];
  String _prenom = '';
  bool _chargementTermine = false;

  final List<Map<String, dynamic>> _stylesIcones = const [
    {'couleur': Color(0xFFF6D9BD), 'icone': Icons.hexagon_outlined},
    {'couleur': Color(0xFFDCEAC4), 'icone': Icons.star_outline_rounded},
    {'couleur': Color(0xFFEAD9F0), 'icone': Icons.diamond_outlined},
    {'couleur': Color(0xFFF6E2BE), 'icone': Icons.change_history_rounded},
    {'couleur': Color(0xFFDCEEF0), 'icone': Icons.blur_circular},
  ];

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final prefs = await SharedPreferences.getInstance();
    final donnees = prefs.getString('habitudes');
    if (donnees != null) {
      final liste = jsonDecode(donnees) as List;
      _habitudes = liste.map((h) => Habitude.fromJson(h)).toList();
    } else {
      _habitudes = [
        Habitude(id: '1', nom: 'Boire de l\'eau'),
        Habitude(id: '2', nom: 'Méditer pour se détendre'),
        Habitude(id: '3', nom: 'Faire du sport'),
      ];
    }
    _prenom = prefs.getString('prenom_utilisateur') ?? '';
    setState(() => _chargementTermine = true);
  }

  Future<void> _sauvegarder() async {
    final prefs = await SharedPreferences.getInstance();
    final donnees = jsonEncode(_habitudes.map((h) => h.toJson()).toList());
    await prefs.setString('habitudes', donnees);
  }

  Future<void> _ouvrirProfil() async {
    final nouveauPrenom = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => ProfilScreen(prenomActuel: _prenom)),
    );
    if (nouveauPrenom != null) {
      setState(() => _prenom = nouveauPrenom);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('prenom_utilisateur', nouveauPrenom);
    }
  }

  void _ouvrirParametres() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ParametresScreen(themeService: widget.themeService)),
    );
  }

  void _ouvrirHistorique() {
    if (_habitudes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajoute au moins une habitude pour voir ton historique.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoriqueScreen(
          habitudes: _habitudes,
          themeService: widget.themeService,
          onChangement: _sauvegarder,
        ),
      ),
    ).then((_) => setState(() {})); // rafraîchit l'accueil si des jours ont été cochés/décochés
  }

  void _toggleCoche(Habitude habitude) {
    setState(() {
      if (habitude.estCocheAujourdhui()) {
        habitude.joursCoches.removeWhere((d) =>
            d.year == DateTime.now().year &&
            d.month == DateTime.now().month &&
            d.day == DateTime.now().day);
      } else {
        habitude.joursCoches.add(DateTime.now());
      }
    });
    _sauvegarder();
  }

  void _supprimer(String id) {
    setState(() => _habitudes.removeWhere((h) => h.id == id));
    _sauvegarder();
  }

  void _ouvrirDialogueModification(Habitude habitude) {
    final controleur = TextEditingController(text: habitude.nom);
    IconData? iconeChoisie = habitude.icone;
    Color? couleurChoisie = habitude.couleur;
    final estSombre = widget.themeService.themeSombreActive;
    final texteAttenue = estSombre ? AppColorsSombre.texteAttenue : AppColors.texteAttenue;
    final brun = estSombre ? AppColorsSombre.brun : AppColors.brun;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialogue) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Modifier l\'habitude'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(controller: controleur, autofocus: true),
              const SizedBox(height: 16),
              Text('Choisis une icône',
                  style: TextStyle(fontSize: 13, color: texteAttenue)),
              const SizedBox(height: 8),
              SelecteurIcone(
                iconeSelectionnee: iconeChoisie,
                couleurSelectionnee: couleurChoisie,
                onSelection: (icone, couleur) {
                  setStateDialogue(() {
                    iconeChoisie = icone;
                    couleurChoisie = couleur;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: brun,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                final texte = controleur.text.trim();
                if (texte.isNotEmpty) {
                  setState(() {
                    habitude.nom = texte;
                    if (iconeChoisie != null && couleurChoisie != null) {
                      habitude.definirIconeEtCouleur(iconeChoisie!, couleurChoisie!);
                    }
                  });
                  _sauvegarder();
                  Navigator.pop(context);
                }
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  void _ouvrirDialogueAjout() {
    final controleur = TextEditingController();
    IconData iconeChoisie = optionsIcones.first.icone;
    Color couleurChoisie = optionsIcones.first.couleur;
    final estSombre = widget.themeService.themeSombreActive;
    final texteAttenue = estSombre ? AppColorsSombre.texteAttenue : AppColors.texteAttenue;
    final brun = estSombre ? AppColorsSombre.brun : AppColors.brun;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialogue) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Nouvelle habitude'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controleur,
                decoration: const InputDecoration(hintText: 'Ex: Méditer 10 minutes'),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              Text('Choisis une icône',
                  style: TextStyle(fontSize: 13, color: texteAttenue)),
              const SizedBox(height: 8),
              SelecteurIcone(
                iconeSelectionnee: iconeChoisie,
                couleurSelectionnee: couleurChoisie,
                onSelection: (icone, couleur) {
                  setStateDialogue(() {
                    iconeChoisie = icone;
                    couleurChoisie = couleur;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: brun,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                final texte = controleur.text.trim();
                if (texte.isNotEmpty) {
                  setState(() {
                    final nouvelleHabitude = Habitude(id: DateTime.now().toString(), nom: texte);
                    nouvelleHabitude.definirIconeEtCouleur(iconeChoisie, couleurChoisie);
                    _habitudes.add(nouvelleHabitude);
                  });
                  _sauvegarder();
                  Navigator.pop(context);
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  String _salutationComplete() {
    final h = DateTime.now().hour;
    final salut = h < 18 ? 'Bonjour' : 'Bonsoir';
    return _prenom.isEmpty ? salut : '$salut, $_prenom';
  }

  String _dateFormatee() {
    const jours = ['lundi','mardi','mercredi','jeudi','vendredi','samedi','dimanche'];
    const mois = ['janvier','février','mars','avril','mai','juin','juillet','août','septembre','octobre','novembre','décembre'];
    final now = DateTime.now();
    return '${jours[now.weekday - 1]} ${now.day} ${mois[now.month - 1]}';
  }

  List<DateTime> _semaineActuelle() {
    final aujourdhui = DateTime.now();
    final lundi = aujourdhui.subtract(Duration(days: aujourdhui.weekday - 1));
    return List.generate(7, (i) => lundi.add(Duration(days: i)));
  }

  Widget _buildEntete(Color accent, Color texteFonce, Color texteAttenue, Color peche, Color brun) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('HABIT',
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3,
                        color: accent)),
                const SizedBox(height: 8),
                Text(_salutationComplete(),
                    style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: texteFonce)),
                const SizedBox(height: 6),
                Text(_dateFormatee(), style: TextStyle(fontSize: 14, color: texteAttenue)),
              ],
            ),
          ),
          IconButton(
            onPressed: _ouvrirParametres,
            icon: Icon(Icons.settings_outlined, color: texteAttenue),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: _ouvrirProfil,
            child: CircleAvatar(
              radius: 24,
              backgroundColor: peche,
              child: Text(
                _prenom.isNotEmpty ? _prenom[0].toUpperCase() : '?',
                style: TextStyle(color: brun, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSemaine(Color texteAttenue, Color texteFonce, Color carte) {
    final jours = _semaineActuelle();
    const labels = ['Lun','Mar','Mer','Jeu','Ven','Sam','Dim'];
    final aujourdhui = DateTime.now();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        children: List.generate(7, (i) {
          final jour = jours[i];
          final estAujourdhui = jour.year == aujourdhui.year &&
              jour.month == aujourdhui.month &&
              jour.day == aujourdhui.day;
          return Expanded(
            child: Column(
              children: [
                Text(labels[i], style: TextStyle(fontSize: 12, color: texteAttenue)),
                const SizedBox(height: 8),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: estAujourdhui ? texteFonce : carte,
                  ),
                  alignment: Alignment.center,
                  child: Text('${jour.day}',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: estAujourdhui ? carte : texteFonce)),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCarteResume(Color peche, Color texteFonce, Color brun, Color carte) {
    final total = _habitudes.length;
    final fait = _habitudes.where((h) => h.estCocheAujourdhui()).length;
    final progression = total == 0 ? 0.0 : fait / total;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: peche, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reste régulier !',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: texteFonce)),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progression,
              minHeight: 8,
              backgroundColor: carte.withOpacity(0.5),
              valueColor: AlwaysStoppedAnimation(brun),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(shape: BoxShape.circle, color: brun),
                child: Icon(Icons.check, color: carte, size: 16),
              ),
              const SizedBox(width: 10),
              Text('$fait/$total',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: texteFonce)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'habitudes complétées aujourd\'hui',
                  style: TextStyle(fontSize: 13, color: texteFonce),
                ),
              ),
              Icon(Icons.local_fire_department, color: brun, size: 26),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_chargementTermine) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return AnimatedBuilder(
      animation: widget.themeService,
      builder: (context, _) {
        final estSombre = widget.themeService.themeSombreActive;
        final fondHaut = estSombre ? AppColorsSombre.fondHaut : AppColors.fondHaut;
        final fondBas = estSombre ? AppColorsSombre.fondBas : AppColors.fondBas;
        final peche = estSombre ? AppColorsSombre.peche : AppColors.peche;
        final brun = estSombre ? AppColorsSombre.brun : AppColors.brun;
        final accent = estSombre ? AppColorsSombre.accent : AppColors.accent;
        final texteFonce = estSombre ? AppColorsSombre.texteFonce : AppColors.texteFonce;
        final texteAttenue = estSombre ? AppColorsSombre.texteAttenue : AppColors.texteAttenue;
        final carte = estSombre ? AppColorsSombre.carte : AppColors.carte;

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [fondHaut, fondBas],
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  _buildEntete(accent, texteFonce, texteAttenue, peche, brun),
                  _buildSemaine(texteAttenue, texteFonce, carte),
                  _buildCarteResume(peche, texteFonce, brun, carte),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Mes habitudes',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: texteFonce)),
                        GestureDetector(
                          onTap: _ouvrirHistorique,
                          child: Text('Voir tout', style: TextStyle(fontSize: 13, color: texteAttenue)),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _habitudes.isEmpty
                        ? Center(
                            child: Text('Aucune habitude pour le moment.\nAppuie sur + pour commencer.',
                                textAlign: TextAlign.center, style: TextStyle(color: texteAttenue)),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 90),
                            itemCount: _habitudes.length,
                            itemBuilder: (context, index) {
                              final habitude = _habitudes[index];
                              final style = _stylesIcones[index % _stylesIcones.length];
                              return Dismissible(
                                key: ValueKey(habitude.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                                  decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(20)),
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 24),
                                  child: const Icon(Icons.delete, color: Colors.white),
                                ),
                                confirmDismiss: (_) async {
                                  return await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                          title: const Text('Supprimer ?'),
                                          content: Text('Supprimer "${habitude.nom}" ?'),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
                                            ),
                                          ],
                                        ),
                                      ) ??
                                      false;
                                },
                                onDismissed: (_) => _supprimer(habitude.id),
                                child: HabitudeCard(
                                  habitude: habitude,
                                  couleurIconeParDefaut: style['couleur'],
                                  iconeParDefaut: style['icone'],
                                  couleurCarte: carte,
                                  couleurTexte: texteFonce,
                                  couleurTexteAttenue: texteAttenue,
                                  onToggle: () => _toggleCoche(habitude),
                                  onModifier: () => _ouvrirDialogueModification(habitude),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _ouvrirDialogueAjout,
            backgroundColor: brun,
            shape: const CircleBorder(),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }
}