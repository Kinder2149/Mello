import 'package:flutter/services.dart';

import '../logique/grille.dart';

/// Les fichiers embarqués, une fois lus.
class Donnees {
  const Donnees(this.grilles, this.ecritures);

  factory Donnees.lire(String grilles, String motsExiges) =>
      Donnees(lireGrilles(grilles), lireEcritures(motsExiges));

  static Future<Donnees> charger(AssetBundle paquet) async => Donnees.lire(
        await paquet.loadString('assets/grilles.tsv'),
        await paquet.loadString('assets/mots_exiges.tsv'),
      );

  final List<Grille> grilles;
  final Map<String, List<String>> ecritures;
}

Iterable<List<String>> _champs(String texte) => texte
    .split('\n')
    .map((ligne) => ligne.trim())
    .where((ligne) => ligne.isNotEmpty && !ligne.startsWith('#'))
    .map((ligne) => ligne.split('\t'));

List<Grille> lireGrilles(String texte) => [
      for (final c in _champs(texte))
        Grille(
          numero: int.parse(c[0]),
          niveau: c[1],
          roue: c[2],
          largeur: int.parse(c[3]),
          hauteur: int.parse(c[4]),
          mots: [for (final mot in c[5].split(' ')) _lireMot(mot)],
        ),
    ];

MotPlace _lireMot(String texte) {
  final p = texte.split(':');
  return MotPlace(
    p[0],
    int.parse(p[1]),
    int.parse(p[2]),
    horizontal: p[3] == 'h',
  );
}

Map<String, List<String>> lireEcritures(String texte) {
  final lignes = _champs(texte).toList()
    ..sort((a, b) => double.parse(b[2]).compareTo(double.parse(a[2])));
  final ecritures = <String, List<String>>{};
  for (final c in lignes) {
    (ecritures[c[0]] ??= []).add(c[1]);
  }
  return ecritures;
}
