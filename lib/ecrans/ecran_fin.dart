import 'package:flutter/widgets.dart';

import 'couleurs.dart';

/// Affiché quand la grille est complète.
class EcranFin extends StatelessWidget {
  const EcranFin({super.key, required this.numero});

  final int numero;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Bravo !',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'La grille $numero est terminée.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, color: Couleurs.encre),
            ),
          ],
        ),
      ),
    );
  }
}
