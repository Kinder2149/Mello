import 'package:flutter/widgets.dart';

import 'donnees/donnees.dart';
import 'donnees/progression.dart';
import 'ecrans/couleurs.dart';
import 'ecrans/dessins.dart';
import 'ecrans/ecran_accueil.dart';
import 'ecrans/ecran_jeu.dart';
import 'ecrans/ecran_sources.dart';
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

/// Reprend la partie gardée, l'ouvre depuis l'accueil, enchaîne les grilles.
class _Jeu extends StatefulWidget {
  const _Jeu({required this.donnees});

  final Donnees donnees;

  @override
  State<_Jeu> createState() => _JeuState();
}

class _JeuState extends State<_Jeu> {
  Progression? _progression;
  Partie? _partie;
  bool _accueil = true;

  @override
  void initState() {
    super.initState();
    _reprendre();
  }

  Future<void> _reprendre() async {
    final progression = await Progression.lire(widget.donnees);
    if (!mounted) return;
    setState(() {
      _progression = progression;
      _partie = progression.ouvrir(progression.courant);
    });
  }

  /// La grille d'après ; après la dernière, la première.
  void _suivante() {
    final grilles = widget.donnees.grilles;
    final i = grilles.indexOf(_partie!.grille);
    final apres = grilles[(i + 1) % grilles.length];
    final partie = _progression!.suivante(apres.numero);
    setState(() => _partie = partie);
  }

  @override
  Widget build(BuildContext context) {
    final partie = _partie;
    if (partie == null) return const SizedBox.expand();
    if (_accueil) {
      return EcranAccueil(
        surJouer: () => setState(() => _accueil = false),
        surSources: () => ouvrirSources(context),
      );
    }
    return EcranJeu(
      partie: partie,
      dictionnaire: widget.donnees.dictionnaire,
      derniere: partie.grille == widget.donnees.grilles.last,
      surProgres: () => _progression!.noter(partie),
      surSuite: _suivante,
    );
  }
}
