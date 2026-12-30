import 'dart:math';

import 'package:flutter/widgets.dart';

import '../donnees/dictionnaire.dart';
import '../logique/grille.dart';
import '../logique/partie.dart';
import 'bouton.dart';
import 'couleurs.dart';
import 'decors_chemin.dart';
import 'ecran_definitions.dart';
import 'ecran_fin.dart';
import 'fond_photo.dart';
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
    required this.surPasser,
    required this.surRejouer,
    this.derniere = false,
    this.photo,
  });

  /// La photo d'un niveau spécial : en fond (posée par l'appelant), puis
  /// entière à la fin.
  final ImageProvider? photo;

  final Partie partie;
  final Dictionnaire dictionnaire;

  /// Appelé quand la partie a changé et doit être gardée.
  final VoidCallback surProgres;

  /// Demandé depuis l'écran de fin : la grille suivante.
  final VoidCallback surSuite;

  /// Demandé par « Passer » : le niveau suivant, sans étoile.
  final VoidCallback surPasser;

  /// Demandé depuis la fin : le même niveau, vide.
  final VoidCallback surRejouer;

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

  /// Vrai quand la photo entière a été vue : place à la fenêtre de fin.
  bool _photoVue = false;

  /// L'ordre des lettres affiché sur la roue.
  late String _roue = widget.partie.grille.roue;

  final Random _hasard = Random();

  @override
  void didUpdateWidget(EcranJeu ancien) {
    super.didUpdateWidget(ancien);
    if (ancien.partie != widget.partie) {
      _roue = widget.partie.grille.roue;
      _enCours = _message = '';
      _choixCase = _photoVue = false;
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
    final cles = _motsTrouves(c);
    if (cles.isNotEmpty) _definir(cles);
  }

  /// Les mots trouvés qui passent par cette case.
  List<String> _motsTrouves(Case c) => [
    for (final m in widget.partie.grille.mots)
      if (widget.partie.trouves.contains(m.cle) && m.cases.contains(c)) m.cle,
  ];

  void _definir(List<String> cles, {String? titre}) =>
      ouvrirDefinitions(context, widget.dictionnaire, cles, titre: titre);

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
    final photo = widget.photo;
    if (partie.terminee) {
      if (photo != null && !_photoVue) {
        return EcranPhoto(
          photo: photo,
          surContinuer: () => setState(() => _photoVue = true),
        );
      }
      return EcranFin(
        numero: partie.grille.numero,
        etoiles: partie.etoiles,
        derniere: widget.derniere,
        surSuite: widget.surSuite,
        surRejouer: widget.surRejouer,
        surCarte: () => Navigator.of(context).maybePop(),
        // Les mots de la grille, puis les mots bonus trouvés.
        surMots: () => _definir([
          for (final m in partie.grille.mots) m.cle,
          ...partie.bonus,
        ], titre: 'Mots et définitions'),
      );
    }
    final message = _choixCase ? 'Touchez une case.' : _message;
    return LayoutBuilder(
      builder: (context, place) {
        // Petit téléphone : chaque point gagné agrandit les cases.
        final serre = place.maxHeight < 600;
        return Padding(
          padding: EdgeInsets.fromLTRB(4, serre ? 0 : 4, 4, serre ? 2 : 4),
          child: Column(
            children: [
              _Entete(
                numero: partie.grille.numero,
                etoiles: partie.etoiles,
                surPhoto: photo != null,
              ),
              Expanded(
                child: VueGrille(
                  grille: partie.grille,
                  lettres: partie.lettres,
                  surCase: _toucher,
                  choix: _choixCase,
                  lisible: (c) => _motsTrouves(c).isNotEmpty,
                ),
              ),
              SizedBox(
                height: serre ? 32 : 40,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: message.isEmpty
                        ? DecoratedBox(
                            decoration: BoxDecoration(
                              color: _enCours.isEmpty ? null : Couleurs.mer,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Text(
                                _enCours.toUpperCase(),
                                key: const ValueKey('mot-en-cours'),
                                style: const TextStyle(
                                  color: Couleurs.blanc,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 3,
                                ),
                              ),
                            ),
                          )
                        : _Etiquette(
                            visible: photo != null,
                            child: Text(
                              message,
                              key: const ValueKey('message'),
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                  ),
                ),
              ),
              // Pour choisir une case, la roue s'efface : la grille prend sa
              // place et ses cases grandissent.
              if (!_choixCase)
                SizedBox(
                  height: serre
                      ? 186
                      : (place.maxHeight * 0.36).clamp(186, 340),
                  child: Row(
                    children: [
                      // Deux marges égales : la roue reste au milieu.
                      const SizedBox(width: 56),
                      Expanded(
                        child: Roue(
                          lettres: _roue,
                          surChangement: _changer,
                          surMot: _proposer,
                        ),
                      ),
                      SizedBox(
                        width: 56,
                        height: 72,
                        child: Bouton(
                          key: const ValueKey('voir-bonus'),
                          action: _voirBonus,
                          plein: false,
                          marge: 4,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Bonus\n${partie.bonus.length}',
                                key: const ValueKey('compteur-bonus'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 18,
                                  height: 1.3,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (!serre) const SizedBox(height: 4),
              SizedBox(
                height: serre ? 56 : 64,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 4,
                  children: [
                    if (!_choixCase) ...[
                      _Aide('melanger', 'Mélanger', _melanger, largeur: 5),
                      _Aide('une-lettre', 'Lettre', _uneLettre, payante: true),
                    ],
                    _Aide(
                      'une-case',
                      _choixCase ? 'Annuler' : 'Case',
                      _uneCase,
                      enfonce: _choixCase,
                      payante: !_choixCase,
                    ),
                    if (!_choixCase)
                      _Aide('passer', 'Passer', widget.surPasser, clair: true),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Le haut de l'écran : retour au chemin, numéro du niveau, étoiles restantes.
class _Entete extends StatelessWidget {
  const _Entete({
    required this.numero,
    required this.etoiles,
    required this.surPhoto,
  });

  final int numero;
  final int etoiles;
  final bool surPhoto;

  @override
  Widget build(BuildContext context) {
    final texte = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);
    return SizedBox(
      height: 56,
      child: Row(
        spacing: 6,
        children: [
          SizedBox(
            width: 96,
            height: 56,
            child: Bouton(
              key: const ValueKey('carte'),
              action: () => Navigator.of(context).maybePop(),
              plein: false,
              marge: 8,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '‹ Carte',
                    textScaler: texte,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _Etiquette(
                visible: surPhoto,
                child: Text(
                  'Niveau $numero',
                  textScaler: texte,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            label: '$etoiles étoiles sur 3',
            child: Container(
              width: 96,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Couleurs.blanc,
                borderRadius: BorderRadius.circular(20),
              ),
              child: CustomPaint(
                key: ValueKey('etoiles-restantes-$etoiles'),
                size: const Size(66, 20),
                painter: Etoiles(etoiles),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sur une photo, un texte posé sur le fond garde une pastille blanche.
class _Etiquette extends StatelessWidget {
  const _Etiquette({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) => visible
      ? DecoratedBox(
          decoration: BoxDecoration(
            color: Couleurs.blanc,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: child,
          ),
        )
      : child;
}

/// Un bouton du bas. Une aide payante annonce son coût : une étoile.
class _Aide extends StatelessWidget {
  const _Aide(
    this.nom,
    this.libelle,
    this.action, {
    this.enfonce = false,
    this.clair = false,
    this.payante = false,
    this.largeur = 4,
  });

  final String nom;
  final String libelle;
  final VoidCallback action;
  final bool enfonce;
  final bool clair;
  final bool payante;

  /// Part de la rangée : « Mélanger », plus long, en demande plus.
  final int largeur;

  @override
  Widget build(BuildContext context) {
    final encre = enfonce || clair ? Couleurs.encre : Couleurs.blanc;
    // Au-delà, le texte ne tiendrait plus dans le bouton.
    final texte = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final style = TextStyle(
      color: encre,
      fontSize: 18,
      height: 1.1,
      fontWeight: FontWeight.bold,
    );
    return Expanded(
      flex: largeur,
      child: Bouton(
        key: ValueKey('aide-$nom'),
        action: action,
        plein: !enfonce && !clair,
        marge: 2,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(libelle, textScaler: texte, style: style),
                  if (payante)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 3,
                      children: [
                        Text('−1', textScaler: texte, style: style),
                        // Dessinée : la police du téléphone peut manquer d'étoile.
                        const CustomPaint(size: Size(18, 18), painter: _Cout()),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Cout extends CustomPainter {
  const _Cout();

  @override
  void paint(Canvas canvas, Size size) =>
      dessinerEtoile(canvas, size.center(Offset.zero), 9, Couleurs.blanc);

  @override
  bool shouldRepaint(_Cout ancien) => false;
}
