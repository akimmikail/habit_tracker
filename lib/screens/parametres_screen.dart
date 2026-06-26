import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/theme_service.dart';
import '../theme/app_colors.dart';

class ParametresScreen extends StatelessWidget {
  final ThemeService themeService;

  const ParametresScreen({super.key, required this.themeService});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: themeService,
      builder: (context, _) {
        final estSombre = themeService.themeSombreActive;
        final fondHaut = estSombre ? AppColorsSombre.fondHaut : AppColors.fondHaut;
        final carte = estSombre ? AppColorsSombre.carte : AppColors.carte;
        final brun = estSombre ? AppColorsSombre.brun : AppColors.brun;
        final accent = estSombre ? AppColorsSombre.accent : AppColors.accent;
        final texteFonce = estSombre ? AppColorsSombre.texteFonce : AppColors.texteFonce;
        final texteAttenue = estSombre ? AppColorsSombre.texteAttenue : AppColors.texteAttenue;

        return Scaffold(
          backgroundColor: fondHaut,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: texteFonce,
            title: Text('Paramètres',
                style: GoogleFonts.poppins(
                    fontSize: 20, fontWeight: FontWeight.w700, color: texteFonce)),
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: carte,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        estSombre ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                        color: brun,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Thème sombre',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 15, color: texteFonce)),
                            const SizedBox(height: 2),
                            Text(
                              estSombre ? 'Activé' : 'Désactivé',
                              style: TextStyle(fontSize: 12, color: texteAttenue),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: estSombre,
                        activeColor: accent,
                        onChanged: (valeur) => themeService.definirThemeSombre(valeur),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
