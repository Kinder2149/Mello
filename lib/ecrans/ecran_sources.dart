import 'package:flutter/widgets.dart';

import 'style.dart';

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
    return PageTexte(
      titre: 'Sources',
      blocs: [
        Bloc(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, texte) in _paragraphes.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : Style.marge),
                  child: Text(texte),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
