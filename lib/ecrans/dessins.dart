import 'dart:math';

import 'package:flutter/widgets.dart';

import 'couleurs.dart';

/// Une bande ondulée qui remplit tout ce qui est sous [haut].
void _onde(Canvas canvas, Size size, double haut, double creux, Color couleur) {
  final pas = size.width / 4;
  final chemin = Path()..moveTo(0, haut);
  for (var i = 0; i < 4; i++) {
    chemin.quadraticBezierTo(
      pas * (i + 0.5),
      haut + (i.isEven ? -creux : creux),
      pas * (i + 1),
      haut,
    );
  }
  chemin
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();
  canvas.drawPath(chemin, Paint()..color = couleur);
}

/// Le fond de tous les écrans, clair partout pour que l'encre reste lisible.
class Decor extends StatelessWidget {
  const Decor({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: const _Plage(), child: child);
}

class _Plage extends CustomPainter {
  const _Plage();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Couleurs.ciel, Couleurs.fond],
        ).createShader(Offset.zero & size),
    );
    _onde(canvas, size, size.height * 0.56, 8, Couleurs.vague);
    _onde(canvas, size, size.height * 0.88, 10, Couleurs.sable);
  }

  @override
  bool shouldRepaint(_Plage ancien) => false;
}

/// La petite image du jeu : soleil, voilier et vagues.
class Marine extends CustomPainter {
  const Marine();

  @override
  void paint(Canvas canvas, Size size) {
    final c = min(size.width, size.height);
    canvas
      ..save()
      ..translate((size.width - c) / 2, (size.height - c) / 2)
      ..clipPath(Path()..addOval(Rect.fromLTWH(0, 0, c, c)))
      ..drawRect(Rect.fromLTWH(0, 0, c, c), Paint()..color = Couleurs.ciel)
      ..drawCircle(
        Offset(c * 0.74, c * 0.26),
        c * 0.12,
        Paint()..color = Couleurs.soleil,
      );
    final voiles = Path()
      ..moveTo(c * 0.46, c * 0.14)
      ..lineTo(c * 0.46, c * 0.58)
      ..lineTo(c * 0.18, c * 0.58)
      ..close()
      ..moveTo(c * 0.50, c * 0.24)
      ..lineTo(c * 0.72, c * 0.58)
      ..lineTo(c * 0.50, c * 0.58)
      ..close();
    canvas.drawPath(voiles, Paint()..color = Couleurs.blanc);
    final coque = Path()
      ..moveTo(c * 0.16, c * 0.62)
      ..lineTo(c * 0.78, c * 0.62)
      ..lineTo(c * 0.66, c * 0.74)
      ..lineTo(c * 0.28, c * 0.74)
      ..close();
    canvas.drawPath(coque, Paint()..color = Couleurs.encre);
    _onde(canvas, Size(c, c), c * 0.72, c * 0.04, Couleurs.mer);
    _onde(canvas, Size(c, c), c * 0.88, c * 0.04, Couleurs.sable);
    canvas.restore();
  }

  @override
  bool shouldRepaint(Marine ancien) => false;
}
