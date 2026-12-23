-- =====================================================================
--  CORRIGÉ : ne pas donner aux joueurs
--  Les numéros correspondent aux étapes de enquete.md.
--  Recherche uniquement : SELECT, WHERE, JOIN, ORDER BY, COUNT, GROUP BY.
-- =====================================================================
SET NAMES utf8mb4;
USE jour_sans_fin;

-- Étape 1 : 6 mardis, tous le 12 mai 2026.
SELECT date_jour, COUNT(*) AS nb_mardis
FROM mardi
GROUP BY date_jour;

-- Étape 2 : la journée normale, 22 moments de 08:00 à 17:00.
SELECT j.heure, p.prenom, p.nom, s.nom AS salle, j.action
FROM journee j
JOIN personne p ON p.id = j.personne_id
JOIN salle s ON s.id = j.salle_id
WHERE j.numero_mardi = 1
ORDER BY j.heure;

-- Étape 3 : le mardi 2, le cours finit à 09:58 et le café est à 10:00.
-- Tranquillet est innocent. (Le mardi 6 manque : ce n'est pas lui qui paie, étape 12.)
SELECT c.numero_mardi, p.nom, c.heure_fin AS fin_du_cours, a.heure AS heure_du_cafe
FROM cours c
JOIN personne p ON p.id = c.personne_id
JOIN achat a ON a.acheteur_id = p.id AND a.numero_mardi = c.numero_mardi
WHERE p.nom = 'Tranquillet'
ORDER BY c.numero_mardi;

-- Étape 4 : le mardi 3, sortie à 11:40, car le patch a échoué.
-- Patchoud est innocent.
SELECT b.numero_mardi, b.heure, b.sens, i.heure AS heure_incident, i.description
FROM badge b
JOIN personne p ON p.id = b.personne_id
JOIN incident i ON i.numero_mardi = b.numero_mardi AND i.salle_id = b.salle_id
WHERE p.nom = 'Patchoud'
ORDER BY b.heure;

-- Étape 5 : le mardi 4, le lecteur de badge de A14 est en panne.
-- Verrouz est innocent.
SELECT b.heure, b.sens, s.nom AS salle_du_badge, si.nom AS salle_en_panne, i.description
FROM badge b
JOIN personne p ON p.id = b.personne_id
JOIN salle s ON s.id = b.salle_id
JOIN incident i ON i.numero_mardi = b.numero_mardi
JOIN salle si ON si.id = i.salle_id
WHERE p.nom = 'Verrouz' AND b.numero_mardi = 4
ORDER BY b.heure;

-- Étape 6 : le compte de Planchoud, 6 fois. Tout l'accuse.
SELECT c.nom AS compte, p.prenom, p.nom, COUNT(*) AS nb_fois
FROM journal_serveur js
JOIN compte c ON c.id = js.compte_id
JOIN personne p ON p.id = c.personne_id
WHERE js.heure = '23:59'
GROUP BY c.nom, p.prenom, p.nom;

-- Étape 7 : sorti à 17:00, 6 fois sur 6. Ce n'est donc pas lui.
SELECT p.nom, b.heure, COUNT(*) AS nb_fois
FROM badge b
JOIN personne p ON p.id = b.personne_id
JOIN salle s ON s.id = b.salle_id
WHERE s.nom = 'Entrée' AND p.nom = 'Planchoud' AND b.sens = 'sortie'
GROUP BY p.nom, b.heure;

-- Étape 8 : la salle B12, tous les mardis.
SELECT js.numero_mardi, js.heure, po.nom AS poste, s.nom AS salle
FROM journal_serveur js
JOIN poste po ON po.id = js.poste_id
JOIN salle s ON s.id = po.salle_id
WHERE js.heure = '23:59'
ORDER BY js.numero_mardi;

-- Étape 9 : Planchoud, qui oublie de fermer sa session, puis Balisier.
SELECT j.numero_mardi, j.heure, p.nom, j.action
FROM journee j
JOIN personne p ON p.id = j.personne_id
JOIN salle s ON s.id = j.salle_id
WHERE s.nom = 'B12'
ORDER BY j.numero_mardi, j.heure;

-- Étape 10 : 12, 9, 6, 4, 2 puis 1. Son travail survit à la boucle.
SELECT w.numero_mardi, COUNT(*) AS nb_erreurs
FROM page_web w
JOIN personne p ON p.id = w.personne_id
JOIN erreur e ON e.page_id = w.id
WHERE p.nom = 'Balisier'
GROUP BY w.numero_mardi
ORDER BY w.numero_mardi;

-- Étape 11 : Balisier, le mardi 5 à 08:20, alors que les notes
-- n'arrivent qu'à 14:30.
SELECT d.numero_mardi, d.heure, p.nom, d.message, n.heure_enregistrement
FROM devoir d
JOIN personne p ON p.id = d.personne_id
JOIN note n ON n.numero_mardi = d.numero_mardi
WHERE d.message LIKE '%notes%' AND d.heure < n.heure_enregistrement;

-- Étape 12 : Balisier, le mardi 6 à 07:50, pour Tranquillet et Sprintz.
SELECT a.numero_mardi, a.heure, pa.nom AS acheteur, pb.nom AS beneficiaire, a.article
FROM achat a
JOIN personne pa ON pa.id = a.acheteur_id
JOIN personne pb ON pb.id = a.beneficiaire_id
WHERE a.acheteur_id <> a.beneficiaire_id;

-- Étape 13 : une div pas centrée, corrigée par margin: 0 auto;
SELECT e.ligne, e.description, e.correction
FROM page_web w
JOIN personne p ON p.id = w.personne_id
JOIN erreur e ON e.page_id = w.id
WHERE p.nom = 'Balisier' AND w.numero_mardi = 6;
