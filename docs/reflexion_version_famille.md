# Mello — réflexion « Version famille » (phase 1, 2026-12-30)

> Contexte de réflexion, rien n'est figé. Seul Kinder fige. Aucun code modifié.

## Demande de Kinder (2026-12-30)
- Renommer le dossier du projet comme l'application.
- Écran de jeu : bouton de retour à l'accueil (manque confirmé : aucun retour dans `lib/ecrans/ecran_jeu.dart`).
- « Jouer » mène à une carte en forme de chemin, avec de petits éléments décoratifs ; vue sur le niveau actuel, défilement libre, puis entrée dans le niveau.
- Fin de niveau : petite fenêtre qui propose d'avancer ou de revenir en arrière.
- Jusqu'à 3 étoiles par niveau ; chaque « bonus » utilisé en coûte une ; niveau rejouable pour gagner les étoiles manquantes ; coût peu élevé pour ne jamais bloquer.
- Un niveau trop dur peut être sauté, puis repris.
- Version spéciale pour la testeuse, sa grand-mère : tous les 10 niveaux, une grille spéciale dont le fond est une photo de famille fournie par Kinder. Module retiré d'une version publiée.
- Style à affiner : blocs de texte, Sources, définitions, écran de jeu (plus professionnel, plus précis).
- Certains mots bonus valides ont une définition bizarre.

## Constats vérifiés
- Mots bonus : sur les 500 grilles, 9 943 mots bonus différents possibles, dont 7 399 sans définition. En comptant grille par grille : 20 832 cas sur 31 777, soit 66 %. L'écran affiche « Pas de définition pour ce mot. »
- Grille 2 (capture de Kinder) : 45 bonus possibles, 28 sans définition (tua, bute, eut, abua...).
- Causes, sur les 7 399 : 2 297 sont la forme d'un mot déjà défini (tua, de tuer) ; 1 753 la forme d'un mot non défini ; 3 196 ont seulement des sens écartés (vieillis, régionaux...) ; 153 n'ont rien dans l'extrait.
- 4 883 des 9 943 mots bonus sont absents de Lexique : mots très rares.
- Définitions bizarres vues : âne (« Étau d'ébéniste »), tire (héraldique), béta (passage pour quitter l'école), int (informatique).
- Cause à l'affichage : `Dictionnaire.fiches` ne montre que les écritures définies et ne rattache pas une forme à son mot de base. La source `extrait.jsonl.gz` contient déjà ce rattachement (`form_of`).
- La progression ne garde que la grille en cours (`lib/donnees/progression.dart`) : étoiles et niveaux finis demandent un nouvel enregistrement.
- Dossier : `Mello` est libre à côté. Le renommage se fait hors de toute session ouverte dans le dossier. Le nom interne `mots_du_large` figure dans `pubspec.yaml` et les tests ; ni Pilotage ni la méthode ne citent le dossier.

## Contradictions avec PROJET_CONTEXTE (à ajuster par décision de Kinder)
- Section 6 : « dossier et noms internes inchangés » / demande de renommer le dossier.
- Section 6 : « Trois aides gratuites et illimitées » / une aide coûte une étoile.
- Section 4, hors scope : « collection d'images » et « Publication sur le Play Store » / photos de famille et version publiée évoquée. À préciser.

## Question posée, sans réponse
Les étoiles servent-elles seulement de note au niveau, sans réserve à dépenser ?
Proposition : oui. Chaque niveau part de 3 étoiles, « Une lettre » et « Une case » en retirent une, jamais sous 0, l'aide reste possible à 0, « Mélanger » est gratuit, le meilleur score est gardé en rejouant.

## Indécidés suivants, un par un
1. Photo : seulement sur les niveaux 10, 20, 30..., ou gardée jusqu'à la suivante ? Combien de photos (50 pour 500 niveaux, ou reprises en boucle) ?
2. Photos de famille : hors du dépôt, et absentes de toute version publiée.
3. Mots bonus : proposition, afficher « tua : forme de tuer » avec la définition de tuer, corriger les définitions bizarres ; sort des mots très rares à décider.
4. Niveaux au-delà du niveau actuel : libres, ou ouverts seulement en finissant ou en sautant ?
5. Progression actuelle de la testeuse : la conserver, et avec combien d'étoiles pour les niveaux déjà finis ?
6. Renommage : dossier seul, ou aussi les noms internes ? L'identifiant Android ne doit pas changer, sinon la progression installée est perdue.

## Réponses de Kinder (2026-12-30, phase 2)
- Étoiles : seulement une note au niveau, aucune réserve à dépenser.
- Un niveau peut être sauté, pour ne jamais être bloqué.
- Aucune progression à conserver : c'est Kinder qui teste pour l'instant.
- Photos : Kinder les dépose dans `assets/photos/` (dossier créé, contenu exclu du dépôt).
- La réflexion continue dans la même conversation jusqu'au plan figé, malgré le seuil de contexte.
- Photos : niveaux 10, 20, 30... seulement ; affichées en plein écran quand la grille spéciale est finie.
- Plan proposé : section 9 de `PROJET_CONTEXTE.md`.
