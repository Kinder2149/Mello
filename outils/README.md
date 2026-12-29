# Outils : mots et définitions

Python 3.14, bibliothèque standard seulement, toujours avec `-I`, depuis la racine du projet.

## Sources (hors dépôt, `G:\DEV_RAPIDE\mots_du_large_sources`)

- `lexique\Lexique400.zip` : https://www.lexique.org/databases/Lexique400/Lexique400.zip, dont on extrait `Lexique4.tsv`
- `kaikki\raw-wiktextract-data.jsonl.gz` : https://kaikki.org/frwiktionary/raw-wiktextract-data.jsonl.gz (lu en flux, jamais décompressé sur disque)

Licence des deux : CC BY-SA 4.0, citation obligatoire.

## Commandes

```
set S=G:/DEV_RAPIDE/mots_du_large_sources
python -I outils/extraire.py %S%/kaikki/raw-wiktextract-data.jsonl.gz %S%/kaikki/extrait.jsonl.gz
python -I outils/construire.py %S%/lexique/Lexique4.tsv %S%/kaikki/extrait.jsonl.gz .
python -I outils/controle.py %S%/lexique/Lexique4.tsv %S%/kaikki/raw-wiktextract-data.jsonl.gz assets
python -I outils/test_controle.py
```

`extraire.py` n'est à relancer que si la source ou ses champs gardés changent. Ajouter un mot à `exclus.txt` demande de relancer `construire.py` puis `controle.py`.

## Choix des mots exigés

- Nom, adjectif ou verbe sous sa forme de base dans Lexique, 3 à 7 lettres sans accent.
- Fréquence du lemme d'au moins 1 par million et prévalence (part des personnes qui connaissent le mot) d'au moins 90 %. Sans prévalence mesurée : fréquence d'au moins 10.
  Sur échantillon, entre 0,5 et 4 par million avec 90 % de prévalence les mots restent familiers (oursin, colibri, mouette) ; le seuil de 1 en garde environ 4 700, de quoi varier 500 grilles.
- « Marqué grossier ou injurieux » : le premier sens d'une entrée l'est, ou au moins la moitié de ses sens. Un sens injurieux secondaire (vache, âne) ne suffit pas ; `exclus.txt` complète.

## Choix des définitions

- Natures de la plus fréquente à la moins fréquente (Lexique) ; une nature cinq fois plus rare que la principale est laissée.
- Sens vieillis, rares, argotiques, péjoratifs, injurieux ou régionaux : écartés. Sens de spécialité ou familiers : seulement s'ils ouvrent la page du Wiktionnaire, sont très traduits, ou faute de mieux.
- Le premier sens du Wiktionnaire passe devant, sauf s'il est bien moins attesté ; les suivants doivent l'être assez (traductions et exemples).
- Un mot qui n'a que des sens hors d'usage n'est pas exigé (il reste accepté).
- `corrections.tsv` remplace à la main quelques définitions, avec leur source.

## Mots crus

Retirés des mots acceptés quand tous leurs sens sont marqués grossiers ou injurieux, avec les formes qui ne renvoient qu'à eux. Un mot qui a aussi un sens ordinaire reste accepté.

## Format des fichiers de `assets/`

UTF-8, une entrée par ligne, champs séparés par une tabulation, lignes `#` d'en-tête à ignorer.
La `cle` est la forme de la roue : minuscules, sans accent, `œ` en `oe`, `æ` en `ae`.

| Fichier | Champs | Remarque |
|---|---|---|
| `mots_exiges.tsv` | `cle`, `mot`, fréquence par million | une ligne par écriture : `pecher` a deux lignes (pêcher, pécher) |
| `mots_acceptes.tsv` | `cle`, puis les écritures séparées par `,` | second champ absent si la seule écriture est la `cle` |
| `definitions.tsv` | `mot`, 1 à 3 définitions séparées par `\|` | couvre les mots exigés et les mots de base acceptés ; source : Wiktionnaire. Absent = pas de définition |
