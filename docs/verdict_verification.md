# Verdict de la vérification finale « Version famille » (2026-12-30)

Session neuve, sans droit de modification. Aucun critère échoué. Les tests n'ont pas été rejoués : code, parcours, banc (`docs/banc.md`, vert à 07:31) et captures lus.

| Critère | Verdict |
|---|---|
| F1 à F5 | réussis |
| F6 photo de famille au niveau 10 | non vérifié : aucune photo déposée ; fonctionne avec une image d'essai, la lecture de vraies photos n'est exercée par aucun test |
| F7, F8 | réussis |
| F9 garder après fermeture | non vérifié : le parcours reconstruit l'application sans arrêter le programme sur l'appareil |

Autres points non vérifiés : fichier famille installé sur aucun appareil.

## Réserves visuelles (aucune ne fait échouer un critère)

- Grille petite sur petit écran (déjà en idée parquée) : le point le plus gênant pour la testeuse.
- « Case −1 » et « Lettre −1 » touchent presque les bords en texte doublé.
- Le niveau 10 fermé n'a pas de cadenas.
- « made » : « Fruit du Saba senegalensis », peu parlant.

## Question pour Kinder

Après un niveau fini puis « Carte », le niveau en jaune reste le dernier joué, pas le suivant : est-ce voulu ?

## Test de Kinder

Installer `build/app/outputs/flutter-apk/app-famille-release.apk`.

1. « Jouer » : le chemin, faire défiler, toucher le niveau 1.
2. Trouver un mot, « Carte », « Accueil », « Jouer », niveau 1 : le mot est toujours là.
3. « Lettre » une fois puis finir : 2 étoiles. « Rejouer » et finir sans aide : 3 étoiles.
4. Niveau 2 : tracer T-U-A, « Bonus 1 », puis « Bonus » : « forme de tuer ».
5. « Passer » : le niveau 3 s'ouvre ; le 2 est marqué « Passé » et se rouvre.
6. « Lettre » quatre fois : 0 étoile, les aides marchent encore.
7. Niveau 10 : bord de mer sans photo, normal tant qu'aucune photo n'est déposée.
8. Fermer depuis les applications récentes, rouvrir : mêmes étoiles, même niveau.
9. Agrandir le texte d'Android et revoir les écrans.
