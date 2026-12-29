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

  /// Réponse au dernier mot, effacée dès que le doigt reprend la roue.
  String _message = '';

  void _changer(String mot) => setState(() {
        _enCours = mot;
        if (mot.isNotEmpty) _message = '';
      });

  void _proposer(String mot) => setState(() {
        _message = switch (widget.partie.proposer(mot)) {
          Resultat.trouve => '',
          Resultat.dejaTrouve => 'Ce mot est déjà dans la grille.',
          Resultat.bonus => 'Bravo, un mot bonus !',
          Resultat.dejaBonus => 'Ce mot bonus est déjà compté.',
          Resultat.inconnu => 'Je ne connais pas ce mot.',
        };
      });

  @override
  Widget build(BuildContext context) {
    final partie = widget.partie;
    if (partie.terminee) return EcranFin(numero: partie.grille.numero);
    return LayoutBuilder(
      builder: (context, place) => Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            SizedBox(
              height: 30,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Mots bonus : ${partie.bonus.length}',
                    key: const ValueKey('compteur-bonus'),
                  ),
                ),
              ),
            ),
            Expanded(
              child: VueGrille(grille: partie.grille, lettres: partie.lettres),
            ),
            SizedBox(
              height: 52,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _message.isEmpty
                      ? Text(
                          _enCours.toUpperCase(),
                          key: const ValueKey('mot-en-cours'),
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                          ),
                        )
                      : Text(
                          _message,
                          key: const ValueKey('message'),
                          style: const TextStyle(fontSize: 24),
                        ),
                ),
              ),
            ),
            SizedBox(
              height: max(224, min(360, place.maxHeight * 0.42)),
              child: Roue(
                lettres: partie.grille.roue,
                surChangement: _changer,
                surMot: _proposer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
