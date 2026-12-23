-- =====================================================================
--  LE JOUR SANS FIN : enquête SQL à l'ETML
--  MySQL 8
--
--  ATTENTION : les parties 5 et 6 contiennent la solution.
--  Ce script supprime puis recrée la base `jour_sans_fin`.
--
--  Partie 1 : les tables
--  Partie 2 : les personnes, les salles, les comptes et les postes
--  Partie 3 : le mardi normal (mardi 1)
--  Partie 4 : la boucle, qui copie le mardi 1 sur les mardis 2 à 36
--  Partie 5 : les mardis où quelque chose change
--  Partie 6 : la page web qui survit à la boucle
-- =====================================================================

SET NAMES utf8mb4;

DROP DATABASE IF EXISTS jour_sans_fin;
CREATE DATABASE jour_sans_fin CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE jour_sans_fin;

-- =====================================================================
--  PARTIE 1 : LES TABLES
--
--  Une colonne en ..._id contient le numéro d'une ligne d'une autre
--  table. C'est elle qu'on utilise dans les jointures.
--
--  Les tables qui racontent les mardis ont une clé primaire de plusieurs
--  colonnes, qui commence par numero_mardi. Les lignes restent ainsi
--  rangées par mardi, et les différences ne sont pas à la fin.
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

-- Le programme habituel : qui fait quoi, où et à quelle heure.
CREATE TABLE journee (
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  personne_id  INT NOT NULL,
  salle_id     INT NOT NULL,
  action       VARCHAR(100) NOT NULL,
  PRIMARY KEY (numero_mardi, heure, personne_id),
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id),
  FOREIGN KEY (salle_id) REFERENCES salle(id)
);

CREATE TABLE cours (
  numero_mardi INT NOT NULL,
  heure_debut  TIME NOT NULL,
  heure_fin    TIME NOT NULL,          -- heure de fin réelle
  personne_id  INT NOT NULL,           -- la personne qui donne le cours
  salle_id     INT NOT NULL,
  sujet        VARCHAR(40) NOT NULL,
  PRIMARY KEY (numero_mardi, heure_debut, personne_id),
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id),
  FOREIGN KEY (salle_id) REFERENCES salle(id)
);

-- Les profs qui assistent au cours ou au pitch de quelqu'un d'autre.
CREATE TABLE presence (
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  personne_id  INT NOT NULL,           -- la personne qui assiste
  salle_id     INT NOT NULL,
  evenement    VARCHAR(40) NOT NULL,
  PRIMARY KEY (numero_mardi, heure, personne_id),
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id),
  FOREIGN KEY (salle_id) REFERENCES salle(id)
);

-- L'acheteur paie, le bénéficiaire boit ou mange.
CREATE TABLE achat (
  numero_mardi    INT NOT NULL,
  heure           TIME NOT NULL,
  acheteur_id     INT NOT NULL,
  beneficiaire_id INT NOT NULL,
  salle_id        INT NOT NULL,
  article         VARCHAR(20) NOT NULL,
  prix            DECIMAL(5,2) NOT NULL,
  PRIMARY KEY (numero_mardi, heure, acheteur_id, beneficiaire_id),
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (acheteur_id) REFERENCES personne(id),
  FOREIGN KEY (beneficiaire_id) REFERENCES personne(id),
  FOREIGN KEY (salle_id) REFERENCES salle(id)
);

-- Les salles serveur, et la sortie de l'école en fin de journée.
-- Après 18:00, la porte de l'école s'ouvre sans badge : rien n'est noté.
CREATE TABLE badge (
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  personne_id  INT NOT NULL,
  salle_id     INT NOT NULL,
  sens         VARCHAR(10) NOT NULL,   -- 'entrée' ou 'sortie'
  PRIMARY KEY (numero_mardi, heure, personne_id),
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id),
  FOREIGN KEY (salle_id) REFERENCES salle(id)
);

CREATE TABLE incident (
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  salle_id     INT NOT NULL,
  description  VARCHAR(100) NOT NULL,
  PRIMARY KEY (numero_mardi, heure, salle_id),
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (salle_id) REFERENCES salle(id)
);

CREATE TABLE reservation (
  numero_mardi INT NOT NULL,
  heure_debut  TIME NOT NULL,
  heure_fin    TIME NOT NULL,
  salle_id     INT NOT NULL,
  personne_id  INT NOT NULL,
  motif        VARCHAR(40) NOT NULL,
  PRIMARY KEY (numero_mardi, heure_debut, salle_id),
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (salle_id) REFERENCES salle(id),
  FOREIGN KEY (personne_id) REFERENCES personne(id)
);

-- Le matériel et les livres empruntés.
CREATE TABLE pret (
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  personne_id  INT NOT NULL,
  objet        VARCHAR(40) NOT NULL,
  PRIMARY KEY (numero_mardi, heure, personne_id),
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id)
);

-- Ce que chaque compte fait sur chaque poste.
CREATE TABLE journal_serveur (
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  compte_id    INT NOT NULL,
  poste_id     INT NOT NULL,
  action       VARCHAR(60) NOT NULL,
  PRIMARY KEY (numero_mardi, heure, poste_id),
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (compte_id) REFERENCES compte(id),
  FOREIGN KEY (poste_id) REFERENCES poste(id)
);

-- personne_id = le prof qui a enregistré les notes.
CREATE TABLE note (
  numero_mardi         INT NOT NULL,
  heure_enregistrement TIME NOT NULL,
  personne_id          INT NOT NULL,
  branche              VARCHAR(20) NOT NULL,
  moyenne              DECIMAL(2,1) NOT NULL,
  PRIMARY KEY (numero_mardi, heure_enregistrement, personne_id),
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id)
);

-- Les messages que les profs envoient à leurs élèves.
CREATE TABLE devoir (
  numero_mardi INT NOT NULL,
  heure        TIME NOT NULL,
  personne_id  INT NOT NULL,
  message      VARCHAR(120) NOT NULL,
  PRIMARY KEY (numero_mardi, heure, personne_id),
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero),
  FOREIGN KEY (personne_id) REFERENCES personne(id)
);

-- L'état d'une page web à la fin de chaque mardi.
CREATE TABLE version (
  id           INT PRIMARY KEY,
  numero_mardi INT NOT NULL,
  fichier      VARCHAR(30) NOT NULL,
  support      VARCHAR(40) NOT NULL,   -- où le fichier est enregistré
  morceau      VARCHAR(30) NULL,       -- code ajouté ce mardi-là
  FOREIGN KEY (numero_mardi) REFERENCES mardi(numero)
);

-- Les erreurs qui restent dans chaque version.
CREATE TABLE erreur (
  version_id  INT NOT NULL,
  ligne       INT NOT NULL,
  description VARCHAR(80) NOT NULL,
  PRIMARY KEY (version_id, ligne),
  FOREIGN KEY (version_id) REFERENCES version(id)
);

-- =====================================================================
--  PARTIE 2 : LES PERSONNES, LES SALLES, LES COMPTES ET LES POSTES
-- =====================================================================

-- Toutes les personnes sont inventées.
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

-- Trente-six fois le même mardi.
INSERT INTO mardi (numero, jour, date_jour) VALUES
(1, 'mardi', '2026-05-12'),
(2, 'mardi', '2026-05-12'),
(3, 'mardi', '2026-05-12'),
(4, 'mardi', '2026-05-12'),
(5, 'mardi', '2026-05-12'),
(6, 'mardi', '2026-05-12'),
(7, 'mardi', '2026-05-12'),
(8, 'mardi', '2026-05-12'),
(9, 'mardi', '2026-05-12'),
(10, 'mardi', '2026-05-12'),
(11, 'mardi', '2026-05-12'),
(12, 'mardi', '2026-05-12'),
(13, 'mardi', '2026-05-12'),
(14, 'mardi', '2026-05-12'),
(15, 'mardi', '2026-05-12'),
(16, 'mardi', '2026-05-12'),
(17, 'mardi', '2026-05-12'),
(18, 'mardi', '2026-05-12'),
(19, 'mardi', '2026-05-12'),
(20, 'mardi', '2026-05-12'),
(21, 'mardi', '2026-05-12'),
(22, 'mardi', '2026-05-12'),
(23, 'mardi', '2026-05-12'),
(24, 'mardi', '2026-05-12'),
(25, 'mardi', '2026-05-12'),
(26, 'mardi', '2026-05-12'),
(27, 'mardi', '2026-05-12'),
(28, 'mardi', '2026-05-12'),
(29, 'mardi', '2026-05-12'),
(30, 'mardi', '2026-05-12'),
(31, 'mardi', '2026-05-12'),
(32, 'mardi', '2026-05-12'),
(33, 'mardi', '2026-05-12'),
(34, 'mardi', '2026-05-12'),
(35, 'mardi', '2026-05-12'),
(36, 'mardi', '2026-05-12');

-- =====================================================================
--  PARTIE 3 : LE MARDI NORMAL (mardi 1)
--  Un changement ici s'applique à tous les mardis.
-- =====================================================================

INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(1, '08:00', 1, 20, 'Boit un café'),
(1, '08:05', 5, 18, 'Badge pour entrer'),
(1, '08:10', 6, 9, 'Commence le cours 319'),
(1, '08:15', 7, 7, 'Ouvre les horaires du T3 pour les modifier'),
(1, '08:30', 3, 12, 'Parle d''IA avec ses élèves'),
(1, '09:00', 4, 16, 'Commence à corriger des tests'),
(1, '09:15', 2, 19, 'Badge pour entrer et lance le patch des serveurs'),
(1, '09:50', 6, 20, 'Prend un café à la pause'),
(1, '09:55', 8, 21, 'Prend un thé avant son pitch'),
(1, '10:15', 8, 17, 'Donne un pitch'),
(1, '10:30', 9, 5, 'Refait la théorie du prochain cours'),
(1, '11:00', 2, 19, 'Termine le patch et badge pour sortir'),
(1, '11:05', 7, 10, 'Ouvre sa session pour afficher les horaires'),
(1, '11:15', 1, 10, 'Donne un cours de HTML'),
(1, '12:00', 3, 22, 'Achète son repas'),
(1, '12:10', 5, 18, 'Badge pour sortir manger'),
(1, '12:15', 8, 10, 'Répète son prochain pitch'),
(1, '12:50', 3, 10, 'Teste une nouvelle IA'),
(1, '13:00', 5, 18, 'Badge pour entrer de nouveau'),
(1, '13:30', 9, 5, 'Donne son cours sur les VLAN'),
(1, '14:30', 4, 16, 'Enregistre les notes des tests'),
(1, '15:30', 7, 7, 'Enregistre les horaires du T3'),
(1, '16:10', 6, 23, 'Badge pour sortir de l''école'),
(1, '16:15', 4, 10, 'Prépare le prochain test'),
(1, '16:20', 9, 23, 'Badge pour sortir de l''école'),
(1, '16:45', 5, 18, 'Badge pour sortir, en dernier'),
(1, '16:50', 5, 23, 'Badge pour sortir de l''école'),
(1, '16:55', 2, 23, 'Badge pour sortir de l''école'),
(1, '17:00', 7, 23, 'Badge pour sortir de l''école');

INSERT INTO cours (numero_mardi, heure_debut, heure_fin, personne_id, salle_id, sujet) VALUES
(1, '08:10', '09:45', 6, 9, 'Module 319'),
(1, '08:30', '10:05', 3, 12, 'Intelligence artificielle'),
(1, '11:15', '11:55', 1, 10, 'HTML'),
(1, '13:30', '15:05', 9, 5, 'VLAN');

INSERT INTO achat (numero_mardi, heure, acheteur_id, beneficiaire_id, salle_id, article, prix) VALUES
(1, '08:00', 1, 1, 20, 'Café', 1.5),
(1, '09:50', 6, 6, 20, 'Café', 1.5),
(1, '09:55', 8, 8, 21, 'Thé', 1.5),
(1, '12:00', 3, 3, 22, 'Repas', 9.0);

INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(1, '08:05', 5, 18, 'entrée'),
(1, '09:15', 2, 19, 'entrée'),
(1, '11:00', 2, 19, 'sortie'),
(1, '12:10', 5, 18, 'sortie'),
(1, '13:00', 5, 18, 'entrée'),
(1, '16:10', 6, 23, 'sortie'),
(1, '16:20', 9, 23, 'sortie'),
(1, '16:45', 5, 18, 'sortie'),
(1, '16:50', 5, 23, 'sortie'),
(1, '16:55', 2, 23, 'sortie'),
(1, '17:00', 7, 23, 'sortie');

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

INSERT INTO devoir (numero_mardi, heure, personne_id, message) VALUES
(1, '11:50', 1, 'Refaire la page du cours sans regarder la solution.'),
(1, '14:35', 4, 'Les notes du test de SQL sont en ligne. On en parle au prochain cours.'),
(1, '15:00', 9, 'Relire la théorie sur les VLAN.');

INSERT INTO note (numero_mardi, heure_enregistrement, personne_id, branche, moyenne) VALUES
(1, '14:30', 4, 'SQL', 3.4);

INSERT INTO reservation (numero_mardi, heure_debut, heure_fin, salle_id, personne_id, motif) VALUES
(1, '10:15', '10:45', 17, 8, 'Pitch');

-- =====================================================================
--  PARTIE 4 : LA BOUCLE
--  CROSS JOIN associe chaque ligne du mardi 1 à chacun des mardis 2 à 36.
-- =====================================================================

INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action)
SELECT m.numero, j.heure, j.personne_id, j.salle_id, j.action
FROM journee j CROSS JOIN mardi m
WHERE j.numero_mardi = 1 AND m.numero > 1;

INSERT INTO cours (numero_mardi, heure_debut, heure_fin, personne_id, salle_id, sujet)
SELECT m.numero, c.heure_debut, c.heure_fin, c.personne_id, c.salle_id, c.sujet
FROM cours c CROSS JOIN mardi m
WHERE c.numero_mardi = 1 AND m.numero > 1;

INSERT INTO achat (numero_mardi, heure, acheteur_id, beneficiaire_id, salle_id, article, prix)
SELECT m.numero, a.heure, a.acheteur_id, a.beneficiaire_id, a.salle_id, a.article, a.prix
FROM achat a CROSS JOIN mardi m
WHERE a.numero_mardi = 1 AND m.numero > 1;

INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens)
SELECT m.numero, b.heure, b.personne_id, b.salle_id, b.sens
FROM badge b CROSS JOIN mardi m
WHERE b.numero_mardi = 1 AND m.numero > 1;

INSERT INTO journal_serveur (numero_mardi, heure, compte_id, poste_id, action)
SELECT m.numero, js.heure, js.compte_id, js.poste_id, js.action
FROM journal_serveur js CROSS JOIN mardi m
WHERE js.numero_mardi = 1 AND m.numero > 1;

INSERT INTO devoir (numero_mardi, heure, personne_id, message)
SELECT m.numero, d.heure, d.personne_id, d.message
FROM devoir d CROSS JOIN mardi m
WHERE d.numero_mardi = 1 AND m.numero > 1;

INSERT INTO note (numero_mardi, heure_enregistrement, personne_id, branche, moyenne)
SELECT m.numero, n.heure_enregistrement, n.personne_id, n.branche, n.moyenne
FROM note n CROSS JOIN mardi m
WHERE n.numero_mardi = 1 AND m.numero > 1;

INSERT INTO reservation (numero_mardi, heure_debut, heure_fin, salle_id, personne_id, motif)
SELECT m.numero, r.heure_debut, r.heure_fin, r.salle_id, r.personne_id, r.motif
FROM reservation r CROSS JOIN mardi m
WHERE r.numero_mardi = 1 AND m.numero > 1;

-- =====================================================================
--  PARTIE 5 : LES MARDIS OÙ QUELQUE CHOSE CHANGE (la solution !)
--
--  Un bloc par mardi, à déplacer ou à modifier librement. Quand un
--  moment change, on retire la ligne normale, puis on ajoute la nouvelle.
--  Les 15 autres mardis sont identiques au mardi 1.
--
--  Balisier, Sprintz, Neuronaz et Jointet restent après 18:00 : leur
--  départ n'est pas noté. Les blocs [ALIBI] innocentent les trois autres.
--
--  Les blocs [PLAN] de Balisier marchent avec la partie 6 : si l'un
--  d'eux change de mardi, il faut aussi changer la partie 6.
-- =====================================================================

-- ---------- Mardi 4 [PLAN] ----------
-- Balisier emprunte une clé USB : sa page ne sera plus effacée.
INSERT INTO pret (numero_mardi, heure, personne_id, objet) VALUES
(4, '12:30', 1, 'Clé USB n° 7');

-- ---------- Mardi 6 [FAUSSE PISTE] ----------
-- Le cours de Tranquillet finit en retard, donc son café aussi.
DELETE FROM cours   WHERE numero_mardi = 6 AND heure_debut = '08:10' AND personne_id = 6;
DELETE FROM achat   WHERE numero_mardi = 6 AND heure = '09:50' AND acheteur_id = 6;
DELETE FROM journee WHERE numero_mardi = 6 AND heure = '09:50' AND personne_id = 6;
INSERT INTO cours (numero_mardi, heure_debut, heure_fin, personne_id, salle_id, sujet) VALUES
(6, '08:10', '09:58', 6, 9, 'Module 319');
INSERT INTO achat (numero_mardi, heure, acheteur_id, beneficiaire_id, salle_id, article, prix) VALUES
(6, '10:00', 6, 6, 20, 'Café', 1.50);
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(6, '10:00', 6, 20, 'Prend un café à la pause');

-- ---------- Mardi 8 [ALIBI] ----------
-- Sprintz part tôt, et pourtant la sauvegarde est restaurée ce soir-là.
INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(8, '16:30', 8, 23, 'sortie');

-- ---------- Mardi 9 [PLAN] ----------
-- Balisier assiste au cours d'IA de Neuronaz.
INSERT INTO presence (numero_mardi, heure, personne_id, salle_id, evenement) VALUES
(9, '08:30', 1, 12, 'Cours d''intelligence artificielle');

-- ---------- Mardi 11 [FAUSSE PISTE] ----------
-- La cantine est fermée, Neuronaz mange en B24.
INSERT INTO incident (numero_mardi, heure, salle_id, description) VALUES
(11, '11:30', 22, 'Fuite d''eau, la cantine est fermée');
DELETE FROM achat   WHERE numero_mardi = 11 AND heure = '12:00' AND acheteur_id = 3;
DELETE FROM journee WHERE numero_mardi = 11 AND heure = '12:00' AND personne_id = 3;
INSERT INTO achat (numero_mardi, heure, acheteur_id, beneficiaire_id, salle_id, article, prix) VALUES
(11, '12:00', 3, 3, 21, 'Repas', 9.00);
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(11, '12:00', 3, 21, 'Achète son repas');

-- ---------- Mardi 13 [FAUSSE PISTE] ----------
-- Le patch échoue, Patchoud reste plus longtemps en A24.
INSERT INTO incident (numero_mardi, heure, salle_id, description) VALUES
(13, '10:50', 19, 'Le patch des serveurs a échoué, il faut le relancer');
DELETE FROM badge           WHERE numero_mardi = 13 AND heure = '11:00' AND personne_id = 2;
DELETE FROM journee         WHERE numero_mardi = 13 AND heure = '11:00' AND personne_id = 2;
DELETE FROM journal_serveur WHERE numero_mardi = 13 AND heure = '10:55' AND poste_id = 2;
INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(13, '11:40', 2, 19, 'sortie');
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(13, '11:40', 2, 19, 'Termine le patch et badge pour sortir');
INSERT INTO journal_serveur (numero_mardi, heure, compte_id, poste_id, action) VALUES
(13, '11:35', 3, 2, 'Fin du patch');

-- ---------- Mardi 14 [PLAN] ----------
-- Balisier assiste au cours 319 de Tranquillet.
INSERT INTO presence (numero_mardi, heure, personne_id, salle_id, evenement) VALUES
(14, '08:10', 1, 9, 'Cours 319');

-- ---------- Mardi 16 [FAUSSE PISTE] ----------
-- Vlanier prépare son cours sur les VLAN.
INSERT INTO pret (numero_mardi, heure, personne_id, objet) VALUES
(16, '11:30', 9, 'Switch 24 ports');

-- ---------- Mardi 17 [FAUSSE PISTE] ----------
-- Planchoud se dépêche, car il a une réunion à 15:00.
INSERT INTO reservation (numero_mardi, heure_debut, heure_fin, salle_id, personne_id, motif) VALUES
(17, '15:00', '16:00', 15, 7, 'Réunion des doyens');
DELETE FROM journee         WHERE numero_mardi = 17 AND heure = '15:30' AND personne_id = 7;
DELETE FROM journal_serveur WHERE numero_mardi = 17 AND heure = '15:32' AND poste_id = 3;
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(17, '14:50', 7, 7, 'Enregistre les horaires du T3');
INSERT INTO journal_serveur (numero_mardi, heure, compte_id, poste_id, action) VALUES
(17, '14:52', 8, 3, 'Fermeture de session');

-- ---------- Mardi 19 [PLAN] ----------
-- Balisier assiste au pitch de Sprintz.
INSERT INTO presence (numero_mardi, heure, personne_id, salle_id, evenement) VALUES
(19, '10:15', 1, 17, 'Pitch');

-- ---------- Mardi 20 [ALIBI] ----------
-- Neuronaz part tôt, et pourtant la sauvegarde est restaurée ce soir-là.
INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(20, '16:40', 3, 23, 'sortie');

-- ---------- Mardi 21 [FAUSSE PISTE] ----------
-- Le lecteur de A14 est en panne, Verrouz va en A24.
INSERT INTO incident (numero_mardi, heure, salle_id, description) VALUES
(21, '12:45', 18, 'Le lecteur de badge est en panne');
DELETE FROM badge   WHERE numero_mardi = 21 AND heure IN ('13:00', '16:45') AND personne_id = 5;
DELETE FROM journee WHERE numero_mardi = 21 AND heure IN ('13:00', '16:45') AND personne_id = 5;
INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(21, '13:00', 5, 19, 'entrée'),
(21, '16:45', 5, 19, 'sortie');
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(21, '13:00', 5, 19, 'Badge pour entrer de nouveau'),
(21, '16:45', 5, 19, 'Badge pour sortir, en dernier');

-- ---------- Mardi 22 [FAUSSE PISTE] ----------
-- Tranquillet est juste curieux.
INSERT INTO presence (numero_mardi, heure, personne_id, salle_id, evenement) VALUES
(22, '10:15', 6, 17, 'Pitch');

-- ---------- Mardi 24 [FAUSSE PISTE] ----------
-- La machine de B24 est en panne, Sprintz va en B14.
INSERT INTO incident (numero_mardi, heure, salle_id, description) VALUES
(24, '09:40', 21, 'La machine à boissons est en panne');
DELETE FROM achat   WHERE numero_mardi = 24 AND heure = '09:55' AND acheteur_id = 8;
DELETE FROM journee WHERE numero_mardi = 24 AND heure = '09:55' AND personne_id = 8;
INSERT INTO achat (numero_mardi, heure, acheteur_id, beneficiaire_id, salle_id, article, prix) VALUES
(24, '09:55', 8, 8, 20, 'Thé', 1.50);
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(24, '09:55', 8, 20, 'Prend un thé avant son pitch');

-- ---------- Mardi 25 [PLAN] ----------
-- Balisier emprunte un livre.
INSERT INTO pret (numero_mardi, heure, personne_id, objet) VALUES
(25, '12:30', 1, 'Livre « Le CSS sans pleurer »');

-- ---------- Mardi 27 [ALIBI] ----------
-- Jointet part tôt, et pourtant la sauvegarde est restaurée ce soir-là.
INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(27, '17:10', 4, 23, 'sortie');

-- ---------- Mardi 28 [FAUSSE PISTE] ----------
-- Le projecteur de A12 est en panne, Vlanier va en A13.
INSERT INTO incident (numero_mardi, heure, salle_id, description) VALUES
(28, '13:15', 5, 'Le projecteur est en panne');
DELETE FROM cours   WHERE numero_mardi = 28 AND heure_debut = '13:30' AND personne_id = 9;
DELETE FROM journee WHERE numero_mardi = 28 AND heure = '13:30' AND personne_id = 9;
INSERT INTO cours (numero_mardi, heure_debut, heure_fin, personne_id, salle_id, sujet) VALUES
(28, '13:30', '15:05', 9, 6, 'VLAN');
INSERT INTO journee (numero_mardi, heure, personne_id, salle_id, action) VALUES
(28, '13:30', 9, 6, 'Donne son cours sur les VLAN');

-- ---------- Mardi 30 [PLAN] ----------
-- Balisier réserve B12 pour travailler sur sa page.
INSERT INTO reservation (numero_mardi, heure_debut, heure_fin, salle_id, personne_id, motif) VALUES
(30, '13:30', '16:00', 10, 1, 'Travail personnel');

-- ---------- Mardi 33 [PLAN] ----------
-- Balisier parle de notes qui n'existent pas encore.
DELETE FROM devoir WHERE numero_mardi = 33 AND heure = '11:50' AND personne_id = 1;
INSERT INTO devoir (numero_mardi, heure, personne_id, message) VALUES
(33, '08:20', 1, 'Devoir de HTML annulé, à cause des mauvaises notes en SQL.');

-- ---------- Mardi 35 [PLAN] ----------
-- Balisier paie d'avance le café de Tranquillet et le thé de Sprintz.
DELETE FROM achat WHERE numero_mardi = 35 AND heure = '09:50' AND acheteur_id = 6;
DELETE FROM achat WHERE numero_mardi = 35 AND heure = '09:55' AND acheteur_id = 8;
INSERT INTO achat (numero_mardi, heure, acheteur_id, beneficiaire_id, salle_id, article, prix) VALUES
(35, '07:50', 1, 6, 20, 'Café', 1.50),
(35, '07:50', 1, 8, 20, 'Thé', 1.50);

-- ---------- Mardi 36 [PLAN] ----------
-- La div est centrée : Balisier rentre chez lui et ne restaure pas
-- la sauvegarde.
DELETE FROM journal_serveur WHERE numero_mardi = 36 AND heure = '23:59' AND poste_id = 4;
INSERT INTO badge (numero_mardi, heure, personne_id, salle_id, sens) VALUES
(36, '17:30', 1, 23, 'sortie');

-- =====================================================================
--  PARTIE 6 : LA PAGE WEB QUI SURVIT À LA BOUCLE (la solution aussi !)
-- =====================================================================

INSERT INTO version (id, numero_mardi, fichier, support, morceau) VALUES
(1, 1, 'index.html', 'Serveur de l''école', NULL),
(2, 2, 'index.html', 'Serveur de l''école', NULL),
(3, 3, 'index.html', 'Serveur de l''école', NULL),
(4, 4, 'index.html', 'Clé USB n° 7', NULL),
(5, 5, 'index.html', 'Clé USB n° 7', NULL),
(6, 6, 'index.html', 'Clé USB n° 7', NULL),
(7, 7, 'index.html', 'Clé USB n° 7', NULL),
(8, 8, 'index.html', 'Clé USB n° 7', NULL),
(9, 9, 'index.html', 'Clé USB n° 7', 'display: block;'),
(10, 10, 'index.html', 'Clé USB n° 7', NULL),
(11, 11, 'index.html', 'Clé USB n° 7', NULL),
(12, 12, 'index.html', 'Clé USB n° 7', NULL),
(13, 13, 'index.html', 'Clé USB n° 7', NULL),
(14, 14, 'index.html', 'Clé USB n° 7', 'width:'),
(15, 15, 'index.html', 'Clé USB n° 7', NULL),
(16, 16, 'index.html', 'Clé USB n° 7', NULL),
(17, 17, 'index.html', 'Clé USB n° 7', NULL),
(18, 18, 'index.html', 'Clé USB n° 7', NULL),
(19, 19, 'index.html', 'Clé USB n° 7', '50%;'),
(20, 20, 'index.html', 'Clé USB n° 7', NULL),
(21, 21, 'index.html', 'Clé USB n° 7', NULL),
(22, 22, 'index.html', 'Clé USB n° 7', NULL),
(23, 23, 'index.html', 'Clé USB n° 7', NULL),
(24, 24, 'index.html', 'Clé USB n° 7', NULL),
(25, 25, 'index.html', 'Clé USB n° 7', 'margin:'),
(26, 26, 'index.html', 'Clé USB n° 7', NULL),
(27, 27, 'index.html', 'Clé USB n° 7', NULL),
(28, 28, 'index.html', 'Clé USB n° 7', NULL),
(29, 29, 'index.html', 'Clé USB n° 7', NULL),
(30, 30, 'index.html', 'Clé USB n° 7', '0 auto;'),
(31, 31, 'index.html', 'Clé USB n° 7', NULL),
(32, 32, 'index.html', 'Clé USB n° 7', NULL),
(33, 33, 'index.html', 'Clé USB n° 7', NULL),
(34, 34, 'index.html', 'Clé USB n° 7', NULL),
(35, 35, 'index.html', 'Clé USB n° 7', NULL),
(36, 36, 'index.html', 'Clé USB n° 7', NULL);

-- Chaque erreur reste dans la page entre deux mardis.
-- Il reste donc 12 erreurs, puis 10, 8, 6, 3, 1 et 0.
-- Dès le mardi 30, Balisier a tous les morceaux, mais il les mélange :
-- il lui faut six essais ratés avant de trouver le mardi 36.
CREATE TEMPORARY TABLE modele_erreur (
  ligne       INT NOT NULL,
  description VARCHAR(80) NOT NULL,
  apparue_le  INT NOT NULL,             -- premier mardi avec l'erreur
  corrigee_le INT NOT NULL              -- premier mardi sans l'erreur
);

INSERT INTO modele_erreur (ligne, description, apparue_le, corrigee_le) VALUES
(3,  'La balise title est vide', 1, 9),
(5,  'Le jeu de caractères manque, les accents sont illisibles', 1, 9),
(9,  'La balise h1 n''est pas fermée', 1, 14),
(12, 'L''image n''a pas de texte alternatif', 1, 14),
(14, 'Le lien ne mène nulle part', 1, 19),
(17, 'Un point-virgule manque dans le CSS', 1, 19),
(20, 'La liste n''est pas fermée', 1, 25),
(23, 'Le texte est blanc sur fond blanc', 1, 25),
(26, 'Le bouton n''a pas de texte', 1, 25),
(31, 'Deux éléments ont le même id', 1, 30),
(34, 'Le tableau n''a pas d''en-tête', 1, 30),
(42, 'La div n''est pas centrée', 1, 30),
(42, 'La div n''est pas centrée. Essai 1 raté : width: block;', 30, 31),
(42, 'La div n''est pas centrée. Essai 2 raté : display: 50%;', 31, 32),
(42, 'La div n''est pas centrée. Essai 3 raté : margin: block;', 32, 33),
(42, 'La div n''est pas centrée. Essai 4 raté : width: 0 auto;', 33, 34),
(42, 'La div n''est pas centrée. Essai 5 raté : display: 0 auto;', 34, 35),
(42, 'La div n''est pas centrée. Essai 6 raté : margin: 50%;', 35, 36);

INSERT INTO erreur (version_id, ligne, description)
SELECT v.id, me.ligne, me.description
FROM version v
JOIN modele_erreur me ON v.numero_mardi >= me.apparue_le AND v.numero_mardi < me.corrigee_le;

DROP TEMPORARY TABLE modele_erreur;
