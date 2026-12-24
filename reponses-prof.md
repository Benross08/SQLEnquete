# Réponses pour le prof

> **Attention, ce fichier donne toute la solution.** Il est ici pour la phase de test. Il sera retiré du dépôt, ou mis dans l'archive, pour la version finale.

Pour tester vite : ouvre <https://enquetesql.benross.ch/#questions>, copie les réponses ci-dessous dans les champs et clique sur **Vérifier**. Pas besoin d'installer la base. Les requêtes SQL complètes sont dans [`corrige.sql`](corrige.sql), avec les mêmes numéros.

Les actes 3 et 4 sont repliés sur le site : clique sur « À ouvrir après la question… ».

## Acte 1 : des gens bizarres

| Question | Champ | Réponse | Explication |
|---|---|---|---|
| 1 | Nombre de mardis | `36` | Tous ont la même date, le 12 mai 2026 |
| 2 | Nombre de lignes | `29` | La journée normale, de 08:00 à 17:00 |
| 3 | Cafés à l'heure habituelle | `34` | À 09:50. Avec celui de 10:00, cela fait 35 : il en manque un, expliqué à la question 16 |
| 3 | Mardi différent | `6` | Son cours a fini à 09:58, donc il a bu son café à 10:00. Il est innocent |
| 4 | Numéro de ce mardi | `13` | Le patch des serveurs a échoué, il a fallu le relancer. Patchoud est innocent |
| 5 | Badges en A14 | `142` | Sa salle habituelle |
| 5 | Badges en A24 | `2` | Une entrée et une sortie |
| 5 | Mardi différent | `21` | Le lecteur de badge de A14 est en panne. Verrouz est innocent |

## Acte 2 : le coupable idéal

| Question | Champ | Réponse | Explication |
|---|---|---|---|
| 6 | Propriétaire du compte | `Planchoud` | Tout semble l'accuser |
| 6 | Nombre de fois | `35` | Tous les mardis sauf le 36 |
| 7 | Heure de sortie | `17:00` | Il est déjà parti à 23:59, ce n'est donc pas lui |
| 7 | Nombre de fois | `36` | Tous les mardis |
| 8 | Salle du poste | `B12` | Le journal montre une ouverture de session à 11:05, mais jamais de fermeture |
| 9 | Passages de chaque personne | `36` | Cinq personnes passent dans cette salle |
| 9 | Suspects qui restent | `4` | Balisier, Jointet, Neuronaz et Sprintz, sans Planchoud |

## Acte 3 : la page qui n'oublie rien

| Question | Champ | Réponse | Explication |
|---|---|---|---|
| 10 | Erreurs le mardi 1 | `12` | Puis 10, 8, 6, 3 et 1. Le mardi 36 manque, car il n'y a plus d'erreur |
| 10 | Où est la page le mardi 35 | `Clé USB n° 7` | Depuis le mardi 4 |
| 11 | Qui | `Balisier` | Il emprunte la clé le mardi 4 |
| 12 | Qui | `Balisier` | |
| 12 | Numéros des mardis | `9, 14, 19` | Tranquillet n'y est pas : il est venu un mardi où la page n'a pas changé |
| 13 | Autre objet | `Livre « Le CSS sans pleurer »` | Le mardi 25 |
| 14 | Salle réservée | `B12` | La salle du poste de la question 8 |
| 14 | Numéro du mardi | `30` | |
| 14 | Heure de début | `13:30` | Jusqu'à 16:00 |

## Acte 4 : la personne qui se souvient

| Question | Champ | Réponse | Explication |
|---|---|---|---|
| 15 | Qui | `Balisier` | |
| 15 | Numéro du mardi | `33` | Il parle des notes à 08:20, mais elles sont enregistrées à 14:30 |
| 16 | Qui paie | `Balisier` | |
| 16 | Numéro du mardi | `35` | Il offre une boisson à Tranquillet et à Sprintz. C'est le café qui manquait à la question 3 |
| 17 | Nom qui manque | `Balisier` | Les huit autres sont partis au moins une fois avant une restauration |
| 18 | Par qui | `Balisier` | |
| 18 | Morceaux de code | `5` | Les mardis 9, 14, 19, 25 et 30. Il les mélange ensuite : six essais ratés, puis le bon le mardi 36 |

Les champs « note » ne sont pas corrigés par le site : ils peuvent rester vides.

## Réponse finale

- **Qui a provoqué la boucle ?** `Balisier`
- **La ligne de code complète :**

```css
display: block; width: 50%; margin: 0 auto;
```

- **Pourquoi ?** Il voulait montrer une page parfaite à son cours de HTML, et il lui manquait une div centrée.
- **Comment ?** Chaque soir à 23:59, il restaurait la sauvegarde avec la session que Planchoud avait oublié de fermer. Il gardait sa page sur la clé USB n° 7 pour ne pas perdre ses progrès.
- **Comment la boucle s'est-elle arrêtée ?** Le mardi 36, la div est enfin centrée. Il rentre chez lui sans lancer la restauration.
