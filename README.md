# SQLEnquête

**Le jour sans fin** : l'ETML revit le même mardi en boucle. Le joueur compare les journées dans la base de données pour trouver qui se souvient de tout, puis casse la boucle.

| Fichier | Pour qui |
|---|---|
| `jour_sans_fin.sql` | Crée la base (contient la solution, à ne pas lire avant de jouer) |
| `enquete.md` | L'énoncé à donner aux joueurs |
| `corrige.sql` | Les réponses, pour nous |

## Installer la base

Il faut MySQL 8. Dans MySQL Workbench, ouvre `jour_sans_fin.sql` et exécute tout le script. En ligne de commande :

```bash
mysql -u root -p --default-character-set=utf8mb4 < jour_sans_fin.sql
```

Le script supprime et recrée la base `jour_sans_fin`. Le relancer remet l'enquête à zéro.

## Modifier l'histoire

- **Partie 2** du script : la journée type. Un changement ici s'applique à tous les mardis.
- **Partie 4** : les différences entre les mardis, avec un commentaire pour chacune.

Après un changement, relance le script et `corrige.sql` pour vérifier que les réponses tiennent toujours.

## Références à vérifier

Les noms des personnes, les classes (INF4, POL3...), les salles, les horaires de cours et les prix sont inventés. À remplacer par vos vraies références ETML, mais gardez des noms inventés pour les personnes.
