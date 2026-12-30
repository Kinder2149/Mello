import 'package:flutter/widgets.dart';

import '../donnees/dictionnaire.dart';
import 'couleurs.dart';
import 'style.dart';

/// Ouvre la page des définitions ; « Retour » (ou le retour d'Android) revient.
void ouvrirDefinitions(
  BuildContext context,
  Dictionnaire dictionnaire,
  List<String> cles, {
  String? titre,
}) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      pageBuilder: (context, _, _) => EcranDefinitions(
        titre: titre,
        fiches: [for (final cle in cles) ...dictionnaire.fiches(cle)],
      ),
    ),
  );
}

class EcranDefinitions extends StatelessWidget {
  const EcranDefinitions({super.key, required this.fiches, this.titre});

  final String? titre;
  final List<Fiche> fiches;

  @override
  Widget build(BuildContext context) {
    return PageTexte(
      titre: titre,
      blocs: [
        if (fiches.isEmpty)
          const Bloc(
            child: Text(
              'Pas encore de mot bonus.',
              textAlign: TextAlign.center,
            ),
          ),
        for (final fiche in fiches) _VueFiche(fiche),
      ],
    );
  }
}

class _VueFiche extends StatelessWidget {
  const _VueFiche(this.fiche);

  final Fiche fiche;

  @override
  Widget build(BuildContext context) {
    final numeroter = fiche.definitions.length > 1;
    final texte = MediaQuery.textScalerOf(context);
    return Bloc(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              fiche.ecriture.toUpperCase(),
              textScaler: texte.clamp(maxScaleFactor: 1.6),
              style: const TextStyle(
                color: Couleurs.mer,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (fiche.mention case final mention?)
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Style.marge,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Couleurs.sable,
                  borderRadius: BorderRadius.circular(Style.rayon),
                ),
                child: Text(
                  mention,
                  textScaler: texte.clamp(maxScaleFactor: 1.6),
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
          // Le trait sépare le mot de son explication.
          Container(
            height: 2,
            margin: const EdgeInsets.only(top: Style.ecart),
            color: Couleurs.vague,
          ),
          if (fiche.definitions.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: Style.ecart),
              child: Text('Mot rare, pas de définition.'),
            )
          else ...[
            for (final (i, definition) in fiche.definitions.indexed)
              Padding(
                padding: const EdgeInsets.only(top: Style.ecart),
                child: Text(
                  numeroter ? '${i + 1}. $definition' : definition,
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: Style.marge),
              // Discrète : petite et grise, même avec le texte agrandi.
              child: Text(
                fiche.source,
                textScaler: texte.clamp(maxScaleFactor: 1.4),
                style: const TextStyle(color: Couleurs.gris, fontSize: 15),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
