import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mots_du_large/donnees/donnees.dart';
import 'package:mots_du_large/logique/partie.dart';

import 'outillage.dart';

void main() {
  final donnees = vraiesDonnees();

  test('les fichiers embarqués se chargent', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final lues = await Donnees.charger(rootBundle);
    expect(lues.grilles, hasLength(500));
    expect(lues.ecritures['etau'], ['étau']);
  });

  test('chaque mot des 500 grilles a une lettre par case', () {
    for (final grille in donnees.grilles) {
      for (final mot in grille.mots) {
        final ecritures = donnees.ecritures[mot.cle];
        expect(ecritures, isNotNull, reason: mot.cle);
        for (final ecriture in ecritures!) {
          expect(decouper(ecriture), hasLength(mot.cle.length),
              reason: ecriture);
        }
      }
    }
  });

  test('un mot de la grille s\'inscrit avec ses accents', () {
    final partie = Partie(donnees.grilles[1], donnees.ecritures,
          acceptes: donnees.acceptes);
    expect(partie.proposer('etau'), Resultat.trouve);
    final mot = partie.grille.mots.firstWhere((m) => m.cle == 'etau');
    expect([for (final c in mot.cases) partie.lettres[c]],
        ['é', 't', 'a', 'u']);
    expect(partie.proposer('etau'), Resultat.dejaTrouve);
    expect(partie.proposer(motInconnu(partie.grille, donnees)),
        Resultat.inconnu);
  });

  test('l\'accent reste au croisement, quel que soit l\'ordre', () {
    for (final grille in donnees.grilles) {
      final partie = Partie(grille, donnees.ecritures,
          acceptes: donnees.acceptes,
          trouves: [for (final m in grille.mots) m.cle]);
      final lettres = partie.lettres;
      for (final mot in grille.mots) {
        final accentuees = decouper(donnees.ecritures[mot.cle]!.first);
        for (var i = 0; i < mot.cle.length; i++) {
          if (accentuees[i] != mot.cle[i]) {
            expect(lettres[mot.cases[i]], isNot(mot.cle[i]));
          }
        }
      }
    }
  });

  test('la liste large embarquée contient tous les mots des grilles', () {
    for (final grille in donnees.grilles) {
      for (final mot in grille.mots) {
        expect(donnees.acceptes, contains(mot.cle));
      }
    }
  });

  test('un vrai mot hors grille compte en bonus, une seule fois', () {
    final partie = Partie(donnees.grilles[1], donnees.ecritures,
        acceptes: donnees.acceptes);
    final mot = motBonus(partie.grille, donnees);
    expect(partie.proposer(mot), Resultat.bonus);
    expect(partie.bonus, {mot});
    expect(partie.proposer(mot), Resultat.dejaBonus);
    expect(partie.bonus, hasLength(1));
    expect(partie.trouves, isEmpty);
  });

  test('un mot inconnu ne change rien', () {
    final partie = Partie(donnees.grilles[1], donnees.ecritures,
        acceptes: donnees.acceptes)
      ..proposer('etau')
      ..proposer(motBonus(donnees.grilles[1], donnees));
    final avant = partie.etat;
    expect(partie.proposer(motInconnu(partie.grille, donnees)),
        Resultat.inconnu);
    expect(partie.etat, avant);
  });

  test('tous les mots trouvés terminent la partie', () {
    for (final grille in donnees.grilles) {
      final partie = Partie(grille, donnees.ecritures,
          acceptes: donnees.acceptes);
      expect(partie.terminee, isFalse);
      for (final mot in grille.mots) {
        partie.proposer(mot.cle);
      }
      expect(partie.terminee, isTrue);
    }
  });

  test('les aides finissent chacune des 500 grilles, accents compris', () {
    for (final grille in donnees.grilles) {
      final partie = Partie(grille, donnees.ecritures,
          acceptes: donnees.acceptes);
      final hasard = Random(grille.numero);
      while (!partie.terminee) {
        final avant = partie.lettres.length;
        partie.revelerAuHasard(hasard);
        expect(partie.lettres.length, avant + 1);
      }
      final parMots = Partie(grille, donnees.ecritures,
          acceptes: donnees.acceptes,
          trouves: [for (final m in grille.mots) m.cle]);
      expect(partie.lettres, parMots.lettres);
    }
  });

  test('un mot entièrement découvert par les aides est trouvé', () {
    final partie = Partie(donnees.grilles[1], donnees.ecritures,
        acceptes: donnees.acceptes);
    final mot = partie.grille.mots.firstWhere((m) => m.cle == 'etau');
    for (final c in mot.cases) {
      expect(partie.trouves, isNot(contains('etau')));
      expect(partie.reveler(c), isTrue);
    }
    expect(partie.trouves, contains('etau'));
    expect(partie.reveler(mot.cases.first), isFalse);
    expect(partie.reveler((colonne: -1, ligne: -1)), isFalse);
    expect(partie.proposer('etau'), Resultat.dejaTrouve);
  });

  test('les cases découvertes se reprennent', () {
    final grille = donnees.grilles[1];
    final partie = Partie(grille, donnees.ecritures,
        acceptes: donnees.acceptes)
      ..reveler(grille.mots.first.cases.first);
    final reprise = Partie.reprendre(grille, donnees.ecritures, partie.etat,
        acceptes: donnees.acceptes);
    expect(reprise.revelees, partie.revelees);
    expect(reprise.lettres, partie.lettres);
  });

  test('une partie enregistrée se reprend à l\'identique', () {
    final grille = donnees.grilles[1];
    final partie = Partie(grille, donnees.ecritures,
        acceptes: donnees.acceptes)
      ..proposer('bateau')
      ..proposer(motBonus(grille, donnees));
    final reprise = Partie.reprendre(grille, donnees.ecritures, partie.etat,
        acceptes: donnees.acceptes);
    expect(reprise.bonus, partie.bonus);
    expect(reprise.proposer(partie.bonus.single), Resultat.dejaBonus);
    expect(reprise.trouves, partie.trouves);
    expect(reprise.lettres, partie.lettres);
  });

  test('chaque mot des 500 grilles a sa définition', () {
    for (final grille in donnees.grilles) {
      for (final mot in grille.mots) {
        for (final fiche in donnees.dictionnaire.fiches(mot.cle)) {
          expect(fiche.definitions, isNotEmpty, reason: mot.cle);
        }
      }
    }
  });

  test('les formes renvoient au mot de base, les sens bizarres sont partis',
      () {
    final tua = donnees.dictionnaire.fiches('tua').single;
    expect(tua.mention, 'forme de tuer');
    expect(tua.definitions,
        donnees.dictionnaire.fiches('tuer').first.definitions);
    String sens(String cle) => [
          for (final f in donnees.dictionnaire.fiches(cle)) ...f.definitions
        ].join(' ');
    expect(sens('ane'), contains('oreilles'));
    expect(sens('ane'), isNot(contains('ébéniste')));
    expect(sens('tire'), isNot(contains('échiqueté')));
    expect(sens('beta'), isNot(contains('quitter l’école')));
    expect(sens('int'), isNot(contains('octets')));
  });

  test('les mots de même forme sont tous montrés, chacun avec sa source', () {
    expect([for (final f in donnees.dictionnaire.fiches('peche')) f.ecriture],
        containsAll(['pêche', 'péché']));
    expect(donnees.dictionnaire.fiches('the').single.source,
        contains('Wiktionnaire'));
    expect(donnees.dictionnaire.fiches('bateau').single.source,
        isNot(contains('Wiktionnaire')));
  });
}
