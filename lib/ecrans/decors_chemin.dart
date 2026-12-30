import 'dart:math';

import 'package:flutter/widgets.dart';

import 'couleurs.dart';

/// Une étoile à cinq branches, pleine ou seulement dessinée.
void dessinerEtoile(Canvas canvas, Offset centre, double rayon, Color couleur,
    {bool pleine = true}) {
  final trace = Path();
  for (var i = 0; i < 10; i++) {
    final angle = -pi / 2 + i * pi / 5;
    final point = centre + Offset.fromDirection(angle, i.isEven ? rayon : rayon / 2);
    i == 0 ? trace.moveTo(point.dx, point.dy) : trace.lineTo(point.dx, point.dy);
  }
  trace.close();
  canvas.drawPath(
    trace,
    Paint()
      ..color = couleur
      ..style = pleine ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = 1.5,
  );
}

/// La place du chemin en travers de l'écran, au niveau [t] (compté depuis 0).
double abscisse(double t, double largeur) =>
    largeur / 2 + max(0, largeur / 2 - 72) * sin(t * 1.15);

/// La tranche du chemin d'un niveau : la mer, le sentier et un décor du côté
/// que le sentier laisse libre.
class Tranche extends CustomPainter {
  const Tranche(this.rang, this.nombre);

  final int rang;
  final int nombre;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    _decor(canvas, size);

    Offset point(double t) => Offset(
          abscisse(t, size.width),
          size.height / 2 - (t - rang) * size.height,
        );
    const pas = 16;
    // Le sentier commence au premier niveau et s'arrête au dernier.
    final debut = rang == 0 ? pas ~/ 2 : 0;
    final fin = rang == nombre - 1 ? pas ~/ 2 : pas;
    final points = [
      for (var i = debut; i <= fin; i++) point(rang - 0.5 + i / pas),
    ];
    // Le fond blanc déborde un peu sur les tranches voisines, puis il est
    // coupé net : le raccord ne se voit pas.
    final sentier = Path()
      ..addPolygon([
        for (var i = rang == 0 ? debut : -1;
            i <= (rang == nombre - 1 ? fin : pas + 1);
            i++)
          point(rang - 0.5 + i / pas),
      ], false);
    canvas.drawPath(
      sentier,
      Paint()
        ..color = Couleurs.blanc
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 16,
    );
    final trait = Paint()
      ..color = Couleurs.mer
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;
    for (var i = 0; i + 1 < points.length; i += 2) {
      canvas.drawLine(
          points[i], Offset.lerp(points[i], points[i + 1], 0.5)!, trait);
    }
  }

  void _decor(Canvas canvas, Size size) {
    final aGauche = abscisse(rang.toDouble(), size.width) > size.width / 2;
    final sorte = rang % 7;
    // Une plage sous les décors qui ont les pieds au sec.
    final aSec = sorte == 0 || sorte == 2 || sorte == 3 || sorte == 5;
    if (aSec) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(aGauche ? 0 : size.width, size.height * 0.56),
          width: 190,
          height: size.height * 0.84,
        ),
        Paint()..color = Couleurs.sable,
      );
    }
    canvas
      ..save()
      ..translate(aGauche ? 40 : size.width - 40, size.height / 2);
    final plein = Paint();
    final ligne = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5;
    Path forme(List<Offset> points) => Path()..addPolygon(points, true);
    switch (sorte) {
      case 0: // palmier
        canvas.drawLine(const Offset(0, 34), const Offset(3, -12),
            ligne..color = Couleurs.etoile);
        ligne.color = Couleurs.feuille;
        for (final (dx, dy) in [
          (-28.0, -6.0),
          (30.0, -6.0),
          (-20.0, -30.0),
          (24.0, -30.0),
        ]) {
          canvas.drawPath(
            Path()
              ..moveTo(3, -12)
              ..quadraticBezierTo(3 + dx / 2, -12 + dy - 8, 3 + dx, -12 + dy / 2),
            ligne,
          );
        }
      case 1: // voilier
        canvas.drawPath(
          forme(const [
            Offset(-24, 12),
            Offset(24, 12),
            Offset(14, 26),
            Offset(-14, 26),
          ]),
          plein..color = Couleurs.etoile,
        );
        plein.color = Couleurs.blanc;
        canvas.drawPath(
            forme(const [Offset(-2, -32), Offset(-2, 7), Offset(-22, 7)]), plein);
        canvas.drawPath(
            forme(const [Offset(3, -22), Offset(3, 7), Offset(18, 7)]), plein);
      case 2: // phare
        canvas.drawPath(
          forme(const [
            Offset(-9, -18),
            Offset(9, -18),
            Offset(13, 32),
            Offset(-13, 32),
          ]),
          plein..color = Couleurs.blanc,
        );
        plein.color = Couleurs.corail;
        canvas
          ..drawRect(const Rect.fromLTRB(-11, 0, 11, 12), plein)
          ..drawPath(
              forme(const [Offset(-12, -30), Offset(0, -42), Offset(12, -30)]),
              plein)
          ..drawRect(const Rect.fromLTRB(-8, -30, 8, -18),
              plein..color = Couleurs.soleil);
      case 3: // étoile de mer
        dessinerEtoile(canvas, const Offset(0, 8), 22, Couleurs.corail);
      case 4: // poisson
        plein.color = Couleurs.mer;
        canvas
          ..drawOval(const Rect.fromLTRB(-20, -10, 14, 12), plein)
          ..drawPath(
              forme(const [Offset(10, 1), Offset(26, -11), Offset(26, 13)]),
              plein)
          ..drawCircle(
              const Offset(-11, -2), 3, plein..color = Couleurs.blanc);
      case 5: // coquillage
        const bas = Offset(0, 22);
        final coque = Path()
          ..moveTo(bas.dx, bas.dy)
          ..lineTo(-24, 0)
          ..quadraticBezierTo(0, -32, 24, 0)
          ..close();
        canvas.drawPath(coque, plein..color = Couleurs.blanc);
        ligne
          ..color = Couleurs.corail
          ..strokeWidth = 2;
        canvas.drawPath(coque, ligne);
        for (final x in [-12.0, 0.0, 12.0]) {
          canvas.drawLine(bas, Offset(x, -10), ligne);
        }
      default: // vaguelettes
        ligne
          ..color = Couleurs.blanc
          ..strokeWidth = 3;
        for (final (x, y) in [(-22.0, -8.0), (-4.0, 12.0)]) {
          canvas.drawPath(
            Path()
              ..moveTo(x, y)
              ..relativeQuadraticBezierTo(7, -9, 14, 0)
              ..relativeQuadraticBezierTo(7, -9, 14, 0),
            ligne,
          );
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(Tranche ancien) =>
      ancien.rang != rang || ancien.nombre != nombre;
}

/// Une note sur trois étoiles, dans une place de 66 sur 20.
class Etoiles extends CustomPainter {
  const Etoiles(this.note);

  final int note;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 3; i++) {
      dessinerEtoile(canvas, Offset(11.0 + 22 * i, size.height / 2 + 1), 10,
          Couleurs.etoile,
          pleine: i < note);
    }
  }

  @override
  bool shouldRepaint(Etoiles ancien) => ancien.note != note;
}
