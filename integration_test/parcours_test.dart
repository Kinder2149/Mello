import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mots_du_large/application.dart';
import 'package:mots_du_large/donnees/donnees.dart';
import 'package:mots_du_large/donnees/progression.dart';
import 'package:mots_du_large/ecrans/ecran_jeu.dart';
import 'package:mots_du_large/ecrans/roue.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Parcours complet sur un appareil, critères F1 à F9 de la version famille.
/// Efface la partie gardée sur l'appareil. Les photos de famille sont
/// remplacées par une image d'essai dessinée ici, jamais embarquée.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('parcours complet', (tester) async {
    await SharedPreferencesAsync().remove(Progression.cle);
    final donnees = (await Donnees.charger(
      rootBundle,
    )).avecPhotos([await _imageEssai(tester)]);

    Finder parCle(String cle) => find.byKey(ValueKey(cle));

    Future<void> appuyer(String cle) async {
      // Déjà sous le doigt, rien ne défile : ensureVisible colle la cible au
      // bord et ferait sortir ses voisins du chemin.
      if (parCle(cle).hitTestable().evaluate().isEmpty) {
        await tester.ensureVisible(parCle(cle));
        await tester.pumpAndSettle();
      }
      await tester.tap(parCle(cle));
      await tester.pumpAndSettle();
    }

    Future<void> retourAndroid() async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    /// Ferme tout et rouvre l'application sur l'accueil.
    Future<void> ouvrir() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        Application(donnees: Future<Donnees>.value(donnees)),
      );
      await tester.pumpAndSettle();
      // La partie gardée se lit sur l'appareil sans qu'aucune image ne soit
      // demandée : pumpAndSettle ne l'attend pas.
      for (var essai = 0;
          essai < 100 && parCle('jouer').evaluate().isEmpty;
          essai++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(parCle('jouer'), findsOneWidget);
    }

    EcranJeu jeu() => tester.widget<EcranJeu>(find.byType(EcranJeu));

    Future<void> glisser(String mot) async {
      // Les lettres telles qu'affichées, mélangées ou non.
      final roue = tester.widget<Roue>(find.byType(Roue)).lettres;
      final libres = List.generate(roue.length, (i) => i);
      final points = <Offset>[];
      for (final lettre in mot.split('')) {
        final i = libres.firstWhere((i) => roue[i] == lettre);
        libres.remove(i);
        points.add(tester.getCenter(parCle('roue-$i')));
      }
      final doigt = await tester.startGesture(points.first);
      for (final point in points.skip(1)) {
        await doigt.moveTo(point);
        await tester.pump();
      }
      await doigt.up();
      await tester.pumpAndSettle();
    }

    Future<void> finir() async {
      for (final mot in jeu().partie.grille.mots) {
        if (!jeu().partie.trouves.contains(mot.cle)) await glisser(mot.cle);
      }
      expect(jeu().partie.terminee, isTrue);
    }

    /// Attend que l'image d'essai soit réellement dessinée.
    Future<void> imageAffichee(String cle) async {
      final brute = find.descendant(
        of: parCle(cle),
        matching: find.byType(RawImage),
      );
      for (var essai = 0; essai < 50; essai++) {
        if (tester.widget<RawImage>(brute).image != null) return;
        await tester.pump(const Duration(milliseconds: 100));
      }
      fail('$cle : image non affichée');
    }

    // F1 : « Jouer » ouvre le chemin sur le niveau actuel.
    await ouvrir();
    await appuyer('jouer');
    expect(parCle('niveau-1'), findsOneWidget);
    await appuyer('niveau-2');
    expect(parCle('message-chemin'), findsOneWidget);
    await appuyer('niveau-1');
    expect(jeu().partie.grille.numero, 1);

    // Un mot, sa définition et sa source, le mélange.
    final premiere = jeu().partie.grille;
    await glisser(premiere.mots.first.cle);
    final c = premiere.mots.first.cases.first;
    await appuyer('case-${c.colonne}-${c.ligne}');
    expect(find.textContaining('CC BY-SA 4.0'), findsWidgets);
    await appuyer('retour');
    await appuyer('aide-melanger');

    // F2 : au chemin puis à l'accueil, et la grille se reprend.
    await appuyer('carte');
    expect(parCle('niveau-1'), findsOneWidget);
    await appuyer('accueil');
    expect(parCle('jouer'), findsOneWidget);
    await appuyer('jouer');
    await appuyer('niveau-1');
    expect(jeu().partie.trouves, contains(premiere.mots.first.cle));
    await retourAndroid();
    expect(parCle('niveau-1'), findsOneWidget);
    await retourAndroid();
    expect(parCle('jouer'), findsOneWidget);
    await appuyer('jouer');
    await appuyer('niveau-1');

    // F3 : 2 étoiles après une aide, 3 en rejouant sans aide.
    await appuyer('aide-une-lettre');
    expect(parCle('etoiles-restantes-2'), findsOneWidget);
    await finir();
    expect(find.text('Bravo !'), findsOneWidget);
    expect(parCle('etoiles-gagnees-2'), findsOneWidget);
    await appuyer('rejouer');
    expect(jeu().partie.trouves, isEmpty);
    await finir();
    expect(parCle('etoiles-gagnees-3'), findsOneWidget);
    await appuyer('suite');

    // F7 : au niveau 2, « tua » est compté et s'explique par « tuer ».
    expect(jeu().partie.grille.numero, 2);
    await glisser('tua');
    expect(find.text('Bravo, un mot bonus !'), findsOneWidget);
    expect(find.text('Bonus\n1'), findsOneWidget);
    await appuyer('voir-bonus');
    expect(find.text('TUA'), findsOneWidget);
    expect(find.text('forme de tuer'), findsOneWidget);
    await appuyer('retour');

    // F4 : « Passer » ouvre le suivant.
    await appuyer('aide-passer');
    expect(jeu().partie.grille.numero, 3);

    // F5 : à 0 étoile, « Lettre » et « Case » marchent encore.
    for (var i = 0; i < 4; i++) {
      await appuyer('aide-une-lettre');
    }
    expect(parCle('etoiles-restantes-0'), findsOneWidget);
    expect(jeu().partie.revelees, hasLength(4));
    await appuyer('aide-une-case');
    final cachee = jeu().partie.grille.mots
        .expand((m) => m.cases)
        .firstWhere((c) => !jeu().partie.lettres.containsKey(c));
    await appuyer('case-${cachee.colonne}-${cachee.ligne}');
    expect(jeu().partie.revelees, hasLength(5));
    await finir();
    expect(parCle('etoiles-gagnees-0'), findsOneWidget);
    await appuyer('fin-mots');
    expect(find.textContaining('CC BY-SA 4.0'), findsWidgets);
    await appuyer('retour');
    await appuyer('suite');

    // Jusqu'au premier niveau spécial.
    while (jeu().partie.grille.numero < 10) {
      await appuyer('aide-passer');
    }

    // F6 : la photo en fond, puis entière à la fin.
    await imageAffichee('photo-fond');
    await finir();
    await imageAffichee('photo-entiere');
    await appuyer('continuer');
    expect(parCle('etoiles-gagnees-3'), findsOneWidget);
    await appuyer('fin-carte');

    // F4 : le niveau passé se reprend là où il en était.
    final liste = find.byType(ListView);
    for (var essai = 0;
        essai < 20 && parCle('niveau-2').hitTestable().evaluate().isEmpty;
        essai++) {
      await tester.drag(liste, const Offset(0, -250));
      await tester.pumpAndSettle();
    }
    await appuyer('niveau-2');
    expect(jeu().partie.grille.numero, 2);
    expect(jeu().partie.bonus, contains('tua'));
    await appuyer('carte');

    // F9 : fermer puis rouvrir garde les étoiles et le niveau actuel.
    // Le niveau 2, ouvert en dernier, est le niveau actuel.
    await ouvrir();
    await appuyer('jouer');
    expect(tester.widget<Text>(parCle('total')).data, '6');
    expect(parCle('etoiles-1-3'), findsOneWidget);
    expect(parCle('etoiles-3-0'), findsOneWidget);
    await appuyer('niveau-2');
    expect(jeu().partie.bonus, contains('tua'));

    // F8 : chaque écran avec le texte d'Android doublé, sans débordement
    // (un débordement fait échouer le parcours). Le style se juge à l'œil.
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await ouvrir();
    await appuyer('sources');
    expect(find.textContaining('CC BY-SA'), findsWidgets);
    await appuyer('retour');
    await appuyer('jouer');
    await appuyer('niveau-2');
    await appuyer('voir-bonus');
    await appuyer('retour');
    await finir();
    expect(parCle('fin'), findsOneWidget);
    await appuyer('fin-mots');
    await appuyer('retour');
  });
}

/// Une image d'essai, plus large que haute, faite en mémoire.
Future<ImageProvider> _imageEssai(WidgetTester tester) async {
  final png = await tester.runAsync(() async {
    final enregistreur = ui.PictureRecorder();
    final toile = Canvas(enregistreur);
    toile.drawRect(
      const Rect.fromLTWH(0, 0, 640, 360),
      Paint()..color = const Color(0xFF8A5A9E),
    );
    toile.drawCircle(
      const Offset(320, 180),
      120,
      Paint()..color = const Color(0xFFE8C05A),
    );
    final image = await enregistreur.endRecording().toImage(640, 360);
    return image.toByteData(format: ui.ImageByteFormat.png);
  });
  return MemoryImage(png!.buffer.asUint8List());
}
