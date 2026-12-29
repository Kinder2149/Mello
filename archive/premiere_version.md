# Mello — mission « Première version » (close le 2026-12-30)

## Plan et critères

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
