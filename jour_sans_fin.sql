-- =====================================================================
--  LE JOUR SANS FIN : enquête SQL à l'ETML
--  MySQL 8
--
--  ATTENTION : ce script contient la solution (partie 4).
--  Il supprime puis recrée la base `jour_sans_fin`.
--  Le relancer remet donc l'enquête à zéro.
--
--  Partie 1 : les tables
--  Partie 2 : la journée type (mardi n° 1)
--  Partie 3 : la copie de cette journée pour les mardis 2 à 6
--  Partie 4 : les différences entre les mardis
--  Partie 5 : la vue `demain`, qui dit si la boucle est cassée
-- =====================================================================

SET NAMES utf8mb4;

-- Workbench bloque certains UPDATE et DELETE : on lève ce blocage
-- pendant le script, puis on le remet à la fin.
SET @ancien_mode = @@SESSION.sql_safe_updates;
SET SESSION sql_safe_updates = 0;

DROP DATABASE IF EXISTS jour_sans_fin;
CREATE DATABASE jour_sans_fin CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE jour_sans_fin;

-- =====================================================================
--  PARTIE 1 : LES TABLES
-- =====================================================================

CREATE TABLE mardi (
  numero    INT PRIMARY KEY,
  jour      VARCHAR(10) NOT NULL,
  date_jour DATE NOT NULL,
  meteo     VARCHAR(50) NOT NULL,
  menu      VARCHAR(50) NOT NULL
);

CREATE TABLE personne (
  id     INT PRIMARY KEY,
  prenom VARCHAR(30) NOT NULL,
  nom    VARCHAR(30) NOT NULL,
  role   VARCHAR(20) NOT NULL,
  classe VARCHAR(10) NULL            -- NULL pour le personnel
);

CREATE TABLE lieu (
  id  INT PRIMARY KEY,
  nom VARCHAR(40) NOT NULL
);

CREATE TABLE cours (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  heure_debut  TIME NOT NULL,
  heure_fin    TIME NOT NULL,
  classe       VARCHAR(10) NOT NULL,
  branche      VARCHAR(40) NOT NULL,
  prof_id      INT NOT NULL,
  lieu_id      INT NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (prof_id) REFERENCES personne(id),
  FOREIGN KEY (lieu_id) REFERENCES lieu(id)
);

-- Chaque ligne = un badge présenté à une porte.
-- Le sens 'sortie' n'existe qu'à l'entrée principale.
CREATE TABLE passage (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  personne_id  INT NOT NULL,         -- propriétaire du badge
  lieu_id      INT NOT NULL,
  sens         VARCHAR(10) NOT NULL, -- 'entrée' ou 'sortie'
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id),
  FOREIGN KEY (lieu_id) REFERENCES lieu(id)
);

CREATE TABLE achat (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  personne_id  INT NOT NULL,
  article      VARCHAR(30) NOT NULL,
  prix         DECIMAL(5,2) NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id)
);

CREATE TABLE reservation (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  heure_debut  TIME NOT NULL,
  heure_fin    TIME NOT NULL,
  lieu_id      INT NOT NULL,
  personne_id  INT NOT NULL,
  motif        VARCHAR(60) NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (lieu_id) REFERENCES lieu(id),
  FOREIGN KEY (personne_id) REFERENCES personne(id)
);

CREATE TABLE temoignage (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  personne_id  INT NOT NULL,
  texte        VARCHAR(400) NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id)
);

CREATE TABLE journal (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  machine      VARCHAR(20) NOT NULL,
  message      VARCHAR(150) NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero)
);

-- Etat de chaque TPI à la fin de chaque mardi.
CREATE TABLE tpi (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  apprenti_id  INT NOT NULL,
  titre        VARCHAR(60) NOT NULL,
  poste        VARCHAR(10) NOT NULL,
  nb_lignes    INT NOT NULL,         -- lignes de code écrites
  statut       VARCHAR(10) NOT NULL, -- 'en cours' ou 'rendu'
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (apprenti_id) REFERENCES personne(id)
);

-- =====================================================================
--  PARTIE 2 : LA JOURNÉE TYPE (mardi n° 1)
--  Pour changer quelque chose dans TOUS les mardis, c'est ici.
-- =====================================================================

INSERT INTO mardi (numero, jour, date_jour, meteo, menu) VALUES
(1, 'mardi', '2026-05-12', 'Pluie fine, 11 degrés', 'Papet vaudois');

-- Toutes les personnes sont inventées.
INSERT INTO personne (id, prenom, nom, role, classe) VALUES
(1,  'Sylvie', 'Carrel',  'prof',       NULL),
(2,  'Alain',  'Monnard', 'prof',       NULL),
(3,  'Denis',  'Jaunin',  'prof',       NULL),
(4,  'Claire', 'Vuadens', 'prof',       NULL),
(5,  'Hugo',   'Perrier', 'prof',       NULL),
(6,  'Nadia',  'Blondel', 'prof',       NULL),
(7,  'Renée',  'Cuche',   'concierge',  NULL),
(8,  'Marco',  'Testa',   'cafétéria',  NULL),
(9,  'Loris',  'Gander',  'apprenti',   'INF4'),
(10, 'Inès',   'Mottaz',  'apprenti',   'INF4'),
(11, 'Théo',   'Baillif', 'apprenti',   'INF4'),
(12, 'Sarah',  'Keller',  'apprenti',   'INF4'),
(13, 'Noé',    'Pittet',  'apprenti',   'INF1'),
(14, 'Lina',   'Sauter',  'apprenti',   'INF1'),
(15, 'Karim',  'Dutoit',  'apprenti',   'POL3'),
(16, 'Elsa',   'Brodard', 'apprenti',   'POL3'),
(17, 'Jules',  'Cornu',   'apprenti',   'EBE2'),
(18, 'Maya',   'Ferrat',  'apprenti',   'EBE2'),
(19, 'David',  'Liaudet', 'apprenti',   'ELO2'),
(20, 'Zoé',    'Grin',    'apprenti',   'ELO2'),
(21, 'Yann',   'Rosset',  'prof',       NULL);

INSERT INTO lieu (id, nom) VALUES
(1,  'Entrée principale'),
(2,  'Cafétéria'),
(3,  'Salle C204'),
(4,  'Salle C205'),
(5,  'Salle B12'),
(6,  'Atelier mécanique'),
(7,  'Atelier bois'),
(8,  'Labo électronique'),
(9,  'Local serveur'),
(10, 'Salle des maîtres');

INSERT INTO cours (numero_mardi, heure_debut, heure_fin, classe, branche, prof_id, lieu_id) VALUES
(1, '08:00', '09:35', 'EBE2', 'Travail du bois', 4, 7),
(1, '08:00', '09:35', 'ELO2', 'Montage électronique', 5, 8),
(1, '08:00', '09:35', 'INF1', 'Bases de données', 21, 4),
(1, '08:00', '09:35', 'INF4', 'TPI', 1, 3),
(1, '08:00', '09:35', 'POL3', 'Mathématiques', 2, 5),
(1, '09:55', '11:30', 'EBE2', 'Mathématiques', 2, 5),
(1, '09:55', '11:30', 'ELO2', 'Montage électronique', 5, 8),
(1, '09:55', '11:30', 'INF1', 'Bases de données', 21, 4),
(1, '09:55', '11:30', 'INF4', 'TPI', 1, 3),
(1, '09:55', '11:30', 'POL3', 'Usinage', 3, 6),
(1, '13:00', '14:35', 'EBE2', 'Travail du bois', 4, 7),
(1, '13:00', '14:35', 'ELO2', 'Montage électronique', 5, 8),
(1, '13:00', '14:35', 'INF1', 'Programmation', 21, 4),
(1, '13:00', '14:35', 'INF4', 'Mathématiques', 2, 5),
(1, '13:00', '14:35', 'POL3', 'Usinage', 3, 6),
(1, '14:50', '16:25', 'EBE2', 'Travail du bois', 4, 7),
(1, '14:50', '16:25', 'ELO2', 'Mathématiques', 2, 5),
(1, '14:50', '16:25', 'INF1', 'Programmation', 21, 4),
(1, '14:50', '16:25', 'INF4', 'TPI', 1, 3),
(1, '14:50', '16:25', 'POL3', 'Usinage', 3, 6);

-- La journée, porte par porte, dans l'ordre des heures.
INSERT INTO passage (numero_mardi, heure, personne_id, lieu_id, sens) VALUES
(1, '06:30', 7, 1, 'entrée'),
(1, '06:45', 8, 1, 'entrée'),
(1, '06:48', 8, 2, 'entrée'),
(1, '07:05', 7, 2, 'entrée'),
(1, '07:15', 3, 1, 'entrée'),
(1, '07:19', 3, 6, 'entrée'),
(1, '07:28', 4, 1, 'entrée'),
(1, '07:32', 1, 1, 'entrée'),
(1, '07:33', 4, 7, 'entrée'),
(1, '07:35', 2, 1, 'entrée'),
(1, '07:36', 1, 10, 'entrée'),
(1, '07:38', 2, 2, 'entrée'),
(1, '07:38', 21, 1, 'entrée'),
(1, '07:39', 15, 1, 'entrée'),
(1, '07:40', 5, 1, 'entrée'),
(1, '07:41', 10, 1, 'entrée'),
(1, '07:42', 19, 1, 'entrée'),
(1, '07:43', 17, 1, 'entrée'),
(1, '07:44', 13, 1, 'entrée'),
(1, '07:45', 5, 8, 'entrée'),
(1, '07:46', 10, 3, 'entrée'),
(1, '07:46', 18, 1, 'entrée'),
(1, '07:47', 14, 1, 'entrée'),
(1, '07:48', 9, 1, 'entrée'),
(1, '07:49', 19, 8, 'entrée'),
(1, '07:49', 20, 1, 'entrée'),
(1, '07:50', 12, 1, 'entrée'),
(1, '07:50', 17, 7, 'entrée'),
(1, '07:51', 13, 4, 'entrée'),
(1, '07:52', 16, 1, 'entrée'),
(1, '07:52', 18, 7, 'entrée'),
(1, '07:52', 21, 4, 'entrée'),
(1, '07:53', 14, 4, 'entrée'),
(1, '07:54', 9, 3, 'entrée'),
(1, '07:55', 1, 3, 'entrée'),
(1, '07:55', 12, 3, 'entrée'),
(1, '07:55', 15, 5, 'entrée'),
(1, '07:55', 20, 8, 'entrée'),
(1, '07:56', 2, 5, 'entrée'),
(1, '07:57', 16, 5, 'entrée'),
(1, '08:04', 11, 1, 'entrée'),
(1, '08:06', 11, 3, 'entrée'),
(1, '09:37', 10, 2, 'entrée'),
(1, '09:38', 1, 10, 'entrée'),
(1, '09:38', 12, 2, 'entrée'),
(1, '09:39', 2, 10, 'entrée'),
(1, '09:39', 11, 2, 'entrée'),
(1, '09:40', 4, 10, 'entrée'),
(1, '09:40', 15, 2, 'entrée'),
(1, '09:41', 13, 2, 'entrée'),
(1, '09:42', 16, 2, 'entrée'),
(1, '09:43', 17, 2, 'entrée'),
(1, '09:44', 19, 2, 'entrée'),
(1, '09:50', 21, 4, 'entrée'),
(1, '09:51', 5, 8, 'entrée'),
(1, '09:52', 1, 3, 'entrée'),
(1, '09:52', 3, 6, 'entrée'),
(1, '09:52', 13, 4, 'entrée'),
(1, '09:52', 19, 8, 'entrée'),
(1, '09:53', 2, 5, 'entrée'),
(1, '09:53', 9, 3, 'entrée'),
(1, '09:53', 16, 6, 'entrée'),
(1, '09:54', 10, 3, 'entrée'),
(1, '09:54', 14, 4, 'entrée'),
(1, '09:54', 15, 6, 'entrée'),
(1, '09:54', 17, 5, 'entrée'),
(1, '09:54', 20, 8, 'entrée'),
(1, '09:55', 12, 3, 'entrée'),
(1, '09:55', 18, 5, 'entrée'),
(1, '09:57', 11, 3, 'entrée'),
(1, '11:34', 13, 2, 'entrée'),
(1, '11:35', 10, 2, 'entrée'),
(1, '11:36', 12, 2, 'entrée'),
(1, '11:36', 21, 2, 'entrée'),
(1, '11:37', 15, 2, 'entrée'),
(1, '11:38', 11, 2, 'entrée'),
(1, '11:39', 16, 2, 'entrée'),
(1, '11:40', 2, 10, 'entrée'),
(1, '11:40', 17, 2, 'entrée'),
(1, '11:41', 18, 2, 'entrée'),
(1, '11:42', 3, 2, 'entrée'),
(1, '11:43', 19, 2, 'entrée'),
(1, '11:44', 20, 2, 'entrée'),
(1, '11:45', 1, 2, 'entrée'),
(1, '11:48', 5, 10, 'entrée'),
(1, '11:50', 4, 2, 'entrée'),
(1, '12:08', 9, 2, 'entrée'),
(1, '12:15', 7, 2, 'entrée'),
(1, '12:46', 14, 2, 'entrée'),
(1, '12:52', 3, 6, 'entrée'),
(1, '12:54', 4, 7, 'entrée'),
(1, '12:55', 5, 8, 'entrée'),
(1, '12:55', 15, 6, 'entrée'),
(1, '12:56', 2, 5, 'entrée'),
(1, '12:56', 10, 5, 'entrée'),
(1, '12:56', 16, 6, 'entrée'),
(1, '12:57', 9, 5, 'entrée'),
(1, '12:57', 17, 7, 'entrée'),
(1, '12:57', 21, 4, 'entrée'),
(1, '12:58', 12, 5, 'entrée'),
(1, '12:58', 13, 4, 'entrée'),
(1, '12:58', 18, 7, 'entrée'),
(1, '12:58', 19, 8, 'entrée'),
(1, '12:59', 11, 5, 'entrée'),
(1, '12:59', 14, 4, 'entrée'),
(1, '12:59', 20, 8, 'entrée'),
(1, '14:46', 1, 3, 'entrée'),
(1, '14:47', 2, 5, 'entrée'),
(1, '14:47', 3, 6, 'entrée'),
(1, '14:47', 10, 3, 'entrée'),
(1, '14:48', 4, 7, 'entrée'),
(1, '14:48', 9, 3, 'entrée'),
(1, '14:48', 16, 6, 'entrée'),
(1, '14:48', 19, 5, 'entrée'),
(1, '14:48', 21, 4, 'entrée'),
(1, '14:49', 12, 3, 'entrée'),
(1, '14:49', 13, 4, 'entrée'),
(1, '14:49', 15, 6, 'entrée'),
(1, '14:49', 17, 7, 'entrée'),
(1, '14:49', 20, 5, 'entrée'),
(1, '14:50', 5, 1, 'sortie'),
(1, '14:50', 14, 4, 'entrée'),
(1, '14:50', 18, 7, 'entrée'),
(1, '14:52', 11, 3, 'entrée'),
(1, '16:27', 13, 1, 'sortie'),
(1, '16:28', 10, 1, 'sortie'),
(1, '16:29', 9, 1, 'sortie'),
(1, '16:29', 14, 1, 'sortie'),
(1, '16:30', 12, 1, 'sortie'),
(1, '16:30', 19, 1, 'sortie'),
(1, '16:31', 11, 1, 'sortie'),
(1, '16:31', 20, 1, 'sortie'),
(1, '16:32', 16, 1, 'sortie'),
(1, '16:33', 15, 1, 'sortie'),
(1, '16:34', 17, 1, 'sortie'),
(1, '16:35', 21, 1, 'sortie'),
(1, '16:36', 18, 1, 'sortie'),
(1, '16:40', 1, 1, 'sortie'),
(1, '16:45', 2, 1, 'sortie'),
(1, '16:50', 3, 1, 'sortie'),
(1, '16:55', 4, 7, 'entrée'),
(1, '17:10', 7, 10, 'entrée'),
(1, '18:15', 8, 1, 'sortie'),
(1, '19:05', 4, 1, 'sortie'),
(1, '19:45', 7, 1, 'sortie');

INSERT INTO achat (numero_mardi, heure, personne_id, article, prix) VALUES
(1, '07:06', 7,  'Café',          1.50),
(1, '09:38', 10, 'Croissant',     1.40),
(1, '09:39', 12, 'Thé froid',     2.00),
(1, '09:40', 11, 'Café',          1.50),
(1, '09:41', 15, 'Croissant',     1.40),
(1, '09:42', 13, 'Chocolat chaud',2.00),
(1, '09:44', 17, 'Café',          1.50),
(1, '09:45', 19, 'Thé froid',     2.00),
(1, '11:37', 10, 'Menu du jour',  9.00),
(1, '11:40', 11, 'Menu du jour',  9.00),
(1, '11:42', 16, 'Menu du jour',  9.00),
(1, '11:44', 3,  'Menu du jour',  9.00),
(1, '11:47', 1,  'Menu du jour',  9.00),
(1, '12:22', 9,  'Menu du jour',  9.00),
(1, '12:48', 14, 'Sandwich',      5.50);

INSERT INTO reservation (numero_mardi, heure_debut, heure_fin, lieu_id, personne_id, motif) VALUES
(1, '11:45', '12:45', 4, 14, 'Club jeux de société'),
(1, '17:00', '19:00', 7, 4,  'Cours du soir');

INSERT INTO journal (numero_mardi, heure, machine, message) VALUES
(1, '06:30', 'PORTE',     'Ouverture du bâtiment'),
(1, '07:00', 'SRV-ETML',  'Démarrage des services : OK'),
(1, '10:12', 'IMPR-C2',   'Bourrage papier'),
(1, '10:15', 'IMPR-C2',   'Bourrage papier, encore'),
(1, '23:58', 'SRV-ETML',  'Script retour_arriere.sh lancé depuis le poste C204-07'),
(1, '23:59', 'SRV-ETML',  'TPI du poste C204-07 non rendu : toute l''école est restaurée à mardi 06:00');

INSERT INTO tpi (numero_mardi, apprenti_id, titre, poste, nb_lignes, statut) VALUES
(1, 9,  'Suivi des machines d''atelier',   'C204-02', 2140, 'en cours'),
(1, 10, 'Réservation de salles',           'C204-05', 2655, 'rendu'),
(1, 11, 'Outil de sauvegarde automatique', 'C204-07', 812,  'en cours'),
(1, 12, 'Gestion des casiers',             'C204-11', 1930, 'en cours');

-- =====================================================================
--  PARTIE 3 : LA BOUCLE
--  On copie le mardi n° 1 à l'identique pour les mardis 2 à 6.
-- =====================================================================

INSERT INTO mardi (numero, jour, date_jour, meteo, menu)
SELECT n.numero, m.jour, m.date_jour, m.meteo, m.menu
FROM mardi m
CROSS JOIN (SELECT 2 AS numero UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6) n
WHERE m.numero = 1;

INSERT INTO cours (numero_mardi, heure_debut, heure_fin, classe, branche, prof_id, lieu_id)
SELECT m.numero, c.heure_debut, c.heure_fin, c.classe, c.branche, c.prof_id, c.lieu_id
FROM cours c CROSS JOIN mardi m
WHERE c.numero_mardi = 1 AND m.numero > 1
ORDER BY m.numero, c.id;

INSERT INTO passage (numero_mardi, heure, personne_id, lieu_id, sens)
SELECT m.numero, p.heure, p.personne_id, p.lieu_id, p.sens
FROM passage p CROSS JOIN mardi m
WHERE p.numero_mardi = 1 AND m.numero > 1
ORDER BY m.numero, p.id;

INSERT INTO achat (numero_mardi, heure, personne_id, article, prix)
SELECT m.numero, a.heure, a.personne_id, a.article, a.prix
FROM achat a CROSS JOIN mardi m
WHERE a.numero_mardi = 1 AND m.numero > 1
ORDER BY m.numero, a.id;

INSERT INTO reservation (numero_mardi, heure_debut, heure_fin, lieu_id, personne_id, motif)
SELECT m.numero, r.heure_debut, r.heure_fin, r.lieu_id, r.personne_id, r.motif
FROM reservation r CROSS JOIN mardi m
WHERE r.numero_mardi = 1 AND m.numero > 1
ORDER BY m.numero, r.id;

INSERT INTO journal (numero_mardi, heure, machine, message)
SELECT m.numero, j.heure, j.machine, j.message
FROM journal j CROSS JOIN mardi m
WHERE j.numero_mardi = 1 AND m.numero > 1
ORDER BY m.numero, j.id;

INSERT INTO tpi (numero_mardi, apprenti_id, titre, poste, nb_lignes, statut)
SELECT m.numero, t.apprenti_id, t.titre, t.poste, t.nb_lignes, t.statut
FROM tpi t CROSS JOIN mardi m
WHERE t.numero_mardi = 1 AND m.numero > 1
ORDER BY m.numero, t.id;

-- =====================================================================
--  PARTIE 4 : LES DIFFÉRENCES (la solution est ici !)
--  Une seule personne se souvient des mardis précédents. Tout ce qui
--  change est dû à elle, directement ou par ricochet.
--  Pour changer l'histoire, c'est cette partie qu'il faut modifier.
-- =====================================================================

SET @coupable = 11;   -- Théo Baillif

-- 4.1 Il arrive toujours plus tôt (mardi 1 : 08:04).
UPDATE passage
SET heure = CASE numero_mardi
              WHEN 2 THEN '07:35' WHEN 3 THEN '07:20' WHEN 4 THEN '07:10'
              WHEN 5 THEN '06:55' WHEN 6 THEN '06:20' END
WHERE personne_id = @coupable AND lieu_id = 1 AND sens = 'entrée' AND numero_mardi > 1;

UPDATE passage SET heure = '07:50'
WHERE personne_id = @coupable AND lieu_id = 3 AND heure = '08:06' AND numero_mardi > 1;

-- 4.2 Un café de plus à chaque mardi.
INSERT INTO achat (numero_mardi, heure, personne_id, article, prix) VALUES
(2, '07:41', @coupable, 'Café', 1.50),
(3, '07:28', @coupable, 'Café', 1.50),
(3, '14:38', @coupable, 'Café', 1.50),
(4, '07:15', @coupable, 'Café', 1.50),
(4, '12:45', @coupable, 'Café', 1.50),
(4, '14:38', @coupable, 'Café', 1.50),
(5, '07:02', @coupable, 'Café', 1.50),
(5, '12:45', @coupable, 'Café', 1.50),
(5, '14:38', @coupable, 'Café', 1.50),
(5, '16:30', @coupable, 'Café', 1.50),
(6, '07:02', @coupable, 'Café', 1.50),
(6, '12:45', @coupable, 'Café', 1.50),
(6, '14:38', @coupable, 'Café', 1.50),
(6, '16:30', @coupable, 'Café', 1.50),
(6, '18:05', @coupable, 'Café', 1.50);

-- Le badge passe à la cafétéria une minute avant chaque café ajouté.
INSERT INTO passage (numero_mardi, heure, personne_id, lieu_id, sens)
SELECT numero_mardi, SUBTIME(heure, '00:01:00'), personne_id, 2, 'entrée'
FROM achat
WHERE personne_id = @coupable AND article = 'Café' AND heure <> '09:40'
ORDER BY numero_mardi, heure;

-- 4.3 Son TPI avance alors que ceux des autres ne bougent pas.
UPDATE tpi
SET nb_lignes = CASE numero_mardi
                  WHEN 2 THEN 1190 WHEN 3 THEN 1745 WHEN 4 THEN 2480
                  WHEN 5 THEN 3360 WHEN 6 THEN 4207 END
WHERE apprenti_id = @coupable AND numero_mardi > 1;

-- 4.4 Mardi 3 : il renverse son café sur M. Monnard, qui rentre se changer.
--     Mme Blondel le remplace toute la journée.
UPDATE cours SET prof_id = 6 WHERE prof_id = 2 AND numero_mardi = 3;
DELETE FROM passage WHERE personne_id = 2 AND numero_mardi = 3 AND heure > '07:40';
INSERT INTO passage (numero_mardi, heure, personne_id, lieu_id, sens) VALUES
(3, '07:46', 2, 1, 'sortie'),
(3, '07:55', 6, 1, 'entrée'),
(3, '07:59', 6, 5, 'entrée'),
(3, '09:53', 6, 5, 'entrée'),
(3, '12:56', 6, 5, 'entrée'),
(3, '14:47', 6, 5, 'entrée'),
(3, '16:45', 6, 1, 'sortie');

-- 4.5 Mardi 4 : il emprunte le badge de Loris pour le local serveur,
--     pendant que Loris mange à la cafétéria.
INSERT INTO passage (numero_mardi, heure, personne_id, lieu_id, sens) VALUES
(4, '12:21', 9, 9, 'entrée');

-- 4.6 Mardi 5 : il retient Elsa dans le couloir. Elle arrive en retard
--     à son cours de 08:00, et lui aussi.
UPDATE passage SET heure = '08:12'
WHERE personne_id = 16 AND numero_mardi = 5 AND heure = '07:57';
UPDATE passage SET heure = '08:14'
WHERE personne_id = @coupable AND numero_mardi = 5 AND heure = '07:50';

-- 4.7 Mardis 5 et 6 : il réserve la salle C204 et reste le soir.
INSERT INTO reservation (numero_mardi, heure_debut, heure_fin, lieu_id, personne_id, motif) VALUES
(5, '17:00', '19:30', 3, @coupable, 'Finitions'),
(6, '17:00', '22:30', 3, @coupable, 'Finitions des finitions');
UPDATE passage SET heure = IF(numero_mardi = 5, '19:31', '22:31')
WHERE personne_id = @coupable AND sens = 'sortie' AND numero_mardi IN (5, 6);
INSERT INTO passage (numero_mardi, heure, personne_id, lieu_id, sens) VALUES
(5, '16:58', @coupable, 3, 'entrée'),
(6, '16:58', @coupable, 3, 'entrée'),
(6, '18:20', @coupable, 3, 'entrée');

-- 4.8 Mardi 6 : la concierge ouvre plus tôt pour lui et ferme plus tard.
UPDATE passage SET heure = '06:15'
WHERE personne_id = 7 AND numero_mardi = 6 AND lieu_id = 1 AND sens = 'entrée';
UPDATE passage SET heure = '22:45'
WHERE personne_id = 7 AND numero_mardi = 6 AND sens = 'sortie';
UPDATE journal SET heure = '06:15'
WHERE machine = 'PORTE' AND numero_mardi = 6;

-- 4.9 Les témoignages.
INSERT INTO temoignage (numero_mardi, personne_id, texte) VALUES
(1, 3,  'Un mardi comme les autres. Il pleut, l''imprimante est en panne, tout va bien.'),
(2, 8,  'Un apprenti m''a annoncé le menu avant que je l''affiche. Il a même dit : « Encore du papet. »'),
(3, 2,  'Un apprenti m''a renversé son café dessus. Le plus bizarre, c''est qu''il s''est excusé avant de me rentrer dedans.'),
(4, 9,  'Le local serveur ? Moi, je mangeais. J''avais prêté mon badge à quelqu''un de ma classe.'),
(5, 16, 'Je suis arrivée en retard en cours parce qu''un apprenti m''a arrêtée dans le couloir pour me demander quel jour on était. Je lui ai dit mardi. Il a soupiré.'),
(6, 7,  'Il y avait déjà un apprenti devant la porte, sous la pluie. J''ai ouvert plus tôt. Le soir, j''ai dû le mettre dehors.'),
(6, 11, 'Fatigué, moi ? Non. Encore une journée et ce sera parfait. Juste une.');

-- =====================================================================
--  PARTIE 5 : LA FIN DE L'ENQUÊTE
--  Le joueur lit cette vue après son UPDATE.
-- =====================================================================

CREATE VIEW demain AS
SELECT CASE
         WHEN SUM(suspect.apprenti_id IS NOT NULL AND t.statut = 'rendu') = 0
           THEN 'Demain, on sera mardi 12 mai 2026. Encore.'
         WHEN SUM(suspect.apprenti_id IS NULL AND t.statut = 'en cours') < 2
           THEN 'Un TPI a été rendu par erreur : son auteur n''est pas content. Relance le script et recommence.'
         ELSE 'Demain, on sera MERCREDI 13 mai 2026. La boucle est cassée, bravo !'
       END AS resultat
FROM tpi t
LEFT JOIN (SELECT apprenti_id FROM tpi
           GROUP BY apprenti_id
           HAVING COUNT(DISTINCT nb_lignes) > 1) suspect
       ON suspect.apprenti_id = t.apprenti_id
WHERE t.numero_mardi = 6;

SET SESSION sql_safe_updates = @ancien_mode;
