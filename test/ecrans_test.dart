import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mots_du_large/application.dart';
import 'package:mots_du_large/donnees/dictionnaire.dart';
import 'package:mots_du_large/donnees/donnees.dart';
import 'package:mots_du_large/donnees/progression.dart';
import 'package:mots_du_large/ecrans/ecran_chemin.dart';
import 'package:mots_du_large/ecrans/ecran_definitions.dart';
import 'package:mots_du_large/ecrans/ecran_jeu.dart';
import 'package:mots_du_large/logique/grille.dart';
import 'package:mots_du_large/logique/partie.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Fournis par shared_preferences : une mémoire de téléphone simulée.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'outillage.dart';

void main() {
  final donnees = vraiesDonnees();

  // Un téléphone neuf pour chaque test.
  setUp(() => SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty());

  void telephone(WidgetTester tester, Size taille, {double texte = 1}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = taille;
    tester.platformDispatcher.textScaleFactorTestValue = texte;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> ouvrir(WidgetTester tester, Partie partie) =>
      tester.pumpWidget(WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(RouteSettings reglages, WidgetBuilder page) =>
            PageRouteBuilder<T>(
          settings: reglages,
          pageBuilder: (context, _, _) => page(context),
        ),
        home: EcranJeu(
          partie: partie,
          dictionnaire: donnees.dictionnaire,
          surProgres: () {},
          surSuite: () {},
          surPasser: () {},
          surRejouer: () {},
        ),
      ));

  Partie partieAffichee(WidgetTester tester) =>
      tester.widget<EcranJeu>(find.byType(EcranJeu)).partie;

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
    expect(compteur(tester), 'Bonus\n0');
    final mot = motBonus(partie.grille, donnees);
    await jouer(tester, partie, mot);
    expect(compteur(tester), 'Bonus\n1');
    expect(find.text('Bravo, un mot bonus !'), findsOneWidget);
    await jouer(tester, partie, mot);
    expect(compteur(tester), 'Bonus\n1');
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
    expect(compteur(tester), 'Bonus\n1');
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
    expect(find.text('Niveau 2 terminé'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  Future<void> toucher(WidgetTester tester, String aide) async {
    await tester.tap(find.byKey(ValueKey('aide-$aide')));
    await tester.pump();
  }

  Future<void> toucherCase(WidgetTester tester, Case c) async {
    await tester.tap(find.byKey(ValueKey('case-${c.colonne}-${c.ligne}')));
    await tester.pump();
  }

  Partie nouvelle([int i = 1]) => Partie(donnees.grilles[i], donnees.ecritures,
      acceptes: donnees.acceptes);

  Set<Case> casesDe(Partie partie) =>
      {for (final m in partie.grille.mots) ...m.cases};

  String roueAffichee(WidgetTester tester, Partie partie) => [
        for (var i = 0; i < partie.grille.roue.length; i++)
          tester
              .widget<Text>(find.descendant(
                  of: find.byKey(ValueKey('roue-$i')),
                  matching: find.byType(Text)))
              .data!
              .toLowerCase(),
      ].join();

  testWidgets('« Mélanger » change l\'ordre des lettres, sans limite',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = nouvelle();
    await ouvrir(tester, partie);
    var avant = roueAffichee(tester, partie);
    expect(avant, partie.grille.roue);
    String triees(String s) => (s.split('')..sort()).join();
    for (var n = 0; n < 30; n++) {
      await toucher(tester, 'melanger');
      final apres = roueAffichee(tester, partie);
      expect(apres, isNot(avant));
      expect(triees(apres), triees(avant));
      avant = apres;
    }
    expect(partie.lettres, isEmpty);
  });

  testWidgets('« Une lettre » découvre une case à chaque appui, jusqu\'à la fin',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = nouvelle();
    await ouvrir(tester, partie);
    var n = 0;
    while (!partie.terminee) {
      await toucher(tester, 'une-lettre');
      n++;
      expect(partie.lettres, hasLength(n));
    }
    expect(n, casesDe(partie).length);
    expect(partie.trouves, {for (final m in partie.grille.mots) m.cle});
    expect(find.text('Bravo !'), findsOneWidget);
    expect(find.text('Niveau 2 terminé'), findsOneWidget);
  });

  testWidgets('« Une case » découvre la case touchée', (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = nouvelle();
    await ouvrir(tester, partie);
    final mot = partie.grille.mots.firstWhere((m) => m.cle == 'etau');
    // Sans « Une case », toucher la grille ne fait rien.
    await toucherCase(tester, mot.cases.first);
    expect(partie.lettres, isEmpty);
    await toucher(tester, 'une-case');
    expect(find.text('Touchez une case.'), findsOneWidget);
    expect(find.text('Annuler'), findsOneWidget);
    await toucherCase(tester, mot.cases.first);
    expect(partie.revelees, {mot.cases.first});
    expect(dansLaCase(tester, mot.cases.first), 'É');
    expect(find.text('Touchez une case.'), findsNothing);
    expect(find.text('Annuler'), findsNothing);
    // Une case déjà pleine ne consomme pas la demande.
    await toucher(tester, 'une-case');
    await toucherCase(tester, mot.cases.first);
    expect(find.text('Annuler'), findsOneWidget);
    await toucherCase(tester, mot.cases[1]);
    expect(partie.revelees, hasLength(2));
  });

  testWidgets('« Une case » s\'annule sans rien découvrir', (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = nouvelle();
    await ouvrir(tester, partie);
    final c = partie.grille.mots.first.cases.first;
    await toucher(tester, 'une-case');
    await toucher(tester, 'une-case');
    expect(find.text('Touchez une case.'), findsNothing);
    await toucherCase(tester, c);
    expect(partie.lettres, isEmpty);
    // Pendant le choix, la roue laisse la place à la grille, puis revient.
    await toucher(tester, 'une-case');
    expect(find.byKey(const ValueKey('roue-0')), findsNothing);
    await toucher(tester, 'une-case');
    expect(find.byKey(const ValueKey('roue-0')), findsOneWidget);
  });

  testWidgets('une grille finie case par case affiche l\'écran de fin',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = nouvelle();
    await ouvrir(tester, partie);
    for (final c in casesDe(partie)) {
      await toucher(tester, 'une-case');
      await toucherCase(tester, c);
    }
    expect(partie.terminee, isTrue);
    expect(find.text('Bravo !'), findsOneWidget);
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
    // Les aides : assez grandes, dans l'écran, sans rien recouvrir.
    final compteurVu =
        tester.getRect(find.byKey(const ValueKey('compteur-bonus')));
    for (final jeton in jetons) {
      expect(compteurVu.overlaps(jeton), isFalse);
    }
    for (final nom in ['melanger', 'une-lettre', 'une-case', 'passer']) {
      final bouton = tester.getRect(find.byKey(ValueKey('aide-$nom')));
      expect(ecran.expandToInclude(bouton), ecran);
      expect(bouton.width, greaterThanOrEqualTo(56));
      expect(bouton.height, greaterThanOrEqualTo(56));
      for (final jeton in jetons) {
        expect(bouton.overlaps(jeton), isFalse);
      }
    }
    await toucher(tester, 'une-case');
    expect(tester.takeException(), isNull);
    await toucher(tester, 'une-case');
    // Les messages et le compteur aussi.
    await jouer(tester, partie, motInconnu(grande, donnees));
    await jouer(tester, partie, motBonus(grande, donnees));
    await jouer(tester, partie, grande.mots.first.cle);
    expect(tester.takeException(), isNull);
    // La fenêtre de fin et les définitions aussi.
    for (final mot in grande.mots) {
      if (!partie.trouves.contains(mot.cle)) {
        await jouer(tester, partie, mot.cle);
      }
    }
    expect(tester.takeException(), isNull);
    for (final cle in ['suite', 'rejouer', 'fin-carte', 'fin-mots']) {
      final bouton = tester.getRect(find.byKey(ValueKey(cle)));
      expect(ecran.expandToInclude(bouton), ecran, reason: cle);
      expect(bouton.height, greaterThanOrEqualTo(55.99), reason: cle);
    }
    await tester.tap(find.byKey(const ValueKey('fin-mots')));
    await tester.pumpAndSettle();
    final retour = tester.getRect(find.byKey(const ValueKey('retour')));
    expect(ecran.expandToInclude(retour), ecran);
    expect(retour.height, greaterThanOrEqualTo(56));
    expect(tester.takeException(), isNull);
  });

  Future<void> appuyer(WidgetTester tester, String cle) async {
    final cible = find.byKey(ValueKey(cle));
    await tester.ensureVisible(cible);
    await tester.pump();
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  Finder sources() => find.textContaining('CC BY-SA 4.0');

  testWidgets('toucher un mot trouvé ouvre sa définition et sa source',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = nouvelle();
    await ouvrir(tester, partie);
    final mot = partie.grille.mots.firstWhere((m) => m.cle == 'etau');
    final c = mot.cases.first;
    // Rien à lire tant que le mot n'est pas trouvé.
    await appuyer(tester, 'case-${c.colonne}-${c.ligne}');
    expect(sources(), findsNothing);
    await jouer(tester, partie, 'etau');
    await appuyer(tester, 'case-${c.colonne}-${c.ligne}');
    expect(find.text('ÉTAU'), findsOneWidget);
    expect(
        find.textContaining(
            donnees.dictionnaire.fiches('etau').first.definitions.first),
        findsOneWidget);
    expect(sources(), findsOneWidget);
    await appuyer(tester, 'retour');
    expect(find.byKey(const ValueKey('roue-0')), findsOneWidget);
    // Le retour d'Android referme aussi la définition.
    await appuyer(tester, 'case-${c.colonne}-${c.ligne}');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(sources(), findsNothing);
  });

  testWidgets('à un croisement, les deux mots sont accessibles',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = nouvelle();
    await ouvrir(tester, partie);
    final mots = partie.grille.mots;
    final (a, b, c) = [
      for (final a in mots)
        for (final b in mots)
          if (a.horizontal && !b.horizontal)
            for (final c in a.cases)
              if (b.cases.contains(c)) (a, b, c),
    ].first;
    await jouer(tester, partie, a.cle);
    await jouer(tester, partie, b.cle);
    await appuyer(tester, 'case-${c.colonne}-${c.ligne}');
    for (final m in [a, b]) {
      for (final fiche in donnees.dictionnaire.fiches(m.cle)) {
        expect(find.text(fiche.ecriture.toUpperCase()), findsOneWidget);
      }
    }
  });

  testWidgets('« Une case » découvre sans ouvrir de définition',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = nouvelle();
    await ouvrir(tester, partie);
    await jouer(tester, partie, 'etau');
    final c = partie.grille.mots.firstWhere((m) => m.cle == 'etau').cases.first;
    await toucher(tester, 'une-case');
    await appuyer(tester, 'case-${c.colonne}-${c.ligne}');
    expect(sources(), findsNothing);
    expect(find.text('Annuler'), findsOneWidget);
  });

  testWidgets('« Mots et définitions » : tous les mots, dernier compris',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = nouvelle();
    await ouvrir(tester, partie);
    for (final mot in partie.grille.mots) {
      if (!partie.trouves.contains(mot.cle)) {
        await jouer(tester, partie, mot.cle);
      }
    }
    await appuyer(tester, 'fin-mots');
    for (final mot in partie.grille.mots) {
      for (final fiche in donnees.dictionnaire.fiches(mot.cle)) {
        expect(find.text(fiche.ecriture.toUpperCase()), findsOneWidget);
        expect(fiche.definitions, isNotEmpty);
      }
    }
    expect(sources(), findsWidgets);
    await appuyer(tester, 'retour');
    expect(find.byKey(const ValueKey('fin')), findsOneWidget);
  });

  testWidgets('les mots bonus se consultent, avec ou sans définition',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = nouvelle();
    await ouvrir(tester, partie);
    await appuyer(tester, 'voir-bonus');
    expect(find.text('Pas encore de mot bonus.'), findsOneWidget);
    await appuyer(tester, 'retour');
    await jouer(tester, partie, motBonus(partie.grille, donnees));
    await appuyer(tester, 'voir-bonus');
    expect(sources(), findsWidgets);
    await appuyer(tester, 'retour');
    // Depuis la fin du niveau aussi, avec les mots de la grille.
    final bonus = partie.bonus.single;
    for (final mot in partie.grille.mots) {
      if (!partie.trouves.contains(mot.cle)) {
        await jouer(tester, partie, mot.cle);
      }
    }
    await appuyer(tester, 'fin-mots');
    for (final fiche in donnees.dictionnaire.fiches(bonus)) {
      expect(find.text(fiche.ecriture.toUpperCase()), findsOneWidget);
    }
  });

  testWidgets('une forme s\'explique par son mot de base, sinon « mot rare »',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final fiches = donnees.dictionnaire.fiches('tua');
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(),
        child: EcranDefinitions(
            fiches: [...fiches, const Fiche('abcd', [])]),
      ),
    ));
    expect(find.text('TUA'), findsOneWidget);
    expect(find.text('forme de tuer'), findsOneWidget);
    expect(
        find.textContaining(
            donnees.dictionnaire.fiches('tuer').first.definitions.first),
        findsOneWidget);
    expect(find.text('Mot rare, pas de définition.'), findsOneWidget);
  });

  testWidgets('un texte qui tient à l\'écran n\'annonce pas de suite', (
    tester,
  ) async {
    telephone(tester, const Size(360, 720));
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(),
        child: EcranDefinitions(fiches: [Fiche('abcd', [])]),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('la-suite')), findsNothing);
  });

  /// Ferme l'application si elle est ouverte, la relance et va au chemin.
  Future<void> versChemin(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
        Application(donnees: Future<Donnees>.value(donnees)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('jouer')));
    await tester.pumpAndSettle();
  }

  Future<void> niveau(WidgetTester tester, int numero) async {
    await tester.tap(find.byKey(ValueKey('niveau-$numero')));
    await tester.pumpAndSettle();
  }

  /// Relance et ouvre le niveau actuel depuis le chemin.
  Future<Partie> lancer(WidgetTester tester) async {
    await versChemin(tester);
    await niveau(tester, (await Progression.lire(donnees)).courant);
    return partieAffichee(tester);
  }

  Future<void> retourAndroid(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> finir(WidgetTester tester, Partie partie) async {
    for (final mot in partie.grille.mots) {
      if (!partie.trouves.contains(mot.cle)) {
        await jouer(tester, partie, mot.cle);
      }
    }
  }

  ScrollPosition defilement(WidgetTester tester) =>
      tester.state<ScrollableState>(find.byType(Scrollable)).position;

  /// Le milieu du niveau, par rapport au milieu de la liste.
  double ecart(WidgetTester tester, int numero) =>
      tester.getCenter(find.byKey(ValueKey('niveau-$numero'))).dy -
      tester.getCenter(find.byType(ListView)).dy;

  testWidgets('« Jouer » ouvre le chemin, et le retour ramène à l\'accueil',
      (tester) async {
    telephone(tester, const Size(360, 720));
    await versChemin(tester);
    expect(find.byKey(const ValueKey('niveau-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('roue-0')), findsNothing);
    await appuyer(tester, 'accueil');
    expect(find.text('Mello'), findsOneWidget);
    await appuyer(tester, 'jouer');
    await niveau(tester, 1);
    expect(find.byKey(const ValueKey('roue-0')), findsOneWidget);
    // Le retour d'Android remonte d'un cran à chaque fois.
    await retourAndroid(tester);
    expect(find.byKey(const ValueKey('niveau-1')), findsOneWidget);
    await retourAndroid(tester);
    expect(find.text('Mello'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('le chemin se centre sur le niveau actuel et va jusqu\'au 500',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = Partie(donnees.grilles[249], donnees.ecritures,
        acceptes: donnees.acceptes);
    await Progression.garder(partie);
    await versChemin(tester);
    expect(ecart(tester, 250).abs(), lessThan(70));
    // Seuls les niveaux proches de l'écran sont construits.
    expect(find.byType(Niveau).evaluate().length, lessThan(20));
    defilement(tester).jumpTo(0);
    await tester.pump();
    expect(find.byKey(const ValueKey('niveau-1')), findsOneWidget);
    defilement(tester).jumpTo(defilement(tester).maxScrollExtent);
    await tester.pump();
    expect(find.byKey(const ValueKey('niveau-500')), findsOneWidget);
    // Et au doigt, vers le bas de l'écran comme vers le haut.
    final avant = defilement(tester).pixels;
    await tester.fling(find.byType(ListView), const Offset(0, -300), 2000);
    await tester.pumpAndSettle();
    expect(defilement(tester).pixels, lessThan(avant));
    expect(tester.takeException(), isNull);
  });

  testWidgets('un niveau fermé répond doucement et ne se lance pas',
      (tester) async {
    telephone(tester, const Size(360, 720));
    await versChemin(tester);
    await niveau(tester, 2);
    expect(find.text('Ce niveau s\'ouvrira après le niveau 1.'), findsOneWidget);
    expect(find.byKey(const ValueKey('roue-0')), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('message-chemin')), findsNothing);
  });

  testWidgets('au retour d\'un niveau, le chemin est à jour', (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = await lancer(tester);
    await finir(tester, partie);
    await retourAndroid(tester);
    expect(find.byKey(const ValueKey('etoiles-1-3')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('total'))).data, '3');
    // Le niveau 2 est ouvert ; le niveau 1 se rejoue vide, avec ses étoiles.
    await niveau(tester, 2);
    expect(partieAffichee(tester).grille.numero, 2);
    await retourAndroid(tester);
    await niveau(tester, 1);
    expect(partieAffichee(tester).lettres, isEmpty);
    await retourAndroid(tester);
    expect(find.byKey(const ValueKey('etoiles-1-3')), findsOneWidget);
  });

  testWidgets('les états se voient : passé, spécial, taille des boutons',
      (tester) async {
    telephone(tester, const Size(320, 540), texte: 2);
    final progression = await Progression.lire(donnees);
    for (var n = 1; n <= 10; n++) {
      await progression.passer(progression.ouvrir(n));
    }
    await progression.noter(progression.ouvrir(11));
    await versChemin(tester);
    expect(find.text('Passé'), findsWidgets);
    for (final n in [9, 10, 11, 12]) {
      final rond = tester.getSize(find.byKey(ValueKey('rond-$n')));
      expect(rond.shortestSide, greaterThanOrEqualTo(56), reason: '$n');
      // Les spéciaux sont plus larges que hauts.
      expect(rond.width > rond.height, n == 10, reason: '$n');
    }
    await appuyer(tester, 'niveau-9');
    expect(partieAffichee(tester).grille.numero, 9);
    expect(tester.takeException(), isNull);
  });

  testWidgets('l\'en-tête : numéro, étoiles restantes et coût des aides',
      (tester) async {
    telephone(tester, const Size(360, 720));
    await ouvrir(tester, nouvelle());
    Finder reste(int n) => find.byKey(ValueKey('etoiles-restantes-$n'));
    expect(find.text('Niveau 2'), findsOneWidget);
    expect(find.text('−1'), findsNWidgets(2));
    expect(reste(3), findsOneWidget);
    await toucher(tester, 'melanger');
    expect(reste(3), findsOneWidget);
    for (final n in [2, 1, 0, 0]) {
      await toucher(tester, 'une-lettre');
      expect(reste(n), findsOneWidget);
    }
  });

  testWidgets('« Carte » ramène au chemin et la grille se reprend',
      (tester) async {
    telephone(tester, const Size(360, 720));
    var partie = await lancer(tester);
    await jouer(tester, partie, partie.grille.mots.first.cle);
    final lettres = partie.lettres;
    await appuyer(tester, 'carte');
    expect(find.byType(EcranJeu), findsNothing);
    await niveau(tester, 1);
    partie = partieAffichee(tester);
    expect(partie.lettres, lettres);
  });

  testWidgets('« Passer » ouvre le suivant et le niveau passé se reprend',
      (tester) async {
    telephone(tester, const Size(360, 720));
    var partie = await lancer(tester);
    await toucher(tester, 'une-lettre');
    final lettres = partie.lettres;
    await appuyer(tester, 'aide-passer');
    expect(partieAffichee(tester).grille.numero, 2);
    await retourAndroid(tester);
    expect(find.text('Passé'), findsOneWidget);
    await niveau(tester, 1);
    partie = partieAffichee(tester);
    expect(partie.lettres, lettres);
  });

  testWidgets('passer le niveau 500 ramène au chemin', (tester) async {
    telephone(tester, const Size(360, 720));
    await Progression.garder(Partie(donnees.grilles.last, donnees.ecritures,
        acceptes: donnees.acceptes));
    await lancer(tester);
    await appuyer(tester, 'aide-passer');
    expect(find.byType(EcranJeu), findsNothing);
    expect((await Progression.lire(donnees)).passe(500), isTrue);
  });

  testWidgets('« Niveau suivant » ouvre le niveau d\'après', (tester) async {
    telephone(tester, const Size(360, 720));
    var partie = await lancer(tester);
    expect(find.byKey(const ValueKey('suite')), findsNothing);
    await finir(tester, partie);
    expect(find.text('Niveau suivant'), findsOneWidget);
    expect(tester.getSize(find.byKey(const ValueKey('suite'))).height,
        greaterThanOrEqualTo(56));
    await appuyer(tester, 'suite');
    partie = partieAffichee(tester);
    expect(partie.grille.numero, 2);
    expect(partie.lettres, isEmpty);
    expect(find.byKey(const ValueKey('roue-0')), findsOneWidget);
    // La grille suivante est gardée avant même d'y avoir joué.
    expect((await lancer(tester)).grille.numero, 2);
  });

  testWidgets('rouvrir ramène à la même grille, dans le même état',
      (tester) async {
    telephone(tester, const Size(360, 720));
    var partie = await lancer(tester);
    await finir(tester, partie);
    await appuyer(tester, 'suite');
    partie = partieAffichee(tester);
    // Chaque geste est gardé seul : on rouvre après chacun.
    Future<void> rouvrirEtComparer() async {
      final avant = partie;
      partie = await lancer(tester);
      expect(partie, isNot(same(avant)));
      expect(partie.grille.numero, 2);
      expect(partie.trouves, avant.trouves);
      expect(partie.revelees, avant.revelees);
      expect(partie.bonus, avant.bonus);
      expect(partie.lettres, avant.lettres);
    }

    await jouer(tester, partie, 'etau');
    await rouvrirEtComparer();
    expect(partie.trouves, contains('etau'));
    await jouer(tester, partie, motBonus(partie.grille, donnees));
    await rouvrirEtComparer();
    expect(compteur(tester), 'Bonus\n1');
    await toucher(tester, 'une-lettre');
    await rouvrirEtComparer();
    expect(partie.revelees, hasLength(1));
    final c = casesDe(partie).firstWhere((c) => partie.lettres[c] == null);
    await toucher(tester, 'une-case');
    await toucherCase(tester, c);
    await rouvrirEtComparer();
    expect(partie.revelees, contains(c));
    expect(dansLaCase(tester, c), isNotNull);
  });

  Finder gagnees(int n) => find.byKey(ValueKey('etoiles-gagnees-$n'));

  testWidgets('la fenêtre de fin : quatre choix et les étoiles gagnées',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = await lancer(tester);
    expect(find.byKey(const ValueKey('fin')), findsNothing);
    await finir(tester, partie);
    for (final libelle in [
      'Niveau suivant',
      'Rejouer',
      'Carte',
      'Mots et définitions',
    ]) {
      expect(find.text(libelle), findsOneWidget, reason: libelle);
    }
    expect(find.text('Niveau 1 terminé'), findsOneWidget);
    expect(gagnees(3), findsOneWidget);
    expect(find.textContaining('Sans aide'), findsNothing);
  });

  testWidgets('une aide : deux étoiles ; « Rejouer » permet d\'avoir les trois',
      (tester) async {
    telephone(tester, const Size(360, 720));
    var partie = await lancer(tester);
    await toucher(tester, 'une-lettre');
    await finir(tester, partie);
    expect(gagnees(2), findsOneWidget);
    expect(find.text('Sans aide, vous aurez la troisième.'), findsOneWidget);
    await appuyer(tester, 'rejouer');
    partie = partieAffichee(tester);
    expect(partie.grille.numero, 1);
    expect(partie.lettres, isEmpty);
    expect((await Progression.lire(donnees)).etoiles(1), 2);
    await finir(tester, partie);
    expect(gagnees(3), findsOneWidget);
    expect((await Progression.lire(donnees)).etoiles(1), 3);
  });

  testWidgets('sans étoile, la fenêtre le montre', (tester) async {
    telephone(tester, const Size(360, 720));
    final partie = nouvelle();
    await ouvrir(tester, partie);
    while (!partie.terminee) {
      await toucher(tester, 'une-lettre');
    }
    expect(gagnees(0), findsOneWidget);
    expect(find.text('Sans aide, vous aurez les trois.'), findsOneWidget);
  });

  testWidgets('« Carte » depuis la fin ramène au chemin à jour',
      (tester) async {
    telephone(tester, const Size(360, 720));
    await finir(tester, await lancer(tester));
    await appuyer(tester, 'fin-carte');
    expect(find.byType(EcranJeu), findsNothing);
    expect(find.byKey(const ValueKey('etoiles-1-3')), findsOneWidget);
  });

  testWidgets('après le niveau 500 : félicitations et retour au chemin',
      (tester) async {
    telephone(tester, const Size(360, 720));
    expect(donnees.grilles, hasLength(500));
    await Progression.garder(Partie(donnees.grilles.last, donnees.ecritures,
        acceptes: donnees.acceptes));
    final partie = await lancer(tester);
    expect(partie.grille.numero, 500);
    await finir(tester, partie);
    expect(find.text('Félicitations !'), findsOneWidget);
    expect(find.text('Vous voilà au bout du chemin\u00A0!'), findsOneWidget);
    expect(find.text('Niveau suivant'), findsNothing);
    expect(gagnees(3), findsOneWidget);
    await appuyer(tester, 'fin-carte');
    expect(find.byType(EcranJeu), findsNothing);
    expect(find.byKey(const ValueKey('niveau-500')), findsOneWidget);
  });

  testWidgets('une progression illisible fait repartir proprement',
      (tester) async {
    telephone(tester, const Size(360, 720));
    final memoire = SharedPreferencesAsync();
    for (final abimee in [
      '',
      'n\'importe quoi',
      '[1, 2]',
      '{}',
      '{"courant": 9999, "etoiles": {}, "passes": [], "parties": {}}',
      '{"courant": 2}',
      '{"courant": 2, "etoiles": {"a": 1}, "passes": [], "parties": {}}',
      '{"courant": 2, "etoiles": {}, "passes": [], "parties": {"2": {}}}',
      // L'ancienne version : la progression repart de zéro.
      '{"numero": 2, "trouves": [], "bonus": [], "revelees": []}',
      null, // une valeur d'un autre type
    ]) {
      if (abimee == null) {
        await memoire.setInt(Progression.cle, 7);
      } else {
        await memoire.setString(Progression.cle, abimee);
      }
      final partie = await lancer(tester);
      expect(partie.grille.numero, 1, reason: abimee);
      expect(partie.lettres, isEmpty, reason: abimee);
      expect(tester.takeException(), isNull, reason: abimee);
    }
    // Et la partie se garde de nouveau.
    final partie = partieAffichee(tester);
    await jouer(tester, partie, partie.grille.mots.first.cle);
    expect((await lancer(tester)).trouves, partie.trouves);
  });
}
