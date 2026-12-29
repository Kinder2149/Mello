import 'package:flutter/widgets.dart';

import 'bouton.dart';
import 'couleurs.dart';
import 'dessins.dart';

/// Ouvre la page des sources ; « Retour » (ou le retour d'Android) revient.
void ouvrirSources(BuildContext context) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      pageBuilder: (context, _, _) => const EcranSources(),
    ),
  );
}

/// Les sources des mots et des définitions, avec leur licence.
class EcranSources extends StatelessWidget {
  const EcranSources({super.key});

  static const _paragraphes = [
    'Les mots et les définitions de Mello viennent de :',
    '• Lexique 4 — lexique.org',
    '• Wiktionnaire en français et ses contributeurs — fr.wiktionary.org, '
        'données préparées par kaikki.org',
    'Certaines définitions ont été écrites pour Mello.',
    'Les mots ont été triés et les textes parfois adaptés pour le jeu.',
    'Ces données sont partagées sous licence Creative Commons Attribution – '
        'Partage dans les mêmes conditions 4.0 (CC BY-SA 4.0) : '
        'creativecommons.org/licenses/by-sa/4.0/deed.fr',
  ];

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
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Sources',
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Couleurs.blanc,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final texte in _paragraphes)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text(texte),
                              ),
                          ],
                        ),
                      ),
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
