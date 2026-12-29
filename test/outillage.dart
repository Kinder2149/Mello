import 'dart:io';

import 'package:mots_du_large/donnees/donnees.dart';

/// Les vrais fichiers d'assets/.
Donnees vraiesDonnees() => Donnees.lire(
      File('assets/grilles.tsv').readAsStringSync(),
      File('assets/mots_exiges.tsv').readAsStringSync(),
    );
