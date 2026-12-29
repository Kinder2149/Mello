# PROJET_CONTEXTE — Mello

> Source de vérité absolue. Lire EN ENTIER avant toute action.
> Toute décision qui contredit ce fichier est interdite.
> Si une demande sort de ce cadre : poser UNE question avant d'agir.

**Famille** : Perso
**Dernière mise à jour** : 2026-12-29

---

## STATUT — fait foi pour les statuts (lu par Pilotage)

```
STATUT DU PROJET : Actif
MISSION : Première version — En cours
ÉTAPE : 10/10 — Clôture — S — En cours
REPRISE
  Fait : plan et critères validés par Kinder (section 9), usage des agents executant-* compris ; étapes 1 à 9 closes, clé de signature créée par Kinder (mots, 500 grilles relues par Kinder : « Rien ne me gêne », jouer une grille, bonus et mot inconnu, trois aides, définitions ; `flutter analyze` propre et `flutter test` 41/41, jamais essayé sur appareil)
  Reste : étape 10 ; à noter pour la clôture : formule de citation propre à Lexique 4 non reprise sur la page « Sources » ; arrêt à l'étape 9 (Kinder crée la clé avec la commande fournie, aucune IA ne la lit) ; fusion sur accord écrit seulement. Étape 8, à noter pour la clôture : cases d’environ 22 points en jeu normal sur la plus grande grille (« Une case » les agrandit), texte des boutons plafonné quand Android agrandit le texte, mot bonus « MADE » à la définition peu utile. Étape 9 : la page « Sources » reprend la mention « texte écrit pour Mots du Large, CC BY-SA 4.0 » des définitions rédigées par l'IA (accord de Kinder demandé au relais, non bloquant). Clôture : environ 1 définition sur 10 imparfaite (accepté) ; injure ayant aussi un sens courant acceptée en bonus ; suites comme « zzz » comptées en bonus ; formes bonus conjuguées ou plurielles sans définition ; proposer /graphify ; reporter en section 10 les commandes N1 (`flutter analyze`, `flutter test`, contrôles `python -I` de outils/README.md) ; réglages du poste à resynchroniser (V:\DEV\CLAUDE_CONFIG\installer_poste.ps1, proposé à Kinder)
  Prochaine action : étape 10, clôture (V:\DEV\METHODO\3_CHANTIER.md §5), critère 10 de la section 9 (executant-sonnet), puis vérification finale par l’agent verificateur ; aucune IA ne lit la clé ni android/key.properties
  Branche : mission/premiere-version, dépôt local V:\DEV\PROJETS\applications_mobile\Mots_du_Large sans copie en ligne (ni envoi ni statut_github.py ; Kinder prévenu, ne rien créer sans sa demande)
  Date : 2026-12-29
SERVICES : section 2
IDÉES PARQUÉES :
  - aucune
```

---

## 1. IDENTITÉ

| Champ | Valeur |
|---|---|
| Nom | Mello (dossier et noms internes : Mots_du_Large) |
| Famille | Perso |
| Type | Mobile (jeu) |
| Objectif (1 phrase) | Offrir à la grand-mère de Kinder un jeu de lettres sans publicité, centré sur le plaisir des mots, à la place de « Jardin des Mots ». |
| Statut | Voir le bloc STATUT en tête de fichier |
| Utilisateurs | La grand-mère de Kinder |
| Dernière mise à jour | 2026-12-29 |

Pas de ligne « Profil de design » : la compétence `conception` ne se charge pas pour les jeux. La direction visuelle est en section 5.

---

## 2. STACK ET SERVICES

> Ce qui n'est pas listé ici ne peut pas être utilisé sans validation.

- **Application** : socle 1 Mobile Flutter (Flutter, Dart, APK). Android seulement.
- **Données** : fichiers embarqués dans l'application (grilles, mots acceptés, définitions). Progression gardée sur le téléphone avec `shared_preferences`, seul paquet ajouté. `integration_test`, fourni avec Flutter, sert aux parcours.
- **Fabrication des mots et des grilles** : scripts Python dans `outils/`, bibliothèque standard seulement, lancés sur le PC, jamais embarqués.

**Sources de mots** (téléchargements autorisés par Kinder le 2026-12-29, à ranger dans `G:\DEV_RAPIDE\mots_du_large_sources`, jamais dans le dépôt)

| Source | À quoi elle sert | Licence |
|---|---|---|
| Lexique 4 (lexique.org) | Mots, nature, forme de base, fréquence | CC BY-SA 4.0, citation obligatoire |
| Wiktionnaire en français, données préparées par kaikki.org (`https://kaikki.org/frwiktionary/raw-wiktextract-data.jsonl.gz`, environ 755 Mo) | Définitions ; complément des mots acceptés | CC BY-SA 4.0, citation obligatoire |

**Services** : aucun.

---

## 3. ARCHITECTURE

```
Mots_du_Large/
  outils/        scripts Python : mots, grilles, contrôle
  assets/        grilles, mots acceptés, définitions
  lib/           application : écrans / logique du jeu / données
  test/          tests rapides
  integration_test/  parcours complet
  docs/          pages de relecture pour Kinder
```

---

## 4. FONCTIONNALITÉS

**✅ Stables**
- aucune

**🚧 En cours**
- Première version (plan en section 9)

**❌ Bugs connus**
- aucun

**🔒 Hors scope** (ne jamais implémenter sans décision explicite)
- Publicités, vidéos, sondages, achats, pièces
- Tournois, ligues, équipes
- Puzzle du jour, collection d'images, badges
- Compte, connexion internet, envoi de données
- Réglage de difficulté
- Publication sur le Play Store, version iPhone

---

## 5. RÈGLES SPÉCIFIQUES AU PROJET

- **Mots exigés dans une grille** : mots courants de 3 à 7 lettres, sous leur forme de base (nom au singulier, adjectif au masculin singulier, verbe à l'infinitif), avec une définition. Jamais de nom propre, de sigle, de mot grossier ou injurieux, ni de verbe conjugué.
- **Mots acceptés en bonus** : liste large, formes conjuguées, féminins et pluriels compris. Un mot bonus ne compte qu'une fois par grille.
- **Mot inconnu** : message doux, aucune pénalité.
- **Accents** : la roue est sans accent. Un mot trouvé s'affiche avec ses accents ; si plusieurs mots correspondent (pêche, péché), la définition les montre tous.
- **Difficulté en vagues** : par série de 10 grilles, 2 faciles (roue de 5 lettres), 6 moyennes (6 lettres), 2 corsées (7 lettres, mots plus rares), jamais deux corsées à la suite. La rareté des mots monte légèrement toutes les 100 grilles.
- **Lisibilité** : lettres de la roue d'au moins 32 points, boutons d'au moins 56 points de côté, contraste d'au moins 4,5 pour 1, affichage intact avec le texte agrandi d'Android.
- **Direction visuelle** : bord de mer calme (ciel, eau, sable), peu d'éléments, aucune animation qui retarde le jeu. Rien n'est repris de « Jardin des Mots » : ni nom, ni image, ni grille.
- **Grand public d'une seule personne** : aucun texte technique à l'écran, aucun menu à explorer pour jouer.

---

## 6. DÉCISIONS FIGÉES

> Prises et validées. Ne se remettent pas en question.

| Date | Décision | Raison |
|---|---|---|
| 2026-12-29 | Jeu pur : roue de lettres et grille croisée, aucune publicité, aucun achat | But du projet |
| 2026-12-29 | Difficulté en vagues, sans réglage | Elle aime alterner facile et difficile |
| 2026-12-29 | Deux listes de mots : exigés (connus) et acceptés (large) ; mots bonus reconnus et comptés | Aucun mot douteux exigé, presque aucun vrai mot refusé |
| 2026-12-29 | Mot inconnu : message doux, sans pénalité | Aucune liste n'est parfaite |
| 2026-12-29 | Roue sans accent, mot trouvé affiché avec ses accents | Usage des mots croisés |
| 2026-12-29 | Trois aides gratuites et illimitées (mélanger, révéler une lettre, révéler une case choisie), sans pièces | Jamais bloquée |
| 2026-12-29 | Définition de chaque mot trouvé, dernier compris, avec sa source | Plaisir des mots |
| 2026-12-29 | 500 grilles au départ, fabriquées et contrôlées automatiquement ; Kinder en relit une trentaine | La qualité des grilles est le point dur |
| 2026-12-29 | Android, hors ligne, sans compte, progression sur le téléphone ; socle Mobile Flutter | Simple et privé |
| 2026-12-29 | Installation directe par fichier, sans Play Store | Usage familial |
| 2026-12-29 | Nom « Mots du Large », univers bord de mer calme (disponibilité du nom non vérifiée) | Rappelle les vagues, loin du jeu d'origine |
| 2026-12-29 | Paquet `shared_preferences` autorisé, seul paquet ajouté | Garder la progression sur le téléphone |
| 2026-12-29 | Sources : Lexique 4 et Wiktionnaire (kaikki.org), citées dans une page « Sources » | Licence CC BY-SA 4.0 |
| 2026-12-29 | Nom officiel « Mello », partout où un nom se voit ; dossier et noms internes inchangés ; univers bord de mer conservé | Choix de Kinder, remplace le nom « Mots du Large » de la décision du même jour |

---

## 7. FICHIERS DE DOCUMENTATION

| Fichier | Note |
|---|---|
| PROJET_CONTEXTE.md | Source de vérité |
| CHANGELOG.md | Historique |
| IDEES.md | Idées en vrac (Pilotage) |
| CLAUDE.md | Consignes du projet |

---

## 8. SESSION EN COURS

**Graphify :** absent, projet sans code. À proposer à la fin de la première mission.
**Objectif de la session :** phases 1 à 4 (réflexion, figeage, plan).
**Résultat fin de session :** projet figé, plan validé par Kinder (« Je valide »), chantier prêt à partir.

---

## 9. PLAN — Mission « Première version »

> 10 étapes : 2 Haiku, 8 Sonnet, 0 Opus. Preuve N1 à chaque étape ; N3 une seule fois, à la clôture.
> La part Haiku est sous le tiers visé : presque tout est à créer.
> Points d'intervention de Kinder, seuls arrêts prévus : fin de l'étape 2 (relire 30 grilles) et étape 9 (créer la clé de signature).

| N° | Étape | Dépend de | Niveau | Périmètre pressenti |
|---|---|---|---|---|
| 1 | Base de mots et définitions | — | S | `outils/`, `assets/`, `docs/` |
| 2 | Fabrication des 500 grilles | 1 | S | `outils/`, `assets/`, `docs/` |
| 3 | Jouer une grille | 2 | S | création de l'application, `lib/`, `test/` |
| 4 | Mots bonus et mot inconnu | 3 | S | `lib/`, `test/` |
| 5 | Les trois aides | 3 | S | `lib/`, `test/` |
| 6 | Définitions | 3 | S | `lib/`, `test/` |
| 7 | Enchaînement et progression gardée | 3 | S | `lib/`, `test/` |
| 8 | Habillage bord de mer — design touché | 4 à 7 | S | `lib/`, `assets/`, icône, `integration_test/` |
| 9 | Page « Sources », nom affiché et réglage de la signature | 8 | H | 1 écran, réglages Android |
| 10 | Clôture | 9 | S | banc, documents, fichier d'installation |

**Critères des étapes**

1. **Base de mots et définitions.** Une page `docs/mots.html` donne le nombre de mots exigés et acceptés, 100 mots exigés tirés au hasard et 20 définitions. Le contrôle automatique confirme les règles de la section 5 : chaque mot exigé a une définition et figure aussi dans les mots acceptés ; aucun nom propre, sigle, mot marqué grossier ou injurieux, ni verbe conjugué. (N1)
2. **Fabrication des 500 grilles.** Le contrôle automatique passe sur les 500 : tous les mots se forment avec la roue ; tous se croisent en une seule grille ; aucune suite de lettres voisines ne forme un mot non prévu ; aucune grille en double ; aucun mot exigé ne revient dans les 10 grilles suivantes ; les vagues suivent la section 5. Une page `docs/grilles.html` montre 30 grilles résolues (10 faciles, 10 moyennes, 10 corsées) : **Kinder les relit et signale les mots douteux, qui sont retirés avant l'étape 3.** (N1)
3. **Jouer une grille.** Glisser le doigt sur les lettres écrit le mot en cours. Un mot de la grille s'y inscrit avec ses accents. La grille complète affiche un écran de fin. (N1)
4. **Mots bonus et mot inconnu.** Un vrai mot absent de la grille fait monter le compteur de bonus, une seule fois. Un mot inconnu affiche un message doux et rien n'est perdu. (N1)
5. **Les trois aides.** « Mélanger » change l'ordre des lettres de la roue. « Une lettre » révèle une case au hasard. « Une case » révèle la case touchée. Toutes restent disponibles sans limite, et une grille finie par les aides se termine normalement. (N1)
6. **Définitions.** Toucher un mot trouvé ouvre sa définition et sa source. Depuis l'écran de fin, tous les mots de la grille sont consultables, dernier compris. Un mot bonus sans définition l'indique simplement. (N1)
7. **Enchaînement et progression gardée.** Finir une grille propose la suivante. Fermer puis rouvrir l'application ramène à la même grille, avec les mots trouvés, les cases révélées et les bonus. Après la grille 500, le jeu félicite et propose de recommencer à la première. (N1)
8. **Habillage bord de mer.** Accueil, jeu, fin de grille et définition portent la direction visuelle et respectent les tailles et contrastes de la section 5, texte agrandi d'Android compris. L'accueil mène au jeu en un seul appui. Une capture par écran, un seul tour de correction. (N1 et captures)
9. **Page « Sources », nom affiché et signature.** La page cite Lexique 4, le Wiktionnaire, kaikki.org et la licence, avec le texte fourni par la mère. Le téléphone affiche « Mello », et plus aucun écran ni document de relecture ne porte l’ancien nom (mention de source des définitions comprise). **Kinder crée la clé de signature avec la commande qu'on lui donne** ; aucune IA ne la lit. (N1)
10. **Clôture.** Le parcours complet passe sur l'émulateur, le fichier d'installation est produit, la vérification finale est faite par une session neuve. (N3)

**Critères de fin de mission** (vérifiables à l'écran, par le test de Kinder)

| N° | Critère |
|---|---|
| F1 | Téléphone en mode avion : le jeu s'ouvre et une grille se joue en un appui depuis l'accueil |
| F2 | Glisser sur les lettres place les mots dans la grille, accents compris |
| F3 | Un vrai mot hors grille est compté en bonus ; un mot inconnu donne un message doux, sans pénalité |
| F4 | Les trois aides marchent, sans limite, sans pièces |
| F5 | Chaque mot trouvé, dernier compris, ouvre sa définition avec sa source |
| F6 | Fermer puis rouvrir ramène à la même grille, dans le même état |
| F7 | Sur les 10 premières grilles, on voit 2 roues de 5 lettres, 6 roues de 6 et 2 roues de 7 |
| F8 | Aucune publicité, aucun achat, aucun compte ; la page « Sources » est présente |
| F9 | Les lettres et les boutons se lisent sans effort, même avec le texte agrandi d'Android |
| F10 | Le fichier d'installation s'installe et s'ouvre sur un téléphone Android |

---

## 10. TESTS ET BANC D'ESSAI

- N1, depuis la racine : `flutter analyze`, `flutter test`, et les contrôles de `outils/` en `python -I` (liste dans `outils/README.md` : `controle.py`, `controle_grilles.py`, `test_controle.py`, `test_grilles.py`).
- N2 : aucun.
- N3 : `python -I outils/banc.py` (démarre l'émulateur du projet, lance `integration_test/parcours_test.dart`, écrit `docs/banc.md`, arrête l'émulateur qu'il a démarré).
- Résumé du dernier N3 de `main` : aucun (dernier N3 de la branche : `docs/banc.md`, vert, version 5dc20a9)
- Rouges connus : aucun
- Émulateur : `Mello_Test`, réservé au projet, dans `G:\DEV_RAPIDE\android-avd` (créé par le banc avec l'image déjà installée)
- Ouvrir en mode démonstration : `python -I outils/banc.py demo` (première grille, deux mots déjà trouvés ; l'émulateur reste ouvert, fermer sa fenêtre pour l'arrêter)
- Fichier d'installation : `flutter build apk --release`, produit `build/app/outputs/flutter-apk/app-release.apk` (clé lue seule par Gradle)
