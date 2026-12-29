import 'package:flutter/widgets.dart';

import 'couleurs.dart';

/// Le bouton du jeu : plein (couleur de la mer) ou clair.
class Bouton extends StatelessWidget {
  const Bouton({
    super.key,
    required this.action,
    required this.child,
    this.plein = true,
    this.marge = 4,
  });

  final VoidCallback action;
  final Widget child;
  final bool plein;
  final double marge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: action,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: plein ? Couleurs.mer : Couleurs.blanc,
            border: Border.all(color: Couleurs.mer, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(padding: EdgeInsets.all(marge), child: child),
        ),
      ),
    );
  }
}

/// Un bouton sur toute la largeur, qui grandit avec le texte.
class BoutonLarge extends StatelessWidget {
  const BoutonLarge(this.libelle, {super.key, required this.action});

  final String libelle;
  final VoidCallback action;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56, minWidth: double.infinity),
      child: Bouton(
        action: action,
        marge: 10,
        child: Center(
          heightFactor: 1,
          child: Text(
            libelle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Couleurs.blanc,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
