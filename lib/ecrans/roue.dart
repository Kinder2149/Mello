import 'dart:math';

import 'package:flutter/widgets.dart';

import 'couleurs.dart';

/// La roue de lettres : on glisse le doigt d'une lettre à l'autre.
class Roue extends StatefulWidget {
  const Roue({
    super.key,
    required this.lettres,
    required this.surChangement,
    required this.surMot,
  });

  final String lettres;

  /// Appelé à chaque lettre ajoutée ou retirée, avec le mot en cours.
  final ValueChanged<String> surChangement;

  /// Appelé quand le doigt se lève.
  final ValueChanged<String> surMot;

  @override
  State<Roue> createState() => _RoueState();
}

class _RoueState extends State<Roue> {
  /// Positions des lettres choisies, dans l'ordre.
  final List<int> _choisies = [];
  int? _pointeur;
  Offset? _doigt;

  String get _mot => [for (final i in _choisies) widget.lettres[i]].join();

  @override
  void didUpdateWidget(Roue ancienne) {
    super.didUpdateWidget(ancienne);
    // Lettres mélangées pendant un glissé : le mot commencé est abandonné.
    if (ancienne.lettres != widget.lettres) {
      _choisies.clear();
      _pointeur = null;
      _doigt = null;
    }
  }

  void _passer(Offset point, List<Offset> centres, double rayon) {
    for (var i = 0; i < centres.length; i++) {
      if ((point - centres[i]).distance > rayon) continue;
      if (!_choisies.contains(i)) {
        _choisies.add(i);
        widget.surChangement(_mot);
      } else if (_choisies.length > 1 && _choisies[_choisies.length - 2] == i) {
        // Revenir sur la lettre précédente efface la dernière.
        _choisies.removeLast();
        widget.surChangement(_mot);
      }
    }
  }

  void _finir({required bool valider}) {
    final mot = _mot;
    setState(() {
      _choisies.clear();
      _pointeur = null;
      _doigt = null;
    });
    widget.surChangement('');
    if (valider && mot.length > 1) widget.surMot(mot);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, place) {
        final taille = min(place.maxWidth, place.maxHeight);
        final diametre = (taille * 0.24).clamp(56.0, 76.0);
        final distance = (taille - diametre) / 2;
        final centres = [
          for (var i = 0; i < widget.lettres.length; i++)
            Offset(taille / 2, taille / 2) +
                Offset.fromDirection(
                  -pi / 2 + 2 * pi * i / widget.lettres.length,
                  distance,
                ),
        ];
        return Center(
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) {
              if (_pointeur != null) return;
              setState(() {
                _pointeur = e.pointer;
                _doigt = e.localPosition;
                _passer(e.localPosition, centres, diametre / 2);
              });
            },
            onPointerMove: (e) {
              if (e.pointer != _pointeur) return;
              setState(() {
                _doigt = e.localPosition;
                _passer(e.localPosition, centres, diametre / 2);
              });
            },
            onPointerUp: (e) {
              if (e.pointer == _pointeur) _finir(valider: true);
            },
            onPointerCancel: (e) {
              if (e.pointer == _pointeur) _finir(valider: false);
            },
            child: SizedBox.square(
              dimension: taille,
              child: CustomPaint(
                painter: const _Galet(),
                child: CustomPaint(
                  painter: _Trait([
                    for (final i in _choisies) centres[i],
                  ], _choisies.isEmpty ? null : _doigt),
                  child: Stack(
                    children: [
                      for (var i = 0; i < centres.length; i++)
                        Positioned.fromRect(
                          key: ValueKey('roue-$i'),
                          rect: Rect.fromCircle(
                            center: centres[i],
                            radius: diametre / 2,
                          ),
                          child: _Jeton(
                            lettre: widget.lettres[i],
                            choisie: _choisies.contains(i),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Le disque blanc sous les lettres.
class _Galet extends CustomPainter {
  const _Galet();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
    size.center(Offset.zero),
    size.shortestSide / 2,
    Paint()..color = Couleurs.blanc,
  );

  @override
  bool shouldRepaint(_Galet ancien) => false;
}

class _Jeton extends StatelessWidget {
  const _Jeton({required this.lettre, required this.choisie});

  final String lettre;
  final bool choisie;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: choisie ? Couleurs.soleil : Couleurs.blanc,
        border: Border.all(color: Couleurs.mer, width: choisie ? 3 : 1),
      ),
      child: Center(
        child: Text(
          lettre.toUpperCase(),
          // Déjà très grande : l'agrandir la ferait sortir de son rond.
          textScaler: TextScaler.noScaling,
          style: const TextStyle(
            color: Couleurs.encre,
            fontSize: 36,
            height: 1,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _Trait extends CustomPainter {
  const _Trait(this.points, this.doigt);

  final List<Offset> points;
  final Offset? doigt;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final chemin = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in [...points.skip(1), ?doigt]) {
      chemin.lineTo(p.dx, p.dy);
    }
    // Jaune bordé de bleu : il se voit sur le disque blanc.
    for (final (couleur, largeur) in [
      (Couleurs.mer, 13.0),
      (Couleurs.soleil, 9.0),
    ]) {
      canvas.drawPath(
        chemin,
        Paint()
          ..color = couleur
          ..style = PaintingStyle.stroke
          ..strokeWidth = largeur
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_Trait ancien) => true;
}
