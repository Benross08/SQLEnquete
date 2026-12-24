-- =====================================================================
--  CORRIGÉ : ne pas donner aux joueurs
--  Les numéros correspondent aux étapes de enquete.md.
--  Recherche uniquement : SELECT, WHERE, JOIN, ORDER BY, COUNT, GROUP BY.
-- =====================================================================
SET NAMES utf8mb4;
USE jour_sans_fin;

-- Étape 1 : 36 mardis, tous le 12 mai 2026.
SELECT date_jour, COUNT(*) AS nb_mardis
FROM mardi
GROUP BY date_jour;

-- Étape 2 : la journée normale, 29 moments de 08:00 à 17:00.
SELECT j.heure, p.prenom, p.nom, s.nom AS salle, j.action
FROM journee j
JOIN personne p ON p.id = j.personne_id
JOIN salle s ON s.id = j.salle_id
WHERE j.numero_mardi = 1
ORDER BY j.heure;

-- Étape 3a : 34 fois à 09:50 et 1 fois à 10:00. Il manque un café
-- pour arriver à 36 : on comprend pourquoi à l'étape 16.
SELECT a.heure, COUNT(*) AS nb_cafes
FROM achat a
JOIN personne p ON p.id = a.acheteur_id
WHERE p.nom = 'Tranquillet'
GROUP BY a.heure;

-- Étape 3b : le mardi 6, son cours a fini à 09:58. Il est innocent.
SELECT c.numero_mardi, c.heure_fin AS fin_du_cours, a.heure AS heure_du_cafe
FROM cours c
JOIN personne p ON p.id = c.personne_id
JOIN achat a ON a.acheteur_id = p.id AND a.numero_mardi = c.numero_mardi
WHERE p.nom = 'Tranquillet' AND a.heure = '10:00';

-- Étape 4 : le mardi 13, sortie à 11:40, car le patch a échoué.
-- Patchoud est innocent.
SELECT b.numero_mardi, b.heure, b.sens, i.heure AS heure_incident, i.description
FROM badge b
JOIN personne p ON p.id = b.personne_id
JOIN incident i ON i.numero_mardi = b.numero_mardi AND i.salle_id = b.salle_id
WHERE p.nom = 'Patchoud'
ORDER BY b.heure;

-- Étape 5a : 142 badges en A14 et 2 en A24.
SELECT s.nom AS salle, COUNT(*) AS nb_badges
FROM badge b
JOIN personne p ON p.id = b.personne_id
JOIN salle s ON s.id = b.salle_id
WHERE p.nom = 'Verrouz' AND s.type = 'serveur'
GROUP BY s.nom;

-- Étape 5b : le mardi 21, le lecteur de badge de A14 est en panne.
-- Verrouz est innocent.
SELECT b.numero_mardi, b.heure, b.sens, s.nom AS salle_du_badge, si.nom AS salle_en_panne, i.description
FROM badge b
JOIN personne p ON p.id = b.personne_id
JOIN salle s ON s.id = b.salle_id
JOIN incident i ON i.numero_mardi = b.numero_mardi
JOIN salle si ON si.id = i.salle_id
WHERE p.nom = 'Verrouz' AND s.nom = 'A24'
ORDER BY b.heure;

-- Étape 6 : le compte de Planchoud, 35 fois. Tout l'accuse.
SELECT c.nom AS compte, p.prenom, p.nom, COUNT(*) AS nb_fois
FROM journal_serveur js
JOIN compte c ON c.id = js.compte_id
JOIN personne p ON p.id = c.personne_id
WHERE js.heure = '23:59'
GROUP BY c.nom, p.prenom, p.nom;

-- Étape 7 : sorti à 17:00, 36 fois sur 36. Ce n'est donc pas lui.
SELECT p.nom, b.heure, COUNT(*) AS nb_fois
FROM badge b
JOIN personne p ON p.id = b.personne_id
JOIN salle s ON s.id = b.salle_id
WHERE s.nom = 'Entrée' AND p.nom = 'Planchoud' AND b.sens = 'sortie'
GROUP BY p.nom, b.heure;

-- Étape 8a : la salle B12, du mardi 1 au mardi 35.
SELECT js.numero_mardi, po.nom AS poste, s.nom AS salle
FROM journal_serveur js
JOIN poste po ON po.id = js.poste_id
JOIN salle s ON s.id = po.salle_id
WHERE js.heure = '23:59'
ORDER BY js.numero_mardi;

-- Étape 8b : une ouverture de session à 11:05, jamais de fermeture.
-- Planchoud a oublié de fermer sa session, n'importe qui peut l'utiliser.
SELECT js.heure, c.nom AS compte, js.action
FROM journal_serveur js
JOIN compte c ON c.id = js.compte_id
JOIN poste po ON po.id = js.poste_id
WHERE po.nom = 'PC-17' AND js.numero_mardi = 1
ORDER BY js.heure;

-- Étape 9 : cinq personnes, 36 fois chacune. Sans Planchoud, il reste
-- quatre suspects : Balisier, Jointet, Neuronaz et Sprintz.
SELECT p.nom, COUNT(*) AS nb_passages
FROM journee j
JOIN personne p ON p.id = j.personne_id
JOIN salle s ON s.id = j.salle_id
WHERE s.nom = 'B12'
GROUP BY p.nom;

-- Étape 10 : 12, puis 10, 8, 6, 3 et 1. Le mardi 36 n'apparaît plus :
-- il n'y a plus d'erreur. La page est sur la clé USB n° 7 dès le mardi 4.
SELECT v.numero_mardi, v.support, COUNT(*) AS nb_erreurs
FROM version v
JOIN erreur e ON e.version_id = v.id
GROUP BY v.numero_mardi, v.support
ORDER BY v.numero_mardi;

-- Étape 11 : Balisier, le mardi 4.
SELECT pr.numero_mardi, p.prenom, p.nom
FROM pret pr
JOIN personne p ON p.id = pr.personne_id
WHERE pr.objet = 'Clé USB n° 7';

-- Étape 12 : Balisier, les mardis 9, 14 et 19. Tranquillet n'y est pas,
-- car il est venu un mardi où la page n'a pas changé.
SELECT pe.numero_mardi, p.nom, pe.evenement, v.morceau
FROM presence pe
JOIN personne p ON p.id = pe.personne_id
JOIN version v ON v.numero_mardi = pe.numero_mardi
WHERE v.morceau IS NOT NULL
ORDER BY pe.numero_mardi;

-- Étape 13 : un livre de CSS, le mardi 25 (et la clé USB).
SELECT pr.numero_mardi, pr.objet
FROM pret pr
JOIN personne p ON p.id = pr.personne_id
WHERE p.nom = 'Balisier'
ORDER BY pr.numero_mardi;

-- Étape 14 : B12, le mardi 30, de 13:30 à 16:00.
SELECT r.numero_mardi, s.nom AS salle, r.heure_debut, r.heure_fin, r.motif
FROM reservation r
JOIN personne p ON p.id = r.personne_id
JOIN salle s ON s.id = r.salle_id
WHERE p.nom = 'Balisier';

-- Étape 15 : Balisier, le mardi 33 à 08:20, alors que les notes
-- n'arrivent qu'à 14:30. Il se souvient des autres mardis.
SELECT d.numero_mardi, d.heure, p.nom, d.message, n.heure_enregistrement
FROM devoir d
JOIN personne p ON p.id = d.personne_id
JOIN note n ON n.numero_mardi = d.numero_mardi
WHERE d.message LIKE '%notes%' AND d.heure < n.heure_enregistrement;

-- Étape 16 : Balisier, le mardi 35 à 07:50, pour Tranquillet et Sprintz.
-- C'est le café qui manquait à l'étape 3.
SELECT a.numero_mardi, a.heure, pa.nom AS acheteur, pb.nom AS beneficiaire, a.article
FROM achat a
JOIN personne pa ON pa.id = a.acheteur_id
JOIN personne pb ON pb.id = a.beneficiaire_id
WHERE a.acheteur_id <> a.beneficiaire_id;

-- Étape 17 : huit noms sur neuf. Il manque Balisier : il n'est jamais
-- parti avant une restauration. Jointet, Neuronaz et Sprintz sont partis
-- une fois, et la sauvegarde a été restaurée sans eux.
SELECT p.nom, COUNT(*) AS nb_sorties
FROM badge b
JOIN personne p ON p.id = b.personne_id
JOIN salle s ON s.id = b.salle_id
JOIN journal_serveur js ON js.numero_mardi = b.numero_mardi
WHERE s.nom = 'Entrée' AND js.heure = '23:59'
GROUP BY p.nom
ORDER BY nb_sorties;

-- Étape 18a : display: block; width: 50%; margin: 0 auto;
SELECT v.numero_mardi, v.morceau, p.prenom, p.nom
FROM version v
JOIN pret pr ON pr.objet = v.support
JOIN personne p ON p.id = pr.personne_id
WHERE v.morceau IS NOT NULL
ORDER BY v.numero_mardi;

-- Étape 18b : il a tous les morceaux, mais il les mélange. Six essais
-- ratés, du mardi 30 au mardi 35, puis le bon le mardi 36.
SELECT v.numero_mardi, e.description
FROM version v
JOIN erreur e ON e.version_id = v.id
WHERE v.numero_mardi >= 30
ORDER BY v.numero_mardi;
