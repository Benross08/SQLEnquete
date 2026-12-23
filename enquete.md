# Le jour sans fin

Mardi 12 mai 2026, à l'ETML. Balisier boit son café à 08:00, Verrouz badge en salle serveur et Tranquillet commence son cours. Comme hier. Et comme avant-hier.

L'école revit le même mardi en boucle et personne ne s'en rend compte. La base de données, elle, a tout gardé.

Quelqu'un se souvient de tout. **Compare les mardis, trouve cette personne et découvre ce qu'il lui manque pour que mercredi arrive.**

On cherche seulement dans la base, sans rien modifier. `SELECT`, `WHERE`, `JOIN`, `ORDER BY`, `COUNT` et `GROUP BY` suffisent.

## Les tables

| Table | Contenu |
|---|---|
| `mardi` | Les mardis enregistrés |
| `personne` | Les personnes de l'école |
| `salle` | Les salles, la cantine et l'entrée |
| `journee` | Qui fait quoi, où et à quelle heure |
| `cours` | Les cours donnés, avec leur heure de fin réelle |
| `achat` | Les boissons et les repas : qui paie et pour qui |
| `badge` | Les badges des salles serveur, et de l'entrée dès 16:50 |
| `incident` | Les pannes et les problèmes |
| `reservation` | Les salles réservées |
| `compte` | Les comptes informatiques et leur propriétaire |
| `poste` | Les ordinateurs et leur salle |
| `journal_serveur` | Ce que chaque compte fait sur chaque poste |
| `note` | L'heure où les notes d'un test sont enregistrées |
| `devoir` | Les messages des profs à leurs élèves |
| `page_web` | Les pages web des profs |
| `erreur` | Les erreurs de chaque page web |

Une colonne en `_id` contient le numéro d'une ligne d'une autre table : `badge.salle_id` correspond à `salle.id`. Presque toutes les tables ont aussi un `numero_mardi`, qui permet de comparer les journées.

## Acte 1 : des gens bizarres

**1.** Combien de mardis sont enregistrés pour chaque date ?

**2.** Qui fait quoi, où et à quelle heure le mardi 1 ? C'est la journée normale.

**3.** Un des mardis, Tranquillet achète son café plus tard. Pourquoi ?

<details><summary>Indice</summary>

Compare la fin de son cours et l'heure de son achat. Les deux tables doivent parler de la même personne **et** du même mardi.
</details>

**4.** Un des mardis, Patchoud reste plus longtemps en salle serveur. Pourquoi ?

<details><summary>Indice</summary>

Cherche un incident du même mardi, dans la même salle.
</details>

**5.** Le mardi 4, Verrouz change de salle serveur. Pourquoi ?

<details><summary>Indice</summary>

Il y a deux salles dans cette histoire : celle du badge et celle de l'incident. Il faut donc joindre `salle` deux fois, avec deux alias.
</details>

## Acte 2 : le coupable idéal

**6.** Chaque soir à 23:59, une sauvegarde est restaurée. Avec le compte de qui, et combien de fois ?

**7.** À quelle heure cette personne quitte-t-elle l'école, et combien de fois à cette heure ? Est-ce que ça colle ?

**8.** Dans quelle salle se trouve le poste qui lance la restauration ?

**9.** Qui passe dans cette salle pendant la journée ?

## Acte 3 : la personne qui se souvient

<details><summary>À ouvrir seulement après l'étape 9</summary>

**10.** Combien d'erreurs a la page web de Balisier, mardi après mardi ? Compare avec l'autre page web de la base.

**11.** Qui parle des notes du test avant qu'elles soient enregistrées ?

*Indice : `WHERE` peut comparer deux colonnes, et `LIKE '%mot%'` cherche un mot dans un texte.*

**12.** Qui paie une boisson pour quelqu'un d'autre, avant même que l'autre arrive ?

*Indice : il faut joindre `personne` deux fois, une fois pour la personne qui paie et une fois pour celle qui boit.*

**13.** Quelle erreur reste-t-il sur la page de Balisier le mardi 6, et quelle ligne la corrige ?

### Et mercredi ?

<details><summary>À ouvrir quand tu as la ligne de l'étape 13</summary>

Tu donnes la ligne à Balisier. La div est enfin centrée. Il ne relance pas la sauvegarde, il ferme la session de Planchoud et il rentre chez lui.

Le lendemain, c'est mercredi. Balisier offre le café à toute l'école.
</details>
</details>
