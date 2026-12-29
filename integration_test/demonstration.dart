import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mots_du_large/application.dart';
import 'package:mots_du_large/donnees/donnees.dart';
import 'package:mots_du_large/donnees/progression.dart';
import 'package:mots_du_large/logique/partie.dart';

/// Mode démonstration (outils/banc.py demo) : la première grille avec deux mots
/// déjà trouvés. Remplace la partie gardée sur l'appareil de test.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final donnees = await Donnees.charger(rootBundle);
  final grille = donnees.grilles.first;
  final partie = Partie(grille, donnees.ecritures, acceptes: donnees.acceptes);
  for (final mot in grille.mots.take(2)) {
    partie.proposer(mot.cle);
  }
  await Progression.garder(partie);
  runApp(Application(donnees: Future<Donnees>.value(donnees)));
}
