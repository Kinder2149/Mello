import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mots_du_large/donnees/photos.dart';

void main() {
  test('les photos se suivent dans l\'ordre des noms, le reste est ignoré', () {
    expect(
      nomsDesPhotos([
        'assets/photos/03.PNG',
        'assets/grilles.tsv',
        'assets/photos/LISEZMOI.txt',
        'assets/photos/01.jpg',
        'assets/photos/02.jpeg',
      ]),
      ['assets/photos/01.jpg', 'assets/photos/02.jpeg', 'assets/photos/03.PNG'],
    );
  });

  test('niveaux 10, 20, 30 : la photo suivante, puis en boucle', () {
    const photos = ['a', 'b'];
    expect(
      [for (final n in [10, 20, 30, 40, 500]) photoDuNiveau(n, photos)],
      ['a', 'b', 'a', 'b', 'b'],
    );
    expect(photoDuNiveau(9, photos), isNull);
    expect(photoDuNiveau(11, photos), isNull);
    expect(photoDuNiveau(10, <String>[]), isNull);
  });

  test('les photos ne sont embarquées que dans la version famille', () {
    final pubspec = File('pubspec.yaml').readAsStringSync().replaceAll('\r', '');
    expect(
      pubspec,
      contains('- path: assets/photos/\n      flavors:\n        - famille\n'),
    );
    expect('assets/photos'.allMatches(pubspec), hasLength(1));
    expect(pubspec, contains('default-flavor: famille'));
    expect(
      File('.gitignore').readAsStringSync(),
      contains('assets/photos/*'),
    );
  });
}
