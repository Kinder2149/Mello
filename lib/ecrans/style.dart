import 'package:flutter/widgets.dart';

import 'bouton.dart';
import 'couleurs.dart';
import 'dessins.dart';

/// Les mesures communes à tous les écrans.
abstract final class Style {
  /// L'arrondi des blocs et des boutons.
  static const rayon = 16.0;

  /// Entre le bord de l'écran et un bloc, et entre deux blocs.
  static const marge = 12.0;

  /// L'intérieur d'un bloc.
  static const dedans = 14.0;

  /// Autour de la barre du haut, et entre les éléments d'un bloc.
  static const ecart = 8.0;

  /// La taille d'un titre.
  static const titre = 34.0;
}

/// Le bloc blanc où se pose un texte.
class Bloc extends StatelessWidget {
  const Bloc({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: Style.marge),
    padding: const EdgeInsets.all(Style.dedans),
    decoration: BoxDecoration(
      color: Couleurs.blanc,
      borderRadius: BorderRadius.circular(Style.rayon),
    ),
    child: child,
  );
}

/// Le bouton de retour, en haut à gauche.
class BoutonRetour extends StatelessWidget {
  const BoutonRetour(
    this.libelle, {
    super.key,
    required this.action,
    this.largeur = 150,
  });

  final String libelle;
  final VoidCallback action;
  final double largeur;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: largeur,
    height: 56,
    child: Bouton(
      action: action,
      plein: false,
      marge: Style.ecart,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '‹ $libelle',
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.4),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    ),
  );
}

/// Une page à lire : « Retour » en haut, le titre, puis des blocs.
class PageTexte extends StatelessWidget {
  const PageTexte({super.key, required this.blocs, this.titre});

  final String? titre;
  final List<Widget> blocs;

  @override
  Widget build(BuildContext context) {
    final titre = this.titre;
    return Decor(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(Style.ecart),
              child: Align(
                alignment: Alignment.centerLeft,
                child: BoutonRetour(
                  'Retour',
                  key: const ValueKey('retour'),
                  action: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            if (titre != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Style.marge,
                  0,
                  Style.marge,
                  Style.ecart,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    titre,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.4),
                    style: const TextStyle(
                      fontSize: Style.titre,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            Expanded(child: _Defilable(blocs)),
          ],
        ),
      ),
    );
  }
}

/// Des blocs qui défilent. Quand tout ne tient pas, « La suite » le dit sous
/// le texte, sans le cacher, et fait avancer d'un appui.
class _Defilable extends StatefulWidget {
  const _Defilable(this.blocs);

  final List<Widget> blocs;

  @override
  State<_Defilable> createState() => _DefilableState();
}

class _DefilableState extends State<_Defilable> {
  final _defilement = ScrollController();

  /// Vrai quand le texte dépasse l'écran.
  bool _depasse = false;

  /// Vrai tant qu'il reste du texte plus bas.
  bool _reste = false;

  @override
  void initState() {
    super.initState();
    _defilement.addListener(() => _mesurer(_defilement.position));
  }

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  void _mesurer(ScrollMetrics mesure) {
    final depasse = mesure.maxScrollExtent > 0.5;
    final reste = mesure.extentAfter > 0.5;
    if (depasse != _depasse || reste != _reste) {
      setState(() {
        _depasse = depasse;
        _reste = reste;
      });
    }
  }

  void _avancer() {
    final place = _defilement.position;
    _defilement.animateTo(
      (place.pixels + place.viewportDimension * 0.8).clamp(
        0,
        place.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: (avis) {
            _mesurer(avis.metrics);
            return false;
          },
          child: SingleChildScrollView(
            controller: _defilement,
            padding: const EdgeInsets.symmetric(horizontal: Style.marge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: widget.blocs,
            ),
          ),
        ),
      ),
      if (_depasse)
        // La place reste prise au bout : le texte ne saute pas.
        Visibility(
          visible: _reste,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Padding(
            padding: const EdgeInsets.all(Style.ecart),
            child: Center(
              child: SizedBox(
                width: 200,
                height: 56,
                child: Bouton(
                  key: const ValueKey('la-suite'),
                  action: _avancer,
                  plein: false,
                  marge: Style.ecart,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        spacing: Style.ecart,
                        children: [
                          Text(
                            'La suite',
                            textScaler: MediaQuery.textScalerOf(context)
                                .clamp(maxScaleFactor: 1.4),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const CustomPaint(
                            size: Size(22, 14),
                            painter: _Chevron(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _Chevron extends CustomPainter {
  const _Chevron();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(2, 2)
      ..lineTo(size.width / 2, size.height - 2)
      ..lineTo(size.width - 2, 2),
    Paint()
      ..color = Couleurs.mer
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4,
  );

  @override
  bool shouldRepaint(_Chevron ancien) => false;
}
