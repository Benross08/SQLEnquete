# Le jour sans fin

**Qui es-tu ?** Tu es apprenti informaticien à l'ETML. Nous sommes mercredi matin.

**Que s'est-il passé ?** Toute l'école a revécu la journée d'hier, mardi, **36 fois de suite**. Chaque soir, au lieu de passer à mercredi, le même mardi recommençait. Ce matin, mercredi est enfin arrivé et personne ne se souvient de rien. Une seule personne sait tout, car c'est elle qui a provoqué la boucle.

**Qu'as-tu pour enquêter ?** La base de données de l'école, `jour_sans_fin`. Elle a gardé la trace des 36 mardis : les cours, les cafés achetés, les passages de badge, les pannes, les salles réservées et le matériel emprunté.

**Comment trouver ?** Le mardi 1 est la journée normale. Les autres mardis lui ressemblent, mais parfois un détail change : quelqu'un arrive plus tard ou va dans une autre salle. Ces différences sont tes indices. Certaines sont de fausses pistes.

**Ta mission :** réponds aux 18 questions avec des requêtes SQL, sans jamais modifier la base. À la fin, tu dois pouvoir dire **qui** a provoqué la boucle, **pourquoi**, et **comment** elle s'est arrêtée.

`SELECT`, `WHERE`, `JOIN`, `ORDER BY`, `COUNT` et `GROUP BY` suffisent. Aucun mardi ne donne la réponse à lui seul : il faut les croiser.

## Les tables

| Table | Contenu |
|---|---|
| `mardi` | Les mardis enregistrés |
| `personne` | Les personnes de l'école |
| `salle` | Les salles, la cantine et l'entrée |
| `journee` | Le programme habituel : qui, où et à quelle heure |
| `cours` | Les cours donnés, avec leur heure de fin réelle |
| `presence` | Les profs qui assistent au cours ou au pitch de quelqu'un d'autre |
| `achat` | Les boissons et les repas : qui paie et pour qui |
| `badge` | Les badges des salles serveur et de la sortie de l'école. Après 18:00, on sort sans badge : rien n'est noté |
| `incident` | Les pannes et les problèmes |
| `reservation` | Les salles réservées |
| `pret` | Le matériel et les livres empruntés |
| `compte` | Les comptes informatiques et leur propriétaire |
| `poste` | Les ordinateurs et leur salle |
| `journal_serveur` | Ce que chaque compte fait sur chaque poste |
| `note` | L'heure où les notes d'un test sont enregistrées |
| `devoir` | Les messages des profs à leurs élèves |
| `version` | L'état d'une page web à la fin de chaque mardi |
| `erreur` | Les erreurs qui restent dans chaque version |

Une colonne en `_id` contient le numéro d'une ligne d'une autre table : `badge.salle_id` correspond à `salle.id`. Presque toutes les tables ont aussi un `numero_mardi`, qui permet de comparer les journées.

## Acte 1 : des gens bizarres

**1.** Combien de mardis sont enregistrés pour chaque date ?

**2.** Qui fait quoi, où et à quelle heure le mardi 1 ? C'est la journée normale.

**3.** Combien de fois Tranquillet achète-t-il son café à chaque heure ? Pourquoi change-t-il d'heure une fois ? Compte bien : il y a un détail à garder pour plus tard.

<details><summary>Indice</summary>

Compare la fin de son cours et l'heure de son achat. Les deux tables doivent parler de la même personne **et** du même mardi.
</details>

**4.** Un des mardis, Patchoud reste plus longtemps en salle serveur. Pourquoi ?

<details><summary>Indice</summary>

Cherche un incident du même mardi, dans la même salle.
</details>

**5.** Combien de fois Verrouz badge-t-il dans chaque salle serveur ? Pourquoi change-t-il de salle un jour ?

<details><summary>Indice</summary>

Il y a deux salles dans cette histoire : celle du badge et celle de l'incident. Il faut donc joindre `salle` deux fois, avec deux alias.
</details>

## Acte 2 : le coupable idéal

**6.** À 23:59, une sauvegarde est restaurée. Avec le compte de qui, et combien de fois ? Est-ce que ça arrive tous les mardis ?

**7.** À quelle heure cette personne quitte-t-elle l'école, et combien de fois à cette heure ? Est-ce que ça colle ?

**8.** Dans quelle salle se trouve le poste qui lance la restauration ? Lis aussi le journal de ce poste sur une journée : quelque chose manque.

**9.** Qui passe dans cette salle pendant la journée, et combien de fois ? Combien de suspects reste-t-il ?

## Acte 3 : la page qui n'oublie rien

<details><summary>À ouvrir seulement après l'étape 9</summary>

**10.** Une page web survit à la boucle. Combien d'erreurs a-t-elle chaque mardi, et où est-elle enregistrée ?

*Indice : `JOIN` ne garde que les mardis qui ont au moins une erreur. Compte tes lignes : si un mardi manque, qu'est-ce que ça veut dire ?*

**11.** Qui a emprunté cet objet ?

**12.** Qui assistait à un cours ou à un pitch les mardis où un morceau de code a été ajouté à la page ?

*Indice : `morceau` est `NULL` quand rien n'a été ajouté. On teste ça avec `IS NOT NULL`.*

**13.** Qu'est-ce que cette personne a emprunté d'autre ?

**14.** Quelle salle a-t-elle réservée, et quand ?
</details>

## Acte 4 : la personne qui se souvient

<details><summary>À ouvrir seulement après l'étape 14</summary>

**15.** Qui parle des notes du test avant qu'elles soient enregistrées ?

*Indice : `WHERE` peut comparer deux colonnes, et `LIKE '%mot%'` cherche un mot dans un texte.*

**16.** Qui paie une boisson pour quelqu'un d'autre ? Repense au détail de l'étape 3.

*Indice : il faut joindre `personne` deux fois, une fois pour la personne qui paie et une fois pour celle qui boit.*

**17.** Les soirs où la sauvegarde est restaurée, combien de fois chaque personne a-t-elle badgé pour sortir de l'école ? Un nom manque : lequel ?

*Indice : joins `badge` et `journal_serveur` sur le même mardi. Quelqu'un qui est déjà parti ne peut pas lancer la restauration.*

**18.** Quels morceaux de code ont été ajoutés à la page, dans l'ordre, et par qui ? Mets-les bout à bout : que fait cette ligne ? Et pourquoi la page n'est-elle réparée que le mardi 36 ?

*Indice : aucune colonne ne donne le nom. Pars de l'endroit où la page est enregistrée, comme aux étapes 10 et 11. Pour le retard, lis les erreurs à partir du mardi 30.*

### Ta réponse finale

Donne le nom de la personne, sa raison, les étapes de son plan dans l'ordre et la ligne de code complète.

<details><summary>La fin, à ouvrir quand tu as ta réponse</summary>

Balisier voulait montrer une page parfaite à son cours de HTML. Il lui manquait une seule chose : une div centrée. Il a donc refusé que mercredi arrive. Chaque soir, il restaurait la sauvegarde du matin avec la session que Planchoud avait oublié de fermer.

Il lui a fallu 30 mardis pour trouver tous les morceaux de code, et six de plus pour les mettre dans le bon ordre. Le mardi 36, la div est enfin centrée. Il rentre chez lui et laisse passer minuit.

Mercredi, il offre le café à toute l'école et montre sa page à tout le monde. Puis il l'ouvre sur son téléphone.

La div n'est plus centrée.
</details>
</details>
