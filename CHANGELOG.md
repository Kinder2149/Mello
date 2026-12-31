# CHANGELOG — Mots du Large

## 2026-12-31 — Statut « En production »
- [DOC] Statut du projet passé à « En production » (tri des projets).

## 2026-12-30 — Version famille close

**Type** : Clôture

**Résumé** : Kinder a validé par écrit la version famille. Les 12 photos déposées sont dans le fichier famille refabriqué, signé par la clé de Kinder ; analyse et 66 tests Flutter verts. Mission close ; plan et critères rangés dans `archive/version_famille.md`.

**Déclencheur** : mission « Version famille », validation de Kinder.

---

## 2026-12-30 — Fusion de la version famille

**Type** : Clôture

**Résumé** : Sur l’accord écrit de Kinder, la version famille est fusionnée dans `main`. La mission est en attente du test de Kinder.

**Déclencheur** : mission « Version famille », clôture.

---

## 2026-12-30 — Version famille : vérification finale et documents de fin

**Type** : Clôture

**Résumé** : La version famille est codée : chemin de 500 niveaux, étoiles, niveaux passés, fin de niveau, photos de famille tous les 10 niveaux, définitions des mots bonus, style commun. Une session neuve a vérifié les neuf critères : sept réussis (F1 à F5, F7, F8), aucun échec, deux non vérifiés (F6, aucune photo déposée ; F9, pas d'arrêt réel de l'application). Rien n'est fusionné : accord, test et validation de Kinder attendus.

**Déclencheur** : mission « Version famille », clôture.

---

## 2026-12-30 — Clôture de la version famille (sans les photos)

**Type** : Clôture

**Résumé** : Le parcours complet passe sur l'émulateur en suivant le chemin : critères F1 à F9, la photo du niveau 10 étant remplacée par une image d'essai faite en mémoire, absente du fichier livré. Premier passage rouge à cause du parcours lui-même (défilement du chemin), corrigé, second passage vert ; le banc ne s'arrête plus sur l'affichage des accents. Aucun changement dans l'application. Analyse, 66 tests Flutter et contrôles de `outils/` verts. Fichier famille fabriqué, encore sans photos (choix de Kinder) : il sera refabriqué quand elles seront déposées. Version publique fabriquée et contrôlée sans photo. Vérification finale à faire.

**Déclencheur** : mission « Version famille », étape 9.

---

## 2026-12-30 — Accueil, définitions et Sources

**Type** : Fonctionnalité

**Résumé** : Sources et les définitions (dont « Mots et définitions » et les mots bonus) suivent la maquette : « ‹ Retour » en haut à gauche (il remplace le grand bouton du bas), titre à gauche, blocs blancs, source petite et grise. Un texte plus long que l'écran affiche « La suite » sous le texte ; un appui fait avancer. Sur l'accueil, « Sources » est clair et étroit, « Jouer » reste seul plein. Retour, titres, arrondis et espacements communs dans `lib/ecrans/style.dart`, repris par le chemin, le jeu et la fin. Définitions et mention des sources inchangées. Tests verts : analyse, 66 tests Flutter. Captures `docs/captures/accueil*`, `sources*`, `definition*`, `mots-bonus*`, `mots-et-definitions*` relues, texte agrandi compris.

**Déclencheur** : mission « Version famille », étape 8.

---

## 2026-12-30 — Les niveaux spéciaux avec photo

**Type** : Fonctionnalité

**Résumé** : Aux niveaux 10, 20, 30..., la photo de famille suivante (ordre des noms de fichiers, en boucle) remplace le fond, avec un voile léger et des pastilles blanches derrière les textes ; grille finie, elle s'affiche entière sur fond sombre, puis « Continuer » ouvre la fenêtre de fin. Sans photo : bord de mer. Deux versions par le réglage `--flavor` : famille (défaut) et publique, sans photo, contrôlée par `outils/controle_publique.py` (essayé sur les deux fichiers de développement, avec une image d'essai retirée ensuite). Les fichiers d'installation s'appellent désormais `app-famille-release.apk` et `app-publique-release.apk`. Tests verts : analyse, 65 tests Flutter, 3 tests du contrôle. Captures `docs/captures/niveau-photo*` et `photo-entiere*` faites avec des images d'essai.

**Déclencheur** : mission « Version famille », étape 7.

---

## 2026-12-30 — La fin de niveau

**Type** : Fonctionnalité

**Résumé** : Une petite fenêtre remplace l'écran de fin : étoiles gagnées, « Niveau suivant », « Rejouer », « Carte », et « Mots et définitions » (mots de la grille, puis mots bonus trouvés). Après le niveau 500 : « Félicitations ! Vous voilà au bout du chemin ! », et « Carte » ramène au chemin. Dans cette fenêtre, l'agrandissement du texte est limité à 1,6 fois pour qu'elle tienne sur un petit téléphone. Étape montée au niveau Opus après deux échecs au test (fenêtre du niveau 500 trop haute de 14 points, arrondi dans un test). Tests verts : analyse, 58 tests Flutter. Captures `docs/captures/fin-de-grille*` et `felicitations*` relues : conformes à la maquette, texte agrandi compris.

**Déclencheur** : mission « Version famille », étape 6.

---

## 2026-12-30 — L'écran de jeu

**Type** : Fonctionnalité

**Résumé** : L'écran de jeu suit la maquette : bouton « Carte », numéro du niveau, étoiles restantes, coût « −1 étoile » écrit sur « Lettre » et « Case », bouton « Passer », tracé jaune entre les lettres. « Carte » et le retour d'Android mènent au chemin, puis à l'accueil ; passer le niveau 500 ramène au chemin. Sur petit téléphone, la roue se resserre pour garder des cases de plus de 20 points. Étape montée au niveau Opus après deux échecs au test (case de 19,96 points). Tests verts : analyse, 54 tests Flutter. Captures `docs/captures/jeu*` relues : conformes à la maquette, texte agrandi compris, après une retouche (marge dans les boutons du bas).

**Déclencheur** : mission « Version famille », étape 5.

---

## 2026-12-30 — Le chemin des niveaux

**Type** : Fonctionnalité

**Résumé** : « Jouer » ouvre le chemin, centré sur le niveau actuel, du 1 au 500, avec des décors marins dessinés en code. Chaque niveau montre son état, les spéciaux ont un cadre doré, un niveau fermé répond par un message doux. Le retour d'Android mène du niveau au chemin puis à l'accueil ; un niveau fini se rejoue vide. Tests verts : analyse, tests Flutter, captures `docs/captures/chemin*`. À reprendre à l'étape 9 : `integration_test/parcours_test.dart` ne passe pas encore par le chemin.

**Déclencheur** : mission « Version famille », étape 4.

---

## 2026-12-30 — Étoiles, niveaux passés et progression par niveau

**Type** : Fonctionnalité

**Résumé** : Logique et enregistrement seulement, sans écran nouveau. Note de 0 à 3 étoiles (une de moins par « Lettre » ou « Case »), meilleur score gardé, niveau rejouable, niveau passable et repris où il en était, grille gardée par niveau. La progression repart de zéro. Tests verts : analyse, 46 tests Flutter.

**Déclencheur** : mission « Version famille », étape 3.

---

## 2026-12-30 — Mots bonus et définitions

**Type** : Fonctionnalité

**Résumé** : Une forme affiche son mot de base (« tua » : forme de tuer) et sa définition. Mots bonus sans définition, grille par grille : de 66 % à 2,6 % (830 sur 31 777), l'écran les dit « mot rare ». « Âne », « tire », « béta » et « int » corrigés, sens injurieux écartés. Les 500 grilles sont inchangées. Page à relire : `docs/bonus.html`. Définitions : de 1,66 à 2,06 Mo. Tests verts : analyse, 43 tests Flutter, contrôles Python (dont `controle_bonus.py`).

**Déclencheur** : mission « Version famille », étape 2.

---

## 2026-12-30 — Remise en route après renommage du dossier

**Type** : Technique

**Résumé** : Le projet vit dans le dossier `Mello`. La fiche PROJET_CONTEXTE cite le nouveau dossier (identité et architecture) ; les noms internes du code et l'identifiant Android ne changent pas. Fichiers générés régénérés (`flutter clean`, `flutter pub get`). Tests verts : analyse, tests Flutter, les 4 contrôles Python.

**Déclencheur** : mission « Version famille », étape 1.

---

## 2026-12-30 — Plan de la version famille validé

**Type** : Décision

**Résumé** : Kinder a validé par écrit le plan, ses critères et la maquette de la mission « Version famille » : chemin de niveaux, étoiles, niveaux passés, photos de famille, définitions des mots bonus et style. Deux décisions figées sont remplacées : le nom du dossier et la gratuité des aides (section 6 de la fiche). Le dossier `assets/photos/` est créé, son contenu reste hors du dépôt.

**Déclencheur** : demande de Kinder, réflexion du 2026-12-30.

---

## 2026-12-30 — Première version close

**Type** : Clôture

**Résumé** : Kinder a testé la première version et l’a validée par écrit. Mission close ; plan et critères rangés dans `archive/premiere_version.md`.

**Déclencheur** : mission « Première version », validation de Kinder.

---

## 2026-12-29 — Fusion de la première version

**Type** : Clôture

**Résumé** : Sur l’accord écrit de Kinder, la première version est fusionnée dans `main`. La mission est en attente du test de Kinder.

**Déclencheur** : mission « Première version », clôture.

---

## 2026-12-29 — Vérification finale de la première version

**Type** : Clôture

**Résumé** : Une session neuve a vérifié les dix critères : huit réussis, aucun échec ; la lisibilité (F9) et l’installation sur un vrai téléphone (F10) restent à constater par Kinder. Quatre défauts visuels non bloquants sont notés, dont des textes coupés sans signe qu’on peut faire défiler.

**Déclencheur** : mission « Première version », clôture.

---

## 2026-12-29 — Étape 10 : banc d'essai et fichier d'installation

**Type** : Fonctionnalité

**Résumé** : Banc `outils/banc.py` (parcours complet sur l'émulateur réservé, résumé dans `docs/banc.md`, mode démonstration). Parcours complet vert. Fichier d'installation produit (41,2 Mo), signé par la clé de Kinder, sans permission Internet, nommé « Mello », installé et ouvert sur l'émulateur en mode avion. Deux défauts corrigés : le réglage de signature ne compilait pas ; le parcours n'attendait pas la lecture de la partie gardée. Prompt de vérification dans `docs/verification_finale.md`.

**Déclencheur** : mission « Première version », étape 10.

---

## 2026-12-29 — Étape 9 : page « Sources », nom affiché et signature

**Type** : Fonctionnalité

**Résumé** : Bouton « Sources » sous « Jouer » ouvrant une page défilable qui cite Lexique 4, le Wiktionnaire (kaikki.org) et la licence CC BY-SA 4.0. Nom « Mello » sur l'application (libellé Android) et dans les titres, la mention de source et les pages de relecture ; dossier et noms internes inchangés. Réglage de la signature : `outils/creer_cle.ps1` crée la clé une fois (Kinder le lance) ; sans clé, la version « release » s'arrête avec un message clair. Marine de l'accueil réduite pour tenir avec le texte agrandi. Tests verts (41), `flutter analyze` propre, capture `docs/captures/sources.png` regardée ; le script n'a pas été lancé.

**Déclencheur** : mission « Première version », étape 9.

---

## 2026-12-29 — Étape 8 : habillage bord de mer

**Type** : Fonctionnalité

**Résumé** : Accueil « Mello » avec un seul bouton « Jouer », décor ciel, eau et sable, voilier et icône dessinés par le code. « Une case » agrandit la grille en masquant la roue ; toucher juste à côté d'un mot trouvé ouvre sa définition ; « Bonus » est à côté de la roue ; « Mélanger » n'est plus réduit. Captures de chaque écran dans `docs/captures/` (un tour de correction : bouton coupé avec le texte agrandi). Parcours complet écrit dans `integration_test/`, pas encore joué. Analyse et tests verts ; pas encore essayée sur un appareil.

**Déclencheur** : mission « Première version », étape 8.

---

## 2026-12-29 — Étape 7 : enchaînement et progression gardée

**Type** : Fonctionnalité

**Résumé** : L'écran de fin propose « Grille suivante » ; après la grille 500, il félicite et propose de recommencer à la première. La partie est gardée sur le téléphone à chaque geste (`shared_preferences`) : rouvrir ramène à la même grille, avec les mots trouvés, les cases révélées et les bonus (l'ordre mélangé de la roue n'est pas gardé). Une sauvegarde illisible fait repartir à la première grille. Analyse et tests verts ; pas encore essayée sur un appareil.

**Déclencheur** : mission « Première version », étape 7.

---

## 2026-12-29 — Nom officiel : Mello

**Type** : Décision

**Résumé** : Kinder fixe le nom officiel du jeu : « Mello », à la place de « Mots du Large ». Le changement à l’écran se fait à l’étape 9 ; dossier et noms internes inchangés.

**Déclencheur** : demande de Kinder.

---

## 2026-12-29 — Étape 6 : les définitions

**Type** : Fonctionnalité

**Résumé** : Les définitions sont embarquées. Toucher un mot trouvé dans la grille ouvre sa définition et sa source (les deux mots à un croisement, et toutes les écritures comme « pêche, péché »). L'écran de fin liste tous les mots ; le compteur « Bonus » devient un bouton qui montre les mots bonus, avec « Pas de définition pour ce mot » quand il n'y en a pas. Les définitions écrites à la main ne sont pas attribuées au Wiktionnaire. Analyse et tests verts ; pas encore essayée sur un appareil.

**Déclencheur** : mission « Première version », étape 6.

---

## 2026-12-29 — Étape 5 : les trois aides

**Type** : Fonctionnalité

**Résumé** : Trois boutons gratuits et sans limite : « Mélanger » change l'ordre des lettres, « Une lettre » découvre une case au hasard, « Une case » découvre la case touchée (le bouton devient « Annuler »). Un mot découvert par les aides compte comme trouvé. Le compteur de bonus passe dans un coin de la roue. Analyse et tests verts ; pas encore essayée sur un appareil.

**Déclencheur** : mission « Première version », étape 5.

---

## 2026-12-29 — Étape 4 : mots bonus et mot inconnu

**Type** : Fonctionnalité

**Résumé** : La liste large des mots acceptés est embarquée dans l'application. Un vrai mot hors grille fait monter le compteur de bonus, une seule fois ; un mot inconnu affiche un message doux, sans rien perdre. Analyse et tests verts ; pas encore essayée sur un appareil.

**Déclencheur** : mission « Première version », étape 4.

---

## 2026-12-29 — Étape 3 : jouer une grille

**Type** : Fonctionnalité

**Résumé** : Application Android créée (aucun paquet ajouté, widgets de base de Flutter). On glisse le doigt sur la roue, le mot trouvé s'inscrit dans la grille avec ses accents, et la grille complète affiche un écran de fin. Analyse et tests verts ; pas encore essayée sur un appareil.

**Déclencheur** : mission « Première version », étape 3.

---

## 2026-12-29 — Étape 2 : les 500 grilles

**Type** : Fonctionnalité

**Résumé** : 500 grilles fabriquées et contrôlées automatiquement, page de relecture `docs/grilles.html` (30 grilles), commande unique pour retirer un mot et tout refaire. Mots douteux retirés à la relecture et définitions les plus déroutantes réécrites.

**Déclencheur** : mission « Première version », étape 2.

---

## 2026-12-29 — Étape 1, complément : définitions usuelles

**Type** : Correction

**Résumé** : Nouvelle règle de choix des définitions (sens courant d'abord, sens vieillis, rares, régionaux et argotiques écartés), trois corrections à la main dans `outils/corrections.tsv`, injures les plus nettes retirées des mots acceptés. Une partie des définitions reste imparfaite (environ 1 sur 10 sur l'échantillon relu).

**Déclencheur** : mission « Première version », complément de l'étape 1.

---

## 2026-12-29 — Étape 1 : base de mots et définitions

**Type** : Fonctionnalité

**Résumé** : Listes des mots demandés et acceptés, définitions, page de relecture `docs/mots.html` et contrôle automatique des règles (vert, avec son test des cas fautifs). Sources : Lexique 4 et Wiktionnaire.

**Déclencheur** : mission « Première version », étape 1.

---

## 2026-12-29 — Plan prêt : mission « Première version »

**Type** : Plan

**Résumé** : Plan en 10 étapes et tous ses critères validés par Kinder. Le chantier peut partir.

**Déclencheur** : « Je valide » de Kinder.

---

## 2026-12-29 — Création du projet

**Type** : Création

**Résumé** : Projet figé après débroussaillage et réflexion. Choix validés par Kinder (section 6 de PROJET_CONTEXTE.md) ; plan de la mission « Première version » écrit, en attente de sa validation.

**Déclencheur** : « Je valide tout » de Kinder, conversation de réflexion.

---
