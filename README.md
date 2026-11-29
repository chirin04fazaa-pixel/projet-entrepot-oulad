# Entrepôt de données OULAD – Réduire l'abandon des étudiants en ligne

Projet Business Intelligence (validation le 06/12/2026) : un entrepôt de données construit sur le dataset
**OULAD** (Open University Learning Analytics Dataset), alimenté avec **SSIS** et exploité dans **Power BI**.

**Problématique :** comment une université en ligne peut-elle réduire le taux d'abandon et améliorer la réussite
de ses étudiants en analysant leurs profils, leurs résultats et leur activité sur la plateforme ?

## Architecture

```
7 CSV OULAD ──► ETL n°1 (01_Chargement_SA) ──► OULAD_SA ──► ETL n°2 (02_Chargement_DW) ──► OULAD_DW ──► Power BI
               conversion + nettoyage          7 tables      dimensions + 8 Lookups        étoile        7 pages
```

- **Modèle en étoile :** `FAIT_PARCOURS_ETUDIANT` (grain : un étudiant × un module × une session, 32 593 lignes,
  18 mesures) et 8 dimensions : ETUDIANT, AGE, NIVEAU_ETUDE, MODULE, SESSION, REGION, NIVEAU_SOCIO, RESULTAT.
- **6 objectifs BI :** profils à risque, détection précoce, engagement, performance, modules et sessions,
  impact socio-géographique.

## Contenu du dépôt

| Chemin | Rôle |
|---|---|
| `sql/01_creation_OULAD_SA.sql` | Crée la Staging Area (7 tables `stg_*`) |
| `sql/02_creation_OULAD_DW.sql` | Crée le Data Warehouse (8 dimensions + fait) |
| `sql/03_verification_SA.sql` | Contrôle du chargement du SA |
| `SSIS/OULAD_ETL.sln` | Projet SSIS à ouvrir dans SQL Server Data Tools |
| `SSIS/OULAD_ETL/01_Chargement_SA.dtsx` | ETL n°1 : CSV → SA |
| `SSIS/OULAD_ETL/02_Chargement_DW.dtsx` | ETL n°2 : SA → DW |
| `PowerBI/Tableau_de_bord_OULAD.pbix` | Tableau de bord Power BI |
| `PowerBI/Tableau_de_bord_OULAD.pbip` | Même tableau de bord, format projet (texte) |
| `OULAD.names` | Description officielle du dataset |

Les fichiers CSV d'OULAD ne sont pas dans le dépôt (trop volumineux) : téléchargez le dataset sur Kaggle ou
UCI et copiez les 7 CSV à la racine du dossier.

## Relancer le projet

Prérequis : SQL Server 2012 (instance par défaut), SSMS, SQL Server Data Tools, Power BI Desktop.

1. Copier les 7 CSV d'OULAD à la racine du dossier.
2. Dans SSMS, exécuter `sql/01_creation_OULAD_SA.sql` puis `sql/02_creation_OULAD_DW.sql`.
3. Dans Data Tools, ouvrir `SSIS/OULAD_ETL.sln`. Si le dossier n'est pas
   `C:\Users\OOUC\OneDrive\Desktop\projet_entrepot`, modifier le chemin des connexions `FF_*` de `01_Chargement_SA`.
4. Exécuter `01_Chargement_SA` (environ 20 s), vérifier avec `sql/03_verification_SA.sql`.
5. Exécuter `02_Chargement_DW` (environ 7 min) : 32 593 lignes dans le fait.
6. Ouvrir `PowerBI/Tableau_de_bord_OULAD.pbix` et cliquer sur **Actualiser**.

## Groupe

[Étudiant 1] · [Étudiant 2] · [Étudiant 3] · [Étudiant 4] · [Étudiant 5]
