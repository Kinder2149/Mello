import 'package:flutter/widgets.dart';

import '../donnees/dictionnaire.dart';
import 'bouton.dart';
import 'couleurs.dart';
import 'dessins.dart';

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
    return Decor(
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
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              titre!,
                              style: const TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Couleurs.blanc,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              fiche.ecriture.toUpperCase(),
              style: const TextStyle(
                color: Couleurs.mer,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (fiche.mention case final mention?)
            Text(mention, style: const TextStyle(fontStyle: FontStyle.italic)),
          if (fiche.definitions.isEmpty)
            const Text('Mot rare, pas de définition.')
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
