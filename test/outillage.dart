import 'dart:io';

import 'package:mots_du_large/donnees/donnees.dart';
import 'package:mots_du_large/logique/grille.dart';

/// Les vrais fichiers d'assets/.
Donnees vraiesDonnees() => Donnees.lire(
      File('assets/grilles.tsv').readAsStringSync(),
      File('assets/mots_exiges.tsv').readAsStringSync(),
      File('assets/mots_acceptes.tsv').readAsStringSync(),
      File('assets/definitions.tsv').readAsStringSync(),
    );

/// Toutes les suites d'au moins deux lettres que la roue permet de glisser.
Iterable<String> suites(String roue, [String debut = '']) sync* {
  for (var i = 0; i < roue.length; i++) {
    final suite = debut + roue[i];
    if (suite.length > 1) yield suite;
    yield* suites(roue.substring(0, i) + roue.substring(i + 1), suite);
  }
}

/// Un vrai mot de la roue, absent de la grille.
String motBonus(Grille grille, Donnees donnees) => suites(grille.roue)
    .firstWhere((s) =>
        s.length > 2 &&
        donnees.acceptes.contains(s) &&
        grille.mots.every((m) => m.cle != s));

/// Une suite de lettres de la roue qui n'est pas un mot.
String motInconnu(Grille grille, Donnees donnees) => suites(grille.roue)
    .firstWhere((s) => s.length > 2 && !donnees.acceptes.contains(s));
