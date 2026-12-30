import 'package:flutter/widgets.dart';

import 'bouton.dart';
import 'couleurs.dart';
import 'decors_chemin.dart';
import 'style.dart';

/// La petite fenêtre affichée quand la grille est complète.
class EcranFin extends StatelessWidget {
  const EcranFin({
    super.key,
    required this.numero,
    required this.etoiles,
    required this.surSuite,
    required this.surRejouer,
    required this.surCarte,
    required this.surMots,
    this.derniere = false,
  });

  final int numero;

  /// Les étoiles gagnées cette fois.
  final int etoiles;

  final VoidCallback surSuite;
  final VoidCallback surRejouer;
  final VoidCallback surCarte;
  final VoidCallback surMots;

  /// Vrai sur le dernier niveau : on félicite et on ramène au chemin.
  final bool derniere;

  @override
  Widget build(BuildContext context) {
    // Au-delà, la fenêtre ne tiendrait plus sur un petit téléphone.
    final texte = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.6);
    final rejouer = _Choix('rejouer', 'Rejouer', surRejouer);
    return CustomPaint(
      painter: const _Voile(),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Style.marge),
          child: Container(
            key: const ValueKey('fin'),
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(Style.dedans),
            decoration: BoxDecoration(
              color: Couleurs.blanc,
              borderRadius: BorderRadius.circular(Style.rayon),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Style.ecart,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    derniere ? 'Félicitations !' : 'Bravo !',
                    textScaler: texte,
                    style: const TextStyle(
                      fontSize: Style.titre,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  derniere
                      // Vrai aussi quand des niveaux ont été passés.
                      ? 'Vous voilà au bout du chemin\u00A0!'
                      : 'Niveau $numero terminé',
                  textAlign: TextAlign.center,
                  textScaler: texte,
                ),
                Semantics(
                  label: '$etoiles étoiles sur 3',
                  child: SizedBox(
                    height: 44,
                    child: FittedBox(
                      child: CustomPaint(
                        key: ValueKey('etoiles-gagnees-$etoiles'),
                        size: const Size(66, 22),
                        painter: Etoiles(etoiles),
                      ),
                    ),
                  ),
                ),
                if (etoiles < 3)
                  Text(
                    etoiles == 2
                        ? 'Sans aide, vous aurez la troisième.'
                        : 'Sans aide, vous aurez les trois.',
                    textAlign: TextAlign.center,
                    textScaler: texte.clamp(maxScaleFactor: 1.4),
                    style: const TextStyle(fontSize: 18, height: 1.2),
                  ),
                if (derniere) ...[
                  _Choix('fin-carte', 'Carte', surCarte, plein: true),
                  rejouer,
                ] else ...[
                  _Choix('suite', 'Niveau suivant', surSuite, plein: true),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(child: rejouer),
                      Expanded(child: _Choix('fin-carte', 'Carte', surCarte)),
                    ],
                  ),
                ],
                _Choix('fin-mots', 'Mots et définitions', surMots),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Un bouton de la fenêtre : son libellé rétrécit plutôt que d'être coupé.
class _Choix extends StatelessWidget {
  const _Choix(this.cle, this.libelle, this.action, {this.plein = false});

  final String cle;
  final String libelle;
  final VoidCallback action;
  final bool plein;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: Bouton(
      key: ValueKey(cle),
      action: action,
      plein: plein,
      marge: 6,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            libelle,
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.6),
            style: TextStyle(
              color: plein ? Couleurs.blanc : Couleurs.encre,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Le voile derrière la fenêtre. Il déborde pour couvrir aussi les bords de
/// l'écran que la zone de jeu laisse libres.
class _Voile extends CustomPainter {
  const _Voile();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    (Offset.zero & size).inflate(200),
    Paint()..color = Couleurs.voile,
  );

  @override
  bool shouldRepaint(_Voile ancien) => false;
}
