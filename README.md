# SQLEnquête

**Le jour sans fin** : l'ETML revit le même mardi en boucle. Le joueur croise 36 journées dans la base de données pour trouver qui se souvient de tout.

| Fichier | Pour qui |
|---|---|
| `jour_sans_fin.sql` | Crée la base (contient la solution, à ne pas lire avant de jouer) |
| `enquete.md` | L'énoncé à donner aux joueurs, en 18 étapes |
| `corrige.sql` | Les réponses, pour nous |
| `reponses-prof.md` | Les réponses à taper sur le site, pour que le prof teste vite (à retirer avant la version finale) |
| `index.html` | Le site des joueurs : histoire, installation et 18 questions à corriger en direct. La fin y est chiffrée |
| `version-groupe.7z` | Une archive protégée par mot de passe, pour notre groupe |

## Installer la base

Avec le MySQL du cours dans Docker (ici, le conteneur s'appelle `mysql`), depuis le dossier du fichier. Ces commandes marchent aussi dans PowerShell :

```bash
docker start mysql
docker cp jour_sans_fin.sql mysql:/tmp/
docker exec mysql mysql -uroot -proot --default-character-set=utf8mb4 -e "source /tmp/jour_sans_fin.sql"
```

Pour ouvrir la base :

```bash
docker exec -it -e LANG=C.UTF-8 mysql mysql -uroot -proot --default-character-set=utf8mb4 jour_sans_fin
```

Le premier `mysql` est le nom du conteneur, le deuxième est le programme à lancer dedans.

`SELECT * FROM mardi;` doit donner 36 lignes.

Avec MySQL Workbench : ouvre `jour_sans_fin.sql` avec **File > Open SQL Script**, exécute tout avec l'éclair, puis actualise la liste **Schemas**.

Le script supprime et recrée la base `jour_sans_fin`. On peut donc le relancer autant de fois qu'on veut.

## Comment la base est faite

Le script suit cet ordre :

1. **Créer les tables** avec `CREATE TABLE`. Une table par sujet : les personnes, les salles, les badges...
2. **Remplir ce qui ne change jamais** avec `INSERT` : les personnes, les salles, les comptes et les postes.
3. **Écrire le mardi 1**, la journée normale, avec `INSERT`.
4. **Copier le mardi 1** sur les mardis 2 à 36 avec `INSERT ... SELECT`. Personne n'écrit 36 journées à la main.
5. **Changer 21 mardis**, un bloc par mardi. `[PLAN]` marque ce que fait le coupable, `[FAUSSE PISTE]` ce qui trompe le joueur et `[ALIBI]` ce qui innocente quelqu'un.
6. **Ajouter la page web** et ses erreurs, mardi par mardi.

Les tables sont reliées par des numéros. `badge.personne_id = 5` veut dire « la personne n° 5 », et une jointure retrouve son nom.

```mermaid
erDiagram
  mardi ||--o{ journee : numero_mardi
  personne ||--o{ journee : personne_id
  salle ||--o{ journee : salle_id
  personne ||--o{ cours : personne_id
  salle ||--o{ cours : salle_id
  personne ||--o{ presence : personne_id
  salle ||--o{ presence : salle_id
  personne ||--o{ pret : personne_id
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
  mardi ||--o{ version : numero_mardi
  version ||--o{ erreur : version_id
```

Pour garder le schéma lisible, `mardi` n'est relié qu'à `journee` et à `version`. Il l'est aussi à toutes les autres tables qui ont un `numero_mardi`.

## Modifier l'histoire

- **Pour tous les mardis** : change la partie 3 du script.
- **Pour un seul mardi** : change son bloc dans la partie 5. Pour le déplacer, change son numéro partout dans le bloc.
- **Pour les morceaux de code et les erreurs** : change la partie 6. Les mardis 4, 9, 14, 19, 25, 30 et 36 doivent rester d'accord avec la partie 5.

Un même événement peut être dans plusieurs tables. Par exemple, le café de Tranquillet est dans `journee` et dans `achat`. Relance ensuite le script, puis `corrige.sql`, pour vérifier les réponses.
