import 'package:flutter/widgets.dart';

import 'bouton.dart';
import 'couleurs.dart';
import 'dessins.dart';

/// Affiché quand la grille est complète, avec ses mots à consulter.
class EcranFin extends StatelessWidget {
  const EcranFin({
    super.key,
    required this.numero,
    required this.mots,
    required this.surMot,
    this.surBonus,
    required this.surSuite,
    this.derniere = false,
  });

  final int numero;
  final List<({String cle, String libelle})> mots;
  final ValueChanged<String> surMot;

  /// Absent quand aucun mot bonus n'a été trouvé.
  final VoidCallback? surBonus;

  final VoidCallback surSuite;

  /// Vrai sur la dernière grille : on félicite et on propose de recommencer.
  final bool derniere;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          SizedBox(
            height: derniere ? 180 : 100,
            child: const CustomPaint(painter: Marine()),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              derniere ? 'Félicitations !' : 'Bravo !',
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            derniere
                ? 'Vous avez terminé les $numero grilles.'
                : 'La grille $numero est terminée.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 26, color: Couleurs.encre),
          ),
          BoutonLarge(
            derniere ? 'Recommencer à la première' : 'Grille suivante',
            key: const ValueKey('suite'),
            action: surSuite,
          ),
          const Text(
            'Touchez un mot pour lire sa définition.',
            textAlign: TextAlign.center,
          ),
          for (final mot in mots)
            BoutonLarge(
              mot.libelle.toUpperCase(),
              key: ValueKey('mot-${mot.cle}'),
              action: () => surMot(mot.cle),
            ),
          if (surBonus != null)
            BoutonLarge(
              'Mots bonus',
              key: const ValueKey('fin-bonus'),
              action: surBonus!,
            ),
        ],
      ),
    );
  }
}
