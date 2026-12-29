import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../logique/partie.dart';
import 'donnees.dart';

/// La partie en cours, gardée sur le téléphone.
class Progression {
  static const cle = 'progression';

  /// La partie gardée. Rien de gardé, ou rien de lisible : la première grille.
  static Future<Partie> lire(Donnees donnees) async {
    try {
      final texte = await SharedPreferencesAsync().getString(cle);
      if (texte != null) {
        final etat = jsonDecode(texte) as Map<String, Object?>;
        return Partie.reprendre(
          donnees.grilles.firstWhere((g) => g.numero == etat['numero']),
          donnees.ecritures,
          etat,
          acceptes: donnees.acceptes,
        );
      }
    } catch (_) {
      // Une progression abîmée ne doit jamais empêcher de jouer.
    }
    return Partie(donnees.grilles.first, donnees.ecritures,
        acceptes: donnees.acceptes);
  }

  static Future<void> garder(Partie partie) async {
    try {
      await SharedPreferencesAsync().setString(cle, jsonEncode(partie.etat));
    } catch (_) {
      // Le jeu continue même si le téléphone refuse d'écrire.
    }
  }
}
