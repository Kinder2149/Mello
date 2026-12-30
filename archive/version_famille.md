# Mello — mission « Version famille » (close le 2026-12-30)

Validée par écrit par Kinder le 2026-12-30. Vérification finale : `docs/verdict_verification.md` (F6 et F9 non vérifiés par la session de vérification, couverts par la validation de Kinder). Les 12 photos ont été déposées ensuite : fichier famille refabriqué, photos comptées dans le fichier et lues par l’application ; leur affichage à l’écran n’a été regardé par aucune session.

### Mission « Version famille » — plan et critères validés par Kinder le 2026-12-30

> 9 étapes : 1 Haiku, 8 Sonnet, 0 Opus. Preuve N1 à chaque étape ; N3 une seule fois, à la clôture.
> La part Haiku est sous le tiers visé : presque toutes les étapes créent un écran ou une règle de jeu.
> Points d'intervention de Kinder, seuls arrêts prévus : renommer le dossier avant l'étape 1 ; relire 60 définitions à la fin de l'étape 2 ; déposer les photos dans `assets/photos/` avant la clôture.
> Contexte et constats : `docs/reflexion_version_famille.md`. Maquette : `docs/maquette_version_famille.html`.

**Règles du jeu**

- **Étoiles** : une note par niveau, sans réserve. Un niveau part de 3 étoiles ; chaque « Lettre » ou « Case » utilisée en retire une, jamais sous 0. À 0, les aides marchent encore. « Mélanger » est gratuit. Les mots bonus ne changent pas les étoiles.
- **Rejouer** : le niveau repart vide avec 3 étoiles ; le meilleur score est gardé.
- **Passer** : ouvre le niveau suivant sans étoile ; le niveau passé reste marqué sur le chemin et se reprend où il en était.
- **Accès** : tous les niveaux déjà ouverts sont libres ; finir ou passer un niveau ouvre le suivant.
- **Niveaux spéciaux** : 10, 20, 30... La photo remplace le fond pendant la grille, puis s'affiche en plein écran à la fin. Photos dans l'ordre des noms de fichiers, reprises en boucle s'il en manque. Sans photo : fond bord de mer.
- **Version publique** : fabriquée par un seul réglage, sans aucune photo dans le fichier d'installation. Elle est préparée, pas publiée.
- **Progression** : repart de zéro (seul Kinder a testé).
- **Nom** : le dossier devient `Mello`. L'identifiant Android et le nom interne du code, invisibles, ne changent pas.

| N° | Étape | Dépend de | Niveau | Périmètre pressenti |
|---|---|---|---|---|
| 1 | Remise en route après le renommage du dossier | dossier renommé | H | documents, fichiers générés |
| 2 | Mots bonus et définitions | 1 | S | `outils/`, `assets/`, `lib/donnees/`, `docs/`, `test/` |
| 3 | Étoiles, niveaux passés et progression par niveau | 1 | S | `lib/logique/`, `lib/donnees/`, `test/` |
| 4 | Le chemin — design touché | 3 | S | `lib/ecrans/`, `lib/application.dart`, `test/` |
| 5 | L'écran de jeu — design touché | 4 | S | `lib/ecrans/`, `test/` |
| 6 | La fin de niveau — design touché | 5 | S | `lib/ecrans/`, `test/` |
| 7 | Les niveaux spéciaux avec photo — design touché | 6 | S | `lib/`, `assets/photos/`, `pubspec.yaml`, `android/`, `test/` |
| 8 | Accueil, définitions et Sources — design touché | 2, 7 | S | `lib/ecrans/`, `test/` |
| 9 | Clôture | 8 | S | banc, documents, fichiers d'installation |

**Critères des étapes**

1. **Remise en route.** Le projet vit dans `Mello`, la fiche et les outils citent le bon dossier, et tous les tests existants passent. (N1)
2. **Mots bonus et définitions.** Une forme (« tua ») affiche son mot de base (« forme de tuer ») et la définition de celui-ci. Sur l'ensemble des 500 grilles, au plus 5 % des mots bonus possibles restent sans définition, contre 66 % aujourd'hui, et l'écran les dit « mot rare ». Aucun sens grossier ou injurieux n'est affiché. « Âne », « tire », « béta » et « int » sont corrigés. Une page `docs/bonus.html` montre 60 mots bonus, les plus courants d'abord : **Kinder signale les définitions bizarres, corrigées avant l'étape 8.** Les 500 grilles ne changent pas. (N1)
3. **Étoiles et progression.** Finir sans aide donne 3 étoiles, avec 1 aide 2, avec 2 aides 1, avec 3 aides ou plus 0. Rejouer ne fait jamais baisser le score. Passer ouvre le niveau suivant. Fermer puis rouvrir garde étoiles, niveaux passés et mots déjà trouvés. (N1)
4. **Le chemin.** « Jouer » ouvre le chemin centré sur le niveau actuel. Il défile sans à-coup du niveau 1 au 500, avec des décors marins. Chaque niveau montre son état (fini et ses étoiles, passé, actuel, fermé) ; les spéciaux se distinguent. Toucher un niveau ouvert le lance ; un niveau fermé répond par un message doux. (N1 et captures)
5. **L'écran de jeu.** Il suit la maquette : bouton de retour au chemin, numéro du niveau, étoiles restantes, coût écrit sur « Lettre » et « Case », bouton « Passer », tracé visible entre les lettres. Le retour d'Android mène aussi au chemin, puis à l'accueil. (N1 et captures)
6. **La fin de niveau.** Une petite fenêtre montre les étoiles gagnées et propose « Niveau suivant », « Rejouer », « Carte » et « Mots et définitions ». Après le niveau 500, elle félicite et ramène au chemin. (N1 et captures)
7. **Les niveaux spéciaux.** Sur les niveaux 10, 20 et 30, la photo suivante remplace le fond, la grille reste lisible, puis la photo s'affiche entière à la fin, sans être coupée. Sans photo, le bord de mer revient. Un contrôle automatique confirme que la version publique ne contient aucune photo. (N1 et captures avec images d'essai)
8. **Accueil, définitions et Sources.** Mêmes blocs, titres et espacements partout ; la source est discrète mais présente ; un texte à faire défiler le montre ; « Jouer » se distingue de « Sources ». Tailles et contrastes de la section 5 respectés, texte agrandi compris. (N1 et captures)
9. **Clôture.** Le parcours complet passe sur l'émulateur, le fichier d'installation famille est produit avec les photos, la vérification finale est faite par une session neuve. (N3)

**Critères de fin de mission** (vérifiables à l'écran, par le test de Kinder)

| N° | Critère |
|---|---|
| F1 | « Jouer » ouvre le chemin sur le niveau actuel ; il défile et un niveau ouvert se lance d'un appui |
| F2 | Depuis une grille, on revient au chemin puis à l'accueil, et la grille se reprend où elle en était |
| F3 | Finir un niveau montre 3 étoiles sans aide, 2 après une aide ; le rejouer sans aide donne les 3 |
| F4 | « Passer » ouvre le niveau suivant ; le niveau passé reste jouable plus tard |
| F5 | Même à 0 étoile, les aides marchent : aucun niveau ne bloque |
| F6 | Le niveau 10 a une photo de famille en fond, montrée en plein écran à la fin |
| F7 | Au niveau 2, « tua » est compté en bonus et s'explique par « tuer » |
| F8 | Accueil, chemin, jeu, fin, définitions et Sources ont le même style, lisible avec le texte agrandi |
| F9 | Fermer puis rouvrir garde les étoiles et le niveau actuel |
