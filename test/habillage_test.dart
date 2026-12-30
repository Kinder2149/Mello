import 'dart:math';
import 'dart:ui' as ui;
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mots_du_large/application.dart';
import 'package:mots_du_large/donnees/donnees.dart';
import 'package:mots_du_large/donnees/progression.dart';
import 'package:mots_du_large/ecrans/bouton.dart';
import 'package:mots_du_large/ecrans/couleurs.dart';
import 'package:mots_du_large/ecrans/dessins.dart';
import 'package:mots_du_large/logique/grille.dart';
import 'package:mots_du_large/logique/partie.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'outillage.dart';

/// Avec `--dart-define=IMAGES=true`, écrit docs/captures/ et les icônes.
const images = bool.fromEnvironment('IMAGES');

double contraste(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

/// La police du téléphone, prise dans Flutter, pour des captures lisibles.
Future<void> chargerPolice() async {
  final dossier =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final police = FontLoader('Roboto');
  for (final nom in ['Regular', 'Bold']) {
    final octets = File('$dossier/Roboto-$nom.ttf').readAsBytesSync();
    police.addFont(Future.value(ByteData.sublistView(octets)));
  }
  await police.load();
}

Future<void> ecrire(ui.Image image, String chemin) async {
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File(chemin)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  final donnees = vraiesDonnees();

  setUpAll(() async {
    if (images) await chargerPolice();
  });
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  test('chaque couple texte et fond dépasse 4,5 pour 1', () {
    for (final fond in [
      Couleurs.fond,
      Couleurs.ciel,
      Couleurs.vague,
      Couleurs.sable,
      Couleurs.blanc,
      Couleurs.aToucher,
    ]) {
      expect(contraste(Couleurs.encre, fond), greaterThanOrEqualTo(4.5));
    }
    expect(contraste(Couleurs.encre, Couleurs.soleil), greaterThanOrEqualTo(4.5));
    expect(contraste(Couleurs.encre, Couleurs.ferme), greaterThanOrEqualTo(4.5));
    expect(contraste(Couleurs.etoile, Couleurs.blanc), greaterThanOrEqualTo(4.5));
    expect(contraste(Couleurs.blanc, Couleurs.mer), greaterThanOrEqualTo(4.5));
    expect(contraste(Couleurs.mer, Couleurs.blanc), greaterThanOrEqualTo(4.5));
    // La source d'une définition.
    expect(contraste(Couleurs.gris, Couleurs.blanc), greaterThanOrEqualTo(4.5));
  });

  final cadre = GlobalKey();

  Future<void> capturer(WidgetTester tester, String nom) async {
    expect(tester.takeException(), isNull, reason: nom);
    if (!images) return;
    await tester.runAsync(() async {
      final rendu =
          cadre.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await ecrire(
        await rendu.toImage(pixelRatio: 2),
        'docs/captures/$nom.png',
      );
    });
  }

  Future<void> appuyer(WidgetTester tester, String cle) async {
    final cible = find.byKey(ValueKey(cle));
    await tester.ensureVisible(cible);
    await tester.pumpAndSettle();
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  /// Parcourt tous les écrans sur un petit téléphone, la plus grande grille.
  Future<void> parcourir(
    WidgetTester tester, {
    required double texte,
    String? suffixe,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 540);
    tester.platformDispatcher.textScaleFactorTestValue = texte;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    Future<void> vue(String nom) async {
      if (suffixe != null) await capturer(tester, '$nom$suffixe');
      expect(tester.takeException(), isNull, reason: nom);
    }

    final grande = donnees.grilles.firstWhere(
      (g) => g.largeur == 9 && g.hauteur == 10 && g.roue.length == 7,
    );
    final debut = Partie(grande, donnees.ecritures, acceptes: donnees.acceptes)
      ..proposer(grande.mots[0].cle)
      ..proposer(grande.mots[1].cle)
      ..proposer(motBonus(grande, donnees));
    await Progression.garder(debut);

    Widget appli() => RepaintBoundary(
      key: cadre,
      child: Application(donnees: Future<Donnees>.value(donnees)),
    );
    await tester.pumpWidget(appli());
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byKey(const ValueKey('jouer'))).height,
      greaterThanOrEqualTo(56),
    );
    await vue('accueil');
    // « Jouer » et « Sources » ne se ressemblent pas.
    Bouton bouton(String cle) => tester.widget<Bouton>(
      find.descendant(
        of: find.byKey(ValueKey(cle)),
        matching: find.byType(Bouton),
      ),
    );
    Size taille(String cle) => tester.getSize(find.byKey(ValueKey(cle)));
    expect(bouton('jouer').plein, isTrue);
    expect(bouton('sources').plein, isFalse);
    expect(taille('sources').height, greaterThanOrEqualTo(56));
    expect(taille('sources').width, lessThan(taille('jouer').width * 0.8));
    await appuyer(tester, 'sources');
    await vue('sources');
    expect(taille('retour').height, greaterThanOrEqualTo(56));
    // Trop long pour l'écran : « La suite » le dit, puis s'efface au bout.
    final suite = find.byKey(const ValueKey('la-suite'));
    expect(suite.hitTestable(), findsOneWidget);
    expect(taille('la-suite').height, greaterThanOrEqualTo(56));
    for (var i = 0; i < 30 && suite.hitTestable().evaluate().isNotEmpty; i++) {
      await tester.tap(suite);
      await tester.pumpAndSettle();
    }
    expect(suite.hitTestable(), findsNothing);
    expect(
      tester.getRect(find.textContaining('CC BY-SA 4.0')).bottom,
      lessThan(540),
    );
    await appuyer(tester, 'retour');
    await appuyer(tester, 'jouer');
    await appuyer(tester, 'niveau-${grande.numero}');

    for (final cle in [
      'voir-bonus',
      'aide-melanger',
      'aide-une-lettre',
      'aide-une-case',
      'aide-passer',
      'carte',
    ]) {
      final taille = tester.getSize(find.byKey(ValueKey(cle)));
      expect(taille.shortestSide, greaterThanOrEqualTo(56), reason: cle);
    }
    for (var i = 0; i < 7; i++) {
      final jeton = find.byKey(ValueKey('roue-$i'));
      expect(tester.getSize(jeton).width, greaterThanOrEqualTo(55.99));
      final lettre = tester.widget<Text>(
        find.descendant(of: jeton, matching: find.byType(Text)),
      );
      expect(lettre.style!.fontSize, greaterThanOrEqualTo(32));
    }
    await vue('jeu');

    // Le doigt posé sur trois lettres : le tracé se voit entre elles.
    final doigt = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('roue-0'))),
    );
    for (final i in [2, 5]) {
      await doigt.moveTo(tester.getCenter(find.byKey(ValueKey('roue-$i'))));
    }
    await tester.pump();
    await vue('jeu-trace');
    await doigt.cancel();
    await tester.pump();

    final c = grande.mots.first.cases.first;
    final carreau = find.byKey(ValueKey('case-${c.colonne}-${c.ligne}'));
    final avant = tester.getSize(carreau).width;
    await appuyer(tester, 'aide-une-case');
    expect(tester.getSize(carreau).width, greaterThan(avant * 1.4));
    await vue('jeu-une-case');
    await appuyer(tester, 'aide-une-case');

    await appuyer(tester, 'case-${c.colonne}-${c.ligne}');
    await vue('definition');
    await appuyer(tester, 'retour');
    await appuyer(tester, 'voir-bonus');
    await vue('mots-bonus');
    await appuyer(tester, 'retour');

    // Le reste de la grille trouvé, ce mot n'a plus qu'une case à découvrir.
    bool uneCaseLibre(Grille g, MotPlace m) =>
        m.cases
            .where((c) => !g.mots.any((n) => n != m && n.cases.contains(c)))
            .length ==
        1;

    // Toutes les grilles finies sauf un mot, complétées par les aides.
    Future<void> finir(Partie partie, String nom, {bool uneAide = false}) async {
      final mots = partie.grille.mots;
      final laisse = uneAide
          ? mots.firstWhere((m) => uneCaseLibre(partie.grille, m))
          : mots.first;
      for (final mot in mots) {
        if (mot != laisse) partie.proposer(mot.cle);
      }
      await Progression.garder(partie);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(appli());
      await tester.pumpAndSettle();
      await appuyer(tester, 'jouer');
      await appuyer(tester, 'niveau-${partie.grille.numero}');
      while (find.byKey(const ValueKey('fin')).evaluate().isEmpty) {
        await appuyer(tester, 'aide-une-lettre');
      }
      if (uneAide) {
        expect(find.byKey(const ValueKey('etoiles-gagnees-2')), findsOneWidget);
      }
      // La fenêtre tient sans défiler, chaque bouton assez grand.
      final fenetre = tester.getRect(find.byKey(const ValueKey('fin')));
      expect(fenetre.top, greaterThanOrEqualTo(0));
      expect(fenetre.bottom, lessThanOrEqualTo(540));
      for (final cle in ['rejouer', 'fin-carte', 'fin-mots']) {
        final bouton = tester.getRect(find.byKey(ValueKey(cle)));
        expect(bouton.height, greaterThanOrEqualTo(55.99), reason: cle);
      }
      await vue(nom);
      if (uneAide) {
        await appuyer(tester, 'fin-mots');
        await vue('mots-et-definitions');
        final source = tester.widget<Text>(
          find.textContaining('CC BY-SA 4.0').first,
        );
        expect(source.style!.fontSize, lessThan(20));
        expect(suite.hitTestable(), findsOneWidget);
        await appuyer(tester, 'retour');
      }
    }

    await finir(
      Partie(
        donnees.grilles.firstWhere(
          (g) => g.mots.any((m) => uneCaseLibre(g, m)),
        ),
        donnees.ecritures,
        acceptes: donnees.acceptes,
      ),
      'fin-de-grille',
      uneAide: true,
    );
    await finir(
      Partie(
        donnees.grilles.last,
        donnees.ecritures,
        acceptes: donnees.acceptes,
      ),
      'felicitations',
    );

    // Le chemin, avec tous les états autour du niveau 9.
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final progression = await Progression.lire(donnees);
    for (var n = 1; n <= 8; n++) {
      final partie = progression.ouvrir(n);
      if (n == 6) {
        await progression.passer(partie);
        continue;
      }
      if (n == 8) partie.revelerAuHasard(Random(1));
      for (final mot in partie.grille.mots) {
        partie.proposer(mot.cle);
      }
      await progression.noter(partie);
    }
    progression.ouvrir(9);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(appli());
    await tester.pumpAndSettle();
    await appuyer(tester, 'jouer');
    expect(
      tester.getSize(find.byKey(const ValueKey('accueil'))).height,
      greaterThanOrEqualTo(56),
    );
    await vue('chemin');
    // Plus bas : un niveau passé parmi les niveaux finis.
    await tester.drag(find.byType(ListView), const Offset(0, -330));
    await tester.pumpAndSettle();
    expect(find.text('Passé'), findsOneWidget);
    await vue('chemin-passe');
    await tester.drag(find.byType(ListView), const Offset(0, 330));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('niveau-10')));
    await tester.pumpAndSettle();
    await vue('chemin-ferme');
  }

  testWidgets('tous les écrans, texte normal', (tester) async {
    await parcourir(tester, texte: 1, suffixe: '');
  });

  testWidgets('tous les écrans, texte agrandi deux fois', (tester) async {
    await parcourir(tester, texte: 2, suffixe: images ? '-texte-x2' : null);
  });

  /// Une image d'essai, fabriquée ici : cadre clair sur les bords (pour voir
  /// qu'elle n'est pas coupée), fond sombre et chargé (pour la lisibilité).
  Future<MemoryImage> imageEssai(
    WidgetTester tester,
    int largeur,
    int hauteur,
  ) async {
    final octets = await tester.runAsync(() async {
      final trace = ui.PictureRecorder();
      final toile = Canvas(trace);
      final tout = Rect.fromLTWH(0, 0, largeur * 1.0, hauteur * 1.0);
      toile.drawRect(tout, Paint()..color = const Color(0xFFD85A30));
      toile.drawRect(tout.deflate(30), Paint()..color = const Color(0xFF14243A));
      for (var i = 0; i < 12; i++) {
        toile.drawCircle(
          Offset(largeur * (i % 4 + 0.5) / 4, hauteur * (i ~/ 4 + 0.5) / 3),
          largeur / 10,
          Paint()..color = Color(i.isEven ? 0xFF3B6D11 : 0xFFF7C948),
        );
      }
      final image = await trace.endRecording().toImage(largeur, hauteur);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      return png!.buffer.asUint8List();
    });
    return MemoryImage(octets!);
  }

  /// Ouvre le chemin avec les niveaux 1 à 29 passés.
  Future<void> allerAuChemin(WidgetTester tester, Donnees lues) async {
    final progression = await Progression.lire(lues);
    for (var n = 1; n < 30; n++) {
      await progression.passer(progression.ouvrir(n));
    }
    await tester.pumpWidget(
      RepaintBoundary(
        key: cadre,
        child: Application(donnees: Future<Donnees>.value(lues)),
      ),
    );
    await tester.pumpAndSettle();
    await appuyer(tester, 'jouer');
  }

  Future<void> voirNiveau(WidgetTester tester, int numero) async {
    final cible = find.byKey(ValueKey('niveau-$numero'));
    await tester.scrollUntilVisible(
      cible,
      // Le chemin est centré sur le niveau 30 : les autres sont avant.
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await appuyer(tester, 'niveau-$numero');
  }

  Future<void> decoder(WidgetTester tester, ImageProvider photo) async {
    await tester.runAsync(
      () => precacheImage(photo, tester.element(find.byType(Application))),
    );
    await tester.pumpAndSettle();
  }

  ImageProvider imageDe(WidgetTester tester, String cle) =>
      tester.widget<Image>(find.byKey(ValueKey(cle))).image;

  for (final (texte, suffixe) in [(1.0, ''), (2.0, '-texte-x2')]) {
    testWidgets('niveau spécial : photo en fond puis entière, texte $texte', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 540);
      tester.platformDispatcher.textScaleFactorTestValue = texte;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final photo = await imageEssai(tester, 900, 600);
      await allerAuChemin(tester, donnees.avecPhotos([photo]));
      await voirNiveau(tester, 10);
      await decoder(tester, photo);
      expect(imageDe(tester, 'photo-fond'), photo);
      await capturer(tester, 'niveau-photo$suffixe');

      while (find.byKey(const ValueKey('continuer')).evaluate().isEmpty) {
        await appuyer(tester, 'aide-une-lettre');
      }
      expect(find.byKey(const ValueKey('fin')), findsNothing);
      final entiere = find.byKey(const ValueKey('photo-entiere'));
      expect(tester.widget<Image>(entiere).fit, BoxFit.contain);
      final place = tester.getRect(entiere);
      expect(place.width, greaterThan(300));
      expect(place.bottom, lessThanOrEqualTo(540));
      await capturer(tester, 'photo-entiere$suffixe');

      await appuyer(tester, 'continuer');
      expect(find.byKey(const ValueKey('fin')), findsOneWidget);
      // Le niveau suivant retrouve le bord de mer.
      await appuyer(tester, 'suite');
      expect(find.byKey(const ValueKey('photo-fond')), findsNothing);
    });
  }

  testWidgets('niveaux 10, 20 et 30 : la photo suivante à chaque fois', (
    tester,
  ) async {
    final photos = [
      for (final largeur in [900, 600, 700])
        await imageEssai(tester, largeur, 800),
    ];
    for (final (i, numero) in [10, 20, 30].indexed) {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      await tester.pumpWidget(const SizedBox());
      await allerAuChemin(tester, donnees.avecPhotos(photos));
      await voirNiveau(tester, numero);
      expect(imageDe(tester, 'photo-fond'), photos[i], reason: '$numero');
    }
  });

  testWidgets('sans photo, le niveau 10 garde le bord de mer', (tester) async {
    await allerAuChemin(tester, donnees);
    await voirNiveau(tester, 10);
    expect(find.byKey(const ValueKey('photo-fond')), findsNothing);
    while (find.byKey(const ValueKey('fin')).evaluate().isEmpty) {
      expect(find.byKey(const ValueKey('photo-entiere')), findsNothing);
      await appuyer(tester, 'aide-une-lettre');
    }
  });

  testWidgets('toucher juste à côté d\'un mot trouvé ouvre sa définition', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 720);
    addTearDown(tester.view.reset);
    final partie = Partie(
      donnees.grilles[1],
      donnees.ecritures,
      acceptes: donnees.acceptes,
    )..proposer('etau');
    await Progression.garder(partie);
    await tester.pumpWidget(
      Application(donnees: Future<Donnees>.value(donnees)),
    );
    await tester.pumpAndSettle();
    await appuyer(tester, 'jouer');
    await appuyer(tester, 'niveau-2');
    final mot = partie.grille.mots.firstWhere((m) => m.cle == 'etau');
    Rect carreau(int i) => tester.getRect(
      find.byKey(
        ValueKey('case-${mot.cases[i].colonne}-${mot.cases[i].ligne}'),
      ),
    );
    final bord = mot.horizontal
        ? carreau(1).topCenter - const Offset(0, 8)
        : carreau(1).centerLeft - const Offset(8, 0);
    await tester.tapAt(bord);
    await tester.pumpAndSettle();
    expect(find.text('ÉTAU'), findsOneWidget);
  });

  testWidgets('icône du jeu', (tester) async {
    if (!images) return;
    await tester.runAsync(() async {
      for (final (densite, cote) in [
        ('mdpi', 48),
        ('hdpi', 72),
        ('xhdpi', 96),
        ('xxhdpi', 144),
        ('xxxhdpi', 192),
      ]) {
        final trace = ui.PictureRecorder();
        const Marine().paint(Canvas(trace), Size.square(cote.toDouble()));
        await ecrire(
          await trace.endRecording().toImage(cote, cote),
          'android/app/src/main/res/mipmap-$densite/ic_launcher.png',
        );
      }
    });
  });
}
