import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

import '../logique/grille.dart';
import 'dictionnaire.dart';
import 'photos.dart';

/// Les fichiers embarqués, une fois lus.
class Donnees {
  const Donnees(
    this.grilles,
    this.ecritures,
    this.acceptes,
    this.dictionnaire, {
    this.photos = const [],
  });

  factory Donnees.lire(String grilles, String motsExiges, String motsAcceptes,
      String definitions) {
    final ecritures = lireEcritures(motsExiges);
    return Donnees(
      lireGrilles(grilles),
      ecritures,
      lireAcceptes(motsAcceptes),
      Dictionnaire(
        ecritures,
        lireEcrituresAcceptees(motsAcceptes),
        lireDefinitions(definitions),
      ),
    );
  }

  static Future<Donnees> charger(AssetBundle paquet) async => Donnees.lire(
        await paquet.loadString('assets/grilles.tsv'),
        await paquet.loadString('assets/mots_exiges.tsv'),
        await paquet.loadString('assets/mots_acceptes.tsv'),
        await paquet.loadString('assets/definitions.tsv'),
      ).avecPhotos(await chargerPhotos(paquet));

  Donnees avecPhotos(List<ImageProvider> photos) =>
      Donnees(grilles, ecritures, acceptes, dictionnaire, photos: photos);

  final List<Grille> grilles;
  final Map<String, List<String>> ecritures;

  /// La liste large, sans accent : les mots comptés en bonus hors grille.
  final Set<String> acceptes;

  final Dictionnaire dictionnaire;

  /// Les photos de famille, dans l'ordre ; vide dans la version publique.
  final List<ImageProvider> photos;
}

Iterable<List<String>> _champs(String texte) => texte
    .split('\n')
    .map((ligne) => ligne.trim())
    .where((ligne) => ligne.isNotEmpty && !ligne.startsWith('#'))
    .map((ligne) => ligne.split('\t'));

List<Grille> lireGrilles(String texte) => [
      for (final c in _champs(texte))
        Grille(
          numero: int.parse(c[0]),
          niveau: c[1],
          roue: c[2],
          largeur: int.parse(c[3]),
          hauteur: int.parse(c[4]),
          mots: [for (final mot in c[5].split(' ')) _lireMot(mot)],
        ),
    ];

MotPlace _lireMot(String texte) {
  final p = texte.split(':');
  return MotPlace(
    p[0],
    int.parse(p[1]),
    int.parse(p[2]),
    horizontal: p[3] == 'h',
  );
}

Set<String> lireAcceptes(String texte) =>
    {for (final c in _champs(texte)) c.first};

Map<String, List<String>> lireEcrituresAcceptees(String texte) => {
      for (final c in _champs(texte))
        if (c.length > 1) c[0]: c[1].split(','),
    };

/// Une ligne « mot <tab> >base » dit que le mot est une forme de la base
/// (« >! » : à montrer avant son sens propre). Voir outils/bonus.py.
Map<String, List<Fiche>> lireDefinitions(String texte) {
  final propres = <String, Fiche>{};
  final formes = <String, String>{};
  for (final c in _champs(texte)) {
    if (c[1].startsWith('>')) {
      formes[c[0]] = c[1].substring(1);
    } else {
      propres[c[0]] = Fiche(c[0], c[1].split('|'),
          ecrite: c.length > 2 && c[2] == 'écrit');
    }
  }
  final fiches = {
    for (final MapEntry(:key, :value) in propres.entries) key: [value],
  };
  for (final MapEntry(key: mot, :value) in formes.entries) {
    final devant = value.startsWith('!');
    final siennes = [
      for (final base in value.substring(devant ? 1 : 0).split(','))
        if (propres[base] case final fiche?)
          Fiche(mot, fiche.definitions, ecrite: fiche.ecrite, formeDe: base),
    ];
    (fiches[mot] ??= []).insertAll(devant ? 0 : fiches[mot]!.length, siennes);
  }
  return fiches;
}

Map<String, List<String>> lireEcritures(String texte) {
  final lignes = _champs(texte).toList()
    ..sort((a, b) => double.parse(b[2]).compareTo(double.parse(a[2])));
  final ecritures = <String, List<String>>{};
  for (final c in lignes) {
    (ecritures[c[0]] ??= []).add(c[1]);
  }
  return ecritures;
}
