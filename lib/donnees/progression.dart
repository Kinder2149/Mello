import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../logique/grille.dart';
import '../logique/partie.dart';
import 'dictionnaire.dart';
import 'donnees.dart';

/// Tout ce qui est gardé sur le téléphone : le niveau en cours, les étoiles,
/// les niveaux passés et la grille de chaque niveau commencé.
class Progression {
  Progression._(this._donnees) : _courant = _donnees.grilles.first.numero;

  /// Une autre clé que celle de l'ancienne version : on repart de zéro.
  static const cle = 'parcours';

  final Donnees _donnees;
  int _courant;

  /// Le meilleur score de chaque niveau fini.
  final Map<int, int> _etoiles = {};
  final Set<int> _passes = {};
  final Map<int, Map<String, Object?>> _parties = {};

  /// Rien de gardé, ou rien de lisible : une progression neuve.
  static Future<Progression> lire(Donnees donnees) async {
    try {
      final texte = await SharedPreferencesAsync().getString(cle);
      if (texte != null) {
        final lu = jsonDecode(texte) as Map<String, Object?>;
        final progression = Progression._(donnees);
        progression._courant =
            progression._grille(lu['courant']! as int).numero;
        (lu['etoiles']! as Map<String, Object?>).forEach((numero, note) =>
            progression._etoiles[int.parse(numero)] = note! as int);
        progression._passes.addAll((lu['passes']! as List<Object?>).cast<int>());
        (lu['parties']! as Map<String, Object?>).forEach((numero, etat) {
          progression._parties[int.parse(numero)] =
              etat! as Map<String, Object?>;
          // Lue une fois ici, pour qu'une grille abîmée ne casse pas plus tard.
          progression._partie(int.parse(numero));
        });
        return progression;
      }
    } catch (_) {
      // Une progression abîmée ne doit jamais empêcher de jouer.
    }
    return Progression._(donnees);
  }

  /// Le dernier niveau joué.
  int get courant => _courant;

  /// Le meilleur score d'un niveau fini ; rien tant qu'il ne l'est pas.
  int? etoiles(int numero) => _etoiles[numero];

  /// Vrai pour un niveau passé et pas encore fini.
  bool passe(int numero) => _passes.contains(numero);

  /// Finir ou passer un niveau ouvre le suivant.
  bool ouvert(int numero) =>
      numero == _donnees.grilles.first.numero ||
      _etoiles.containsKey(numero - 1) ||
      _passes.contains(numero - 1);

  /// Le niveau là où il en était ; il devient le niveau en cours.
  Partie ouvrir(int numero) {
    final partie = _partie(numero);
    noter(partie);
    return partie;
  }

  /// Le niveau repart vide ; le meilleur score est gardé.
  Partie rejouer(int numero) {
    _parties.remove(numero);
    return ouvrir(numero);
  }

  /// « Niveau suivant » : une grille commencée se reprend, une grille déjà
  /// finie repart vide.
  Partie suivante(int numero) =>
      _partie(numero).terminee ? rejouer(numero) : ouvrir(numero);

  /// Ouvre le niveau d'après sans donner d'étoile. Un niveau déjà fini ne
  /// devient pas « passé ».
  Future<void> passer(Partie partie) {
    final numero = partie.grille.numero;
    if (!_etoiles.containsKey(numero)) _passes.add(numero);
    return noter(partie);
  }

  /// À appeler à chaque changement de la partie.
  Future<void> noter(Partie partie) async {
    final numero = _courant = partie.grille.numero;
    _parties[numero] = partie.etat;
    if (partie.terminee) {
      _etoiles[numero] = max(partie.etoiles, _etoiles[numero] ?? 0);
      _passes.remove(numero);
    }
    try {
      await SharedPreferencesAsync().setString(
          cle,
          jsonEncode({
            'courant': _courant,
            'etoiles': {
              for (final MapEntry(:key, :value) in _etoiles.entries)
                '$key': value,
            },
            'passes': _passes.toList(),
            'parties': {
              for (final MapEntry(:key, :value) in _parties.entries)
                '$key': value,
            },
          }));
    } catch (_) {
      // Le jeu continue même si le téléphone refuse d'écrire.
    }
  }

  /// Prépare le téléphone avec cette seule grille en cours, sans étoile ni
  /// niveau passé : pour la démonstration et les essais.
  static Future<void> garder(Partie partie) =>
      Progression._(Donnees([partie.grille], partie.ecritures, partie.acceptes,
              const Dictionnaire({}, {}, {})))
          .noter(partie);

  Grille _grille(int numero) =>
      _donnees.grilles.firstWhere((g) => g.numero == numero);

  Partie _partie(int numero) {
    final etat = _parties[numero];
    if (etat == null) {
      return Partie(_grille(numero), _donnees.ecritures,
          acceptes: _donnees.acceptes);
    }
    return Partie.reprendre(_grille(numero), _donnees.ecritures, etat,
        acceptes: _donnees.acceptes);
  }
}
