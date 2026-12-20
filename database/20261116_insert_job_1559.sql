-- Emplify: insert job 1559, SQL Server 2016 SP1+.
-- Source: 1559.numbers, Sheet 1, row 1 (matches supplemental sheet row 3).
-- Director, Human Resources Operations / Human Resources.
-- Imports ONLY code 1559; other jobs and notes in the workbook are excluded.
-- Requires database/01_tables.sql schema. No schema changes.
-- Inserts 1 job, 1 description, 7 original duties, 13 AI duties and 2 reviewers.
-- Functional Leaders only; HR Leaders/Admin roles remain unchanged.
-- No legacy mappings: the source supplies no region or legacy code.
-- Preserves source wording, including duties repeated inside the original summary.
-- Uses existing seed blank/bullet conventions; removes redundant physical heading.
-- Reuses the active family or creates it if missing; database assigns job identity.
-- Description id equals job_id. New job status: Not Started.
-- ABORTS atomically if job code 1559 already exists, including on rerun.
-- Take a backup and test on a restored production copy before production use.
-- Run the whole file in SSMS or sqlcmd -f 65001 -b (UTF-8).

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

    CREATE TABLE #SeedJobs (
        job_code NVARCHAR(50) COLLATE DATABASE_DEFAULT NOT NULL PRIMARY KEY,
        job_title NVARCHAR(255) COLLATE DATABASE_DEFAULT NOT NULL,
        job_family NVARCHAR(150) COLLATE DATABASE_DEFAULT NOT NULL
    );
    CREATE TABLE #SeedDescriptions (
        job_code NVARCHAR(50) COLLATE DATABASE_DEFAULT NOT NULL PRIMARY KEY,
        summary_original NVARCHAR(MAX) NULL,
        summary_ai NVARCHAR(MAX) NULL,
        blob_original NVARCHAR(MAX) NULL,
        blob_ai NVARCHAR(MAX) NULL
    );
    CREATE TABLE #SeedOriginalDuties (
        job_code NVARCHAR(50) COLLATE DATABASE_DEFAULT NOT NULL,
        sort_order INT NOT NULL,
        function_text NVARCHAR(MAX) NOT NULL,
        PRIMARY KEY (job_code, sort_order)
    );
    CREATE TABLE #SeedAiDuties (
        job_code NVARCHAR(50) COLLATE DATABASE_DEFAULT NOT NULL,
        sort_order INT NOT NULL,
        function_text NVARCHAR(MAX) NOT NULL,
        PRIMARY KEY (job_code, sort_order)
    );
    CREATE TABLE #SeedReviewers (
        job_code NVARCHAR(50) COLLATE DATABASE_DEFAULT NOT NULL,
        reviewer NVARCHAR(255) COLLATE DATABASE_DEFAULT NOT NULL,
        PRIMARY KEY (job_code, reviewer)
    );
    CREATE TABLE #InsertedJobs (
        job_code NVARCHAR(50) COLLATE DATABASE_DEFAULT NOT NULL PRIMARY KEY,
        job_id INT NOT NULL UNIQUE
    );
    DECLARE @FamiliesCreated INT;
    DECLARE @Now DATETIME2(0) = SYSDATETIME();

INSERT INTO #SeedJobs (job_code, job_title, job_family) VALUES
    (N'1559', N'Director, Human Resources Operations', N'Human Resources');

INSERT INTO #SeedDescriptions (job_code, summary_original, summary_ai, blob_original, blob_ai) VALUES
    (N'1559', N'The Director, HR Operations is responsible for providing leadership in developing and executing HR operations strategy to support the organization''s overall direction.The role provides seamless HR support to employees across multiple states and manage a diverse team in onsite, hybrid, and remote locations. Reporting to the Chief People Officer, the role partners with other HR leaders, healthcare clinicians, operations leaders, and staff to deliver cohesive company-wide HR operations, implement well-conceived programs, and synchronize HR processes, systems, policies, and procedures to ease workforce interactions and reinforce a culture of belonging.

The Director must possess outstanding leadership qualities, technical skills, management experience, and a solid commitment to service and accountability. Proven strategic thinker capable of leading change at the operational and strategic levels is required. Ability to be highly motivated, committed to the development of the team, have a passion for delivering high-quality service, and have a deep interest in building collaborative cross-functional relationships essential. Decision-making skills must be decisive yet grounded in flexibility with a hands-on orientation, strong attention to detail, and data-driven curiosity.

Essential Job Duties:
Transformational LeadershipAccountable to the organization''s workforce processes, mature the HR function, provide customer service, and create business value – by driving operational excellence and strategic impact. This includes inspiring employees to strive beyond required expectations and to work towards a shared vision.
HR Service Delivery CenterAccountable for developing and driving high-quality HR services to employees, managers, and stakeholders while driving efficiency and continuous improvement in HR operations. This includes delivering relevant, timely, and active service across end-to-end processes in various self-service, phone, and chat channels.
HR TechnologyAccountable for aligning HR technology strategies and operations to support the organization''s top business priorities. This includes building and deploying digital solutions with solid end-user adoption—creation, and evaluation of business cases with a strong return on investment.Active participation in external forums to influence product roadmaps and benchmarks ensuring internal relevancy is an expectation.
HR AnalyticsAccountable for establishing and driving our workforce analytics strategy, providing valuable and actionable data-driven insights to inform our HR initiatives. This includes collaborating with cross-functional teams to ensure relevant information is available, there is high data quality, and leaders can make timely decisions.
HR Process ManagementAccountable for establishing clearly defined, well-documented HR processes and policies maintained and embedded in service delivery operating procedures. This includes:• Promptly addressing any process concerns.• Ensuring changes are effectively communicated.• Ensuring service delivery remains consistent and relevant.
Team ManagementExpectations are to build a high-performing team by developing, attracting, and engaging existing and new team members with a commitment to employee experience and service delivery. Teams have a culture of inclusivity and respect while remaining committed to innovation and change.Cross-Functional Collaboration
Success will require strong working relationships with various partners across support functions and regional leaders. This includes but is not limited to HR peers, Information Technology & Digital Solutions (ITDS), Finance, Bellin and Gundersen Operations & Clinical Leaders, Corporate Communications, and Legal.', N'Provides leadership in developing and executing comprehensive human resources operations strategies that advance organizational objectives and strengthen workforce alignment across multiple regions. This position oversees the delivery of high-quality HR services, ensuring efficiency, compliance, and consistency in processes that support employee engagement and organizational performance. In addition, this role drives initiatives in HR technology and analytics to enhance decision-making through data-driven insights and optimized digital solutions. Additionally, this position establishes standardized processes, policies, and service delivery frameworks that promote operational excellence and continuous improvement. Contributes to organizational success by building collaborative, high-performing teams and fostering partnerships across functional areas to achieve strategic and sustainable human resources outcomes.', N'Education
• Bachelor''s degree in a business-related field, Human Resources, Communications or Marketing Required
• Master''s or advanced degrees Preferred
Experience
• Minimum of seven years of experience in Human Resources, Operations, or customer service. Required
• Experience in the healthcare industry Preferred
• Experience working in a shared service environment and mergers. Preferred
Certification Registration_Licensure
• Human Resources, Technology, or Analytics certifications Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Static Standing Frequently (34-66% or 5.5 hours) Walking/Standing Frequently (34-66% or 5.5 hours)
• Stooping/Bending Occasionally (6-33% or 3 hours)
• Squatting Occasionally (6-33% or 3 hours) Kneeling/Half Kneel Occasionally (6-33% or 3 hours) Climbing Stair Occasionally (6-33% or 3 hours)
• Reaching - Shoulder Level Frequently (34-66% or 5.5 hours) Reaching - Below Shoulder Frequently (34-66% or 5.5 hours) Reaching - Above Shoulder Frequently (34-66% or 5.5 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)', N'Education
• Bachelor''s degree in a business-related field, Human Resources, Communications or Marketing Required
• Master''s degree in a business-related field, Human Resources, Communications or Marketing Preferred
Experience
• 7 years of experience in Human Resources, Operations, or customer service Required
Certification Registration_Licensure
• Human Resources, Technology, or Analytics certifications Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Static Standing Frequently (34-66% or 5.5 hours) Walking/Standing Frequently (34-66% or 5.5 hours)
• Stooping/Bending Occasionally (6-33% or 3 hours)
• Squatting Occasionally (6-33% or 3 hours) Kneeling/Half Kneel Occasionally (6-33% or 3 hours) Climbing Stair Occasionally (6-33% or 3 hours)
• Reaching - Shoulder Level Frequently (34-66% or 5.5 hours) Reaching - Below Shoulder Frequently (34-66% or 5.5 hours) Reaching - Above Shoulder Frequently (34-66% or 5.5 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)');

INSERT INTO #SeedOriginalDuties (job_code, sort_order, function_text) VALUES
    (N'1559', N'1', N'Transformational LeadershipAccountable to the organization''s workforce processes, mature the HR function, provide customer service, and create business value – by driving operational excellence and strategic impact. This includes inspiring employees to strive beyond required expectations and to work towards a shared vision.'),
    (N'1559', N'2', N'HR Service Delivery CenterAccountable for developing and driving high-quality HR services to employees, managers, and stakeholders while driving efficiency and continuous improvement in HR operations. This includes delivering relevant, timely, and active service across end-to-end processes in various self-service, phone, and chat channels.'),
    (N'1559', N'3', N'HR TechnologyAccountable for aligning HR technology strategies and operations to support the organization''s top business priorities. This includes building and deploying digital solutions with solid end-user adoption—creation, and evaluation of business cases with a strong return on investment.Active participation in external forums to influence product roadmaps and benchmarks ensuring internal relevancy is an expectation.'),
    (N'1559', N'4', N'HR AnalyticsAccountable for establishing and driving our workforce analytics strategy, providing valuable and actionable data-driven insights to inform our HR initiatives. This includes collaborating with cross-functional teams to ensure relevant information is available, there is high data quality, and leaders can make timely decisions.'),
    (N'1559', N'5', N'HR Process ManagementAccountable for establishing clearly defined, well-documented HR processes and policies maintained and embedded in service delivery operating procedures. This includes:• Promptly addressing any process concerns.• Ensuring changes are effectively communicated.• Ensuring service delivery remains consistent and relevant.'),
    (N'1559', N'6', N'Team ManagementExpectations are to build a high-performing team by developing, attracting, and engaging existing and new team members with a commitment to employee experience and service delivery. Teams have a culture of inclusivity and respect while remaining committed to innovation and change.Cross-Functional Collaboration'),
    (N'1559', N'7', N'Success will require strong working relationships with various partners across support functions and regional leaders. This includes but is not limited to HR peers, Information Technology & Digital Solutions (ITDS), Finance, Bellin and Gundersen Operations & Clinical Leaders, Corporate Communications, and Legal.');

INSERT INTO #SeedAiDuties (job_code, sort_order, function_text) VALUES
    (N'1559', N'1', N'Lead transformational initiatives to mature the HR function, strengthen workforce processes, and deliver strategic value by inspiring teams to achieve operational excellence and shared organizational goals.'),
    (N'1559', N'2', N'Oversee development and execution of high-quality HR services that drive efficiency, optimize employee and manager experiences, and continuously improve HR service delivery across multiple channels.'),
    (N'1559', N'3', N'Develop and implement HR technology strategies that advance business priorities, deploy digital solutions with high adoption, and evaluate investment opportunities for strong organizational ROI.'),
    (N'1559', N'4', N'Establish and drive workforce analytics strategies that provide actionable insights, promote data integrity, and enable timely, informed decision-making across leadership teams.'),
    (N'1559', N'5', N'Design, communicate, and maintain standardized HR processes and policies that ensure consistent, compliant, and effective service delivery across all HR operations.'),
    (N'1559', N'6', N'Build and lead a high-performing, inclusive HR team by attracting, developing, and engaging talent committed to innovation, service excellence, and organizational success.'),
    (N'1559', N'7', N'Collaborate with cross-functional leaders and departments to align HR operations with enterprise goals and strengthen partnerships across Finance, IT, Communications, Legal, and clinical operations.'),
    (N'1559', N'8', N'Influence external HR technology and analytics forums to shape product development and benchmarking efforts that support internal relevance and continuous innovation.'),
    (N'1559', N'9', N'Foster a culture of continuous improvement and accountability through proactive problem-solving, performance management, and change leadership across HR operational areas.'),
    (N'1559', N'10', N'Drive compliance and alignment of HR initiatives with evolving organizational strategies, workforce needs, and regulatory requirements.'),
    (N'1559', N'11', N'Promote effective communication and stakeholder engagement to enhance HR transparency, trust, and service impact across all levels of the organization.'),
    (N'1559', N'12', N'Adheres to regular and predictable attendance.'),
    (N'1559', N'13', N'Other duties as assigned.');

INSERT INTO #SeedReviewers (job_code, reviewer) VALUES
    (N'1559', N'Collin Schreck'),
    (N'1559', N'Dave Anders');

    IF EXISTS (
        SELECT 1 FROM dbo.jobs AS j WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN #SeedJobs AS s ON s.job_code = j.job_code
    )
    BEGIN
        SELECT j.id, j.job_code, j.job_title
        FROM dbo.jobs AS j INNER JOIN #SeedJobs AS s ON s.job_code = j.job_code;
        THROW 51010, 'Source job codes already exist. Nothing seeded; existing jobs are untouched.', 1;
    END;

    IF EXISTS (
        SELECT f.job_family
        FROM dbo.job_families AS f WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN (SELECT DISTINCT job_family FROM #SeedJobs) AS s
            ON s.job_family = f.job_family
        GROUP BY f.job_family
        HAVING COUNT(*) > 1 OR MIN(CONVERT(INT, f.is_active)) = 0
    )
        THROW 51011, 'Source family matches duplicate or inactive job families. Nothing seeded.', 1;

    INSERT INTO dbo.job_families (job_family, is_active, created_at, updated_at)
    SELECT DISTINCT s.job_family, 1, @Now, @Now
    FROM #SeedJobs AS s
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.job_families AS f WITH (UPDLOCK, HOLDLOCK)
        WHERE f.job_family = s.job_family
    );
    SET @FamiliesCreated = @@ROWCOUNT;

    INSERT INTO dbo.jobs (job_code, job_title, job_family_id, status, is_active, last_updated, created_at)
    OUTPUT inserted.job_code, inserted.id INTO #InsertedJobs (job_code, job_id)
    SELECT s.job_code, s.job_title, f.id, N'Not Started', 1, @Now, @Now
    FROM #SeedJobs AS s
    INNER JOIN dbo.job_families AS f ON f.job_family = s.job_family;

    IF (SELECT COUNT(*) FROM #InsertedJobs) <> 1
        THROW 51012, 'Expected exactly 1 inserted job. All inserts rolled back.', 1;

    INSERT INTO dbo.job_descriptions (
        id, job_id, job_summary_original, job_summary_ai,
        other_job_description, other_job_description_ai,
        is_active, is_critical, last_updated_date, created_at
    )
    SELECT j.job_id, j.job_id, s.summary_original, s.summary_ai,
        s.blob_original, s.blob_ai, 1, 0, @Now, @Now
    FROM #SeedDescriptions AS s
    INNER JOIN #InsertedJobs AS j ON j.job_code = s.job_code;

    IF @@ROWCOUNT <> 1
        THROW 51013, 'Description row-count verification failed. All inserts rolled back.', 1;

    INSERT INTO dbo.essential_functions_original (job_id, function_text, sort_order, created_at)
    SELECT j.job_id, s.function_text, s.sort_order, @Now
    FROM #SeedOriginalDuties AS s INNER JOIN #InsertedJobs AS j ON j.job_code = s.job_code;
    IF @@ROWCOUNT <> 7
        THROW 51014, 'Original-duty row-count verification failed. All inserts rolled back.', 1;

    INSERT INTO dbo.essential_functions_ai (job_id, function_text, sort_order, created_at)
    SELECT j.job_id, s.function_text, s.sort_order, @Now
    FROM #SeedAiDuties AS s INNER JOIN #InsertedJobs AS j ON j.job_code = s.job_code;
    IF @@ROWCOUNT <> 13
        THROW 51015, 'AI-duty row-count verification failed. All inserts rolled back.', 1;

    INSERT INTO dbo.job_reviewers (job_id, reviewer, assigned_at)
    SELECT j.job_id, s.reviewer, @Now
    FROM #SeedReviewers AS s INNER JOIN #InsertedJobs AS j ON j.job_code = s.job_code;
    IF @@ROWCOUNT <> 2
        THROW 51016, 'Reviewer row-count verification failed. All inserts rolled back.', 1;

    COMMIT TRANSACTION;

    SELECT @FamiliesCreated AS job_families_created, 1 AS jobs_inserted,
        1 AS descriptions_inserted, 7 AS original_duties_inserted,
        13 AS ai_duties_inserted, 2 AS functional_leader_assignments_inserted;
    SELECT job_code, job_id FROM #InsertedJobs ORDER BY job_code;
    DROP TABLE #InsertedJobs;
    DROP TABLE #SeedReviewers;
    DROP TABLE #SeedAiDuties;
    DROP TABLE #SeedOriginalDuties;
    DROP TABLE #SeedDescriptions;
    DROP TABLE #SeedJobs;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
