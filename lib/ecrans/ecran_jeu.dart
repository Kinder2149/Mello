import 'dart:math';

import 'package:flutter/widgets.dart';

import '../logique/partie.dart';
import 'ecran_fin.dart';
import 'roue.dart';
import 'vue_grille.dart';

/// Une grille à jouer : la grille, le mot en cours, la roue.
class EcranJeu extends StatefulWidget {
  const EcranJeu({super.key, required this.partie});

  final Partie partie;

  @override
  State<EcranJeu> createState() => _EcranJeuState();
}

class _EcranJeuState extends State<EcranJeu> {
  String _enCours = '';

  @override
  Widget build(BuildContext context) {
    final partie = widget.partie;
    if (partie.terminee) return EcranFin(numero: partie.grille.numero);
    return LayoutBuilder(
      builder: (context, place) => Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Expanded(
              child: VueGrille(grille: partie.grille, lettres: partie.lettres),
            ),
            SizedBox(
              height: 52,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _enCours.toUpperCase(),
                    key: const ValueKey('mot-en-cours'),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: max(224, min(360, place.maxHeight * 0.42)),
              child: Roue(
                lettres: partie.grille.roue,
                surChangement: (mot) => setState(() => _enCours = mot),
                surMot: (mot) => setState(() => partie.proposer(mot)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
