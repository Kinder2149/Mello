import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mots_du_large/donnees/progression.dart';
import 'package:mots_du_large/logique/partie.dart';
// Fournis par shared_preferences : une mémoire de téléphone simulée.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'outillage.dart';

void main() {
  final donnees = vraiesDonnees();

  setUp(() => SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty());

  Future<Progression> lire() => Progression.lire(donnees);

  void finir(Partie partie) {
    for (final mot in partie.grille.mots) {
      partie.proposer(mot.cle);
    }
  }

  void aider(Partie partie, int fois) {
    final hasard = Random(1);
    for (var i = 0; i < fois; i++) {
      partie.revelerAuHasard(hasard);
    }
  }

  test('chaque aide retire une étoile, jamais sous zéro, sans bloquer',
      () async {
    for (final (aides, note) in [(0, 3), (1, 2), (2, 1), (3, 0), (5, 0)]) {
      final progression = await lire();
      final partie = progression.rejouer(1);
      aider(partie, aides);
      expect(partie.revelees, hasLength(aides));
      expect(partie.etoiles, note);
      partie.proposer(motBonus(partie.grille, donnees));
      expect(partie.etoiles, note);
      finir(partie);
      expect(partie.terminee, isTrue);
    }
  });

  test('rejouer repart vide à 3 étoiles et ne fait jamais baisser le score',
      () async {
    final progression = await lire();
    Future<void> jouer(int aides) async {
      final partie = progression.rejouer(1);
      expect(partie.lettres, isEmpty);
      expect(partie.etoiles, 3);
      aider(partie, aides);
      finir(partie);
      await progression.noter(partie);
    }

    expect(progression.etoiles(1), isNull);
    await jouer(2);
    expect(progression.etoiles(1), 1);
    await jouer(0);
    expect(progression.etoiles(1), 3);
    await jouer(3);
    expect(progression.etoiles(1), 3);
    expect((await lire()).etoiles(1), 3);
  });

  test('passer ouvre le suivant ; le niveau passé se reprend où il en était',
      () async {
    var progression = await lire();
    expect(progression.ouvert(1), isTrue);
    expect(progression.ouvert(2), isFalse);
    final premier = progression.ouvrir(1);
    premier.proposer(premier.grille.mots.first.cle);
    aider(premier, 1);
    await progression.passer(premier);
    expect(progression.passe(1), isTrue);
    expect(progression.etoiles(1), isNull);
    expect(progression.ouvert(2), isTrue);
    expect(progression.ouvert(3), isFalse);

    final second = progression.suivante(2);
    second.proposer(second.grille.mots.first.cle);
    await progression.noter(second);

    progression = await lire();
    expect(progression.courant, 2);
    expect(progression.passe(1), isTrue);
    expect(progression.ouvert(2), isTrue);
    final repris = progression.ouvrir(1);
    expect(repris.trouves, premier.trouves);
    expect(repris.lettres, premier.lettres);
    expect(repris.etoiles, 2);
    expect(progression.ouvrir(2).trouves, second.trouves);

    final fin = progression.ouvrir(1);
    finir(fin);
    await progression.noter(fin);
    progression = await lire();
    expect(progression.passe(1), isFalse);
    expect(progression.etoiles(1), 2);
    expect(progression.ouvert(2), isTrue);
    // Passer un niveau déjà fini ne lui retire rien.
    await progression.passer(progression.rejouer(1));
    expect(progression.passe(1), isFalse);
    expect(progression.etoiles(1), 2);
  });
}
