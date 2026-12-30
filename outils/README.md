# Outils : mots, définitions et grilles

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
python -I outils/grilles.py .
python -I outils/controle_grilles.py assets
python -I outils/test_grilles.py
python -I outils/bonus.py %S%/lexique/Lexique4.tsv %S%/kaikki/extrait.jsonl.gz %S%/kaikki/raw-wiktextract-data.jsonl.gz .
python -I outils/controle_bonus.py assets
```

`extraire.py` n'est à relancer que si la source ou ses champs gardés changent. 
## Retirer un mot ou corriger une définition

Ajouter le mot (avec ses accents) dans `exclus.txt`, ou sa définition dans `corrections.tsv`, puis une seule commande refait listes, grilles, pages de relecture et contrôles :

```
python -I outils/refabriquer.py G:/DEV_RAPIDE/mots_du_large_sources
```

Retirer un mot refabrique toutes les grilles : celles déjà relues changent. Corriger une définition ne les change pas.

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
- `corrections.tsv` remplace à la main quelques définitions, avec leur source ; `écrit` en troisième champ quand le texte n'est pas celui du Wiktionnaire.

## Mots bonus

- `bonus.py` complète `definitions.tsv` après sa ligne repère, pour les seuls mots que les roues permettent ; `grilles.tsv` n'est que lu. Page de relecture : `docs/bonus.html`.
- Une forme (Lexique, sinon Wiktionnaire) s'écrit `mot<tabulation>>base` (`>!base` : à montrer avant son sens propre) ; 2 bases au plus.
- Sens vieillis, rares ou régionaux admis faute de mieux, jamais péjoratifs ni injurieux. Sans rien : « mot rare ». Contrôle : au plus 5 %.
- Dans `corrections.tsv`, `-` retire la définition d'un mot.

## Mots crus

Retirés des mots acceptés quand tous leurs sens sont marqués grossiers ou injurieux, avec les formes qui ne renvoient qu'à eux. Un mot qui a aussi un sens ordinaire reste accepté.

## Format des fichiers de `assets/`

UTF-8, une entrée par ligne, champs séparés par une tabulation, lignes `#` d'en-tête à ignorer.
La `cle` est la forme de la roue : minuscules, sans accent, `œ` en `oe`, `æ` en `ae`.

| Fichier | Champs | Remarque |
|---|---|---|
| `mots_exiges.tsv` | `cle`, `mot`, fréquence par million | une ligne par écriture : `pecher` a deux lignes (pêcher, pécher) |
| `mots_acceptes.tsv` | `cle`, puis les écritures séparées par `,` | second champ absent si la seule écriture est la `cle` |
| `definitions.tsv` | `mot`, 1 à 3 définitions séparées par `\|`, `écrit` éventuel | couvre les mots exigés et les mots de base acceptés ; source : Wiktionnaire. Absent = pas de définition |

## Grilles

500 grilles, graine fixe : mêmes listes, mêmes grilles.

| Niveau | Roue | Mots dans la grille |
|---|---|---|
| `F` facile | 5 lettres | 5 à 7 |
| `M` moyenne | 6 lettres | 7 à 10 |
| `C` corsée | 7 lettres | 9 à 12 |

- Série de 10 : `FMMCMFMCMM`. Taille au plus 9 cases de large sur 10 de haut (cases assez grandes sur un téléphone en hauteur).
- Rareté (rang de fréquence) en hausse à chaque centaine ; corsées plus rares que les autres. La fabrication va de la grille 500 à la grille 1.
- Aucune roue en double (mêmes lettres), aucun mot repris dans les 10 grilles suivantes, toute suite de 2 cases ou plus est un mot de la grille.

`assets/grilles.tsv` : une grille par ligne, champs séparés par une tabulation, lignes `#` à ignorer.

`numero  niveau  roue  largeur  hauteur  mots`

- `roue` : les lettres sans accent, dans l'ordre d'affichage.
- `mots` : séparés par une espace, chacun `cle:colonne:ligne:sens` (position de la première lettre, à partir de 0 en haut à gauche ; `h` vers la droite, `v` vers le bas).
- Écritures accentuées : les lignes de `mots_exiges.tsv` ayant cette `cle` (parfois plusieurs, à montrer toutes) ; définitions : `definitions.tsv` par écriture.

Page de relecture : `docs/grilles.html` (10 grilles de chaque niveau, réparties de la première à la dernière).

## Versions famille et publique

Un seul réglage, `--flavor` :

```
flutter build apk --release                      (famille, avec les photos : app-famille-release.apk)
flutter build apk --release --flavor publique    (aucune photo : app-publique-release.apk)
python -I outils/controle_publique.py            (contrôle le fichier public ; ou donner un autre .apk)
python -I outils/test_controle_publique.py
```

Fichiers dans `build/app/outputs/flutter-apk/`. La version publique est préparée, pas publiée ; elle a le même identifiant que la famille, l'une remplace donc l'autre sur un téléphone.

## Signature de l'application (une seule fois)

Kinder lance, dans son terminal Windows : `powershell -ExecutionPolicy Bypass -File outils\creer_cle.ps1`. Le script crée la clé dans `V:\DEV\keys\mello.jks`, écrit `android/key.properties` (ignoré par git) et ne remplace jamais une clé existante. Sans clé, la version « release » ne se fait pas (message clair) ; la version de développement marche.
