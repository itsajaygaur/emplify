-- Emplify: update job titles by job code, SQL Server 2016 SP1+.
-- Source: Emplify _EE  Labor Relations 11.13.26 Job Title Updates_Robert.numbers, Data Load.
-- 22 source rows -> 21 distinct codes; identical duplicate 1717 collapsed.
-- Run AFTER 20261114_seed_employee_labor_relations.sql.
-- Changes job_title ONLY; preserves ids, workflow state, edits and assignments.
-- All 21 codes must match exactly one existing job, or ALL changes roll back.
-- Take a backup and test on a restored production copy before production use.
-- UTF-8: use SSMS or sqlcmd -f 65001 -b. Run the entire file as one batch.

SET NOCOUNT ON;
SET ANSI_WARNINGS ON;

IF @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) = 2
BEGIN
    RAISERROR('Run this file with no open transaction and IMPLICIT_TRANSACTIONS OFF.', 16, 1);
    RETURN;
END;

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE #TitleUpdates (
        job_code NVARCHAR(50) COLLATE DATABASE_DEFAULT NOT NULL PRIMARY KEY,
        job_title NVARCHAR(255) COLLATE DATABASE_DEFAULT NOT NULL
    );
    DECLARE @ChangedTitles TABLE (
        job_code NVARCHAR(50),
        old_title NVARCHAR(255),
        new_title NVARCHAR(255)
    );
INSERT INTO #TitleUpdates (job_code, job_title) VALUES
    (N'73', N'Director, Human Resources Business Partner and Employee Relations'),
    (N'115', N'Human Resources Business Partner'),
    (N'145', N'Manager, Human Resources Business Partner'),
    (N'1182', N'Manager, Employee and Labor Relations'),
    (N'1184', N'Manager, Employee Assistance Program'),
    (N'1186', N'Manager, Child Care Center'),
    (N'1621', N'Clinician Relations Partner Senior'),
    (N'1717', N'Human Resources Business Partner Senior'),
    (N'1718', N'Human Resources Business Partner'),
    (N'1863', N'Vice President, Employee and Labor Relations, Child Care Center, and Employee Assistance Program'),
    (N'2256', N'Human Resources Compliance Specialist'),
    (N'2365', N'Employee Assistance Program Counselor'),
    (N'2380', N'Human Resources Program Specialist'),
    (N'2381', N'Human Resources Business Partner Associate'),
    (N'5072', N'Office Assistant'),
    (N'5171', N'Human Resources Assistant'),
    (N'5202', N'Child Care Education Coordinator'),
    (N'9011', N'Child Care Teacher'),
    (N'9050', N'Child Care Kitchen Technician'),
    (N'1349', N'Manager, Human Resources Technology'),
    (N'1416', N'Manager, Human Resources Service Delivery Center');

    IF EXISTS (
        SELECT s.job_code
        FROM #TitleUpdates AS s
        LEFT JOIN dbo.jobs AS j WITH (UPDLOCK, HOLDLOCK) ON j.job_code = s.job_code
        GROUP BY s.job_code
        HAVING COUNT(j.id) <> 1
    )
    BEGIN
        SELECT s.job_code, COUNT(j.id) AS matching_jobs
        FROM #TitleUpdates AS s
        LEFT JOIN dbo.jobs AS j ON j.job_code = s.job_code
        GROUP BY s.job_code
        HAVING COUNT(j.id) <> 1;
        THROW 51001, 'Every source job code must match exactly one job. No titles updated.', 1;
    END;

    UPDATE j
    SET job_title = s.job_title
    OUTPUT inserted.job_code, deleted.job_title, inserted.job_title
        INTO @ChangedTitles (job_code, old_title, new_title)
    FROM dbo.jobs AS j
    INNER JOIN #TitleUpdates AS s ON s.job_code = j.job_code
    WHERE j.job_title IS NULL
        OR j.job_title COLLATE Latin1_General_100_BIN2 <> s.job_title COLLATE Latin1_General_100_BIN2
        OR DATALENGTH(j.job_title) <> DATALENGTH(s.job_title);

    IF EXISTS (
        SELECT 1 FROM #TitleUpdates AS s
        INNER JOIN dbo.jobs AS j ON j.job_code = s.job_code
        WHERE j.job_title IS NULL
            OR j.job_title COLLATE Latin1_General_100_BIN2 <> s.job_title COLLATE Latin1_General_100_BIN2
            OR DATALENGTH(j.job_title) <> DATALENGTH(s.job_title)
    )
        THROW 51002, 'Title verification failed. All title changes rolled back.', 1;

    DROP TABLE #TitleUpdates;
    COMMIT TRANSACTION;

    SELECT 21 AS matched_jobs, COUNT(*) AS updated_titles,
        21 - COUNT(*) AS already_correct_titles FROM @ChangedTitles;
    SELECT job_code, old_title, new_title FROM @ChangedTitles ORDER BY job_code;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
