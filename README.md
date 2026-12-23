# SQLEnquête

**Le jour sans fin** : l'ETML revit le même mardi en boucle. Le joueur compare les journées dans la base de données pour trouver qui se souvient de tout.

| Fichier | Pour qui |
|---|---|
| `jour_sans_fin.sql` | Crée la base (contient la solution, à ne pas lire avant de jouer) |
| `enquete.md` | L'énoncé à donner aux joueurs, en 13 étapes |
| `corrige.sql` | Les réponses, pour nous |

## Installer la base

Il faut MySQL 8. Dans MySQL Workbench :

1. Ouvre `jour_sans_fin.sql` avec **File > Open SQL Script**.
2. Exécute tout le script avec l'éclair.
3. Actualise la liste **Schemas** : `jour_sans_fin` apparaît.
4. Teste avec `SELECT * FROM jour_sans_fin.mardi;`. Tu dois voir 6 lignes.

En ligne de commande :

```bash
mysql -u root -p --default-character-set=utf8mb4 < jour_sans_fin.sql
```

Le script supprime et recrée la base `jour_sans_fin`. On peut donc le relancer autant de fois qu'on veut.

## Comment la base est faite

Le script suit trois étapes, dans cet ordre :

1. **Créer les tables** avec `CREATE TABLE`. Une table par sujet : les personnes, les salles, les badges...
2. **Remplir ce qui ne change jamais** avec `INSERT` : les personnes, les salles, les comptes et les postes.
3. **Remplir les six mardis** avec `INSERT`. Chaque ligne porte un `numero_mardi`. Le mardi 1 est la journée normale, et les lignes marquées `-- différence` sont les indices et les fausses pistes.

Les tables sont reliées par des numéros. `badge.personne_id = 5` veut dire « la personne n° 5 », et une jointure retrouve son nom.

```mermaid
erDiagram
  mardi ||--o{ journee : numero_mardi
  personne ||--o{ journee : personne_id
  salle ||--o{ journee : salle_id
  personne ||--o{ cours : personne_id
  salle ||--o{ cours : salle_id
  personne ||--o{ achat : "acheteur_id et beneficiaire_id"
  salle ||--o{ achat : salle_id
  personne ||--o{ badge : personne_id
  salle ||--o{ badge : salle_id
  salle ||--o{ incident : salle_id
  personne ||--o{ reservation : personne_id
  salle ||--o{ reservation : salle_id
  personne |o--o{ compte : personne_id
  salle ||--o{ poste : salle_id
  compte ||--o{ journal_serveur : compte_id
  poste ||--o{ journal_serveur : poste_id
  personne ||--o{ note : personne_id
  personne ||--o{ devoir : personne_id
  personne ||--o{ page_web : personne_id
  page_web ||--o{ erreur : page_id
```

Pour garder le schéma lisible, `mardi` n'est relié qu'à `journee`. Il l'est aussi à toutes les autres tables qui ont un `numero_mardi`.

## Modifier l'histoire

Un même événement peut être dans plusieurs tables. Par exemple, le café de Tranquillet est dans `journee` et dans `achat` : il faut changer les deux. Relance ensuite le script, puis `corrige.sql`, pour vérifier les réponses.
