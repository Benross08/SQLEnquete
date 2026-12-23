-- =====================================================================
--  CORRIGÉ : ne pas donner aux joueurs
--  Les numéros correspondent aux étapes de enquete.md.
--  L'étape 8 casse la boucle : relancer jour_sans_fin.sql avant de jouer.
-- =====================================================================
SET NAMES utf8mb4;
USE jour_sans_fin;

-- Étape 1 : 6 lignes, toutes à la date du 12 mai 2026.
SELECT * FROM mardi;

-- Étape 2 : Renée Cuche, la concierge, à 06:30.
SELECT pa.heure, pe.prenom, pe.nom, l.nom AS lieu, pa.sens
FROM passage pa
JOIN personne pe ON pe.id = pa.personne_id
JOIN lieu l ON l.id = pa.lieu_id
WHERE pa.numero_mardi = 1
ORDER BY pa.heure;

-- Étape 3a : les 4 cours de maths ont eu deux profs différents.
SELECT classe, heure_debut, branche, COUNT(DISTINCT prof_id) AS nb_profs
FROM cours
GROUP BY classe, heure_debut, branche
HAVING COUNT(DISTINCT prof_id) > 1;

-- Étape 3b : Alain Monnard est remplacé par Nadia Blondel le mardi 3.
SELECT c.numero_mardi, c.classe, c.heure_debut, p.prenom, p.nom
FROM cours c
JOIN personne p ON p.id = c.prof_id
WHERE c.branche = 'Mathématiques'
ORDER BY c.numero_mardi, c.heure_debut;

-- Étape 3c : un apprenti lui a renversé son café dessus. Fausse piste,
-- mais l'apprenti savait ce qui allait arriver.
SELECT p.prenom, p.nom, t.texte
FROM temoignage t
JOIN personne p ON p.id = t.personne_id
WHERE t.numero_mardi = 3;

-- Étape 4a : le badge de Loris Gander, mardi 4 à 12:21.
SELECT pa.numero_mardi, pa.heure, pe.prenom, pe.nom, pe.classe
FROM passage pa
JOIN personne pe ON pe.id = pa.personne_id
JOIN lieu l ON l.id = pa.lieu_id
WHERE l.nom = 'Local serveur';

-- Étape 4b : une minute plus tard, Loris paie son repas à la cafétéria.
SELECT a.heure, a.article
FROM achat a
JOIN personne p ON p.id = a.personne_id
WHERE p.prenom = 'Loris' AND a.numero_mardi = 4;

-- Étape 4c : il a prêté son badge à quelqu'un de l'INF4.
SELECT t.texte
FROM temoignage t
JOIN personne p ON p.id = t.personne_id
WHERE p.prenom = 'Loris';

-- Étape 5 : Théo Baillif (6 heures différentes) et Renée Cuche (2).
-- Renée a ouvert plus tôt à cause d'un apprenti (témoignage du mardi 6).
SELECT p.prenom, p.nom, p.classe, COUNT(DISTINCT pa.heure) AS nb_heures
FROM passage pa
JOIN personne p ON p.id = pa.personne_id
JOIN lieu l ON l.id = pa.lieu_id
WHERE l.nom = 'Entrée principale' AND pa.sens = 'entrée'
GROUP BY p.id, p.prenom, p.nom, p.classe
HAVING COUNT(DISTINCT pa.heure) > 1;

-- Étape 6 : Théo boit 1, 2, 3, 4, 5 puis 6 cafés.
SELECT a.numero_mardi, p.prenom, p.nom, COUNT(*) AS nb_cafes
FROM achat a
JOIN personne p ON p.id = a.personne_id
WHERE a.article = 'Café'
GROUP BY a.numero_mardi, p.id, p.prenom, p.nom
ORDER BY p.nom, a.numero_mardi;

-- Étape 7a : le script part du poste C204-07 à 23:58.
SELECT heure, machine, message
FROM journal
WHERE numero_mardi = 1
ORDER BY heure;

-- Étape 7b : c'est le poste de Théo. Son TPI passe de 812 à 4207 lignes.
SELECT t.numero_mardi, p.prenom, p.nom, t.titre, t.nb_lignes, t.statut
FROM tpi t
JOIN personne p ON p.id = t.apprenti_id
WHERE t.poste = 'C204-07'
ORDER BY t.numero_mardi;

-- Étape 8 : rendre le TPI de Théo le mardi 6. Son id se lit d'abord.
SELECT id FROM tpi WHERE poste = 'C204-07' AND numero_mardi = 6;   -- 23
UPDATE tpi SET statut = 'rendu' WHERE id = 23;
SELECT * FROM demain;

-- Bonus : Elsa Brodard, 08:12 au lieu de 07:57 le mardi 5.
SELECT pa.numero_mardi, p.prenom, p.nom, p.classe, pa.heure
FROM passage pa
JOIN personne p ON p.id = pa.personne_id
JOIN lieu l ON l.id = pa.lieu_id
WHERE l.nom = 'Salle B12' AND p.classe = 'POL3'
ORDER BY p.nom, pa.numero_mardi;
