import 'dart:math';

import 'grille.dart';

enum Resultat { trouve, dejaTrouve, bonus, dejaBonus, inconnu }

/// L'état d'une grille en cours, sans rien d'affiché.
class Partie {
  Partie(
    this.grille,
    this.ecritures, {
    required this.acceptes,
    Iterable<String> trouves = const [],
    Iterable<String> bonus = const [],
    Iterable<Case> revelees = const [],
  }) {
    _trouves.addAll(trouves.where(_cles.contains));
    _bonus.addAll(bonus.where((cle) => !_cles.contains(cle)));
    _revelees.addAll(revelees.where(_cases.contains));
    _completer();
  }

  /// Reprend une partie enregistrée par [etat].
  factory Partie.reprendre(
    Grille grille,
    Map<String, List<String>> ecritures,
    Map<String, Object?> etat, {
    required Set<String> acceptes,
  }) =>
      Partie(
        grille,
        ecritures,
        acceptes: acceptes,
        trouves: (etat['trouves']! as List<Object?>).cast<String>(),
        bonus: (etat['bonus']! as List<Object?>).cast<String>(),
        revelees: [
          for (final texte
              in (etat['revelees']! as List<Object?>).cast<String>())
            _lireCase(texte),
        ],
      );

  static Case _lireCase(String texte) {
    final p = texte.split(':');
    return (colonne: int.parse(p[0]), ligne: int.parse(p[1]));
  }

  final Grille grille;

  /// Forme sans accent vers les écritures accentuées, la plus courante d'abord.
  final Map<String, List<String>> ecritures;

  /// La liste large des mots acceptés, sans accent.
  final Set<String> acceptes;

  final Set<String> _trouves = {};
  final Set<String> _bonus = {};

  /// Les cases découvertes par les aides.
  final Set<Case> _revelees = {};

  Set<Case> get revelees => Set.unmodifiable(_revelees);

  Set<String> get trouves => Set.unmodifiable(_trouves);

  /// Les mots bonus déjà comptés sur cette grille.
  Set<String> get bonus => Set.unmodifiable(_bonus);

  Set<String> get _cles => {for (final m in grille.mots) m.cle};

  Set<Case> get _cases => {for (final m in grille.mots) ...m.cases};

  /// Les cases déjà remplies, par un mot trouvé ou par une aide.
  Set<Case> get _remplies => {
        ..._revelees,
        for (final m in grille.mots)
          if (_trouves.contains(m.cle)) ...m.cases,
      };

  /// La note de la grille : chaque case découverte par une aide retire une
  /// étoile, jamais sous zéro. Les aides, elles, restent permises.
  int get etoiles => max(0, 3 - _revelees.length);

  bool get terminee => _trouves.length == grille.mots.length;

  Map<String, Object?> get etat => {
        'numero': grille.numero,
        'trouves': _trouves.toList(),
        'bonus': _bonus.toList(),
        'revelees': [for (final c in _revelees) '${c.colonne}:${c.ligne}'],
      };

  Resultat proposer(String cle) {
    if (!_cles.contains(cle)) {
      if (!acceptes.contains(cle)) return Resultat.inconnu;
      return _bonus.add(cle) ? Resultat.bonus : Resultat.dejaBonus;
    }
    if (_trouves.contains(cle)) return Resultat.dejaTrouve;
    _trouves.add(cle);
    _completer();
    return Resultat.trouve;
  }

  /// Découvre la case demandée. Faux si rien n'y était caché.
  bool reveler(Case c) {
    if (!_cases.contains(c) || _remplies.contains(c)) return false;
    _revelees.add(c);
    _completer();
    return true;
  }

  /// Découvre une case cachée tirée au hasard.
  void revelerAuHasard(Random hasard) {
    final cachees = _cases.difference(_remplies).toList();
    if (cachees.isNotEmpty) reveler(cachees[hasard.nextInt(cachees.length)]);
  }

  /// Les lettres visibles, accents compris. Une case absente est vide.
  Map<Case, String> get lettres {
    final visibles = <Case, String>{};
    for (final mot in grille.mots) {
      final trouve = _trouves.contains(mot.cle);
      final accentuees = decouper(ecritures[mot.cle]?.first ?? mot.cle);
      final cases = mot.cases;
      for (var i = 0; i < cases.length; i++) {
        if (!trouve && !_revelees.contains(cases[i])) continue;
        // Au croisement, la lettre accentuée l'emporte sur la lettre nue.
        final deja = visibles[cases[i]];
        if (deja == null || deja == mot.cle[i]) {
          visibles[cases[i]] = accentuees[i];
        }
      }
    }
    return visibles;
  }

  /// Un mot dont toutes les cases sont remplies, par les croisements ou par
  /// les aides, est acquis.
  void _completer() {
    final remplies = _remplies;
    for (final m in grille.mots) {
      if (m.cases.every(remplies.contains)) _trouves.add(m.cle);
    }
  }
}

/// Découpe une écriture en une lettre par case (œ et æ en prennent deux).
List<String> decouper(String mot) => [
      for (final rune in mot.runes)
        ...switch (String.fromCharCode(rune)) {
          'œ' => const ['o', 'e'],
          'æ' => const ['a', 'e'],
          final lettre => [lettre],
        },
    ];
