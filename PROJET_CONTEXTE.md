# PROJET_CONTEXTE — Mello

> Source de vérité absolue. Lire EN ENTIER avant toute action.
> Toute décision qui contredit ce fichier est interdite.
> Si une demande sort de ce cadre : poser UNE question avant d'agir.

**Famille** : Perso
**Dernière mise à jour** : 2026-12-30

---

## STATUT — fait foi pour les statuts (lu par Pilotage)

```
STATUT DU PROJET : Actif
MISSION : aucune
REPRISE
  Fait : version famille validée par écrit par Kinder (2026-12-30) ; fichier famille avec les 12 photos prêt à installer chez la grand-mère (build/app/outputs/flutter-apk/app-famille-release.apk) ; détail dans archive/version_famille.md
  Reste : rien d’obligatoire ; retouches possibles en idées parquées, selon les retours de la grand-mère
  Prochaine action : À trancher par Kinder : ouvrir une nouvelle mission (retours de la grand-mère ou autre) ou s’arrêter là
  Branche : main, dépôt public Kinder2149/Mello (mis en ligne à la demande de Kinder, 2026-12-30) ; photos de famille jamais envoyées
  Date : 2026-12-30
SERVICES : section 2
IDÉES PARQUÉES :
  - montrer qu’un texte coupé se fait défiler (Sources, définition, bonus)
  - mieux hiérarchiser les textes quand le texte Android est doublé
  - différencier les couleurs de « Jouer » et « Sources »
  - agrandir les lettres de grille sur petit écran
  - améliorer les définitions imparfaites et le tri des mots bonus
  - ajouter un cadenas au niveau spécial fermé
  - donner de l’air aux boutons « Case » et « Lettre » en texte doublé
  - niveau en jaune après « Carte » : le dernier joué (à confirmer)
```

---

## 1. IDENTITÉ

| Champ | Valeur |
|---|---|
| Nom | Mello (dossier : Mello ; noms internes : Mots_du_Large) |
| Famille | Perso |
| Type | Mobile (jeu) |
| Objectif (1 phrase) | Offrir à la grand-mère de Kinder un jeu de lettres sans publicité, centré sur le plaisir des mots, à la place de « Jardin des Mots ». |
| Statut | Voir le bloc STATUT en tête de fichier |
| Utilisateurs | La grand-mère de Kinder |
| Dernière mise à jour | 2026-12-30 |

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
Mello/
  outils/        scripts Python : mots, grilles, contrôle
  assets/        grilles, mots acceptés, définitions ; photos/ (photos de famille, jamais versionnées)
  lib/           application : écrans / logique du jeu / données
  test/          tests rapides
  integration_test/  parcours complet
  docs/          pages de relecture pour Kinder
```

---

## 4. FONCTIONNALITÉS

**✅ Stables**
- Jeu de lettres hors ligne : 500 grilles, mots bonus, trois aides, définitions, progression gardée, page « Sources »
- Version famille : chemin de 500 niveaux, étoiles, niveaux passés, fin de niveau, photos de famille aux niveaux 10, 20, 30..., définitions des mots bonus, style commun
- Deux fichiers d'installation : famille (avec photos) et publique (sans photo, préparée, pas publiée)

**❌ Bugs connus**
- aucun

**🔒 Hors scope** (ne jamais implémenter sans décision explicite)
- Publicités, vidéos, sondages, achats, pièces
- Tournois, ligues, équipes
- Puzzle du jour, collection d'images, badges (exception : photos de famille en fond des niveaux 10, 20, 30..., version famille seulement)
- Compte, connexion internet, envoi de données
- Réglage de difficulté
- Publication sur le Play Store, version iPhone

---

## 5. RÈGLES SPÉCIFIQUES AU PROJET

- **Mots exigés dans une grille** : mots courants de 3 à 7 lettres, sous leur forme de base (nom au singulier, adjectif au masculin singulier, verbe à l'infinitif), avec une définition. Jamais de nom propre, de sigle, de mot grossier ou injurieux, ni de verbe conjugué.
- **Mots acceptés en bonus** : liste large, formes conjuguées, féminins et pluriels compris. Un mot bonus ne compte qu'une fois par grille.
- **Étoiles** : note du niveau, 3 au départ ; « Lettre » et « Case » en retirent une chacune, jamais sous 0, et restent possibles à 0 ; « Mélanger » est gratuit. Meilleur score gardé.
- **Niveaux** : finir ou passer un niveau ouvre le suivant ; un niveau ouvert reste toujours jouable.
- **Photos de famille** : dans `assets/photos/`, jamais versionnées, jamais décrites ni envoyées ailleurs, absentes de toute version publique. Une seule exception (accord écrit de Kinder, 2026-12-30) : l'APK famille, qui les contient, est déposé dans son dossier Drive « Appli 🚀 ».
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
| 2026-12-30 | Le dossier du projet s'appelle `Mello` ; le nom interne du code et l'identifiant Android ne changent pas | Choix de Kinder, remplace « dossier et noms internes inchangés » de la décision du 2026-12-29 |
| 2026-12-30 | Aides toujours illimitées et sans pièces ; « Lettre » et « Case » retirent chacune une étoile de la note du niveau | Choix de Kinder, remplace « Trois aides gratuites et illimitées » de la décision du 2026-12-29 |
| 2026-12-30 | Étoiles : une note de 0 à 3 par niveau, aucune réserve à dépenser ; niveau rejouable, meilleur score gardé | Donner envie sans bloquer |
| 2026-12-30 | « Jouer » mène à un chemin de niveaux ; un niveau peut être passé et repris plus tard | Jamais bloquée |
| 2026-12-30 | Niveaux 10, 20, 30... : photo de famille en fond, puis en plein écran à la fin ; version famille seulement | Testeuse : la grand-mère de Kinder |
| 2026-12-30 | La progression repart de zéro avec la version famille | Seul Kinder a testé |
| 2026-12-30 | Direction visuelle : maquette `docs/maquette_version_famille.html` | Validée par Kinder |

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

**Graphify :** absent. À proposer (Kinder décide).
**Objectif de la session :** clôture de la version famille.
**Résultat fin de session :** mission validée par Kinder et close ; fichier famille avec photos prêt à installer.

---

## 9. PLAN

Aucune mission ouverte. Plans et critères des missions closes : `archive/premiere_version.md`, `archive/version_famille.md`.

---

## 10. TESTS ET BANC D'ESSAI

- N1, depuis la racine : `flutter analyze`, `flutter test`, et les contrôles de `outils/` en `python -I` (liste dans `outils/README.md` : `controle.py`, `controle_grilles.py`, `test_controle.py`, `test_grilles.py`).
- N2 : aucun.
- N3 : `python -I outils/banc.py` (démarre l'émulateur du projet, lance `integration_test/parcours_test.dart`, écrit `docs/banc.md`, arrête l'émulateur qu'il a démarré).
- Résumé du dernier N3 de `main` : vert, `docs/banc.md`, version 8a05c8e
- Rouges connus : aucun
- Émulateur : `Mello_Test`, réservé au projet, dans `G:\DEV_RAPIDE\android-avd` (créé par le banc avec l'image déjà installée)
- Ouvrir en mode démonstration : `python -I outils/banc.py demo` (première grille, deux mots déjà trouvés ; l'émulateur reste ouvert, fermer sa fenêtre pour l'arrêter)
- Fichier d'installation famille : `flutter build apk --release`, produit `build/app/outputs/flutter-apk/app-famille-release.apk` (clé lue seule par Gradle)
- Version publique (sans photo, préparée, pas publiée) : `flutter build apk --release --flavor publique`, puis `python -I outils/controle_publique.py`
