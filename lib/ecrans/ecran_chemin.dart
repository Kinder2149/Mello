import 'package:flutter/widgets.dart';

import '../donnees/progression.dart';
import 'bouton.dart';
import 'couleurs.dart';
import 'decors_chemin.dart';

/// Le chemin des niveaux, le premier en bas. Il s'ouvre sur le niveau actuel.
class EcranChemin extends StatefulWidget {
  const EcranChemin({
    super.key,
    required this.progression,
    required this.numeros,
    required this.surNiveau,
  });

  final Progression progression;

  /// Les numéros des niveaux, dans l'ordre.
  final List<int> numeros;

  /// Lance un niveau ouvert ; se termine quand on en revient.
  final Future<void> Function(int numero) surNiveau;

  /// La hauteur d'une tranche du chemin : toutes égales, pour que le défilement
  /// reste fluide et que le niveau actuel se place d'un coup.
  static const tranche = 128.0;

  @override
  State<EcranChemin> createState() => _EcranCheminState();
}

class _EcranCheminState extends State<EcranChemin> {
  ScrollController? _defilement;

  /// Affiché après un appui sur un niveau fermé, effacé dès qu'on défile.
  String _message = '';

  @override
  void dispose() {
    _defilement?.dispose();
    super.dispose();
  }

  /// Le défilement qui met le niveau actuel au milieu d'une vue de [hauteur].
  double _milieu(double hauteur) {
    const t = EcranChemin.tranche;
    final rang = widget.numeros.indexOf(widget.progression.courant);
    final bout = widget.numeros.length * t - hauteur;
    return (rang * t + t / 2 - hauteur / 2).clamp(0, bout < 0 ? 0 : bout)
        .toDouble();
  }

  // Le niveau en cours a forcément été ouvert.
  bool _ouvert(int numero) =>
      numero == widget.progression.courant ||
      widget.progression.ouvert(numero);

  Future<void> _toucher(int numero) async {
    if (!_ouvert(numero)) {
      setState(() => _message =
          'Ce niveau s\'ouvrira après le niveau ${numero - 1}.');
      return;
    }
    setState(() => _message = '');
    await widget.surNiveau(numero);
    if (!mounted) return;
    // Le chemin se met à jour et se replace sur le niveau actuel.
    setState(() {});
    final defilement = _defilement!;
    defilement.jumpTo(_milieu(defilement.position.viewportDimension));
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.numeros.fold(
        0, (somme, n) => somme + (widget.progression.etoiles(n) ?? 0));
    return ColoredBox(
      color: Couleurs.vague,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 150,
                    height: 56,
                    child: Bouton(
                      key: const ValueKey('accueil'),
                      action: () => Navigator.of(context).pop(),
                      plein: false,
                      marge: 10,
                      child: const Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '‹ Accueil',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _Total(total),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, place) {
                  final defilement = _defilement ??= ScrollController(
                    initialScrollOffset: _milieu(place.maxHeight),
                  );
                  return Stack(
                    children: [
                      NotificationListener<ScrollStartNotification>(
                        onNotification: (_) {
                          if (_message.isNotEmpty) {
                            setState(() => _message = '');
                          }
                          return false;
                        },
                        child: ListView.builder(
                          controller: defilement,
                          reverse: true,
                          padding: EdgeInsets.zero,
                          itemExtent: EcranChemin.tranche,
                          itemCount: widget.numeros.length,
                          itemBuilder: _tranche,
                        ),
                      ),
                      if (_message.isNotEmpty)
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: IgnorePointer(child: _Bandeau(_message)),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tranche(BuildContext context, int rang) {
    final numero = widget.numeros[rang];
    final progression = widget.progression;
    return CustomPaint(
      painter: Tranche(rang, widget.numeros.length),
      child: LayoutBuilder(
        builder: (context, place) => Stack(
          children: [
            Positioned(
              left: abscisse(rang.toDouble(), place.maxWidth) - 60,
              width: 120,
              top: 0,
              bottom: 0,
              child: Niveau(
                numero: numero,
                etoiles: progression.etoiles(numero),
                passe: progression.passe(numero),
                actuel: numero == progression.courant,
                ouvert: _ouvert(numero),
                action: () => _toucher(numero),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un niveau sur le chemin : son numéro et son état. Tous les dix niveaux, un
/// cadre doré avec une petite image remplace le rond.
class Niveau extends StatelessWidget {
  const Niveau({
    super.key,
    required this.numero,
    required this.etoiles,
    required this.passe,
    required this.actuel,
    required this.ouvert,
    required this.action,
  });

  final int numero;

  /// Rien tant que le niveau n'est pas fini.
  final int? etoiles;
  final bool passe;
  final bool actuel;
  final bool ouvert;
  final VoidCallback action;

  bool get special => numero % 10 == 0;

  @override
  Widget build(BuildContext context) {
    final agrandi =
        (MediaQuery.textScalerOf(context).scale(20) / 20).clamp(1.0, 1.2);
    final cote = (actuel ? 76.0 : 64.0) * agrandi;
    final fini = etoiles != null;
    final fond = actuel
        ? Couleurs.soleil
        : !ouvert
            ? Couleurs.ferme
            : fini
                ? Couleurs.mer
                : passe
                    ? Couleurs.sable
                    : Couleurs.blanc;
    final encre = fond == Couleurs.mer ? Couleurs.blanc : Couleurs.encre;
    final etat = [
      if (actuel) 'niveau actuel',
      if (fini) '$etoiles étoiles sur 3' else if (passe) 'passé',
      if (!ouvert) 'fermé',
    ];
    return Semantics(
      button: true,
      label: ['Niveau $numero', if (special) 'spécial', ...etat].join(', '),
      excludeSemantics: true,
      onTap: action,
      child: Center(
        child: GestureDetector(
          key: ValueKey('niveau-$numero'),
          behavior: HitTestBehavior.opaque,
          onTap: action,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                key: ValueKey('rond-$numero'),
                width: special ? cote + 16 : cote,
                height: cote,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: fond,
                  shape: special ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: special ? BorderRadius.circular(14) : null,
                  border: Border.all(
                    width: special || actuel ? 5 : 3,
                    color: special
                        ? Couleurs.etoile
                        : actuel
                            ? Couleurs.blanc
                            : ouvert
                                ? Couleurs.mer
                                : Couleurs.gris,
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$numero',
                          style: TextStyle(
                            color: encre,
                            fontSize: actuel ? 30 : 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    if (special || !ouvert)
                      CustomPaint(
                        size: const Size(28, 14),
                        painter: special
                            ? _Image(encre)
                            : const _Cadenas() as CustomPainter,
                      ),
                  ],
                ),
              ),
              if (fini)
                _Etiquette(
                  child: CustomPaint(
                    key: ValueKey('etoiles-$numero-$etoiles'),
                    size: const Size(66, 20),
                    painter: _Etoiles(etoiles!),
                  ),
                )
              else if (passe)
                const _Etiquette(
                  child: Text(
                    'Passé',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontSize: 18,
                      height: 1.1,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La pastille claire sous un niveau.
class _Etiquette extends StatelessWidget {
  const _Etiquette({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Couleurs.blanc,
          borderRadius: BorderRadius.circular(12),
        ),
        child: child,
      );
}

class _Etoiles extends CustomPainter {
  const _Etoiles(this.note);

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
  bool shouldRepaint(_Etoiles ancien) => ancien.note != note;
}

/// La petite image d'un niveau spécial : deux collines et un soleil.
class _Image extends CustomPainter {
  const _Image(this.couleur);

  final Color couleur;

  @override
  void paint(Canvas canvas, Size size) {
    final encre = Paint()..color = couleur;
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, size.height)
          ..lineTo(size.width * 0.32, size.height * 0.2)
          ..lineTo(size.width * 0.52, size.height * 0.7)
          ..lineTo(size.width * 0.68, size.height * 0.4)
          ..lineTo(size.width, size.height)
          ..close(),
        encre,
      )
      ..drawCircle(Offset(size.width * 0.78, size.height * 0.2), 3, encre);
  }

  @override
  bool shouldRepaint(_Image ancien) => ancien.couleur != couleur;
}

class _Cadenas extends CustomPainter {
  const _Cadenas();

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    canvas
      ..drawArc(
        Rect.fromLTRB(x - 5, 0, x + 5, 12),
        3.14159,
        3.14159,
        false,
        Paint()
          ..color = Couleurs.gris
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      )
      ..drawRRect(
        RRect.fromLTRBR(x - 8, 6, x + 8, 15, const Radius.circular(3)),
        Paint()..color = Couleurs.gris,
      );
  }

  @override
  bool shouldRepaint(_Cadenas ancien) => false;
}

/// Le total des étoiles gagnées.
class _Total extends StatelessWidget {
  const _Total(this.total);

  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$total étoiles gagnées',
      excludeSemantics: true,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Couleurs.blanc,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          spacing: 8,
          children: [
            const CustomPaint(size: Size(26, 26), painter: _Une()),
            Text(
              '$total',
              key: const ValueKey('total'),
              textScaler:
                  MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _Une extends CustomPainter {
  const _Une();

  @override
  void paint(Canvas canvas, Size size) =>
      dessinerEtoile(canvas, size.center(Offset.zero), 13, Couleurs.etoile);

  @override
  bool shouldRepaint(_Une ancien) => false;
}

class _Bandeau extends StatelessWidget {
  const _Bandeau(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Couleurs.blanc,
          border: Border.all(color: Couleurs.mer, width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message,
          key: const ValueKey('message-chemin'),
          textAlign: TextAlign.center,
        ),
      );
}
