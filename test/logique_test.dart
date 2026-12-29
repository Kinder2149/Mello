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
    final partie = Partie(donnees.grilles[1], donnees.ecritures);
    expect(partie.proposer('etau'), Resultat.trouve);
    final mot = partie.grille.mots.firstWhere((m) => m.cle == 'etau');
    expect([for (final c in mot.cases) partie.lettres[c]],
        ['é', 't', 'a', 'u']);
    expect(partie.proposer('etau'), Resultat.dejaTrouve);
    expect(partie.proposer('zzz'), Resultat.horsGrille);
  });

  test('l\'accent reste au croisement, quel que soit l\'ordre', () {
    for (final grille in donnees.grilles) {
      final partie = Partie(grille, donnees.ecritures,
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

  test('tous les mots trouvés terminent la partie', () {
    for (final grille in donnees.grilles) {
      final partie = Partie(grille, donnees.ecritures);
      expect(partie.terminee, isFalse);
      for (final mot in grille.mots) {
        partie.proposer(mot.cle);
      }
      expect(partie.terminee, isTrue);
    }
  });

  test('une partie enregistrée se reprend à l\'identique', () {
    final grille = donnees.grilles[1];
    final partie = Partie(grille, donnees.ecritures)..proposer('bateau');
    final reprise =
        Partie.reprendre(grille, donnees.ecritures, partie.etat);
    expect(reprise.trouves, partie.trouves);
    expect(reprise.lettres, partie.lettres);
  });
}
