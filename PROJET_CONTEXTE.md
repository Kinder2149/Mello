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
MISSION : Version famille — En attente de ton test
REPRISE
  Fait : étapes 1 à 9 closes (dernier commit d’étape 1acac57), N3 vert (docs/banc.md), fichier famille produit SANS photos (choix de Kinder le 2026-12-30) ; vérification finale faite, aucun échec, F1 à F5, F7, F8 réussis, F6 (aucune photo) et F9 (pas d’arrêt réel de l’application) non vérifiés : verdict, réserves et test de Kinder dans docs/verdict_verification.md
  Reste : test de Kinder puis validation écrite ; réponses attendues de Kinder : niveau en jaune = dernier joué, est-ce voulu ; définitions bizarres de docs/bonus.html et « made » (à corriger) ; photos à déposer dans assets/photos/ puis fichier famille à refabriquer ; graphify absent (à proposer)
  Prochaine action : attendre le retour de Kinder après son test (étapes dans docs/verdict_verification.md) ; validation écrite = fermer la mission (R41) ; défaut signalé = mode retouche ; critère : mission close seulement sur validation écrite
  Branche : main (fusion sur accord écrit de Kinder le 2026-12-30, branche de mission supprimée), dépôt local Mello sans copie en ligne (ne rien créer sans demande de Kinder ; envoi du statut R94 sauté pour cette raison)
  Date : 2026-12-30
SERVICES : section 2
IDÉES PARQUÉES :
  - montrer qu’un texte coupé se fait défiler (Sources, définition, bonus)
  - mieux hiérarchiser les textes quand le texte Android est doublé
  - différencier les couleurs de « Jouer » et « Sources »
  - agrandir les lettres de grille sur petit écran
  - améliorer les définitions imparfaites et le tri des mots bonus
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

**🚧 En cours** (codé et vérifié, attend le test et la validation de Kinder)
- Version famille : chemin de 500 niveaux, étoiles, niveaux passés, fin de niveau, photos de famille aux niveaux 10, 20, 30... (aucune photo déposée à ce jour), définitions des mots bonus, style commun (plan en section 9)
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
- **Photos de famille** : dans `assets/photos/`, jamais versionnées, jamais décrites ni envoyées ailleurs, absentes de toute version publique.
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
**Objectif de la session :** chantier et clôture de la version famille.
**Résultat fin de session :** étapes 1 à 9 closes, banc complet vert, vérification finale sans échec (F6 et F9 non vérifiés, `docs/verdict_verification.md`). Reste : accord de fusion, photos, test et validation écrite de Kinder.

---

## 9. PLAN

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
