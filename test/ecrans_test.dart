import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mots_du_large/application.dart';
import 'package:mots_du_large/donnees/donnees.dart';
import 'package:mots_du_large/ecrans/ecran_jeu.dart';
import 'package:mots_du_large/logique/grille.dart';
import 'package:mots_du_large/logique/partie.dart';

import 'outillage.dart';

void main() {
  final donnees = vraiesDonnees();

  void telephone(WidgetTester tester, Size taille, {double texte = 1}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = taille;
    tester.platformDispatcher.textScaleFactorTestValue = texte;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> ouvrir(WidgetTester tester, Partie partie) =>
      tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery.fromView(
          view: tester.view,
          child: EcranJeu(partie: partie),
        ),
      ));

  String enCours(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const ValueKey('mot-en-cours'))).data!;

  /// Pose le doigt et le fait glisser sur les lettres, sans le lever.
  Future<TestGesture> glisser(
      WidgetTester tester, Partie partie, String mot) async {
    final libres = List.generate(partie.grille.roue.length, (i) => i);
    final points = <Offset>[];
    for (final lettre in mot.split('')) {
      final i = libres.firstWhere((i) => partie.grille.roue[i] == lettre);
      libres.remove(i);
      points.add(tester.getCenter(find.byKey(ValueKey('roue-$i'))));
    }
    final doigt = await tester.startGesture(points.first);
    for (final point in points.skip(1)) {
      await doigt.moveTo(point);
    }
    await tester.pump();
    return doigt;
  }

  Future<void> jouer(WidgetTester tester, Partie partie, String mot) async {
    final doigt = await glisser(tester, partie, mot);
    await doigt.up();
    await tester.pump();
  }

  String? dansLaCase(WidgetTester tester, Case c) {
    final texte = find.descendant(
      of: find.byKey(ValueKey('case-${c.colonne}-${c.ligne}')),
      matching: find.byType(Text),
    );
    return texte.evaluate().isEmpty ? null : tester.widget<Text>(texte).data;
  }

  testWidgets('glisser sur les lettres écrit le mot en cours', (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = Partie(donnees.grilles[1], donnees.ecritures,
          acceptes: donnees.acceptes);
    await ouvrir(tester, partie);
    final doigt = await glisser(tester, partie, 'eta');
    expect(enCours(tester), 'ETA');
    // Revenir en arrière efface la dernière lettre.
    final t = partie.grille.roue.indexOf('t');
    await doigt.moveTo(tester.getCenter(find.byKey(ValueKey('roue-$t'))));
    await tester.pump();
    expect(enCours(tester), 'ET');
    await doigt.up();
    await tester.pump();
    // Le mot en cours laisse la place à la réponse.
    expect(find.text('ET'), findsNothing);
    expect(partie.trouves, isEmpty);
  });

  testWidgets('un mot de la grille s\'inscrit avec ses accents',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = Partie(donnees.grilles[1], donnees.ecritures,
          acceptes: donnees.acceptes);
    await ouvrir(tester, partie);
    final mot = partie.grille.mots.firstWhere((m) => m.cle == 'etau');
    expect(dansLaCase(tester, mot.cases.first), isNull);
    await jouer(tester, partie, 'etau');
    expect([for (final c in mot.cases) dansLaCase(tester, c)],
        ['É', 'T', 'A', 'U']);
  });

  String compteur(WidgetTester tester) => tester
      .widget<Text>(find.byKey(const ValueKey('compteur-bonus')))
      .data!;

  testWidgets('un vrai mot hors grille fait monter le compteur, une seule fois',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = Partie(donnees.grilles[1], donnees.ecritures,
        acceptes: donnees.acceptes);
    await ouvrir(tester, partie);
    expect(compteur(tester), 'Mots bonus : 0');
    final mot = motBonus(partie.grille, donnees);
    await jouer(tester, partie, mot);
    expect(compteur(tester), 'Mots bonus : 1');
    expect(find.text('Bravo, un mot bonus !'), findsOneWidget);
    await jouer(tester, partie, mot);
    expect(compteur(tester), 'Mots bonus : 1');
    expect(find.text('Ce mot bonus est déjà compté.'), findsOneWidget);
  });

  testWidgets('un mot inconnu : message doux et rien n\'est perdu',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = Partie(donnees.grilles[1], donnees.ecritures,
        acceptes: donnees.acceptes);
    await ouvrir(tester, partie);
    await jouer(tester, partie, 'etau');
    await jouer(tester, partie, motBonus(partie.grille, donnees));
    final trouves = partie.trouves;
    final lettres = partie.lettres;
    await jouer(tester, partie, motInconnu(partie.grille, donnees));
    expect(find.text('Je ne connais pas ce mot.'), findsOneWidget);
    expect(compteur(tester), 'Mots bonus : 1');
    expect(partie.trouves, trouves);
    expect(partie.lettres, lettres);
    // Le message s'efface dès qu'on reprend la roue.
    final doigt = await glisser(tester, partie, 'eta');
    expect(find.byKey(const ValueKey('message')), findsNothing);
    expect(enCours(tester), 'ETA');
    await doigt.up();
  });

  testWidgets('la grille complète affiche l\'écran de fin', (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = Partie(donnees.grilles[1], donnees.ecritures,
          acceptes: donnees.acceptes);
    await ouvrir(tester, partie);
    for (final mot in partie.grille.mots) {
      expect(find.text('Bravo !'), findsNothing);
      if (!partie.trouves.contains(mot.cle)) {
        await jouer(tester, partie, mot.cle);
      }
    }
    expect(find.text('Bravo !'), findsOneWidget);
    expect(find.text('La grille 2 est terminée.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('petit téléphone et texte agrandi : tout tient', (tester) async {
    telephone(tester, const Size(320, 540), texte: 2);
    // La plus haute et large des grilles, avec la roue la plus remplie.
    final grande = donnees.grilles.firstWhere(
        (g) => g.largeur == 9 && g.hauteur == 10 && g.roue.length == 7);
    final partie = Partie(grande, donnees.ecritures,
          acceptes: donnees.acceptes);
    await ouvrir(tester, partie);
    const ecran = Rect.fromLTWH(0, 0, 320, 540);
    final jetons = <Rect>[
      for (var i = 0; i < 7; i++)
        tester.getRect(find.byKey(ValueKey('roue-$i'))),
    ];
    for (final (i, jeton) in jetons.indexed) {
      expect(ecran.expandToInclude(jeton), ecran);
      expect(jeton.width, greaterThanOrEqualTo(55.99));
      for (final autre in jetons.skip(i + 1)) {
        expect((jeton.center - autre.center).distance,
            greaterThan(jeton.width));
      }
    }
    for (final mot in grande.mots) {
      for (final c in mot.cases) {
        final carreau = tester
            .getRect(find.byKey(ValueKey('case-${c.colonne}-${c.ligne}')));
        expect(ecran.expandToInclude(carreau), ecran);
        expect(carreau.width, greaterThan(20));
      }
    }
    // Les messages et le compteur aussi.
    await jouer(tester, partie, motInconnu(grande, donnees));
    await jouer(tester, partie, motBonus(grande, donnees));
    await jouer(tester, partie, grande.mots.first.cle);
    expect(tester.takeException(), isNull);
    // L'écran de fin aussi.
    for (final mot in grande.mots) {
      partie.proposer(mot.cle);
    }
    await ouvrir(tester, partie);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('l\'application s\'ouvre sur la première grille', (tester) async {
    telephone(tester, const Size(360, 720));
    await tester.pumpWidget(
        Application(donnees: Future<Donnees>.value(donnees)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('roue-0')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
