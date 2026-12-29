import 'dart:math';

import 'package:flutter/widgets.dart';

import '../logique/grille.dart';
import 'couleurs.dart';

/// La grille croisée, à la plus grande taille qui tient dans la place donnée.
class VueGrille extends StatelessWidget {
  const VueGrille({
    super.key,
    required this.grille,
    required this.lettres,
    required this.surCase,
    this.choix = false,
    required this.lisible,
  });

  final Grille grille;
  final Map<Case, String> lettres;

  final ValueChanged<Case> surCase;

  /// Vrai quand on attend que la joueuse choisisse une case à découvrir.
  final bool choix;

  /// Les cases qui ouvrent une définition : un doigt tombé juste à côté
  /// les atteint quand même.
  final bool Function(Case) lisible;

  /// La case visée par un appui en [point], compté depuis le coin de la grille.
  void _viser(Offset point, double cote, Set<Case> cases) {
    final dessous = (
      colonne: (point.dx / cote).floor(),
      ligne: (point.dy / cote).floor(),
    );
    final dedans = cases.contains(dessous);
    if (dedans && (choix || lisible(dessous))) return surCase(dessous);
    if (choix) return;
    double ecart(Case c) =>
        (Offset((c.colonne + 0.5) * cote, (c.ligne + 0.5) * cote) - point)
            .distance;
    final proches = cases.where(lisible).toList()
      ..sort((a, b) => ecart(a).compareTo(ecart(b)));
    if (proches.isNotEmpty && ecart(proches.first) <= 28) {
      surCase(proches.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cases = {for (final mot in grille.mots) ...mot.cases};
    return LayoutBuilder(
      builder: (context, place) {
        final cote = min(
          48.0,
          min(
            place.maxWidth / grille.largeur,
            place.maxHeight / grille.hauteur,
          ),
        );
        final coin = Offset(
          (place.maxWidth - cote * grille.largeur) / 2,
          (place.maxHeight - cote * grille.hauteur) / 2,
        );
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (appui) => _viser(appui.localPosition - coin, cote, cases),
          child: Center(
            child: SizedBox(
              width: cote * grille.largeur,
              height: cote * grille.hauteur,
              child: Stack(
                children: [
                  for (final c in cases)
                    Positioned(
                      key: ValueKey('case-${c.colonne}-${c.ligne}'),
                      left: c.colonne * cote,
                      top: c.ligne * cote,
                      width: cote,
                      height: cote,
                      child: _Carreau(
                        lettre: lettres[c],
                        cote: cote,
                        aToucher: choix,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Carreau extends StatelessWidget {
  const _Carreau({
    required this.lettre,
    required this.cote,
    required this.aToucher,
  });

  final String? lettre;
  final double cote;

  /// Une case vide que l'on peut choisir de découvrir.
  final bool aToucher;

  @override
  Widget build(BuildContext context) {
    final pleine = lettre != null;
    return Container(
      margin: const EdgeInsets.all(1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: pleine
            ? Couleurs.mer
            : (aToucher ? Couleurs.aToucher : Couleurs.blanc),
        border: Border.all(color: Couleurs.mer, width: 1.5),
        borderRadius: BorderRadius.circular(cote * 0.15),
      ),
      child: pleine
          ? Text(
              lettre!.toUpperCase(),
              // La lettre suit la taille de la case, pas le réglage du texte.
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: Couleurs.blanc,
                fontSize: cote * 0.62,
                height: 1,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
    );
  }
}
