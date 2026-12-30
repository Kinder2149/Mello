import 'package:flutter/widgets.dart';

import 'bouton.dart';
import 'couleurs.dart';
import 'dessins.dart';

/// Le fond d'un niveau : le bord de mer, ou la photo posée par-dessus. Une
/// photo illisible laisse voir le bord de mer.
class FondNiveau extends StatelessWidget {
  const FondNiveau({super.key, required this.photo, required this.child});

  final ImageProvider? photo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    if (photo == null) return Decor(child: child);
    return Decor(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            key: const ValueKey('photo-fond'),
            image: photo,
            fit: BoxFit.cover,
            // Un voile léger calme la photo derrière la grille.
            color: Couleurs.voilePhoto,
            colorBlendMode: BlendMode.srcATop,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          child,
        ],
      ),
    );
  }
}

/// La photo entière sur tout l'écran, avant la fenêtre de fin.
class EcranPhoto extends StatelessWidget {
  const EcranPhoto({super.key, required this.photo, required this.surContinuer});

  final ImageProvider photo;
  final VoidCallback surContinuer;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _Nuit(),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        spacing: 8,
        children: [
          Expanded(
            child: Image(
              key: const ValueKey('photo-entiere'),
              image: photo,
              // Entière : jamais coupée, quitte à laisser des bandes.
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
              semanticLabel: 'Photo de famille',
              errorBuilder: (_, _, _) => const SizedBox.expand(),
            ),
          ),
          BoutonLarge(
            'Continuer',
            key: const ValueKey('continuer'),
            action: surContinuer,
          ),
        ],
      ),
    ),
  );
}

/// Le fond sombre autour de la photo, jusqu'aux bords de l'écran.
class _Nuit extends CustomPainter {
  const _Nuit();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    (Offset.zero & size).inflate(200),
    Paint()..color = Couleurs.encre,
  );

  @override
  bool shouldRepaint(_Nuit ancien) => false;
}
