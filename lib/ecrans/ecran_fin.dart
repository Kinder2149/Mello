import 'package:flutter/widgets.dart';

import 'bouton.dart';
import 'couleurs.dart';

/// Affiché quand la grille est complète, avec ses mots à consulter.
class EcranFin extends StatelessWidget {
  const EcranFin({
    super.key,
    required this.numero,
    required this.mots,
    required this.surMot,
    this.surBonus,
  });

  final int numero;
  final List<({String cle, String libelle})> mots;
  final ValueChanged<String> surMot;

  /// Absent quand aucun mot bonus n'a été trouvé.
  final VoidCallback? surBonus;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          const Text(
            'Bravo !',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
          ),
          Text(
            'La grille $numero est terminée.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 26, color: Couleurs.encre),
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
