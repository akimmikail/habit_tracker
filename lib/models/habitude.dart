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

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'joursCoches': joursCoches.map((d) => d.toIso8601String()).toList(),
      };

  factory Habitude.fromJson(Map<String, dynamic> json) {
    return Habitude(
      id: json['id'],
      nom: json['nom'],
      joursCoches: (json['joursCoches'] as List)
          .map((s) => DateTime.parse(s))
          .toList(),
    );
  }
}