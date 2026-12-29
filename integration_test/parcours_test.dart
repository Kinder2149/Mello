import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mots_du_large/application.dart';
import 'package:mots_du_large/donnees/donnees.dart';
import 'package:mots_du_large/donnees/progression.dart';
import 'package:mots_du_large/ecrans/ecran_jeu.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Parcours complet sur un appareil : accueil, grille, définition, fermeture
/// et réouverture, grille suivante. Efface la partie gardée sur l'appareil.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('parcours complet', (tester) async {
    await SharedPreferencesAsync().remove(Progression.cle);
    final donnees = await Donnees.charger(rootBundle);

    Future<void> appuyer(String cle) async {
      final cible = find.byKey(ValueKey(cle));
      await tester.ensureVisible(cible);
      await tester.pumpAndSettle();
      await tester.tap(cible);
      await tester.pumpAndSettle();
    }

    Future<void> ouvrir() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        Application(donnees: Future<Donnees>.value(donnees)),
      );
      await tester.pumpAndSettle();
      // La partie gardée se lit sur l'appareil sans qu'aucune image ne soit
      // demandée : pumpAndSettle ne l'attend pas.
      for (var essai = 0;
          essai < 100 && find.byKey(const ValueKey('jouer')).evaluate().isEmpty;
          essai++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await appuyer('jouer');
    }

    EcranJeu jeu() => tester.widget<EcranJeu>(find.byType(EcranJeu));

    Future<void> glisser(String mot) async {
      final roue = jeu().partie.grille.roue;
      final libres = List.generate(roue.length, (i) => i);
      final points = <Offset>[];
      for (final lettre in mot.split('')) {
        final i = libres.firstWhere((i) => roue[i] == lettre);
        libres.remove(i);
        points.add(tester.getCenter(find.byKey(ValueKey('roue-$i'))));
      }
      final doigt = await tester.startGesture(points.first);
      for (final point in points.skip(1)) {
        await doigt.moveTo(point);
        await tester.pump();
      }
      await doigt.up();
      await tester.pumpAndSettle();
    }

    await ouvrir();
    final grille = jeu().partie.grille;
    expect(grille.numero, 1);

    await glisser(grille.mots.first.cle);
    expect(jeu().partie.trouves, contains(grille.mots.first.cle));
    final c = grille.mots.first.cases.first;
    await appuyer('case-${c.colonne}-${c.ligne}');
    expect(find.textContaining('CC BY-SA 4.0'), findsWidgets);
    await appuyer('retour');

    await appuyer('aide-melanger');
    await appuyer('aide-melanger');
    // La roue mélangée ne suit plus l'ordre de la grille : on rouvre.
    await ouvrir();
    expect(jeu().partie.trouves, contains(grille.mots.first.cle));

    for (final mot in grille.mots) {
      if (!jeu().partie.trouves.contains(mot.cle)) await glisser(mot.cle);
    }
    expect(find.text('Bravo !'), findsOneWidget);
    await appuyer('suite');
    expect(jeu().partie.grille.numero, 2);
  });
}
