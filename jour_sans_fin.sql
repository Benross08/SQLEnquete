-- =====================================================================
--  LE JOUR SANS FIN : enquête SQL à l'ETML
--  MySQL 8
--
--  ATTENTION : la partie 3 contient la solution.
--  Ce script supprime puis recrée la base `jour_sans_fin`.
--
--  Partie 1 : les tables
--  Partie 2 : les personnes, les salles, les comptes et les postes
--  Partie 3 : les six mardis
-- =====================================================================

SET NAMES utf8mb4;

DROP DATABASE IF EXISTS jour_sans_fin;
CREATE DATABASE jour_sans_fin CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE jour_sans_fin;

-- =====================================================================
--  PARTIE 1 : LES TABLES
--  Une colonne en ..._id contient le numéro d'une ligne d'une autre
--  table. C'est elle qu'on utilise dans les jointures.
-- =====================================================================

CREATE TABLE mardi (
  numero    INT PRIMARY KEY,
  jour      VARCHAR(10) NOT NULL,
  date_jour DATE NOT NULL
);

CREATE TABLE personne (
  id     INT PRIMARY KEY,
  prenom VARCHAR(30) NOT NULL,
  nom    VARCHAR(30) NOT NULL,
  role   VARCHAR(30) NOT NULL
);

CREATE TABLE salle (
  id   INT PRIMARY KEY,
  nom  VARCHAR(20) NOT NULL,
  type VARCHAR(20) NOT NULL
);

-- Les comptes informatiques. Le compte automatique n'a pas de personne.
CREATE TABLE compte (
  id          INT PRIMARY KEY,
  nom         VARCHAR(20) NOT NULL,
  personne_id INT NULL,
  FOREIGN KEY (personne_id) REFERENCES personne(id)
);

-- Les ordinateurs de l'école.
CREATE TABLE poste (
  id       INT PRIMARY KEY,
  nom      VARCHAR(20) NOT NULL,
  salle_id INT NOT NULL,
  FOREIGN KEY (salle_id) REFERENCES salle(id)
);

-- Qui fait quoi, où et à quelle heure.
CREATE TABLE journee (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  personne_id  INT NOT NULL,
  salle_id     INT NOT NULL,
  action       VARCHAR(100) NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id),
  FOREIGN KEY (salle_id) REFERENCES salle(id)
);

CREATE TABLE cours (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  heure_debut  TIME NOT NULL,
  heure_fin    TIME NOT NULL,          -- heure de fin réelle
  personne_id  INT NOT NULL,
  salle_id     INT NOT NULL,
  sujet        VARCHAR(40) NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id),
  FOREIGN KEY (salle_id) REFERENCES salle(id)
);

-- L'acheteur paie, le bénéficiaire boit ou mange.
CREATE TABLE achat (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi    INT NOT NULL,
  heure           TIME NOT NULL,
  acheteur_id     INT NOT NULL,
  beneficiaire_id INT NOT NULL,
  salle_id        INT NOT NULL,
  article         VARCHAR(20) NOT NULL,
  prix            DECIMAL(5,2) NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (acheteur_id) REFERENCES personne(id),
  FOREIGN KEY (beneficiaire_id) REFERENCES personne(id),
  FOREIGN KEY (salle_id) REFERENCES salle(id)
);

-- Les salles serveur, et la porte d'entrée à partir de 16:50.
CREATE TABLE badge (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  personne_id  INT NOT NULL,
  salle_id     INT NOT NULL,
  sens         VARCHAR(10) NOT NULL,   -- 'entrée' ou 'sortie'
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id),
  FOREIGN KEY (salle_id) REFERENCES salle(id)
);

CREATE TABLE incident (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  salle_id     INT NOT NULL,
  description  VARCHAR(100) NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (salle_id) REFERENCES salle(id)
);

CREATE TABLE reservation (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  heure_debut  TIME NOT NULL,
  heure_fin    TIME NOT NULL,
  salle_id     INT NOT NULL,
  personne_id  INT NOT NULL,
  motif        VARCHAR(40) NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (salle_id) REFERENCES salle(id),
  FOREIGN KEY (personne_id) REFERENCES personne(id)
);

-- Ce que chaque compte fait sur chaque poste.
CREATE TABLE journal_serveur (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  compte_id    INT NOT NULL,
  poste_id     INT NOT NULL,
  action       VARCHAR(60) NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (compte_id) REFERENCES compte(id),
  FOREIGN KEY (poste_id) REFERENCES poste(id)
);

-- personne_id = le prof qui a enregistré les notes.
CREATE TABLE note (
  id                   INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi         INT NOT NULL,
  personne_id          INT NOT NULL,
  branche              VARCHAR(20) NOT NULL,
  moyenne              DECIMAL(2,1) NOT NULL,
  heure_enregistrement TIME NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id)
);

-- Les messages que les profs envoient à leurs élèves.
CREATE TABLE devoir (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  personne_id  INT NOT NULL,
  message      VARCHAR(120) NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id)
);

CREATE TABLE page_web (
  id           INT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  personne_id  INT NOT NULL,
  titre        VARCHAR(40) NOT NULL,
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id)
);

CREATE TABLE erreur (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  page_id     INT NOT NULL,
  ligne       INT NOT NULL,
  description VARCHAR(80) NOT NULL,
  correction  VARCHAR(80) NOT NULL,
  FOREIGN KEY (page_id) REFERENCES page_web(id)
);

-- =====================================================================
--  PARTIE 2 : LES PERSONNES, LES SALLES, LES COMPTES ET LES POSTES
-- =====================================================================

-- Six fois le même mardi
INSERT INTO mardi (numero, jour, date_jour) VALUES
(1, 'mardi', '2026-05-12'),
(2, 'mardi', '2026-05-12'),
(3, 'mardi', '2026-05-12'),
(4, 'mardi', '2026-05-12'),
(5, 'mardi', '2026-05-12'),
(6, 'mardi', '2026-05-12');

INSERT INTO personne (id, prenom, nom, role) VALUES
(1, 'Basile', 'Balisier', 'HTML Master'),
(2, 'Firmin', 'Patchoud', 'ETML Master'),
(3, 'Nestor', 'Neuronaz', 'AI Master'),
(4, 'Gaspard', 'Jointet', 'SQL Master'),
(5, 'Octave', 'Verrouz', 'CyberSec Master'),
(6, 'Lucien', 'Tranquillet', 'Chill Master'),
(7, 'Edmond', 'Planchoud', 'Doyen Master'),
(8, 'Colette', 'Sprintz', 'Scrum Master'),
(9, 'Ignace', 'Vlanier', 'VLAN Master');

INSERT INTO salle (id, nom, type) VALUES
(1, 'A01', 'cours et travail'),
(2, 'A02', 'cours et travail'),
(3, 'A03', 'cours et travail'),
(4, 'A11', 'cours et travail'),
(5, 'A12', 'cours et travail'),
(6, 'A13', 'cours et travail'),
(7, 'B01', 'cours et travail'),
(8, 'B02', 'cours et travail'),
(9, 'B11', 'cours et travail'),
(10, 'B12', 'cours et travail'),
(11, 'B13', 'cours et travail'),
(12, 'B21', 'cours et travail'),
(13, 'B22', 'cours et travail'),
(14, 'B23', 'cours et travail'),
(15, 'C21', 'cours et travail'),
(16, 'C22', 'cours et travail'),
(17, 'C23', 'cours et travail'),
(18, 'A14', 'serveur'),
(19, 'A24', 'serveur'),
(20, 'B14', 'repas'),
(21, 'B24', 'repas'),
(22, 'Cantine', 'repas'),
(23, 'Entrée', 'entrée');

INSERT INTO compte (id, nom, personne_id) VALUES
(1, 'robot', NULL),   -- compte automatique, sans personne
(2, 'balisier', 1),
(3, 'patchoud', 2),
(4, 'neuronaz', 3),
(5, 'jointet', 4),
(6, 'verrouz', 5),
(7, 'tranquillet', 6),
(8, 'planchoud', 7),
(9, 'sprintz', 8),
(10, 'vlanier', 9);

INSERT INTO poste (id, nom, salle_id) VALUES
(1, 'PC-04', 18),
(2, 'PC-09', 19),
(3, 'PC-12', 7),
(4, 'PC-17', 10),
(5, 'PC-23', 12),
(6, 'PC-31', 16);


-- =====================================================================
--  PARTIE 3 : LES SIX MARDIS
--  Chaque table est remplie mardi par mardi. Les lignes marquées
--  « différence » sont celles que le joueur doit repérer.
-- =====================================================================

-- ---------- Journée ----------

-- Mardi 1 (le mardi normal)
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(1, '08:00', 1, 20, 'Boit un café'),
(1, '08:05', 5, 18, 'Badge pour entrer'),
(1, '08:10', 6, 9, 'Commence le cours 319'),
(1, '08:15', 7, 7, 'Ouvre les horaires du T3 pour les modifier'),
(1, '08:30', 3, 12, 'Parle d''IA avec ses élèves'),
(1, '09:00', 4, 16, 'Commence à corriger des tests'),
(1, '09:15', 2, 19, 'Badge pour entrer et lance le patch des serveurs'),
(1, '09:50', 6, 20, 'Achète un café à la pause'),
(1, '09:55', 8, 21, 'Achète un thé avant son pitch'),
(1, '10:15', 8, 17, 'Donne un pitch'),
(1, '10:30', 9, 5, 'Refait la théorie du prochain cours'),
(1, '11:00', 2, 19, 'Termine le patch et badge pour sortir'),
(1, '11:05', 7, 10, 'Ouvre sa session pour afficher les horaires et oublie de la fermer'),
(1, '11:15', 1, 10, 'Donne un cours de HTML'),
(1, '12:00', 3, 22, 'Achète son repas'),
(1, '12:10', 5, 18, 'Badge pour sortir manger'),
(1, '13:00', 5, 18, 'Badge pour entrer de nouveau'),
(1, '13:30', 9, 5, 'Donne son cours sur les VLAN'),
(1, '14:30', 4, 16, 'Enregistre les notes des tests'),
(1, '15:30', 7, 7, 'Enregistre les horaires du T3'),
(1, '16:45', 5, 18, 'Badge pour sortir, en dernier'),
(1, '17:00', 7, 23, 'Badge pour sortir de l''école');

-- Mardi 2
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(2, '08:00', 1, 20, 'Boit un café'),
(2, '08:05', 5, 18, 'Badge pour entrer'),
(2, '08:10', 6, 9, 'Commence le cours 319'),
(2, '08:15', 7, 7, 'Ouvre les horaires du T3 pour les modifier'),
(2, '08:30', 3, 12, 'Parle d''IA avec ses élèves'),
(2, '09:00', 4, 16, 'Commence à corriger des tests'),
(2, '09:15', 2, 19, 'Badge pour entrer et lance le patch des serveurs'),
(2, '09:55', 8, 21, 'Achète un thé avant son pitch'),
(2, '10:00', 6, 20, 'Achète un café à la pause'),   -- différence
(2, '10:15', 8, 17, 'Donne un pitch'),
(2, '10:30', 9, 5, 'Refait la théorie du prochain cours'),
(2, '11:00', 2, 19, 'Termine le patch et badge pour sortir'),
(2, '11:05', 7, 10, 'Ouvre sa session pour afficher les horaires et oublie de la fermer'),
(2, '11:15', 1, 10, 'Donne un cours de HTML'),
(2, '12:00', 3, 22, 'Achète son repas'),
(2, '12:10', 5, 18, 'Badge pour sortir manger'),
(2, '13:00', 5, 18, 'Badge pour entrer de nouveau'),
(2, '13:30', 9, 5, 'Donne son cours sur les VLAN'),
(2, '14:30', 4, 16, 'Enregistre les notes des tests'),
(2, '15:30', 7, 7, 'Enregistre les horaires du T3'),
(2, '16:45', 5, 18, 'Badge pour sortir, en dernier'),
(2, '17:00', 7, 23, 'Badge pour sortir de l''école');

-- Mardi 3
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(3, '08:00', 1, 20, 'Boit un café'),
(3, '08:05', 5, 18, 'Badge pour entrer'),
(3, '08:10', 6, 9, 'Commence le cours 319'),
(3, '08:15', 7, 7, 'Ouvre les horaires du T3 pour les modifier'),
(3, '08:30', 3, 12, 'Parle d''IA avec ses élèves'),
(3, '09:00', 4, 16, 'Commence à corriger des tests'),
(3, '09:15', 2, 19, 'Badge pour entrer et lance le patch des serveurs'),
(3, '09:50', 6, 20, 'Achète un café à la pause'),
(3, '09:55', 8, 21, 'Achète un thé avant son pitch'),
(3, '10:15', 8, 17, 'Donne un pitch'),
(3, '10:30', 9, 5, 'Refait la théorie du prochain cours'),
(3, '11:05', 7, 10, 'Ouvre sa session pour afficher les horaires et oublie de la fermer'),
(3, '11:15', 1, 10, 'Donne un cours de HTML'),
(3, '11:40', 2, 19, 'Termine le patch et badge pour sortir'),   -- différence
(3, '12:00', 3, 21, 'Achète son repas'),   -- différence
(3, '12:10', 5, 18, 'Badge pour sortir manger'),
(3, '13:00', 5, 18, 'Badge pour entrer de nouveau'),
(3, '13:30', 9, 5, 'Donne son cours sur les VLAN'),
(3, '14:30', 4, 16, 'Enregistre les notes des tests'),
(3, '15:30', 7, 7, 'Enregistre les horaires du T3'),
(3, '16:45', 5, 18, 'Badge pour sortir, en dernier'),
(3, '17:00', 7, 23, 'Badge pour sortir de l''école');

-- Mardi 4
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(4, '08:00', 1, 20, 'Boit un café'),
(4, '08:05', 5, 18, 'Badge pour entrer'),
(4, '08:10', 6, 9, 'Commence le cours 319'),
(4, '08:15', 7, 7, 'Ouvre les horaires du T3 pour les modifier'),
(4, '08:30', 3, 12, 'Parle d''IA avec ses élèves'),
(4, '09:00', 4, 16, 'Commence à corriger des tests'),
(4, '09:15', 2, 19, 'Badge pour entrer et lance le patch des serveurs'),
(4, '09:50', 6, 20, 'Achète un café à la pause'),
(4, '09:55', 8, 21, 'Achète un thé avant son pitch'),
(4, '10:15', 8, 17, 'Donne un pitch'),
(4, '10:30', 9, 5, 'Refait la théorie du prochain cours'),
(4, '11:00', 2, 19, 'Termine le patch et badge pour sortir'),
(4, '11:05', 7, 10, 'Ouvre sa session pour afficher les horaires et oublie de la fermer'),
(4, '11:15', 1, 10, 'Donne un cours de HTML'),
(4, '12:00', 3, 22, 'Achète son repas'),
(4, '12:10', 5, 18, 'Badge pour sortir manger'),
(4, '13:00', 5, 19, 'Badge pour entrer'),   -- différence
(4, '13:30', 9, 5, 'Donne son cours sur les VLAN'),
(4, '14:30', 4, 16, 'Enregistre les notes des tests'),
(4, '14:50', 7, 7, 'Enregistre les horaires du T3'),   -- différence
(4, '16:45', 5, 19, 'Badge pour sortir, en dernier'),   -- différence
(4, '17:00', 7, 23, 'Badge pour sortir de l''école');

-- Mardi 5
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(5, '08:00', 1, 20, 'Boit un café'),
(5, '08:05', 5, 18, 'Badge pour entrer'),
(5, '08:10', 6, 9, 'Commence le cours 319'),
(5, '08:15', 7, 7, 'Ouvre les horaires du T3 pour les modifier'),
(5, '08:20', 1, 20, 'Annule son devoir de HTML'),   -- différence
(5, '08:30', 3, 12, 'Parle d''IA avec ses élèves'),
(5, '09:00', 4, 16, 'Commence à corriger des tests'),
(5, '09:15', 2, 19, 'Badge pour entrer et lance le patch des serveurs'),
(5, '09:50', 6, 20, 'Achète un café à la pause'),
(5, '09:55', 8, 20, 'Achète un thé avant son pitch'),   -- différence
(5, '10:15', 8, 17, 'Donne un pitch'),
(5, '10:30', 9, 5, 'Refait la théorie du prochain cours'),
(5, '11:00', 2, 19, 'Termine le patch et badge pour sortir'),
(5, '11:05', 7, 10, 'Ouvre sa session pour afficher les horaires et oublie de la fermer'),
(5, '11:15', 1, 10, 'Donne un cours de HTML'),
(5, '12:00', 3, 22, 'Achète son repas'),
(5, '12:10', 5, 18, 'Badge pour sortir manger'),
(5, '13:00', 5, 18, 'Badge pour entrer de nouveau'),
(5, '13:30', 9, 5, 'Donne son cours sur les VLAN'),
(5, '14:30', 4, 16, 'Enregistre les notes des tests'),
(5, '15:30', 7, 7, 'Enregistre les horaires du T3'),
(5, '16:45', 5, 18, 'Badge pour sortir, en dernier'),
(5, '17:00', 7, 23, 'Badge pour sortir de l''école');

-- Mardi 6
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(6, '07:50', 1, 20, 'Paie deux boissons'),   -- différence
(6, '08:00', 1, 20, 'Boit un café'),
(6, '08:05', 5, 18, 'Badge pour entrer'),
(6, '08:10', 6, 9, 'Commence le cours 319'),
(6, '08:15', 7, 7, 'Ouvre les horaires du T3 pour les modifier'),
(6, '08:30', 3, 12, 'Parle d''IA avec ses élèves'),
(6, '09:00', 4, 16, 'Commence à corriger des tests'),
(6, '09:15', 2, 19, 'Badge pour entrer et lance le patch des serveurs'),
(6, '09:50', 6, 20, 'Prend son café, déjà payé'),   -- différence
(6, '09:55', 8, 21, 'Prend son thé, déjà payé'),   -- différence
(6, '10:15', 8, 17, 'Donne un pitch'),
(6, '10:30', 9, 5, 'Refait la théorie du prochain cours'),
(6, '11:00', 2, 19, 'Termine le patch et badge pour sortir'),
(6, '11:05', 7, 10, 'Ouvre sa session pour afficher les horaires et oublie de la fermer'),
(6, '11:15', 1, 10, 'Donne un cours de HTML'),
(6, '12:00', 3, 22, 'Achète son repas'),
(6, '12:10', 5, 18, 'Badge pour sortir manger'),
(6, '13:00', 5, 18, 'Badge pour entrer de nouveau'),
(6, '13:30', 9, 6, 'Donne son cours sur les VLAN'),   -- différence
(6, '14:30', 4, 16, 'Enregistre les notes des tests'),
(6, '15:30', 7, 7, 'Enregistre les horaires du T3'),
(6, '16:45', 5, 18, 'Badge pour sortir, en dernier'),
(6, '17:00', 7, 23, 'Badge pour sortir de l''école');

-- ---------- Cours ----------

-- Mardi 1 (le mardi normal)
INSERT INTO cours (numero_mardi, heure_debut, heure_fin, personne_id, salle_id, sujet) VALUES
(1, '08:10', '09:45', 6, 9, 'Module 319'),
(1, '08:30', '10:05', 3, 12, 'Intelligence artificielle'),
(1, '11:15', '11:55', 1, 10, 'HTML'),
(1, '13:30', '15:05', 9, 5, 'VLAN');

-- Mardi 2
INSERT INTO cours (numero_mardi, heure_debut, heure_fin, personne_id, salle_id, sujet) VALUES
(2, '08:10', '09:58', 6, 9, 'Module 319'),   -- différence
(2, '08:30', '10:05', 3, 12, 'Intelligence artificielle'),
(2, '11:15', '11:55', 1, 10, 'HTML'),
(2, '13:30', '15:05', 9, 5, 'VLAN');

-- Mardi 3
INSERT INTO cours (numero_mardi, heure_debut, heure_fin, personne_id, salle_id, sujet) VALUES
(3, '08:10', '09:45', 6, 9, 'Module 319'),
(3, '08:30', '10:05', 3, 12, 'Intelligence artificielle'),
(3, '11:15', '11:55', 1, 10, 'HTML'),
(3, '13:30', '15:05', 9, 5, 'VLAN');

-- Mardi 4
INSERT INTO cours (numero_mardi, heure_debut, heure_fin, personne_id, salle_id, sujet) VALUES
(4, '08:10', '09:45', 6, 9, 'Module 319'),
(4, '08:30', '10:05', 3, 12, 'Intelligence artificielle'),
(4, '11:15', '11:55', 1, 10, 'HTML'),
(4, '13:30', '15:05', 9, 5, 'VLAN');

-- Mardi 5
INSERT INTO cours (numero_mardi, heure_debut, heure_fin, personne_id, salle_id, sujet) VALUES
(5, '08:10', '09:45', 6, 9, 'Module 319'),
(5, '08:30', '10:05', 3, 12, 'Intelligence artificielle'),
(5, '11:15', '11:55', 1, 10, 'HTML'),
(5, '13:30', '15:05', 9, 5, 'VLAN');

-- Mardi 6
INSERT INTO cours (numero_mardi, heure_debut, heure_fin, personne_id, salle_id, sujet) VALUES
(6, '08:10', '09:45', 6, 9, 'Module 319'),
(6, '08:30', '10:05', 3, 12, 'Intelligence artificielle'),
(6, '11:15', '11:55', 1, 10, 'HTML'),
(6, '13:30', '15:05', 9, 6, 'VLAN');   -- différence

-- ---------- Achats ----------

-- Mardi 1 (le mardi normal)
INSERT INTO achat (numero_mardi, heure, acheteur_id, beneficiaire_id, salle_id, article, prix) VALUES
(1, '08:00', 1, 1, 20, 'Café', 1.5),
(1, '09:50', 6, 6, 20, 'Café', 1.5),
(1, '09:55', 8, 8, 21, 'Thé', 1.5),
(1, '12:00', 3, 3, 22, 'Repas', 9.0);

-- Mardi 2
INSERT INTO achat (numero_mardi, heure, acheteur_id, beneficiaire_id, salle_id, article, prix) VALUES
(2, '08:00', 1, 1, 20, 'Café', 1.5),
(2, '09:55', 8, 8, 21, 'Thé', 1.5),
(2, '10:00', 6, 6, 20, 'Café', 1.5),   -- différence
(2, '12:00', 3, 3, 22, 'Repas', 9.0);

-- Mardi 3
INSERT INTO achat (numero_mardi, heure, acheteur_id, beneficiaire_id, salle_id, article, prix) VALUES
(3, '08:00', 1, 1, 20, 'Café', 1.5),
(3, '09:50', 6, 6, 20, 'Café', 1.5),
(3, '09:55', 8, 8, 21, 'Thé', 1.5),
(3, '12:00', 3, 3, 21, 'Repas', 9.0);   -- différence

-- Mardi 4
INSERT INTO achat (numero_mardi, heure, acheteur_id, beneficiaire_id, salle_id, article, prix) VALUES
(4, '08:00', 1, 1, 20, 'Café', 1.5),
(4, '09:50', 6, 6, 20, 'Café', 1.5),
(4, '09:55', 8, 8, 21, 'Thé', 1.5),
(4, '12:00', 3, 3, 22, 'Repas', 9.0);

-- Mardi 5
INSERT INTO achat (numero_mardi, heure, acheteur_id, beneficiaire_id, salle_id, article, prix) VALUES
(5, '08:00', 1, 1, 20, 'Café', 1.5),
(5, '09:50', 6, 6, 20, 'Café', 1.5),
(5, '09:55', 8, 8, 20, 'Thé', 1.5),   -- différence
(5, '12:00', 3, 3, 22, 'Repas', 9.0);

-- Mardi 6
INSERT INTO achat (numero_mardi, heure, acheteur_id, beneficiaire_id, salle_id, article, prix) VALUES
(6, '07:50', 1, 6, 20, 'Café', 1.5),   -- différence
(6, '07:50', 1, 8, 20, 'Thé', 1.5),   -- différence
(6, '08:00', 1, 1, 20, 'Café', 1.5),
(6, '12:00', 3, 3, 22, 'Repas', 9.0);

-- ---------- Badges ----------

-- Mardi 1 (le mardi normal)
INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(1, '08:05', 5, 18, 'entrée'),
(1, '09:15', 2, 19, 'entrée'),
(1, '11:00', 2, 19, 'sortie'),
(1, '12:10', 5, 18, 'sortie'),
(1, '13:00', 5, 18, 'entrée'),
(1, '16:45', 5, 18, 'sortie'),
(1, '17:00', 7, 23, 'sortie');

-- Mardi 2
INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(2, '08:05', 5, 18, 'entrée'),
(2, '09:15', 2, 19, 'entrée'),
(2, '11:00', 2, 19, 'sortie'),
(2, '12:10', 5, 18, 'sortie'),
(2, '13:00', 5, 18, 'entrée'),
(2, '16:45', 5, 18, 'sortie'),
(2, '17:00', 7, 23, 'sortie');

-- Mardi 3
INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(3, '08:05', 5, 18, 'entrée'),
(3, '09:15', 2, 19, 'entrée'),
(3, '11:40', 2, 19, 'sortie'),   -- différence
(3, '12:10', 5, 18, 'sortie'),
(3, '13:00', 5, 18, 'entrée'),
(3, '16:45', 5, 18, 'sortie'),
(3, '17:00', 7, 23, 'sortie');

-- Mardi 4
INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(4, '08:05', 5, 18, 'entrée'),
(4, '09:15', 2, 19, 'entrée'),
(4, '11:00', 2, 19, 'sortie'),
(4, '12:10', 5, 18, 'sortie'),
(4, '13:00', 5, 19, 'entrée'),   -- différence
(4, '16:45', 5, 19, 'sortie'),   -- différence
(4, '17:00', 7, 23, 'sortie');

-- Mardi 5
INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(5, '08:05', 5, 18, 'entrée'),
(5, '09:15', 2, 19, 'entrée'),
(5, '11:00', 2, 19, 'sortie'),
(5, '12:10', 5, 18, 'sortie'),
(5, '13:00', 5, 18, 'entrée'),
(5, '16:45', 5, 18, 'sortie'),
(5, '17:00', 7, 23, 'sortie');

-- Mardi 6
INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(6, '08:05', 5, 18, 'entrée'),
(6, '09:15', 2, 19, 'entrée'),
(6, '11:00', 2, 19, 'sortie'),
(6, '12:10', 5, 18, 'sortie'),
(6, '13:00', 5, 18, 'entrée'),
(6, '16:45', 5, 18, 'sortie'),
(6, '17:00', 7, 23, 'sortie');

-- ---------- Journal du serveur ----------

-- Mardi 1 (le mardi normal)
INSERT INTO journal_serveur (numero_mardi, heure, compte_id, poste_id, action) VALUES
(1, '06:00', 1, 1, 'Sauvegarde du matin'),
(1, '08:15', 8, 3, 'Ouverture de session'),
(1, '09:00', 5, 6, 'Ouverture de session'),
(1, '09:20', 3, 2, 'Lancement du patch'),
(1, '10:55', 3, 2, 'Fin du patch'),
(1, '11:05', 8, 4, 'Ouverture de session'),
(1, '14:32', 5, 6, 'Fermeture de session'),
(1, '15:32', 8, 3, 'Fermeture de session'),
(1, '23:59', 8, 4, 'Restauration de la sauvegarde');

-- Mardi 2
INSERT INTO journal_serveur (numero_mardi, heure, compte_id, poste_id, action) VALUES
(2, '06:00', 1, 1, 'Sauvegarde du matin'),
(2, '08:15', 8, 3, 'Ouverture de session'),
(2, '09:00', 5, 6, 'Ouverture de session'),
(2, '09:20', 3, 2, 'Lancement du patch'),
(2, '10:55', 3, 2, 'Fin du patch'),
(2, '11:05', 8, 4, 'Ouverture de session'),
(2, '14:32', 5, 6, 'Fermeture de session'),
(2, '15:32', 8, 3, 'Fermeture de session'),
(2, '23:59', 8, 4, 'Restauration de la sauvegarde');

-- Mardi 3
INSERT INTO journal_serveur (numero_mardi, heure, compte_id, poste_id, action) VALUES
(3, '06:00', 1, 1, 'Sauvegarde du matin'),
(3, '08:15', 8, 3, 'Ouverture de session'),
(3, '09:00', 5, 6, 'Ouverture de session'),
(3, '09:20', 3, 2, 'Lancement du patch'),
(3, '11:05', 8, 4, 'Ouverture de session'),
(3, '11:35', 3, 2, 'Fin du patch'),   -- différence
(3, '14:32', 5, 6, 'Fermeture de session'),
(3, '15:32', 8, 3, 'Fermeture de session'),
(3, '23:59', 8, 4, 'Restauration de la sauvegarde');

-- Mardi 4
INSERT INTO journal_serveur (numero_mardi, heure, compte_id, poste_id, action) VALUES
(4, '06:00', 1, 1, 'Sauvegarde du matin'),
(4, '08:15', 8, 3, 'Ouverture de session'),
(4, '09:00', 5, 6, 'Ouverture de session'),
(4, '09:20', 3, 2, 'Lancement du patch'),
(4, '10:55', 3, 2, 'Fin du patch'),
(4, '11:05', 8, 4, 'Ouverture de session'),
(4, '14:32', 5, 6, 'Fermeture de session'),
(4, '14:52', 8, 3, 'Fermeture de session'),   -- différence
(4, '23:59', 8, 4, 'Restauration de la sauvegarde');

-- Mardi 5
INSERT INTO journal_serveur (numero_mardi, heure, compte_id, poste_id, action) VALUES
(5, '06:00', 1, 1, 'Sauvegarde du matin'),
(5, '08:15', 8, 3, 'Ouverture de session'),
(5, '09:00', 5, 6, 'Ouverture de session'),
(5, '09:20', 3, 2, 'Lancement du patch'),
(5, '10:55', 3, 2, 'Fin du patch'),
(5, '11:05', 8, 4, 'Ouverture de session'),
(5, '14:32', 5, 6, 'Fermeture de session'),
(5, '15:32', 8, 3, 'Fermeture de session'),
(5, '23:59', 8, 4, 'Restauration de la sauvegarde');

-- Mardi 6
INSERT INTO journal_serveur (numero_mardi, heure, compte_id, poste_id, action) VALUES
(6, '06:00', 1, 1, 'Sauvegarde du matin'),
(6, '08:15', 8, 3, 'Ouverture de session'),
(6, '09:00', 5, 6, 'Ouverture de session'),
(6, '09:20', 3, 2, 'Lancement du patch'),
(6, '10:55', 3, 2, 'Fin du patch'),
(6, '11:05', 8, 4, 'Ouverture de session'),
(6, '14:32', 5, 6, 'Fermeture de session'),
(6, '15:32', 8, 3, 'Fermeture de session'),
(6, '23:59', 8, 4, 'Restauration de la sauvegarde');

-- ---------- Devoirs ----------

-- Mardi 1 (le mardi normal)
INSERT INTO devoir (numero_mardi, heure, personne_id, message) VALUES
(1, '11:50', 1, 'Refaire la page du cours sans regarder la solution.'),
(1, '14:35', 4, 'Les notes du test de SQL sont en ligne. On en parle au prochain cours.'),
(1, '15:00', 9, 'Relire la théorie sur les VLAN.');

-- Mardi 2
INSERT INTO devoir (numero_mardi, heure, personne_id, message) VALUES
(2, '11:50', 1, 'Refaire la page du cours sans regarder la solution.'),
(2, '14:35', 4, 'Les notes du test de SQL sont en ligne. On en parle au prochain cours.'),
(2, '15:00', 9, 'Relire la théorie sur les VLAN.');

-- Mardi 3
INSERT INTO devoir (numero_mardi, heure, personne_id, message) VALUES
(3, '11:50', 1, 'Refaire la page du cours sans regarder la solution.'),
(3, '14:35', 4, 'Les notes du test de SQL sont en ligne. On en parle au prochain cours.'),
(3, '15:00', 9, 'Relire la théorie sur les VLAN.');

-- Mardi 4
INSERT INTO devoir (numero_mardi, heure, personne_id, message) VALUES
(4, '11:50', 1, 'Refaire la page du cours sans regarder la solution.'),
(4, '14:35', 4, 'Les notes du test de SQL sont en ligne. On en parle au prochain cours.'),
(4, '15:00', 9, 'Relire la théorie sur les VLAN.');

-- Mardi 5
INSERT INTO devoir (numero_mardi, heure, personne_id, message) VALUES
(5, '08:20', 1, 'Devoir de HTML annulé, à cause des mauvaises notes en SQL.'),   -- différence
(5, '14:35', 4, 'Les notes du test de SQL sont en ligne. On en parle au prochain cours.'),
(5, '15:00', 9, 'Relire la théorie sur les VLAN.');

-- Mardi 6
INSERT INTO devoir (numero_mardi, heure, personne_id, message) VALUES
(6, '11:50', 1, 'Refaire la page du cours sans regarder la solution.'),
(6, '14:35', 4, 'Les notes du test de SQL sont en ligne. On en parle au prochain cours.'),
(6, '15:00', 9, 'Relire la théorie sur les VLAN.');

-- ---------- Tables plus courtes ----------

INSERT INTO note (numero_mardi, personne_id, branche, moyenne, heure_enregistrement) VALUES
(1, 4, 'SQL', 3.4, '14:30'),
(2, 4, 'SQL', 3.4, '14:30'),
(3, 4, 'SQL', 3.4, '14:30'),
(4, 4, 'SQL', 3.4, '14:30'),
(5, 4, 'SQL', 3.4, '14:30'),
(6, 4, 'SQL', 3.4, '14:30');

INSERT INTO reservation (numero_mardi, heure_debut, heure_fin, salle_id, personne_id, motif) VALUES
(1, '10:15', '10:45', 17, 8, 'Pitch'),
(2, '10:15', '10:45', 17, 8, 'Pitch'),
(3, '10:15', '10:45', 17, 8, 'Pitch'),
(4, '10:15', '10:45', 17, 8, 'Pitch'),
(4, '15:00', '16:00', 15, 7, 'Réunion des doyens'),   -- différence
(5, '10:15', '10:45', 17, 8, 'Pitch'),
(6, '10:15', '10:45', 17, 8, 'Pitch');

INSERT INTO incident (numero_mardi, heure, salle_id, description) VALUES
(3, '10:50', 19, 'Le patch des serveurs a échoué, il faut le relancer'),
(3, '11:30', 22, 'Fuite d''eau, la cantine est fermée'),
(4, '12:45', 18, 'Le lecteur de badge est en panne'),
(5, '09:40', 21, 'La machine à boissons est en panne'),
(6, '13:15', 5, 'Le projecteur est en panne');

INSERT INTO page_web (id, numero_mardi, personne_id, titre) VALUES
(1, 1, 1, 'Page du cours de HTML'),
(2, 2, 1, 'Page du cours de HTML'),
(3, 3, 1, 'Page du cours de HTML'),
(4, 4, 1, 'Page du cours de HTML'),
(5, 5, 1, 'Page du cours de HTML'),
(6, 6, 1, 'Page du cours de HTML'),
(7, 1, 9, 'Résumé sur les VLAN'),
(8, 2, 9, 'Résumé sur les VLAN'),
(9, 3, 9, 'Résumé sur les VLAN'),
(10, 4, 9, 'Résumé sur les VLAN'),
(11, 5, 9, 'Résumé sur les VLAN'),
(12, 6, 9, 'Résumé sur les VLAN');

-- La page de Balisier a 12, 9, 6, 4, 2 puis 1 erreur. Celle de Vlanier en garde 3.
INSERT INTO erreur (page_id, ligne, description, correction) VALUES
(1, 3, 'La balise title est vide', '<title>Mon cours de HTML</title>'),
(1, 5, 'Le jeu de caractères manque, les accents sont illisibles', '<meta charset="utf-8">'),
(1, 9, 'La balise h1 n''est pas fermée', '</h1>'),
(1, 12, 'L''image n''a pas de texte alternatif', 'alt="Logo de l''ETML"'),
(1, 14, 'Le lien ne mène nulle part', 'href="https://www.etml.ch"'),
(1, 17, 'Un point-virgule manque dans le CSS', 'color: black;'),
(1, 20, 'La liste n''est pas fermée', '</ul>'),
(1, 23, 'Le texte est blanc sur fond blanc', 'color: black;'),
(1, 26, 'Le bouton n''a pas de texte', '<button>Envoyer</button>'),
(1, 31, 'Deux éléments ont le même id', 'id="menu-bas"'),
(1, 34, 'Le tableau n''a pas d''en-tête', '<th>Heure</th>'),
(1, 42, 'Une div n''est pas centrée', 'margin: 0 auto;'),
(2, 12, 'L''image n''a pas de texte alternatif', 'alt="Logo de l''ETML"'),
(2, 14, 'Le lien ne mène nulle part', 'href="https://www.etml.ch"'),
(2, 17, 'Un point-virgule manque dans le CSS', 'color: black;'),
(2, 20, 'La liste n''est pas fermée', '</ul>'),
(2, 23, 'Le texte est blanc sur fond blanc', 'color: black;'),
(2, 26, 'Le bouton n''a pas de texte', '<button>Envoyer</button>'),
(2, 31, 'Deux éléments ont le même id', 'id="menu-bas"'),
(2, 34, 'Le tableau n''a pas d''en-tête', '<th>Heure</th>'),
(2, 42, 'Une div n''est pas centrée', 'margin: 0 auto;'),
(3, 20, 'La liste n''est pas fermée', '</ul>'),
(3, 23, 'Le texte est blanc sur fond blanc', 'color: black;'),
(3, 26, 'Le bouton n''a pas de texte', '<button>Envoyer</button>'),
(3, 31, 'Deux éléments ont le même id', 'id="menu-bas"'),
(3, 34, 'Le tableau n''a pas d''en-tête', '<th>Heure</th>'),
(3, 42, 'Une div n''est pas centrée', 'margin: 0 auto;'),
(4, 26, 'Le bouton n''a pas de texte', '<button>Envoyer</button>'),
(4, 31, 'Deux éléments ont le même id', 'id="menu-bas"'),
(4, 34, 'Le tableau n''a pas d''en-tête', '<th>Heure</th>'),
(4, 42, 'Une div n''est pas centrée', 'margin: 0 auto;'),
(5, 34, 'Le tableau n''a pas d''en-tête', '<th>Heure</th>'),
(5, 42, 'Une div n''est pas centrée', 'margin: 0 auto;'),
(6, 42, 'Une div n''est pas centrée', 'margin: 0 auto;'),
(7, 4, 'La balise title est vide', '<title>VLAN</title>'),
(7, 11, 'L''image n''a pas de texte alternatif', 'alt="Schéma du réseau"'),
(7, 18, 'Le tableau n''est pas fermé', '</table>'),
(8, 4, 'La balise title est vide', '<title>VLAN</title>'),
(8, 11, 'L''image n''a pas de texte alternatif', 'alt="Schéma du réseau"'),
(8, 18, 'Le tableau n''est pas fermé', '</table>'),
(9, 4, 'La balise title est vide', '<title>VLAN</title>'),
(9, 11, 'L''image n''a pas de texte alternatif', 'alt="Schéma du réseau"'),
(9, 18, 'Le tableau n''est pas fermé', '</table>'),
(10, 4, 'La balise title est vide', '<title>VLAN</title>'),
(10, 11, 'L''image n''a pas de texte alternatif', 'alt="Schéma du réseau"'),
(10, 18, 'Le tableau n''est pas fermé', '</table>'),
(11, 4, 'La balise title est vide', '<title>VLAN</title>'),
(11, 11, 'L''image n''a pas de texte alternatif', 'alt="Schéma du réseau"'),
(11, 18, 'Le tableau n''est pas fermé', '</table>'),
(12, 4, 'La balise title est vide', '<title>VLAN</title>'),
(12, 11, 'L''image n''a pas de texte alternatif', 'alt="Schéma du réseau"'),
(12, 18, 'Le tableau n''est pas fermé', '</table>');
