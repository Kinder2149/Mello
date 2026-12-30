PROMPT DE VÉRIFICATION — Version famille — projet Mello
TYPE : finale

Tu es le vérificateur. Tu n'as pas codé cette mission. Tu ne modifies aucun fichier et tu ne corriges rien. Tu ne lis jamais V:\DEV\keys ni android/key.properties, et tu n'ouvres jamais assets/photos/.

Projet : `V:\DEV\PROJETS\applications_mobile\Mello`, branche `mission/version-famille`.

CRITÈRES DE FIN DE MISSION (section 9 de PROJET_CONTEXTE.md, validés par Kinder) :
- F1. « Jouer » ouvre le chemin sur le niveau actuel ; il défile et un niveau ouvert se lance d'un appui
- F2. Depuis une grille, on revient au chemin puis à l'accueil, et la grille se reprend où elle en était
- F3. Finir un niveau montre 3 étoiles sans aide, 2 après une aide ; le rejouer sans aide donne les 3
- F4. « Passer » ouvre le niveau suivant ; le niveau passé reste jouable plus tard
- F5. Même à 0 étoile, les aides marchent : aucun niveau ne bloque
- F6. Le niveau 10 a une photo de famille en fond, montrée en plein écran à la fin
- F7. Au niveau 2, « tua » est compté en bonus et s'explique par « tuer »
- F8. Accueil, chemin, jeu, fin, définitions et Sources ont le même style, lisible avec le texte agrandi
- F9. Fermer puis rouvrir garde les étoiles et le niveau actuel

CONTRÔLE RAPIDE (R10) : 1. le projet se lance et l'écran d'accueil (« Mello », « Jouer », « Sources ») s'affiche ; 2. « Jouer » ouvre le chemin, et un appui sur le niveau actuel ouvre sa grille.

CE QUI A ÉTÉ FAIT ET TESTÉ (tests verts à chaque étape) :
1. Projet renommé en Mello — tests existants.
2. Mots bonus et définitions — contrôle automatique, `docs/bonus.html`.
3. Étoiles, niveaux passés, progression par niveau — `flutter test`.
4. Le chemin — `flutter test` et captures.
5. L'écran de jeu — `flutter test` et captures.
6. La fin de niveau — `flutter test` et captures.
7. Niveaux spéciaux avec photo, deux versions (famille, publique) — `flutter test`, contrôle de la version publique, captures avec images d'essai.
8. Accueil, définitions et Sources — `flutter test` et captures.
9. Clôture : analyse propre, 66 tests Flutter, `controle.py`, `controle_grilles.py`, `controle_bonus.py` (2,6 % de mots bonus sans définition), `test_controle.py`, `test_grilles.py`, `test_controle_publique.py` verts ; banc N3 ; les deux fichiers d'installation.

NOUVEAUTÉS À VÉRIFIER EN PRIORITÉ :
- Le chemin, les étoiles, « Passer », « Rejouer », la fin de niveau, les niveaux 10, 20, 30..., le style commun. Voisins : reprise d'une grille, mots bonus, définitions.
- L'ancien comportement ne doit plus exister : « Jouer » n'ouvre plus directement une grille ; la fin n'est plus un écran entier.
- Base de données ou migration touchée : pas de base de données. La progression gardée sur le téléphone repart de zéro (décision figée).
- À l'étape 9, aucun code de l'application (`lib/`) n'a changé.

LIMITES DÉCLARÉES :
- AUCUNE PHOTO DE FAMILLE : `assets/photos/` ne contient que son mode d'emploi (choix de Kinder, elles viendront plus tard ; le fichier famille sera alors refabriqué). F6 n'est constaté qu'avec une image d'essai : avec de vraies photos, il n'est PAS constatable aujourd'hui. Sans photo, le niveau 10 du fichier livré montre le bord de mer.
- F8 : le parcours vérifie l'absence de débordement au texte doublé sur l'accueil, Sources, le chemin, le jeu, les mots bonus, la fin et les définitions ; le « même style » se juge sur les captures. Des textes sont volontairement plafonnés (boutons, fenêtre de fin à 1,6 fois).
- F9 : « fermer puis rouvrir » = l'application reconstruite et la progression relue sur l'appareil, sans arrêt du processus Android.
- Le niveau 500 n'est pas joué par le parcours (couvert par `test/`).
- La relecture des 60 définitions de `docs/bonus.html` par Kinder n'est pas encore reçue ; la définition de « made » reste à lui soumettre.

PREUVES À LIRE :
- Code : `lib/`, `test/`, `integration_test/parcours_test.dart`, `assets/` (hors `photos/`), `pubspec.yaml`, `android/app/build.gradle.kts`.
- Résumé du banc (N3) : `docs/banc.md`, VERT, 2026-12-30 07:31. Version notée « 8a05c8e + changements non enregistrés » : les changements sont le parcours et le banc, enregistrés ensuite dans le commit de clôture ; `lib/`, `assets/`, `android/` et `pubspec.yaml` sont ceux de 8a05c8e. Premier passage rouge : le parcours faisait sortir le niveau 1 de l'écran en visant le niveau 2.
- Fichier famille : `build/app/outputs/flutter-apk/app-famille-release.apk`, 44 440 959 octets, version 1.0.0 (1), SHA-256 `6d671fe130553af95ff7f7753938f346e7eb4837fb341a0d9c45f126b2aac866`, toujours présent après la fabrication publique. Non installé sur un appareil pendant cette clôture.
- Version publique : `app-publique-release.apk`, `outils/controle_publique.py` : aucune photo.
- Design touché : oui ; captures dans `docs/captures/` (accueil, chemin, jeu, fin, photo, définitions, mots bonus, Sources, texte doublé compris). Maquette : `docs/maquette_version_famille.html`.
- Liste de contrôle : `V:\DEV\CLAUDE_CONFIG\skills\conception\SKILL.md`, partie 7 (jeu : direction visuelle en section 5 de PROJET_CONTEXTE.md, pas de profil de design).

COMMENT LANCER (preuve à demander au lecteur) :
- Parcours : `python -I outils/banc.py`
- Démonstration : `python -I outils/banc.py demo` (fermer la fenêtre de l'émulateur ensuite)
- N1 : `flutter analyze`, `flutter test`

TON TRAVAIL :
1. Juge chaque critère à partir du critère, du code et des résultats des parcours. Pas de capture par défaut.
2. Design touché : regarde chaque capture de `docs/captures/` une fois et challenge le visuel.
3. Ne rejoue pas les tests des étapes.
4. Un critère que tu n'as pas pu constater n'est jamais « réussi » : « non vérifié », avec la raison.

RENDU :
- Tableau : critère | verdict (réussi / échoué / non vérifié) | ce qui a été constaté, en français
- Contrôle rapide : fait, avec ce qui a été constaté
- L'écran exact que Kinder doit utiliser pour son test, et ce qu'il doit y voir
- Puis le bilan au format R15
