/* =====================================================================
   Projet entrepot de donnees OULAD - Etape 4 : modele en etoile
   Script a executer dans SSMS (SQL Server 2012).
   Cree la base OULAD_DW : 8 dimensions + 1 table de faits.
   Grain du fait : 1 ligne = 1 etudiant x 1 module x 1 session.
   Les tables sont vides : elles seront remplies a l'etape 7 (SSIS).
   ===================================================================== */

IF DB_ID('OULAD_DW') IS NULL
    CREATE DATABASE OULAD_DW;
GO

USE OULAD_DW;
GO

/* La table de faits est supprimee en premier (cles etrangeres) */
IF OBJECT_ID('dbo.FAIT_PARCOURS_ETUDIANT', 'U') IS NOT NULL DROP TABLE dbo.FAIT_PARCOURS_ETUDIANT;
IF OBJECT_ID('dbo.DIM_ETUDIANT', 'U')       IS NOT NULL DROP TABLE dbo.DIM_ETUDIANT;
IF OBJECT_ID('dbo.DIM_AGE', 'U')            IS NOT NULL DROP TABLE dbo.DIM_AGE;
IF OBJECT_ID('dbo.DIM_NIVEAU_ETUDE', 'U')   IS NOT NULL DROP TABLE dbo.DIM_NIVEAU_ETUDE;
IF OBJECT_ID('dbo.DIM_MODULE', 'U')         IS NOT NULL DROP TABLE dbo.DIM_MODULE;
IF OBJECT_ID('dbo.DIM_SESSION', 'U')        IS NOT NULL DROP TABLE dbo.DIM_SESSION;
IF OBJECT_ID('dbo.DIM_REGION', 'U')         IS NOT NULL DROP TABLE dbo.DIM_REGION;
IF OBJECT_ID('dbo.DIM_NIVEAU_SOCIO', 'U')   IS NOT NULL DROP TABLE dbo.DIM_NIVEAU_SOCIO;
IF OBJECT_ID('dbo.DIM_RESULTAT', 'U')       IS NOT NULL DROP TABLE dbo.DIM_RESULTAT;
GO

/* ---------------------------- DIMENSIONS ---------------------------- */

-- 1. Etudiant : seulement ce qui ne change pas d'une inscription a l'autre
CREATE TABLE dbo.DIM_ETUDIANT (
    sk_etudiant INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DIM_ETUDIANT PRIMARY KEY,
    id_student  INT         NOT NULL CONSTRAINT UQ_DIM_ETUDIANT UNIQUE,
    genre       VARCHAR(10) NOT NULL,   -- M / F
    handicap    VARCHAR(3)  NOT NULL    -- Y / N
);

-- 2. Tranche d'age
CREATE TABLE dbo.DIM_AGE (
    sk_age      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DIM_AGE PRIMARY KEY,
    tranche_age VARCHAR(10) NOT NULL CONSTRAINT UQ_DIM_AGE UNIQUE,  -- 0-35 / 35-55 / 55<=
    libelle     VARCHAR(30) NOT NULL,                               -- Jeune adulte / Adulte / Senior
    ordre_tri   TINYINT     NOT NULL
);

-- 3. Niveau d'etude a l'entree
CREATE TABLE dbo.DIM_NIVEAU_ETUDE (
    sk_niveau    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DIM_NIVEAU_ETUDE PRIMARY KEY,
    niveau_etude VARCHAR(50) NOT NULL CONSTRAINT UQ_DIM_NIVEAU_ETUDE UNIQUE,
    rang         TINYINT     NOT NULL,   -- 1 = No Formal quals ... 5 = Post Graduate
    categorie    VARCHAR(30) NOT NULL    -- Faible / Secondaire / Superieur
);

-- 4. Module (cours)
CREATE TABLE dbo.DIM_MODULE (
    sk_module         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DIM_MODULE PRIMARY KEY,
    code_module       CHAR(3)     NOT NULL CONSTRAINT UQ_DIM_MODULE UNIQUE,  -- AAA ... GGG
    domaine           VARCHAR(20) NOT NULL,  -- STEM / Social Sciences
    nb_ressources_vle INT         NOT NULL,  -- ressources distinctes, toutes sessions
    nb_evaluations    INT         NOT NULL   -- evaluations distinctes, toutes sessions
);

-- 5. Session (dimension temps)
--    La duree en jours n'est pas ici : elle depend du module ET de la
--    session (courses.csv), elle sert au calcul de duree_participation_jours.
CREATE TABLE dbo.DIM_SESSION (
    sk_session        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DIM_SESSION PRIMARY KEY,
    code_presentation CHAR(5)     NOT NULL CONSTRAINT UQ_DIM_SESSION UNIQUE,  -- 2013B, 2013J ...
    annee             SMALLINT    NOT NULL,
    semestre          CHAR(1)     NOT NULL,  -- B / J
    mois_debut        VARCHAR(10) NOT NULL   -- Fevrier / Octobre
);

-- 6. Region
CREATE TABLE dbo.DIM_REGION (
    sk_region  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DIM_REGION PRIMARY KEY,
    nom_region VARCHAR(50) NOT NULL CONSTRAINT UQ_DIM_REGION UNIQUE,
    pays       VARCHAR(30) NOT NULL   -- Angleterre / Ecosse / Pays de Galles / Irlande
);

-- 7. Niveau socio-economique (tranche IMD)
CREATE TABLE dbo.DIM_NIVEAU_SOCIO (
    sk_imd    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DIM_NIVEAU_SOCIO PRIMARY KEY,
    imd_band  VARCHAR(10) NOT NULL CONSTRAINT UQ_DIM_NIVEAU_SOCIO UNIQUE,  -- 0-10% ... 90-100%, Inconnu
    niveau    VARCHAR(20) NOT NULL,   -- Defavorise / Moyen / Favorise / Inconnu
    ordre_tri TINYINT     NOT NULL
);

-- 8. Resultat final
CREATE TABLE dbo.DIM_RESULTAT (
    sk_resultat  INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DIM_RESULTAT PRIMARY KEY,
    final_result VARCHAR(15) NOT NULL CONSTRAINT UQ_DIM_RESULTAT UNIQUE,  -- Distinction / Pass / Fail / Withdrawn
    categorie    VARCHAR(15) NOT NULL,   -- Reussite / Echec / Abandon
    ordre_tri    TINYINT     NOT NULL
);
GO

/* ---------------------------- TABLE DE FAITS ------------------------ */

CREATE TABLE dbo.FAIT_PARCOURS_ETUDIANT (
    -- cles etrangeres (8 dimensions)
    sk_etudiant INT NOT NULL CONSTRAINT FK_FAIT_ETUDIANT REFERENCES dbo.DIM_ETUDIANT(sk_etudiant),
    sk_age      INT NOT NULL CONSTRAINT FK_FAIT_AGE      REFERENCES dbo.DIM_AGE(sk_age),
    sk_niveau   INT NOT NULL CONSTRAINT FK_FAIT_NIVEAU   REFERENCES dbo.DIM_NIVEAU_ETUDE(sk_niveau),
    sk_module   INT NOT NULL CONSTRAINT FK_FAIT_MODULE   REFERENCES dbo.DIM_MODULE(sk_module),
    sk_session  INT NOT NULL CONSTRAINT FK_FAIT_SESSION  REFERENCES dbo.DIM_SESSION(sk_session),
    sk_region   INT NOT NULL CONSTRAINT FK_FAIT_REGION   REFERENCES dbo.DIM_REGION(sk_region),
    sk_imd      INT NOT NULL CONSTRAINT FK_FAIT_IMD      REFERENCES dbo.DIM_NIVEAU_SOCIO(sk_imd),
    sk_resultat INT NOT NULL CONSTRAINT FK_FAIT_RESULTAT REFERENCES dbo.DIM_RESULTAT(sk_resultat),

    -- mesures d'engagement (7)
    nb_clics_total                INT NOT NULL DEFAULT 0,
    nb_jours_actifs               INT NOT NULL DEFAULT 0,
    nb_ressources_consultees      INT NOT NULL DEFAULT 0,
    nb_clics_avant_debut          INT NOT NULL DEFAULT 0,
    nb_clics_4_premieres_semaines INT NOT NULL DEFAULT 0,
    nb_clics_quiz                 INT NOT NULL DEFAULT 0,
    nb_clics_forum                INT NOT NULL DEFAULT 0,

    -- mesures d'evaluation (6)
    nb_evaluations_prevues        INT NOT NULL DEFAULT 0,
    nb_evaluations_soumises       INT NOT NULL DEFAULT 0,
    nb_evaluations_echouees       INT NOT NULL DEFAULT 0,
    score_moyen                   DECIMAL(5,2) NULL,   -- NULL si aucune note
    score_pondere                 DECIMAL(5,2) NULL,
    retard_moyen_soumission_jours DECIMAL(6,2) NULL,

    -- mesures de parcours (5)
    jour_inscription              INT NULL,
    jour_desinscription           INT NULL,            -- NULL = n'a pas abandonne
    duree_participation_jours     INT NULL,
    nb_tentatives_precedentes     INT NOT NULL DEFAULT 0,
    credits_etudies               INT NOT NULL DEFAULT 0,

    -- une seule ligne par etudiant x module x session (le grain)
    CONSTRAINT PK_FAIT_PARCOURS_ETUDIANT PRIMARY KEY (sk_etudiant, sk_module, sk_session)
);
GO

PRINT 'OULAD_DW cree : 8 dimensions + FAIT_PARCOURS_ETUDIANT';
