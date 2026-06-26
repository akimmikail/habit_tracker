# Habit Tracker 🌿

Application mobile Flutter de suivi d'habitudes quotidiennes, développée dans le cadre du projet tutoré — 2ème année IT, COLLEGE DE PARIS SUPERIEUR.

Habit Tracker permet de créer ses propres habitudes (boire de l'eau, lire, faire du sport...), de les cocher chaque jour, de suivre sa régularité dans le temps, et de visualiser ses progrès grâce à un historique mensuel et des statistiques.

---

## ✨ Fonctionnalités

- ✅ **Ajout, modification et suppression d'habitudes**, avec sauvegarde locale (`shared_preferences`)
- 🎨 **Icône et couleur personnalisées** pour chaque habitude, choisies par l'utilisateur dans un sélecteur dédié
- 🔥 **Calcul automatique des séries (streaks)** : nombre de jours consécutifs où l'habitude a été respectée
- 📅 **Historique mensuel par habitude** : calendrier interactif permettant de visualiser et même de cocher/décocher rétroactivement un jour passé
- 📊 **Statistiques par habitude** : série actuelle, meilleure série jamais atteinte, et taux de réussite sur les 30 derniers jours
- 🌗 **Thème sombre / clair**, activable depuis l'écran Paramètres et conservé entre les sessions
- 👤 **Profil utilisateur** : personnalisation du prénom affiché sur l'écran d'accueil
- 🗑️ **Suppression par glissement** (swipe) avec confirmation, pour éviter les suppressions accidentelles

---

## 📱 Captures d'écran

| Accueil | Historique & Statistiques | Paramètres |
|---|---|---|
| <img width="301" height="624" alt="Capture d&#39;écran 2026-06-25 225233" src="https://github.com/user-attachments/assets/52c0c195-4611-4884-8c9a-b1cae02489ad" />| <img width="293" height="617" alt="Capture d&#39;écran 2026-06-25 225553" src="https://github.com/user-attachments/assets/1a9ba5ee-6ab4-4fe0-b9ca-80742971c29b" />
| <img width="303" height="625" alt="Capture d&#39;écran 2026-06-26 095347" src="https://github.com/user-attachments/assets/27297af4-d81f-4960-8cca-0ca6003bd11d" /> |

> Ajoute ici tes captures d'écran (glisser les images dans ce fichier sur GitHub, ou les déposer dans un dossier `screenshots/` et les référencer avec `![Accueil](screenshots/accueil.png)`).

---

## 🛠️ Stack technique

- **Framework** : [Flutter](https://flutter.dev) 3.x
- **Langage** : Dart
- **Persistance locale** : [`shared_preferences`](https://pub.dev/packages/shared_preferences)
- **Polices** : [`google_fonts`](https://pub.dev/packages/google_fonts) (Poppins, Manrope)

---

## 🚀 Comment lancer le projet

### Prérequis

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installé (`flutter --version` doit fonctionner)
- Un émulateur Android/iOS lancé, ou un téléphone physique connecté en USB avec le débogage activé

### Étapes

```bash
# 1. Cloner le dépôt
git clone https://github.com/akimmikail/habit_tracker.git
cd habit_tracker

# 2. Installer les dépendances
flutter pub get

# 3. Lancer l'application
flutter run
```

Une fois lancée, l'application s'ouvre directement sur l'écran d'accueil. Quelques habitudes d'exemple sont proposées au premier lancement si aucune donnée n'existe encore.

### Commandes utiles

```bash
flutter clean       # Nettoie le cache si l'app ne se lance pas correctement
flutter pub get     # Réinstalle les dépendances
flutter analyze     # Vérifie la qualité du code
flutter build apk   # Compile un APK Android
```

---

## 📂 Structure du projet

```
lib/
├── main.dart                    # Point d'entrée, configuration des thèmes
├── models/
│   └── habitude.dart             # Modèle de données (habitude, streaks, statistiques)
├── screens/
│   ├── accueil_screen.dart       # Écran principal
│   ├── historique_screen.dart    # Calendrier mensuel + statistiques par habitude
│   ├── parametres_screen.dart    # Réglage du thème sombre/clair
│   └── profil_screen.dart        # Modification du prénom utilisateur
├── services/
│   └── theme_service.dart        # Gestion et persistance du thème
├── theme/
│   └── app_colors.dart           # Palette de couleurs (clair et sombre)
└── widgets/
    ├── habitude_card.dart        # Carte d'affichage d'une habitude
    └── selecteur_icone.dart      # Sélecteur d'icône/couleur pour une habitude
```

---

## 👤 Auteur

Développé par **Mikail** — projet individuel.

---

## 📄 Licence

Projet réalisé dans un cadre pédagogique (projet tutoré, COLLEGE DE PARIS SUPERIEUR).
