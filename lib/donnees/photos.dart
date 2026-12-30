import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

/// Le dossier des photos de famille, embarqué dans la seule version famille.
const dossierPhotos = 'assets/photos/';

/// Les photos parmi les fichiers embarqués, dans l'ordre de leurs noms.
List<String> nomsDesPhotos(Iterable<String> fichiers) => [
  for (final f in fichiers)
    if (f.startsWith(dossierPhotos) &&
        RegExp(r'\.(jpe?g|png)$', caseSensitive: false).hasMatch(f))
      f,
]..sort();

/// Les photos embarquées. Aucune : la liste est vide, le bord de mer reste.
Future<List<ImageProvider>> chargerPhotos(AssetBundle paquet) async {
  final manifeste = await AssetManifest.loadFromAssetBundle(paquet);
  return [
    for (final nom in nomsDesPhotos(manifeste.listAssets()))
      // Réduite à la lecture : une photo d'appareil pèse trop en mémoire.
      ResizeImage(
        AssetImage(nom, bundle: paquet),
        width: 2048,
        height: 2048,
        policy: ResizeImagePolicy.fit,
      ),
  ];
}

/// La photo d'un niveau : la première au 10, la suivante au 20, et en boucle.
/// Les autres niveaux n'en ont pas.
T? photoDuNiveau<T>(int numero, List<T> photos) =>
    numero % 10 != 0 || photos.isEmpty
    ? null
    : photos[(numero ~/ 10 - 1) % photos.length];
