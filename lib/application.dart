import 'package:flutter/widgets.dart';

import 'donnees/donnees.dart';
import 'ecrans/couleurs.dart';
import 'ecrans/ecran_jeu.dart';
import 'logique/partie.dart';

class Application extends StatelessWidget {
  const Application({super.key, required this.donnees});

  final Future<Donnees> donnees;

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Mots du Large',
      color: Couleurs.mer,
      debugShowCheckedModeBanner: false,
      textStyle: const TextStyle(color: Couleurs.encre, fontSize: 20),
      pageRouteBuilder: <T>(RouteSettings reglages, WidgetBuilder page) =>
          PageRouteBuilder<T>(
        settings: reglages,
        pageBuilder: (context, _, _) => page(context),
      ),
      home: ColoredBox(
        color: Couleurs.fond,
        child: SafeArea(
          child: FutureBuilder<Donnees>(
            future: donnees,
            builder: (context, lecture) {
              final lues = lecture.data;
              if (lues == null) return const SizedBox.expand();
              // Enchaînement et reprise : étape 7.
              return _PremiereGrille(donnees: lues);
            },
          ),
        ),
      ),
    );
  }
}

class _PremiereGrille extends StatefulWidget {
  const _PremiereGrille({required this.donnees});

  final Donnees donnees;

  @override
  State<_PremiereGrille> createState() => _PremiereGrilleState();
}

class _PremiereGrilleState extends State<_PremiereGrille> {
  late final Partie _partie = Partie(
    widget.donnees.grilles.first,
    widget.donnees.ecritures,
    acceptes: widget.donnees.acceptes,
  );

  @override
  Widget build(BuildContext context) =>
      EcranJeu(partie: _partie, dictionnaire: widget.donnees.dictionnaire);
}
