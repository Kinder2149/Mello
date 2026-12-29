import 'package:flutter/widgets.dart';

import '../donnees/dictionnaire.dart';
import 'bouton.dart';
import 'couleurs.dart';

/// Ouvre la page des définitions ; « Retour » (ou le retour d'Android) revient.
void ouvrirDefinitions(
  BuildContext context,
  Dictionnaire dictionnaire,
  List<String> cles, {
  String? titre,
}) {
  Navigator.of(context).push(PageRouteBuilder<void>(
    pageBuilder: (context, _, _) => EcranDefinitions(
      titre: titre,
      fiches: [for (final cle in cles) ...dictionnaire.fiches(cle)],
    ),
  ));
}

class EcranDefinitions extends StatelessWidget {
  const EcranDefinitions({super.key, required this.fiches, this.titre});

  final String? titre;
  final List<Fiche> fiches;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Couleurs.fond,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (titre != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            titre!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 30, fontWeight: FontWeight.bold),
                          ),
                        ),
                      if (fiches.isEmpty)
                        const Text(
                          'Pas encore de mot bonus.',
                          textAlign: TextAlign.center,
                        ),
                      for (final fiche in fiches) _VueFiche(fiche),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              BoutonLarge(
                'Retour',
                key: const ValueKey('retour'),
                action: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VueFiche extends StatelessWidget {
  const _VueFiche(this.fiche);

  final Fiche fiche;

  @override
  Widget build(BuildContext context) {
    final numeroter = fiche.definitions.length > 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            fiche.ecriture.toUpperCase(),
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
          if (fiche.definitions.isEmpty)
            const Text('Pas de définition pour ce mot.')
          else ...[
            for (final (i, texte) in fiche.definitions.indexed)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(numeroter ? '${i + 1}. $texte' : texte),
              ),
            const SizedBox(height: 8),
            Text(fiche.source, style: const TextStyle(fontSize: 16)),
          ],
        ],
      ),
    );
  }
}
