/* =====================================================================
   Etape 5 - Verification du chargement de la Staging Area (ETL n°1)
   A executer dans SSMS apres le package SSIS 01_Chargement_SA.
   Chaque ligne doit afficher "OK".
   ===================================================================== */
USE OULAD_SA;
GO

SELECT t.table_sa, t.lignes_chargees, t.lignes_attendues,
       CASE WHEN t.lignes_chargees = t.lignes_attendues THEN 'OK' ELSE 'ERREUR' END AS statut
FROM (
    SELECT 'stg_courses'             AS table_sa, (SELECT COUNT(*) FROM dbo.stg_courses)             AS lignes_chargees, 22       AS lignes_attendues UNION ALL
    SELECT 'stg_assessments',                     (SELECT COUNT(*) FROM dbo.stg_assessments),                           206      UNION ALL
    SELECT 'stg_vle',                             (SELECT COUNT(*) FROM dbo.stg_vle),                                   6364     UNION ALL
    SELECT 'stg_studentInfo',                     (SELECT COUNT(*) FROM dbo.stg_studentInfo),                           32593    UNION ALL
    SELECT 'stg_studentRegistration',             (SELECT COUNT(*) FROM dbo.stg_studentRegistration),                   32593    UNION ALL
    SELECT 'stg_studentAssessment',               (SELECT COUNT(*) FROM dbo.stg_studentAssessment),                     173912   UNION ALL
    SELECT 'stg_studentVle',                      (SELECT COUNT(*) FROM dbo.stg_studentVle),                            10655280
) AS t;

-- Controle du nettoyage : les '?' sont devenus NULL ou 'Inconnu'
SELECT c.controle, c.nb, c.attendu, CASE WHEN c.nb = c.attendu THEN 'OK' ELSE 'ERREUR' END AS statut
FROM (
    SELECT 'imd_band = Inconnu'          AS controle, (SELECT COUNT(*) FROM dbo.stg_studentInfo WHERE imd_band = 'Inconnu') AS nb, 1111 AS attendu UNION ALL
    SELECT 'imd_band = 10-20%',          (SELECT COUNT(*) FROM dbo.stg_studentInfo WHERE imd_band = '10-20%'),                3516 UNION ALL
    SELECT 'date_registration NULL',     (SELECT COUNT(*) FROM dbo.stg_studentRegistration WHERE date_registration IS NULL),  45   UNION ALL
    SELECT 'date_unregistration NULL',   (SELECT COUNT(*) FROM dbo.stg_studentRegistration WHERE date_unregistration IS NULL), 22521 UNION ALL
    SELECT 'score NULL',                 (SELECT COUNT(*) FROM dbo.stg_studentAssessment WHERE score IS NULL),                173  UNION ALL
    SELECT 'assessments.date NULL',      (SELECT COUNT(*) FROM dbo.stg_assessments WHERE [date] IS NULL),                     11   UNION ALL
    SELECT 'vle.week_from NULL',         (SELECT COUNT(*) FROM dbo.stg_vle WHERE week_from IS NULL),                          5243
) AS c;

SELECT TOP 5 * FROM dbo.stg_studentInfo;
