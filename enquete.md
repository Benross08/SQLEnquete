# Le jour sans fin

Mardi 12 mai 2026, à l'ETML. Il pleut, il y a du papet vaudois à la cafétéria et l'imprimante est en panne. Comme hier. Et comme avant-hier.

L'école revit le même mardi en boucle et personne ne s'en rend compte. La base de données, elle, a tout gardé. Chaque journée y est enregistrée, porte par porte et café par café.

Quelqu'un se souvient de tout. **Compare les mardis, trouve cette personne et fais arriver mercredi.**

## Les tables

| Table | Contenu |
|---|---|
| `mardi` | Les mardis enregistrés |
| `personne` | Les apprentis, les profs et le personnel |
| `lieu` | Les salles, les ateliers et l'entrée |
| `cours` | L'horaire de chaque classe |
| `passage` | Chaque badge présenté à une porte |
| `achat` | Les achats à la cafétéria |
| `reservation` | Les salles réservées |
| `temoignage` | Ce que les gens ont raconté |
| `journal` | Les messages des machines de l'école |
| `tpi` | L'état des TPI à la fin de chaque mardi |

Presque toutes les tables ont une colonne `numero_mardi`. C'est elle qui permet de comparer les journées.

## L'enquête

### 1. Quel jour on est ?

Affiche les mardis. Combien y en a-t-il, et qu'ont-ils en commun ?

### 2. Une journée normale

Déroule le mardi n° 1 dans l'ordre des heures : qui passe où ? Qui arrive en premier à l'école ?

<details><summary>Indice</summary>

`passage` contient des numéros. Il faut deux `JOIN` pour obtenir les noms des personnes et des lieux, puis un `ORDER BY`.
</details>

### 3. Un cours qui change

L'horaire devrait être le même chaque mardi. Dans une branche, ce n'est pas le cas. Laquelle, quel mardi, et que raconte la personne concernée ?

<details><summary>Indice</summary>

`COUNT(DISTINCT prof_id)` compte les profs différents. Regroupe par classe et par heure, puis garde les groupes qui en ont plus d'un avec `HAVING`.
</details>

### 4. Le badge impossible

Un seul badge est entré dans le local serveur. À qui est-il ? Que faisait cette personne à ce moment-là ?

<details><summary>Indice</summary>

Cherche ses achats du même mardi, puis son témoignage.
</details>

### 5. Ceux qui n'arrivent pas à la même heure

Qui n'arrive pas à l'école à la même heure chaque mardi ? Il y a deux noms. Pour l'un des deux, il existe une bonne explication.

<details><summary>Indice</summary>

Ne garde que les entrées par l'entrée principale, puis compte les heures différentes de chaque personne.
</details>

### 6. Un café de trop

Compte les cafés de chaque personne, mardi par mardi. Qu'est-ce que tu remarques ?

### 7. Ce qui se passe à 23 h 58

Lis le journal des machines. Qu'est-ce qui relance la boucle ? À qui est ce poste, et qu'est-ce que cette personne gagne à revivre le même jour ?

### 8. Faire arriver mercredi

Tu sais qui, et tu sais pourquoi. Il manque une seule action pour arrêter la boucle au dernier mardi. Fais-la avec un `UPDATE`, puis vérifie :

```sql
SELECT * FROM demain;
```

Fais attention au `WHERE`. En cas d'erreur, relance `jour_sans_fin.sql` pour recommencer.

### Bonus

Le mardi 5, quelqu'un arrive en retard à son cours de 08:00 en salle B12. Qui, et à cause de quoi ?
