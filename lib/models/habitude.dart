class Habitude {
  final String id;
  final String nom;
  List<DateTime> joursCoches;

  Habitude({
    required this.id,
    required this.nom,
    List<DateTime>? joursCoches,
  }) : joursCoches = joursCoches ?? [];

  bool estCocheAujourdhui() {
    final aujourdhui = DateTime.now();
    return joursCoches.any((d) =>
        d.year == aujourdhui.year &&
        d.month == aujourdhui.month &&
        d.day == aujourdhui.day);
  }
}