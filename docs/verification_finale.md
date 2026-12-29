PROMPT DE VÉRIFICATION — Première version — projet Mello
TYPE : finale

Tu es le vérificateur. Tu n'as pas codé cette mission. Tu ne modifies aucun fichier et tu ne corriges rien. Tu ne lis jamais V:\DEV\keys ni android/key.properties.

Projet : `V:\DEV\PROJETS\applications_mobile\Mots_du_Large`, branche `mission/premiere-version`.

CRITÈRES DE FIN DE MISSION (section 9 de PROJET_CONTEXTE.md, validés par Kinder) :
- F1. Téléphone en mode avion : le jeu s'ouvre et une grille se joue en un appui depuis l'accueil
- F2. Glisser sur les lettres place les mots dans la grille, accents compris
- F3. Un vrai mot hors grille est compté en bonus ; un mot inconnu donne un message doux, sans pénalité
- F4. Les trois aides marchent, sans limite, sans pièces
- F5. Chaque mot trouvé, dernier compris, ouvre sa définition avec sa source
- F6. Fermer puis rouvrir ramène à la même grille, dans le même état
- F7. Sur les 10 premières grilles, on voit 2 roues de 5 lettres, 6 roues de 6 et 2 roues de 7
- F8. Aucune publicité, aucun achat, aucun compte ; la page « Sources » est présente
- F9. Les lettres et les boutons se lisent sans effort, même avec le texte agrandi d'Android
- F10. Le fichier d'installation s'installe et s'ouvre sur un téléphone Android

CONTRÔLE RAPIDE (R10) : 1. le projet se lance et l'écran d'accueil (« Mello », « Jouer », « Sources ») s'affiche ; 2. « Jouer » ouvre la grille 1.

CE QUI A ÉTÉ FAIT ET TESTÉ (tests verts à chaque étape) :
1. Base de mots et définitions : contrôle automatique des règles, `docs/mots.html`.
2. 500 grilles : contrôle automatique, `docs/grilles.html`, relues par Kinder (« Rien ne me gêne »).
3 à 7. Jouer une grille, bonus et mot inconnu, trois aides, définitions, enchaînement et progression gardée : `flutter test`.
8. Habillage bord de mer : `flutter test` et captures.
9. Page « Sources », nom « Mello », signature : `flutter test` et capture.
10. Banc, parcours complet, fichier d'installation.
N1 à la clôture : contrôles de `outils/` verts, `flutter analyze` propre, `flutter test` 41/41.

NOUVEAUTÉS À VÉRIFIER EN PRIORITÉ :
- Tout est neuf (création). Première compilation « release » et premier passage sur appareil à l'étape 10.
- Corrigé à l'étape 10 : `android/app/build.gradle.kts` (import manquant, la signature ne compilait pas) ; `integration_test/parcours_test.dart` (attente de la partie gardée).
- Base de données ou migration touchée : non.

LIMITES DÉJÀ CONNUES (notées, pas à redécouvrir ; à juger seulement si elles font échouer un critère) :
- Plus grande grille : cases d'environ 22 points en jeu normal (« Une case » les agrandit) ; texte des boutons plafonné avec le texte agrandi.
- Environ 1 définition sur 10 imparfaite (accepté) ; bonus « MADE » peu utile ; injure ayant aussi un sens courant et suites comme « zzz » acceptées en bonus ; formes bonus conjuguées ou plurielles sans définition.
- La formule de citation propre à Lexique 4 n'est pas reprise sur la page « Sources ».
- Le parcours complet ne joue ni le bonus, ni le mot inconnu, ni « Une lettre » et « Une case », ni la page « Sources » : ces points sont couverts par `test/`.

PREUVES À LIRE :
- Code : `lib/`, `test/`, `integration_test/parcours_test.dart`, `assets/`, `android/app/`.
- Résumé du banc (N3) : `docs/banc.md`, VERT, version du code 5dc20a9 (les enregistrements suivants ne touchent que des documents).
- Fichier d'installation : `build/app/outputs/flutter-apk/app-release.apk`, 43 202 345 octets (41,2 Mo), version 1.0.0 (1), Android 7.0 et plus. Signature `CN=Mello, C=FR` (pas la clé de débogage), SHA-256 `0f851694a40b0a7152e60bbadb8d1dead41c83a42e201856f6f8227da3ffcd34`. Aucune permission Internet. Nom affiché « Mello ».
- Contrôle de l'installation : installé sur l'émulateur en mode avion, l'accueil s'affiche.
- Design touché : oui (étapes 8 et 9) ; captures dans `docs/captures/`.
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
