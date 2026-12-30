import 'package:flutter/widgets.dart';

import 'donnees/donnees.dart';
import 'donnees/photos.dart';
import 'donnees/progression.dart';
import 'ecrans/couleurs.dart';
import 'ecrans/dessins.dart';
import 'ecrans/ecran_accueil.dart';
import 'ecrans/ecran_chemin.dart';
import 'ecrans/ecran_jeu.dart';
import 'ecrans/ecran_sources.dart';
import 'ecrans/fond_photo.dart';
import 'logique/partie.dart';

class Application extends StatelessWidget {
  const Application({super.key, required this.donnees});

  final Future<Donnees> donnees;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Mello',
      color: Couleurs.mer,
      debugShowCheckedModeBanner: false,
      textStyle: const TextStyle(
        color: Couleurs.encre,
        fontSize: 20,
        fontFamily: 'Roboto',
      ),
      pageRouteBuilder: <T>(RouteSettings reglages, WidgetBuilder page) =>
          PageRouteBuilder<T>(
            settings: reglages,
            pageBuilder: (context, _, _) => page(context),
          ),
      home: Decor(
        child: SafeArea(
          child: FutureBuilder<Donnees>(
            future: donnees,
            builder: (context, lecture) {
              final lues = lecture.data;
              if (lues == null) return const SizedBox.expand();
              return _Jeu(donnees: lues);
            },
          ),
        ),
      ),
    );
  }
}

/// L'accueil ; « Jouer » mène au chemin, le chemin aux niveaux. Le retour
/// d'Android remonte d'un cran à chaque fois.
class _Jeu extends StatefulWidget {
  const _Jeu({required this.donnees});

  final Donnees donnees;

  @override
  State<_Jeu> createState() => _JeuState();
}

class _JeuState extends State<_Jeu> {
  Progression? _progression;

  @override
  void initState() {
    super.initState();
    _reprendre();
  }

  Future<void> _reprendre() async {
    final progression = await Progression.lire(widget.donnees);
    if (mounted) setState(() => _progression = progression);
  }

  Future<void> _ouvrirChemin() => Navigator.of(context).push(
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) => EcranChemin(
            progression: _progression!,
            numeros: [for (final g in widget.donnees.grilles) g.numero],
            surNiveau: (numero) => _ouvrirNiveau(context, numero),
          ),
        ),
      );

  Future<void> _ouvrirNiveau(BuildContext context, int numero) =>
      Navigator.of(context).push(
        PageRouteBuilder<void>(
          pageBuilder: (context, _, _) => _Niveau(
            donnees: widget.donnees,
            progression: _progression!,
            numero: numero,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (_progression == null) return const SizedBox.expand();
    return EcranAccueil(
      surJouer: _ouvrirChemin,
      surSources: () => ouvrirSources(context),
    );
  }
}

/// Un niveau lancé depuis le chemin, puis les grilles qui s'enchaînent.
class _Niveau extends StatefulWidget {
  const _Niveau({
    required this.donnees,
    required this.progression,
    required this.numero,
  });

  final Donnees donnees;
  final Progression progression;
  final int numero;

  @override
  State<_Niveau> createState() => _NiveauState();
}

class _NiveauState extends State<_Niveau> {
  /// Commencé, le niveau se reprend ; déjà fini, il repart vide.
  late Partie _partie = widget.progression.suivante(widget.numero);

  /// La grille d'après ; la dernière n'en a pas.
  void _suivante() {
    final grilles = widget.donnees.grilles;
    final i = grilles.indexOf(_partie.grille);
    final apres = grilles[i + 1];
    setState(() => _partie = widget.progression.suivante(apres.numero));
  }

  /// Le même niveau, vide ; le meilleur score est gardé.
  void _rejouer() => setState(
    () => _partie = widget.progression.rejouer(_partie.grille.numero),
  );

  /// Passer ouvre le niveau d'après ; après le dernier, retour au chemin.
  void _passer() {
    widget.progression.passer(_partie);
    if (_partie.grille == widget.donnees.grilles.last) {
      Navigator.of(context).pop();
    } else {
      _suivante();
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = photoDuNiveau(_partie.grille.numero, widget.donnees.photos);
    return FondNiveau(
      photo: photo,
      child: SafeArea(
        child: EcranJeu(
          partie: _partie,
          dictionnaire: widget.donnees.dictionnaire,
          photo: photo,
          derniere: _partie.grille == widget.donnees.grilles.last,
          surProgres: () => widget.progression.noter(_partie),
          surSuite: _suivante,
          surPasser: _passer,
          surRejouer: _rejouer,
        ),
      ),
    );
  }
}
