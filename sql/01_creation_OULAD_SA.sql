/* =====================================================================
   Projet entrepot de donnees OULAD - Etape 5 : Staging Area
   Script a executer dans SSMS (SQL Server 2012).
   Cree la base OULAD_SA et une table stg_* par fichier CSV.

   Les colonnes ont de vrais types : le package SSIS 01_Chargement_SA
   fait l'ETL n°1 pendant le chargement :
     - Conversion de donnees : texte -> INT / DECIMAL
     - Colonne derivee      : '?' -> NULL, imd_band '?' -> 'Inconnu',
                              '10-20' -> '10-20%'
   Les colonnes qui peuvent etre vides apres nettoyage sont NULL.
   ===================================================================== */

IF DB_ID('OULAD_SA') IS NULL
    CREATE DATABASE OULAD_SA;
GO

USE OULAD_SA;
GO

IF OBJECT_ID('dbo.stg_courses', 'U') IS NOT NULL DROP TABLE dbo.stg_courses;
CREATE TABLE dbo.stg_courses (
    code_module                VARCHAR(3) NOT NULL,
    code_presentation          VARCHAR(5) NOT NULL,
    module_presentation_length INT        NOT NULL
);

IF OBJECT_ID('dbo.stg_assessments', 'U') IS NOT NULL DROP TABLE dbo.stg_assessments;
CREATE TABLE dbo.stg_assessments (
    code_module       VARCHAR(3)   NOT NULL,
    code_presentation VARCHAR(5)   NOT NULL,
    id_assessment     INT          NOT NULL,
    assessment_type   VARCHAR(10)  NOT NULL,   -- TMA / CMA / Exam
    [date]            INT          NULL,       -- '?' -> NULL (11 examens sans date)
    [weight]          DECIMAL(5,2) NOT NULL    -- 12.5, 7.5 ... existent
);

IF OBJECT_ID('dbo.stg_vle', 'U') IS NOT NULL DROP TABLE dbo.stg_vle;
CREATE TABLE dbo.stg_vle (
    id_site           INT         NOT NULL,
    code_module       VARCHAR(3)  NOT NULL,
    code_presentation VARCHAR(5)  NOT NULL,
    activity_type     VARCHAR(20) NOT NULL,
    week_from         INT         NULL,        -- '?' -> NULL
    week_to           INT         NULL         -- '?' -> NULL
);

IF OBJECT_ID('dbo.stg_studentInfo', 'U') IS NOT NULL DROP TABLE dbo.stg_studentInfo;
CREATE TABLE dbo.stg_studentInfo (
    code_module          VARCHAR(3)  NOT NULL,
    code_presentation    VARCHAR(5)  NOT NULL,
    id_student           INT         NOT NULL,
    gender               VARCHAR(1)  NOT NULL,
    region               VARCHAR(50) NOT NULL,
    highest_education    VARCHAR(50) NOT NULL,
    imd_band             VARCHAR(10) NOT NULL, -- '?' -> 'Inconnu', '10-20' -> '10-20%'
    age_band             VARCHAR(10) NOT NULL,
    num_of_prev_attempts INT         NOT NULL,
    studied_credits      INT         NOT NULL,
    disability           VARCHAR(1)  NOT NULL,
    final_result         VARCHAR(15) NOT NULL
);

IF OBJECT_ID('dbo.stg_studentRegistration', 'U') IS NOT NULL DROP TABLE dbo.stg_studentRegistration;
CREATE TABLE dbo.stg_studentRegistration (
    code_module         VARCHAR(3) NOT NULL,
    code_presentation   VARCHAR(5) NOT NULL,
    id_student          INT        NOT NULL,
    date_registration   INT        NULL,       -- '?' -> NULL (45 lignes)
    date_unregistration INT        NULL        -- '?' -> NULL = pas d'abandon
);

IF OBJECT_ID('dbo.stg_studentAssessment', 'U') IS NOT NULL DROP TABLE dbo.stg_studentAssessment;
CREATE TABLE dbo.stg_studentAssessment (
    id_assessment  INT NOT NULL,
    id_student     INT NOT NULL,
    date_submitted INT NOT NULL,
    is_banked      INT NOT NULL,
    score          INT NULL                    -- '?' -> NULL (173 lignes)
);

IF OBJECT_ID('dbo.stg_studentVle', 'U') IS NOT NULL DROP TABLE dbo.stg_studentVle;
CREATE TABLE dbo.stg_studentVle (
    code_module       VARCHAR(3) NOT NULL,
    code_presentation VARCHAR(5) NOT NULL,
    id_student        INT        NOT NULL,
    id_site           INT        NOT NULL,
    [date]            INT        NOT NULL,
    sum_click         INT        NOT NULL
);
GO

PRINT 'OULAD_SA cree : 7 tables stg_* typees';
