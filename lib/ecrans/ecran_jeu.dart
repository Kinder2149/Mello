import 'dart:math';

import 'package:flutter/widgets.dart';

import '../donnees/dictionnaire.dart';
import '../logique/grille.dart';
import '../logique/partie.dart';
import 'bouton.dart';
import 'couleurs.dart';
import 'ecran_definitions.dart';
import 'ecran_fin.dart';
import 'roue.dart';
import 'vue_grille.dart';

/// Une grille à jouer : la grille, le mot en cours, la roue.
class EcranJeu extends StatefulWidget {
  const EcranJeu({
    super.key,
    required this.partie,
    required this.dictionnaire,
    required this.surProgres,
    required this.surSuite,
    this.derniere = false,
  });

  final Partie partie;
  final Dictionnaire dictionnaire;

  /// Appelé quand la partie a changé et doit être gardée.
  final VoidCallback surProgres;

  /// Demandé depuis l'écran de fin : la grille suivante.
  final VoidCallback surSuite;

  /// Vrai sur la dernière grille du jeu.
  final bool derniere;

  @override
  State<EcranJeu> createState() => _EcranJeuState();
}

class _EcranJeuState extends State<EcranJeu> {
  String _enCours = '';

  /// Réponse au dernier mot, effacée dès que le doigt reprend la roue.
  String _message = '';

  /// Vrai après « Une case », tant qu'aucune case n'a été touchée.
  bool _choixCase = false;

  /// L'ordre des lettres affiché sur la roue.
  late String _roue = widget.partie.grille.roue;

  final Random _hasard = Random();

  @override
  void didUpdateWidget(EcranJeu ancien) {
    super.didUpdateWidget(ancien);
    if (ancien.partie != widget.partie) {
      _roue = widget.partie.grille.roue;
      _enCours = _message = '';
      _choixCase = false;
    }
  }

  void _melanger() => setState(() {
        final lettres = _roue.split('');
        // Un mélange qui redonne le même ordre ne se verrait pas.
        if (lettres.toSet().length > 1) {
          do {
            lettres.shuffle(_hasard);
          } while (lettres.join() == _roue);
        }
        _roue = lettres.join();
        _enCours = _message = '';
        _choixCase = false;
      });

  void _uneLettre() => setState(() {
        widget.partie.revelerAuHasard(_hasard);
        widget.surProgres();
        _message = '';
        _choixCase = false;
      });

  /// Demande une case, ou annule la demande.
  void _uneCase() => setState(() {
        _choixCase = !_choixCase;
        _message = '';
      });

  /// Après « Une case », découvre la case ; sinon ouvre la définition des mots
  /// trouvés qui passent par elle (deux à un croisement).
  void _toucher(Case c) {
    if (_choixCase) {
      setState(() {
        if (widget.partie.reveler(c)) {
          _choixCase = false;
          widget.surProgres();
        }
      });
      return;
    }
    final cles = [
      for (final m in widget.partie.grille.mots)
        if (widget.partie.trouves.contains(m.cle) && m.cases.contains(c)) m.cle,
    ];
    if (cles.isNotEmpty) _definir(cles);
  }

  void _definir(List<String> cles, {String? titre}) => ouvrirDefinitions(
        context,
        widget.dictionnaire,
        cles,
        titre: titre,
      );

  void _voirBonus() =>
      _definir(widget.partie.bonus.toList(), titre: 'Mots bonus');

  void _changer(String mot) => setState(() {
        _enCours = mot;
        if (mot.isNotEmpty) {
          _message = '';
          _choixCase = false;
        }
      });

  void _proposer(String mot) => setState(() {
        _message = switch (widget.partie.proposer(mot)) {
          Resultat.trouve => '',
          Resultat.dejaTrouve => 'Ce mot est déjà dans la grille.',
          Resultat.bonus => 'Bravo, un mot bonus !',
          Resultat.dejaBonus => 'Ce mot bonus est déjà compté.',
          Resultat.inconnu => 'Je ne connais pas ce mot.',
        };
        widget.surProgres();
      });

  @override
  Widget build(BuildContext context) {
    final partie = widget.partie;
    if (partie.terminee) {
      return EcranFin(
        numero: partie.grille.numero,
        mots: [
          for (final m in partie.grille.mots)
            (cle: m.cle, libelle: partie.ecritures[m.cle]!.join(', ')),
        ],
        surMot: (cle) => _definir([cle]),
        surBonus: partie.bonus.isEmpty ? null : _voirBonus,
        derniere: widget.derniere,
        surSuite: widget.surSuite,
      );
    }
    final message = _choixCase ? 'Touchez une case.' : _message;
    return LayoutBuilder(
      builder: (context, place) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          children: [
            Expanded(
              child: VueGrille(
                grille: partie.grille,
                lettres: partie.lettres,
                surCase: _toucher,
                choix: _choixCase,
              ),
            ),
            SizedBox(
              height: 44,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: message.isEmpty
                      ? Text(
                          _enCours.toUpperCase(),
                          key: const ValueKey('mot-en-cours'),
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                          ),
                        )
                      : Text(
                          message,
                          key: const ValueKey('message'),
                          style: const TextStyle(fontSize: 24),
                        ),
                ),
              ),
            ),
            SizedBox(
              height: max(224, min(360, place.maxHeight * 0.42)),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Roue(
                      lettres: _roue,
                      surChangement: _changer,
                      surMot: _proposer,
                    ),
                  ),
                  // Le compteur occupe un coin que le rond laisse libre.
                  Positioned(
                    left: 0,
                    top: 0,
                    width: 56,
                    height: 56,
                    child: Bouton(
                      key: const ValueKey('voir-bonus'),
                      action: _voirBonus,
                      plein: false,
                      marge: 2,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Bonus\n${partie.bonus.length}',
                          key: const ValueKey('compteur-bonus'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18, height: 1.1),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 56,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  _Aide('melanger', 'Mélanger', _melanger),
                  _Aide('une-lettre', 'Une lettre', _uneLettre),
                  _Aide(
                    'une-case',
                    _choixCase ? 'Annuler' : 'Une case',
                    _uneCase,
                    enfonce: _choixCase,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Le bouton d'une aide, gratuite et sans limite.
class _Aide extends StatelessWidget {
  const _Aide(this.nom, this.libelle, this.action, {this.enfonce = false});

  final String nom;
  final String libelle;
  final VoidCallback action;
  final bool enfonce;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Bouton(
        key: ValueKey('aide-$nom'),
        action: action,
        plein: !enfonce,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            libelle,
            style: TextStyle(
              color: enfonce ? Couleurs.encre : Couleurs.blanc,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
