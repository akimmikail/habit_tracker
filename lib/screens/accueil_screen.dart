import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habitude.dart';

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  List<Habitude> _habitudes = [];
  bool _chargementTermine = false;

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
        Habitude(id: '2', nom: 'Lire 20 minutes'),
        Habitude(id: '3', nom: 'Faire du sport'),
      ];
    }
    setState(() => _chargementTermine = true);
  }

  Future<void> _sauvegarder() async {
    final prefs = await SharedPreferences.getInstance();
    final donnees = jsonEncode(_habitudes.map((h) => h.toJson()).toList());
    await prefs.setString('habitudes', donnees);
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
    setState(() {
      _habitudes.removeWhere((h) => h.id == id);
    });
    _sauvegarder();
  }

  void _ouvrirDialogueAjout() {
    final controleur = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvelle habitude'),
        content: TextField(
          controller: controleur,
          decoration: const InputDecoration(hintText: 'Ex: Méditer 10 minutes'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              final texte = controleur.text.trim();
              if (texte.isNotEmpty) {
                setState(() {
                  _habitudes.add(Habitude(
                    id: DateTime.now().toString(),
                    nom: texte,
                  ));
                });
                _sauvegarder();
                Navigator.pop(context);
              }
            },
            child: const Text('Ajouter'),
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
    return Scaffold(
      appBar: AppBar(title: const Text('Mes Habitudes')),
      body: ListView.builder(
        itemCount: _habitudes.length,
        itemBuilder: (context, index) {
          final habitude = _habitudes[index];
          final estCochee = habitude.estCocheAujourdhui();
          return ListTile(
            title: Text(habitude.nom),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    estCochee ? Icons.check_circle : Icons.check_circle_outline,
                    color: estCochee ? Colors.green : Colors.grey,
                  ),
                  onPressed: () => _toggleCoche(habitude),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _supprimer(habitude.id),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _ouvrirDialogueAjout,
        child: const Icon(Icons.add),
      ),
    );
  }
}