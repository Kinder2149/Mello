/// Une case de la grille (0, 0 en haut à gauche).
typedef Case = ({int colonne, int ligne});

/// Un mot placé dans la grille, sous sa forme sans accent.
class MotPlace {
  const MotPlace(this.cle, this.colonne, this.ligne, {required this.horizontal});

  final String cle;
  final int colonne;
  final int ligne;
  final bool horizontal;

  List<Case> get cases => [
        for (var i = 0; i < cle.length; i++)
          (
            colonne: colonne + (horizontal ? i : 0),
            ligne: ligne + (horizontal ? 0 : i),
          ),
      ];
}

class Grille {
  const Grille({
    required this.numero,
    required this.niveau,
    required this.roue,
    required this.largeur,
    required this.hauteur,
    required this.mots,
  });

  final int numero;

  /// F (facile), M (moyenne) ou C (corsée).
  final String niveau;

  /// Lettres sans accent, dans l'ordre d'affichage.
  final String roue;
  final int largeur;
  final int hauteur;
  final List<MotPlace> mots;
}
