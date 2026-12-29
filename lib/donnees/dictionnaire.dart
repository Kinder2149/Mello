/// Ce qu'on montre pour une écriture : ses définitions et leur source.
class Fiche {
  const Fiche(this.ecriture, this.definitions, {this.ecrite = false});

  final String ecriture;

  /// Vide quand le mot n'a pas de définition.
  final List<String> definitions;

  /// Vrai quand le texte n'est pas celui du Wiktionnaire.
  final bool ecrite;

  String get source => ecrite
      ? 'Source : texte écrit pour Mots du Large, licence CC BY-SA 4.0'
      : 'Source : Wiktionnaire (fr.wiktionary.org), licence CC BY-SA 4.0';
}

class Dictionnaire {
  const Dictionnaire(this._exiges, this._autres, this._definitions);

  /// Forme sans accent vers les écritures des mots exigés.
  final Map<String, List<String>> _exiges;

  /// Toutes les écritures acceptées, quand elles diffèrent de la forme nue.
  final Map<String, List<String>> _autres;

  final Map<String, Fiche> _definitions;

  /// Tous les mots qui s'écrivent ainsi sans accent (pêche, péché), ceux des
  /// grilles d'abord. Sans aucune définition : une seule fiche vide.
  List<Fiche> fiches(String cle) {
    final acceptees = _autres[cle] ?? [cle];
    final ecritures = <String>{...?_exiges[cle], ...acceptees};
    final definies = [for (final e in ecritures) ?_definitions[e]];
    if (definies.isNotEmpty) return definies;
    return [Fiche(ecritures.join(', '), const [])];
  }
}
