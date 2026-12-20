-- Emplify: insert employee/labor relations jobs, SQL Server 2016 SP1+.
-- Source: Emplify _EE  Labor Relations 11.10.26_Robert.numbers, Data Load.
-- Additional source: 1559.numbers, Sheet 1, row 1 (Director, Human Resources Operations).
-- Requires the schema in database/01_tables.sql. Does not create/alter schema.
-- 19 jobs from the main workbook + job 1559 from the additional source -> 20 jobs.
-- Code 1717: main workbook row 17 kept, row 18 omitted by agreement.
-- Existing codes 1349 and 1416 and all their related seed rows are excluded.
-- Original/current titles come from this workbook; run the title-update file SECOND.
-- Inserts 20 descriptions, 243 original duties, 237 AI duties,
-- and 40 functional-leader assignments. Reuses/creates job families by name.
-- HR Leaders/Admin columns intentionally excluded; existing AD roles unchanged.
-- No legacy code mappings: this workbook supplies no region or legacy code.
-- Blank/N/A/None/TBD/0 cells and section bullets use the existing seed conventions.
-- Existing jobs, edits, statuses, reviewers, comments and notifications are untouched.
-- ABORTS atomically if ANY source job code already exists, including on rerun.
-- Includes job 1559: do NOT also run 20261116_insert_job_1559.sql.
-- Job identities are database-generated; description id is set equal to job_id.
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
    (N'1863', N'Vice President, Employee and Labor Relations, Child Care Center and Employee Assistance Program', N'Human Resources'),
    (N'73', N'Director, HR Business Partner & Employee Relations', N'Human Resources'),
    (N'1186', N'Manager', N'Human Resources'),
    (N'1182', N'Manager', N'Human Resources'),
    (N'1184', N'Manager', N'Human Resources'),
    (N'145', N'Manager, Human Resources', N'Human Resources'),
    (N'2381', N'HR Generalist', N'Human Resources'),
    (N'9011', N'Child Care Teacher', N'Human Resources'),
    (N'2365', N'EAP Consultant', N'Human Resources'),
    (N'115', N'Human Resources Business Partner', N'Human Resources'),
    (N'1718', N'HR Business Partner', N'Human Resources'),
    (N'2256', N'Human Resources Compliance Specialist', N'Human Resources'),
    (N'2380', N'HR Program Consultant', N'Human Resources'),
    (N'1621', N'Senior Consultant - Clinician Relations', N'Human Resources'),
    (N'1717', N'Senior HR Business Partner', N'Human Resources'),
    (N'9050', N'Child Care Kitchen Tech', N'Food and Nutrition Services'),
    (N'5171', N'Human Resources Assistant', N'Human Resources'),
    (N'5202', N'Child Care Education Coord', N'Human Resources'),
    (N'5072', N'Senior Office Assistant', N'Organizational Shared Services'),
    (N'1559', N'Director, Human Resources Operations', N'Human Resources');

INSERT INTO #SeedDescriptions (job_code, summary_original, summary_ai, blob_original, blob_ai) VALUES
    (N'1863', N'The Vice President, HR Business Partner (HRBP) serves as a strategic advisor to senior leadership, including direct HR support for the Emplify Health President. This leader provides enterprise-wide oversight of HR Business Partners, Employee Relations, Performance Management, Labor Relations, Compliance, Accommodations, Childcare, and EAP. The VP, HRBP partners closely with business executives to enable Emplify Health’s mission, culture, and workforce strategy, ensuring the alignment of talent capabilities to business goals.', N'Provides strategic leadership and oversight for employee and labor relations, child care center operations, and the employee assistance program to ensure alignment with organizational goals and workforce strategies. This position directs the development and execution of comprehensive human resources initiatives that foster a productive, compliant, and supportive work environment. In addition, this position leads the design and implementation of policies and practices that promote effective performance management, fair labor practices, and employee engagement. Additionally, this role collaborates with executive leadership and cross-functional teams to strengthen organizational culture, address workforce challenges, and drive continuous improvement. Responsibilities for this role include developing enterprise-wide HR strategies, guiding leadership on complex employee relation matters, and ensuring regulatory compliance across assigned programs.', N'Education
• Bachelor’s degree in Human Resources, Business Administration, or related field Required
• Master’s degree or relevant certification (e.g., SPHR, SHRM-SCP) preferred. Preferred
Experience
• 15+ years of progressive HR leadership experience, with at least 7 years in a senior HRBP or equivalent role. Required', N'Education
• Bachelor''s degree in Human Resources, Business Administration, or related field of study Required
• Master''s degree in Human Resources, Business Administration, or related field of study Preferred
Experience
• 15 years of experience in Human Resources leadership Required
• 16+ years of experience in Human Resources Preferred'),
    (N'73', N'The Director, HR Business Partners & Employee Relations - Bellin region is a strategic partner accountable for integrating human capital strategies and alignment with business objectives, including proactively assessing the efficiency and talent of the organization based on key metrics, industry trends, and external best practices. The Director also collaborates closely with HR Centers of Excellence (COEs) to leverage enterprise and regional solutions to complex business issues that enable business results.', N'The primary purpose of the role is to lead the development and execution of human capital strategies that align workforce practices with organizational objectives. This position oversees the assessment of organizational effectiveness, evaluates talent needs using key metrics and industry benchmarks, and implements initiatives that enhance performance outcomes. In addition, this position collaborates with internal HR Centers of Excellence to integrate strategic solutions supporting enterprise-wide and regional priorities. Additionally, this role drives consistency and accountability in employee relations programs, ensuring compliance, engagement, and resolution of complex issues across the health system. The position contributes to organizational success by promoting a cohesive, results-driven human resources function that advances business operations and supports workforce excellence.', N'Education
• Bachelor’s degree required. Required
• Master’s degree preferred. Preferred
Experience
• Seven – 10 years of experience within HR. Required
• .  Preference for operational experience and business collaboration. Preferred', N'Education
• Bachelor''s degree in related field of study Required
• Master''s degree in related field of study Preferred
Experience
• 7 years of experience in Human Resources Required
• 8+ years of experience in Human Resources Preferred'),
    (N'1186', N'The Child Care Center manager is responsible for the business functions of the Child Care Center and maintaining compliance with all regulatory standards while supporting the mission and business objectives of Gundersen Health System. The manager provides leadership and oversight in areas of program implementation and fiscal management. The manager also ensures that the program standards are met in all areas, including food service, facilities, the hiring and supervision of staff, and classroom curriculum, while providing leadership for the ongoing development of program quality and the identification of opportunities for operational efficiencies.', N'Directs the overall operations and administrative management of the child care center to ensure compliance with regulatory standards and support of organizational objectives. This position oversees fiscal planning, program implementation, and adherence to established quality and safety requirements across all service areas. In addition, this position manages staff recruitment, training, and performance to maintain a qualified and engaged workforce, ensuring effective delivery of child care services. Additionally, this role coordinates resources for curriculum development, facility maintenance, and food service to sustain excellence in daily operations and program outcomes. Contributes to organizational success by optimizing operational efficiency, enhancing program quality, and aligning center practices with broader institutional goals.', N'Education
• Bachelor''s degree in Early Childhood Education from a post-secondary program approved by the Department of Social Services Required
Experience
• 3-4 years of daycare experience including 1 year in a leadership role. Required
Environmental Conditions
• Exposed to infectious diseases
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Pinch Forces Occasionally (6-33% or 3 hours) Pounds of force 0-25
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)
• Lifting - Other Rarely (1-5% or .5 hours) Number of lbs 0-25
• Carrying - Short Carry Rarely (1-5% or .5 hours) Number of lbs 0-25', N'Education
• Bachelor''s degree in Early Childhood Education from a post-secondary program approved by the Department of Social Services Required
Experience
• 3 years of experience in daycare Required
• 1 year of experience in leadership Required
• 4+ years of experience in Human Resources Preferred
• 1 year of experience in leadership Preferred
Environmental Conditions
• Exposed to infectious diseases
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Pinch Forces Occasionally (6-33% or 3 hours) Pounds of force 0-25
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)
• Lifting - Other Rarely (1-5% or .5 hours) Number of lbs 0-25
• Carrying - Short Carry Rarely (1-5% or .5 hours) Number of lbs 0-25'),
    (N'1182', N'The Manager of Employee and Labor Relations works closely with the Director of Employee and Labor Relations to provide leadership in planning and organizing work, developing staff and improving processes for the work of the ELR department. This includes managing the work of the Human Resource Consultant staff as well as development and maintenance of strong partnerships with leaders.', N'Provides leadership in managing employee and labor relations functions to ensure consistent application of policies and support for organizational goals. This position oversees employee relations programs, addresses workplace issues, and ensures compliance with established standards and labor regulations. In addition, this position manages investigations, guides resolution of complex employee matters, and provides consultation to management on labor relations strategies. Additionally, this role develops and implements process improvements, supports staff development, and fosters effective communication across teams. Contributes to organizational success by maintaining positive employee relations and strengthening collaboration between management and workforce.', N'Education
• Bachelor''s degree in Human Resources or a related field Required
• Master''s degree in Administration or Business Administration (MBA) Preferred
Experience
• 5-7 years of management experience in Human Resources, including 1-2 years of in depth specialty knowledge. Required
• 1 year of prior HR experience in health care or service industry setting, healthcare management experience can be substituted for HR experience. Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Static Standing Rarely (1-5% or .5 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Driving Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Frequently (34-66% or 5.5 hours)
• Repetitive Actions - Pinch Forces Frequently (34-66% or 5.5 hours) Pounds of force 0-25
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)
• Lifting - Other Rarely (1-5% or .5 hours) Number of lbs 0-25
• Carrying - Short Carry Rarely (1-5% or .5 hours) Number of lbs 0-25', N'Education
• Bachelor''s degree in Human Resources or related field of study Required
• Master''s degree n Administration or Business Administration (MBA) Preferred
Experience
• 3 years of experience in Human Resources Required
• 4+ years of experience in Human Resources Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Static Standing Rarely (1-5% or .5 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Driving Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Frequently (34-66% or 5.5 hours)
• Repetitive Actions - Pinch Forces Frequently (34-66% or 5.5 hours) Pounds of force 0-25
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)
• Lifting - Other Rarely (1-5% or .5 hours) Number of lbs 0-25
• Carrying - Short Carry Rarely (1-5% or .5 hours) Number of lbs 0-25'),
    (N'1184', N'Operational management of the Employee Assistance Program (EAP) for Gundersen Health System, and all external and affiliate contacts. Design, develop, implement and evaluate EAP programming, services (including substance abuse professional services), and wellness strategies and programs. Manage affiliate services, sub contractual relationships and Psychiatric Consultation in order to provide consistent service delivery and to provide clinically sound programming.', N'Provides leadership and oversight for the Employee Assistance Program to ensure delivery of effective employee support and wellness services across internal and affiliate organizations. This position manages program design, development, implementation, and evaluation to promote employee well-being and organizational effectiveness. In addition, this position oversees affiliate service contracts and external partnerships to maintain high-quality and consistent service performance. Additionally, this role integrates wellness initiatives and substance abuse professional services to support comprehensive employee assistance strategies. Contributes to organizational health by fostering a supportive environment that enhances employee engagement, productivity, and retention.', N'Education
• Master''s degree in Social Work or Marriage and Family Therapy or Psychology or a related field Required
Experience
• 3-4 years of Professional Mental Health experience Required
• 1 year of management experience in the Employee Assistance field Preferred
Certification Registration_Licensure
• Licensed Professional Counselor In Training (LPC-IT) or Licensed Professional Counselor (LPC) or Social Worker, Independent (ISW) or Advanced Practice Social Worker (APSW) or Licensed Clinical Social Worker (LCSW) or Social Worker - Wisconsin (SOCIAL WRK) within 9 months of hire date or Licensed Marriage and Family Therapist (LMFT) Required
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Driving Rarely (1-5% or .5 hours)
• Reaching - Shoulder Level Occasionally (6-33% or 3 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)', N'Education
• Bachelor''s degree in Social Work or Marriage and Family Therapy or Psychology or a related field Required
• Master''s degree in Social Work or Marriage and Family Therapy or Psychology or related field of study Preferred
Experience
• 3 years of experience in Professional Mental Health Required
• 4+ years of experience in applicable experience Preferred
• 1 year of management experience in the Employee Assistance field Preferred
Certification Registration_Licensure
• APSW – Advanced Practice Social Worker, or ISW – Independent Social Worker, or LCSW – Licensed Clinical Social Worker, or LMFT – Licensed Marriage and Family Therapist, or LPC – Licensed Professional Counselor, or LPC-IT – Licensed Professional Counselor In Training, or SOCIAL WRK – Social Worker – Wisconsin Required
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Driving Rarely (1-5% or .5 hours)
• Reaching - Shoulder Level Occasionally (6-33% or 3 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)'),
    (N'145', N'The Human Resources (HR) Manager works closely with the Director, HR Business Partner & Employee Relations to provide leadership in planning and organizing work, developing staff and improving processes for the work of the HR Department.  Partners with the Director and leaders to align organizational and HR strategies. The Manager is accountable to work closely with leadership and HR team members providing support to identify issues, develop and implement solutions.  There is accountability for performance and results of the HR team.   The Manager adapts departmental plans and priorities to address resource and operational challenges.  Provides leadership in quality improvement activities and develops people within a team focus. Acts as a change agent consistent with organization''s vision, mission, and strategic objectives.', N'Provides leadership in developing, implementing, and managing human resources initiatives that align with organizational goals and support workforce effectiveness. This position oversees HR operations, ensures consistent application of policies and programs, and collaborates with leadership to address strategic objectives. In addition, this position guides process improvements, supports talent development activities, and ensures compliance with applicable employment practices. Additionally, this role analyzes workforce data, identifies performance trends, and drives solutions to enhance staff engagement and organizational performance. Contributes to overall organizational success by fostering a culture of accountability, continuous improvement, and operational excellence in human resources practices.', N'Education
• Bachelor''s degree required. Required
Experience
• Five – seven years of HR Business Partner and/or Leadership experience required. Required
Certification Registration_Licensure
• Professional Human Resources (PHR) certification preferred. Preferred', N'Education
• Bachelor''s degree in related field of study Required
Experience
• 3 years of experience in HR Business Partner or Leadership Required
• 4+ years of experience in Human Resources Preferred
Certification Registration_Licensure
• PHR – Professional Human Resources Preferred'),
    (N'2381', N'In partnership with Gundersen Health System (GHS) and Affiliate Hospital Senior Leadership, the HR Generalist is responsible for applying business knowledge and human resources (HR) expertise in a wide range of HR services to a specific Gundersen affiliate. As a key role in the success of the organization, offers guidance on recruitment, benefits, leave programs, performance management, and HR best practices while facilitating a positive relationship between staff and Senior Leadership within the affiliate location and Gundersen Health System.', N'Provides professional support in delivering human resources services and aligning workforce needs with organizational goals across multiple healthcare entities. This position applies business and HR expertise to recruitment, benefits, leave administration, performance management, and related employee programs. In addition, this position collaborates with leadership teams to develop and implement consistent HR practices that enhance employee engagement and operational effectiveness. Additionally, this role ensures compliance with organizational policies and employment regulations, maintaining accurate documentation and consistent communication across affiliated entities. Contributes to organizational success by promoting standardization of HR functions and supporting the optimization of talent management processes.', N'Education
• Bachelor''s degree in a Human Resources or related field Required
Experience
• 1-2 years of progressive human resources related experience Required
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Static Standing Occasionally (6-33% or 3 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Stooping/Bending Occasionally (6-33% or 3 hours)
• Squatting Occasionally (6-33% or 3 hours)
• Kneeling/Half Kneel Occasionally (6-33% or 3 hours)
• Climbing Stair Occasionally (6-33% or 3 hours)
• Reaching - Shoulder Level Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Reaching - Above Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)', N'Education
• Bachelor''s degree in Human Resources or related field of study Required
Experience
• 1 year of experience in human resources Required
• 2+ years of experience in Human Resources Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Static Standing Occasionally (6-33% or 3 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Stooping/Bending Occasionally (6-33% or 3 hours)
• Squatting Occasionally (6-33% or 3 hours)
• Kneeling/Half Kneel Occasionally (6-33% or 3 hours)
• Climbing Stair Occasionally (6-33% or 3 hours)
• Reaching - Shoulder Level Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Reaching - Above Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)'),
    (N'9011', N'The Child Care Teacher plans and carries out a daily program designed to meet the physical and developmental needs of a group of children. This person works collaboratively with other staff assisting in the classroom, is sensitive and accommodating to the needs of individual children, and relates well to both children and adults. The Child Care Teacher is the point person in his/her assigned classroom and is responsible for oversight of classroom operations.', N'Plans and implements daily educational and developmental programs to meet the physical, emotional, and cognitive needs of children in group settings. This position organizes classroom activities, monitors child progress, and ensures a safe and supportive learning environment. In addition, this position collaborates with teaching assistants and other staff to facilitate consistent and nurturing care. Additionally, this role adapts instructional methods to accommodate individual learning styles and developmental stages, maintaining compliance with established standards. Contributes to the overall quality of early childhood education through structured programming and effective classroom management that enhances child growth and development.', (CAST(N'' AS NVARCHAR(MAX)) + N'Education
• High School Diploma or equivalency. Required
• If higher education is not in child development, the following course work will be required within 6 months of hire: Required
• “Introduction to the Child Care Profession” or equivalent coursework from a college or school curriculum Required
• Associate degree in Child Development or Early Childhood Education or Associate''s degree in unrelated field plus 30 related credits; or Bachelor''s degree in unrelated field. Completion of required coursework as described in DCF 251 Licensing Rules for Group Child Care Centers. Preferred
Experience
• 6 months of experience or a minimum of 80 days as a full-time childcare worker or 120 days as a half-time worker or volunteer in a licensed day care center, a kindergarten, or an early childhood program approved by the Wisconsin Department of Children and Families (DCF). Preferred
Certification Registration_Licensure
• Current Infant-Adult Basic Life Support for Health Care Providers (with hands on learning) from one of the following programs; American Heart Association or American Red Cross. Required
• First Aid Certification Preferred
Environmental Conditions
• Subject to outside environmental conditions.Not substantially exposed to adverse environmental conditions (as in typical office or administrative work).Exposed to infectious diseases.Subject to hazards
Physical Requirements/Demands of the Position
• :Sitting Occasionally (6-33% or 3 hours)Walking/Standing Frequently (34-66% ' + N'or 5.5 hours)Stooping/Bending Frequently (34-66% or 5.5 hours)Squatting Rarely (1-5% or .5 hours)Kneeling/Half Kneel Rarely (1-5% or .5 hours)Climbing Stair Rarely (1-5% or .5 hours)Reaching - Shoulder Level Rarely (1-5% or .5 hours)Reaching - Below Shoulder Rarely (1-5% or .5 hours)Reaching - Above Shoulder Rarely (1-5% or .5 hours)Repetitive Actions - Pinch Forces Rarely (1-5% or .5 hours) Pounds of force 0-25Repetitive Actions - Grip Forces Rarely (1-5% or .5 hours) Pounds of force 0-25Repetitive Actions - Fine Manipulation Rarely (1-5% or .5 hours)Balance - Right Leg Rarely (1-5% or .5 hours)Balance - Left Leg Rarely (1-5% or .5 hours)Lifting - Floor to Waist Occasionally (6-33% or 3 hours) Number of lbs 25-50Lifting - Waist to Overhead Rarely (1-5% or .5 hours) Number of lbs 0-25Lifting - Other Occasionally (6-33% or 3 hours) Number of lbs 25-50Carrying - Long Carry (>50 feet) Rarely (1-5% or .5 hours) Number of lbs 25-50Carrying - Short Carry Rarely (1-5% or .5 hours) Number of lbs 25-50Carrying - Right Carry Rarely (1-5% or .5 hours) Number of lbs 25-50Carrying - Left Carry Rarely (1-5% or .5 hours) Number of lbs 25-50Push/Pull (Static Force) Rarely (1-5% or .5 hours) Number of lbs 50-75'), (CAST(N'' AS NVARCHAR(MAX)) + N'Education
• Bachelor''s degree in related field of study Required
Experience
• 2 years of experience in applicable experience Required
Certification Registration_Licensure
• BLS – Basic Life Support Required
• FAC – First Aid Certification Preferred
Environmental Conditions
• Subject to outside environmental conditions.Not substantially exposed to adverse environmental conditions (as in typical office or administrative work).Exposed to infectious diseases.Subject to hazards
Physical Requirements/Demands of the Position
• :Sitting Occasionally (6-33% or 3 hours)Walking/Standing Frequently (34-66% or 5.5 hours)Stooping/Bending Frequently (34-66% or 5.5 hours)Squatting Rarely (1-5% or .5 hours)Kneeling/Half Kneel Rarely (1-5% or .5 hours)Climbing Stair Rarely (1-5% or .5 hours)Reaching - Shoulder Level Rarely (1-5% or .5 hours)Reaching - Below Shoulder Rarely (1-5% or .5 hours)Reaching - Above Shoulder Rarely (1-5% or .5 hours)Repetitive Actions - Pinch Forces Rarely (1-5% or .5 hours) Pounds of force 0-25Repetitive Actions - Grip Forces Rarely (1-5% or .5 hours) Pounds of force 0-25Repetitive Actions - Fine Manipulation Rarely (1-5% or .5 hours)Balance - Right Leg Rarely (1-5% or .5 hours)Balance - Left Leg Rarely (1-5% or .5 hours)Lifting - Floor to Waist Occasionally (6-33% or 3 hours) Number of lbs 25-50Lifting - Waist to Overhead Rarely (1-5% or .5 hours) Number of lbs 0-25Lifting - Other Occasionally (6-33% or 3 hours) Number of lbs 25-50Carrying - Long Carry (>50 feet) Rar' + N'ely (1-5% or .5 hours) Number of lbs 25-50Carrying - Short Carry Rarely (1-5% or .5 hours) Number of lbs 25-50Carrying - Right Carry Rarely (1-5% or .5 hours) Number of lbs 25-50Carrying - Left Carry Rarely (1-5% or .5 hours) Number of lbs 25-50Push/Pull (Static Force) Rarely (1-5% or .5 hours) Number of lbs 50-75')),
    (N'2365', N'The EAP Consultant provides assessment, crisis intervention, referral, and short-term counseling services to clients utilizing EAP for a variety of personal, family and work-related concerns. Directs all EAP services for assigned contracts. Develops and provides EAP training and education to employees and managers of Gundersen Health System as well as tri-state area businesses holding EAP contracts.', N'Provides professional support through assessment, crisis intervention, referral, and short-term counseling services addressing personal, family, and work-related concerns for employees utilizing assistance resources. This position develops and delivers training and educational programs to promote awareness and effective use of employee assistance offerings. In addition, this position coordinates contracted assistance programs, ensuring consistent service delivery and compliance with established standards. Additionally, this role evaluates program effectiveness, identifies needs for improvement, and maintains collaborative relationships with staff, management, and affiliated organizations. Contributes to organizational well-being by fostering a supportive environment that enhances employee health, productivity, and professional resilience.', N'Education
• Master''s degree in Social Work or a related field Required
Experience
• 2 years experience in mental health counseling, human services, or social work in a hospital or clinic setting. Required
• 2 years post-graduate experience in counseling with previous EAP, Human Service, AODA, Mental Health, and/or CISM experience. Preferred
Certification Registration_Licensure
• Licensed Professional Counselor In Training (LPC-IT) or Required
• Licensed Professional Counselor (LPC) or Required
• Social Worker, Independent (ISW) or Required
• Advanced Practice Social Worker (APSW) or Required
• Licensed Clinical Social Worker (LCSW) or Required
• Licensed Marriage and Family Therapist (LMFT) Required
• Alcohol and Other Drug Abuse certification (AODA) Preferred
• Certified Employee Assistance Professional (CEAP) Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Driving Rarely (1-5% or .5 hours)
• Reaching - Shoulder Level Rarely (1-5% or .5 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)', N'Education
• Bachelor''s degree in Social Work or a related field Required
• Master''s degree in Social Work or related field of study Preferred
Experience
• 2 years of experience in mental health counseling, human services, or social work Required
Certification Registration_Licensure
• APSW – Advanced Practice Social Worker, or ISW – Independent Social Worker, or LCSW – Licensed Clinical Social Worker, or LMFT – Licensed Marriage and Family Therapist, or LPC – Licensed Professional Counselor, or LPC-IT – Licensed Professional Counselor In Training Required
• AODA – Alcohol and Other Drug Abuse certification, CEAP – Certified Employee Assistance Professional Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Driving Rarely (1-5% or .5 hours)
• Reaching - Shoulder Level Rarely (1-5% or .5 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)'),
    (N'115', N'Partners with the HRM Director, HRM Team Leader and leaders to align organizational and human resources strategies. Works closely with leadership providing support to identify issues, and develop and implement possible solutions as leaders manage/lead their staff providing expertise in all area of human capital management. Responsible for establishing the employment process for Bellin Health. Provides consultation services to leaders on compensation, recruitment, employment, employee relations, legal compliance, benefits, and human resource policies/practices. Remains current on all laws and regulations affecting employment and benefit practices.', N'Provides strategic and operational human resources expertise to align organizational goals with workforce initiatives. This position partners with leadership to assess and address human capital needs, ensuring effective implementation of HR strategies and practices. In addition, this position advises on compensation, recruitment, employment, and employee relations to support consistent and compliant management of staff. Additionally, this role ensures adherence to legal and regulatory requirements governing employment and benefits, maintaining current knowledge of applicable laws and standards. Contributes to organizational performance by promoting effective talent management practices that support a cohesive and compliant work environment.', N'Education
• Bachelor’s degree with course emphasis in human resource management Required
Experience
• Two to five years of experience in human resources or related field Required
Certification Registration_Licensure
• WI RN license required if position requirement in hiring Required', N'Education
• Bachelor''s degree in human resource management Required
Experience
• 2 years of experience in human resources or related field Required
• 3+ years of experience in Human Resources Preferred
Certification Registration_Licensure
• WI RN – Wisconsin Registered Nurse License Required'),
    (N'1718', N'The HR Business Partner (HRBP) plays a pivotal role in aligning human resources strategies with business objectives. This role is essential in transforming HR from a traditional service provider to a strategic partner that addresses the company''s most pressing business challenges. The HRBP acts as a consultant, leveraging data-driven insights to enhance organizational effectiveness and employee experience.', N'Provides strategic human resources expertise to align organizational goals with workforce strategies and ensure effective talent management across all functions. This position collaborates with leadership to analyze workforce trends, implement strategic initiatives, and support operational goals through evidence-based HR solutions. In addition, this position develops and administers programs that improve employee engagement, retention, and leadership capability across multiple functions. Additionally, this role facilitates organizational effectiveness by applying data-driven insights to guide decision-making and enhance performance outcomes. Contributes to long-term organizational success by advancing an integrated human resources approach that supports adaptability, innovation, and sustained employee excellence.', N'Education
• Bachelor''s degree in a related field Required
• Master''s degree in Administration or Business Administration (MBA) Preferred
Experience
• 5-7 years of generalist experience in Human Resources, including 1-2 years of in-depth specialty knowledge. Required
• 1 year of prior HR experience in a health care or service industry setting. Health care management experience can be substituted for HR experience. Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Continually (67-100% or 8 hours)
• Static Standing Frequently (34-66% or 5.5 hours)
• Walking/Standing Frequently (34-66% or 5.5 hours)
• Climbing Stair Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Pinch Forces Rarely (1-5% or .5 hours) Pounds of force 0-25
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)', N'Education
• Bachelor''s degree in related field of study Required
• Master''s degree in Administration or Business Administration (MBA) Preferred
Experience
• 2 years of experience in Human Resources Required
• 3+ years of experience in Human Resources Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Continually (67-100% or 8 hours)
• Static Standing Frequently (34-66% or 5.5 hours)
• Walking/Standing Frequently (34-66% or 5.5 hours)
• Climbing Stair Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Pinch Forces Rarely (1-5% or .5 hours) Pounds of force 0-25
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)'),
    (N'2256', N'Ensures the organization and employees for the enterprise comply with relevant internal and external regulations, policies, and standards.  Responsible for auditing, developing, implementing and reporting on compliance plans.  Provide training and advice to leadership and staff on compliance matters.', N'Ensures organizational compliance with applicable laws, regulations, policies, and internal standards across all enterprise entities. This position develops, audits, implements, and monitors compliance programs to maintain organizational integrity and reduce risk exposure. In addition, this position reviews operational processes to identify compliance gaps and recommends corrective actions to support consistent regulatory alignment. Additionally, this role provides education and guidance to leaders and employees to promote understanding and adherence to compliance requirements. Contributes to organizational effectiveness by maintaining a culture of accountability, transparency, and adherence to high ethical and regulatory standards.', N'Education
• Bachelor’s degree in human resource management or related field. Required
Experience
• Minimum of 5 years extensive experience with healthcare industry compliance, project management, and Human Resource employment law. Required
Certification Registration_Licensure
• N/A Work Experience: REQUIRED Minimum of 5 years extensive experience with healthcare industry compliance, project management, and Human Resource employment law Required
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Static Standing Occasionally (6-33% or 3 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Stooping/Bending Occasionally (6-33% or 3 hours)
• Squatting Occasionally (6-33% or 3 hours)
• Kneeling/Half Kneel Occasionally (6-33% or 3 hours)
• Climbing Stair Occasionally (6-33% or 3 hours)
• Reaching - Shoulder Level Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Reaching - Above Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)', N'Education
• Bachelor''s degree in human resource management or related field of study Required
Experience
• 2 years of experience in healthcare industry compliance, project management, and Human Resource employment law Required
• 3+ years of experience in Human Resources Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Static Standing Occasionally (6-33% or 3 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Stooping/Bending Occasionally (6-33% or 3 hours)
• Squatting Occasionally (6-33% or 3 hours)
• Kneeling/Half Kneel Occasionally (6-33% or 3 hours)
• Climbing Stair Occasionally (6-33% or 3 hours)
• Reaching - Shoulder Level Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Reaching - Above Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)'),
    (N'2380', N'Works with human resources leaders, managers and consultants to implement programs related to a wide range of human resource related needs. This may include limited development of a narrow scope of programs, but primarily involved with the implementation aspects of programs, systems and processes.', N'Provides specialized support for the development and implementation of human resources programs that enhance organizational effectiveness and employee engagement. This position collaborates with human resources leaders and managers to coordinate the execution of initiatives related to staffing, employee relations, performance management, and compliance. In addition, this position ensures consistent application of policies and procedures across all job classes and assists with program evaluations to identify improvement opportunities. Additionally, this role collects and analyzes relevant workforce data to inform decision-making and optimize program results. Contributes to the overall standardization and quality of human resources practices that support operational efficiency across the healthcare system.', N'Education
• Bachelor''s degree in a Human Resources related field Required
Experience
• 3-4 years of progressive human resources related experience Required
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Static Standing Occasionally (6-33% or 3 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Stooping/Bending Occasionally (6-33% or 3 hours)
• Squatting Occasionally (6-33% or 3 hours)
• Kneeling/Half Kneel Occasionally (6-33% or 3 hours)
• Climbing Stair Occasionally (6-33% or 3 hours)
• Reaching - Shoulder Level Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Reaching - Above Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)', N'Education
• Bachelor''s degree in Human Resources or related field of study Required
Experience
• 2 years of experience in Human Resources Required
• 3+ years of experience in Human Resources Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Static Standing Occasionally (6-33% or 3 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Stooping/Bending Occasionally (6-33% or 3 hours)
• Squatting Occasionally (6-33% or 3 hours)
• Kneeling/Half Kneel Occasionally (6-33% or 3 hours)
• Climbing Stair Occasionally (6-33% or 3 hours)
• Reaching - Shoulder Level Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Reaching - Above Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)'),
    (N'1621', N'Serve as an internal consultant to Gundersen Health System’s clinician leadership on complex, strategic organizational projects. This position will specialize in the multi-faceted advanced analysis, interpretation and communication of data as well as providing recommendations to clinician leadership regarding directional strategy needed to drive organizational performance.', N'Provides expert consultation and strategic guidance to clinician leadership on complex organizational initiatives to enhance overall performance. This position analyzes and interprets advanced data, develops recommendations, and communicates insights that support informed decision-making and strategic planning. In addition, this position collaborates with clinical and administrative leaders to align initiatives with operational goals and workforce objectives. Additionally, this role synthesizes information from multiple sources to evaluate performance trends, identify improvement opportunities, and guide strategic actions. Contributes to organizational effectiveness by strengthening clinician engagement, optimizing strategic outcomes, and supporting long-term institutional success.', N'Education
• Master''s degree in a related field with a quantitative focus Required
• PhD in a related field Preferred
Experience
• 5-7 years of experience in human resources, statistical analysis, data interpretation, or project management experience. Required
• 1 year of healthcare experience. Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting - Frequently (34-66% or 5.5 hours)Walking/Standing - Occasionally (6-33% or 3 hours)Reaching - Below Shoulder Occasionally (6-33% or 3 hours)Repetitive Actions - Pinch Forces  Occasionally (6-33% or 3 hours)  Pounds of force 0-25Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)Lifting - Other  Rarely (1-5% or .5 hours)   Number of lbs 0-25Carrying - Short Carry  Rarely (1-5% or .5 hours)  Number of lbs 0-25', N'Education
• Bachelor''s degree in a related field with a quantitative focus Required
• PhD in a related field Preferred
Experience
• 5 years of experience in human resources, statistical analysis, data interpretation, or project management Required
• 6+ years of experience in applicable experience Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting - Frequently (34-66% or 5.5 hours)Walking/Standing - Occasionally (6-33% or 3 hours)Reaching - Below Shoulder Occasionally (6-33% or 3 hours)Repetitive Actions - Pinch Forces  Occasionally (6-33% or 3 hours)  Pounds of force 0-25Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)Lifting - Other  Rarely (1-5% or .5 hours)   Number of lbs 0-25Carrying - Short Carry  Rarely (1-5% or .5 hours)  Number of lbs 0-25'),
    (N'1717', N'Consults, develops and implements integrated HR strategies to support achievement of operating goals and objectives.  Serves as HR Business Partner with an operating team.  Responsible for partnering on key HR strategies and programs such as organizational development, performance management, compensation, recruitment, retention, employee relations, workforce planning and employee development and training.  Assists leadership in planning, implementing and evaluating HR initiatives.', N'Provides strategic human resources consultation and direction to align workforce initiatives with organizational goals and objectives. This position develops and implements integrated HR strategies that enhance organizational performance and workforce effectiveness. In addition, this position advises leadership on complex HR matters, including organizational development, performance management, employee relations, compensation, and talent management. Additionally, this role collaborates with cross-functional teams to design and execute employee engagement, retention, and training programs that strengthen workforce capability. Responsibilities for this role include evaluating HR programs, identifying process improvements, and supporting leadership decision-making to promote a cohesive and high-performing work environment.', N'Education
• Bachelor’s degree Required
• Master’s degree Preferred
Experience
• Five – seven years Human Resources, Business Partner or Leader experience is required with 2-3 years demonstrated consulting and/or business partner experience Required
• Two – three years previous experience working in healthcare industry Preferred
Certification Registration_Licensure
• Professional Human Resources (PHR) certification Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Continually (67-100% or 8 hours)
• Static Standing Frequently (34-66% or 5.5 hours) Walking/Standing Frequently (34-66% or 5.5 hours) Climbing Stair Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Pinch Forces Rarely (1-5% or .5 hours) Pounds of force 0-25 Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)', N'Education
• Bachelor''s degree in related field of study Required
• Master''s degree in related field of study Preferred
Experience
• 5 years of experience in human resources, statistical analysis, data interpretation, or project management Required
• 6+ years of experience in applicable experience Preferred
Certification Registration_Licensure
• PHR – Professional in Human Resources Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Continually (67-100% or 8 hours)
• Static Standing Frequently (34-66% or 5.5 hours) Walking/Standing Frequently (34-66% or 5.5 hours) Climbing Stair Occasionally (6-33% or 3 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Pinch Forces Rarely (1-5% or .5 hours) Pounds of force 0-25 Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)'),
    (N'9050', N'The technician is responsible for a variety of daily operational activities at the center. This includes facilitating the set-up and clean-up of snacks and meals for children at the center, as well as varied cleaning activities throughout the day.', N'Provides nutritious meal service and maintains sanitary food preparation environments to support child care operations. This position prepares, portions, and serves snacks and meals according to established guidelines and health standards. In addition, this position cleans and sanitizes food service areas, utensils, and equipment to ensure compliance with safety and hygiene requirements. Additionally, this role assists in organizing food supplies, monitors inventory levels, and replenishes items as needed to maintain uninterrupted service. Contributes to overall operational efficiency by supporting consistent, safe, and healthy meal delivery for children.', N'Education
• High school or equivalency Required
• Post high school education in a specialized field Preferred
Experience
• No experience Required
• 6 month of customer service experience or experience working with children Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office work)
Physical Requirements/Demands of the Position
• Walking/Standing Approximately 8 hours in a day
• Stooping/Bending Approximately 30 minutes to 1.5 hours total in a day
• Reaching – Shoulder Level Approximately 30 minutes to 1.5 hours total in a day
• Reaching – Below Shoulder Approximately 30 minutes to 1.5 hours total in a day
• Balance – Right Leg Approximately 30 minutes to 1.5 hours total in a day
• Balance – Left Leg Approximately 30 minutes to 1.5 hours total in a day
• Repetitive Actions – Pinch Forces Approximately 30 minutes to 1.5 hours total in a day 0-25lbs
• Repetitive Actions – Grip Forces Approximately 30 minutes to 1.5 hours total in a day 0-25lbs
• Repetitive Actions – Fine manipulation Approximately 30 minutes to 1.5 hours total in a day 0-25lbs
• Lifting Floor to Waist Approximately 30 minutes to 1.5 hours total in a day 0-25lbs
• Lifting – Other Approximately 30 minutes to 1.5 hours total in a day 0-25lbs
• Carrying less than 50 feet Approximately 30 minutes to 1.5 hours total in a day 0-25lbs
• Pushing or Pulling          Approximately 30 minutes to 1.5 hours total in a day 0-25lbs', N'Education
• High School diploma or GED Required
• Post high school education in a specialized field Preferred
Experience
• 1 year of experience in applicable experience Required
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office work)
Physical Requirements/Demands of the Position
• Walking/Standing Approximately 8 hours in a day
• Stooping/Bending Approximately 30 minutes to 1.5 hours total in a day
• Reaching – Shoulder Level Approximately 30 minutes to 1.5 hours total in a day
• Reaching – Below Shoulder Approximately 30 minutes to 1.5 hours total in a day
• Balance – Right Leg Approximately 30 minutes to 1.5 hours total in a day
• Balance – Left Leg Approximately 30 minutes to 1.5 hours total in a day
• Repetitive Actions – Pinch Forces Approximately 30 minutes to 1.5 hours total in a day 0-25lbs
• Repetitive Actions – Grip Forces Approximately 30 minutes to 1.5 hours total in a day 0-25lbs
• Repetitive Actions – Fine manipulation Approximately 30 minutes to 1.5 hours total in a day 0-25lbs
• Lifting Floor to Waist Approximately 30 minutes to 1.5 hours total in a day 0-25lbs
• Lifting – Other Approximately 30 minutes to 1.5 hours total in a day 0-25lbs
• Carrying less than 50 feet Approximately 30 minutes to 1.5 hours total in a day 0-25lbs
• Pushing or Pulling          Approximately 30 minutes to 1.5 hours total in a day 0-25lbs'),
    (N'5171', N'The Human Resources Assistant is responsible for supporting various HR related functions by providing administrative support and coordinating projects and project components.', N'Provides administrative support to ensure efficient execution of daily human resources operations and processes across multiple functional areas. This position coordinates documentation, scheduling, and communication for recruitment, onboarding, and personnel record management. In addition, this role prepares and organizes employee information, maintains accurate HR files, and assists with compliance and reporting activities. Additionally, this position supports employee relations and training initiatives, facilitating coordination between HR staff and other departments. Contributes to organizational consistency and accuracy by supporting standardized human resources practices and documentation.', N'Education
• Associate degree in Human Resources or a business related field Required
Experience
• 1 year relevant experience in office or administrative setting Required
• 2 years Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Continually (67-100% or 8 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Stooping/Bending Rarely (1-5% or .5 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Pinch Forces Rarely (1-5% or .5 hours) Pounds of force 0-25
• Repetitive Actions - Fine Manipulation Continually (67-100% or 8 hours)
• Carrying - Short Carry Rarely (1-5% or .5 hours) Number of lbs 0-25', N'Education
• High School diploma or GED Required
• Associate''s degree in Human Resources or a business related field Preferred
Experience
• 1 year of experience in office or administrative setting Required
• 2+ years of experience in applicable experience Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Continually (67-100% or 8 hours)
• Walking/Standing Occasionally (6-33% or 3 hours)
• Stooping/Bending Rarely (1-5% or .5 hours)
• Reaching - Below Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Pinch Forces Rarely (1-5% or .5 hours) Pounds of force 0-25
• Repetitive Actions - Fine Manipulation Continually (67-100% or 8 hours)
• Carrying - Short Carry Rarely (1-5% or .5 hours) Number of lbs 0-25'),
    (N'5202', N'The Child Care Education Coordinator is responsible, under the direction of the manager and supervisor, for maintaining compliance with all regulatory standards and quality assurance guidelines for the Child Care Center. The Child Care Education Coordinator provides input in areas of curriculum development and implementation, quality improvement efforts and developmentally appropriate practices. The Child Care Education Coordinator tracks and monitors professional development needs of the child care staff and works with the manager and supervisor to plan and implement an appropriate professional development program.', N'Coordinates compliance activities to ensure all child care operations meet regulatory standards and quality assurance guidelines. This position supports curriculum development and implementation to promote effective and developmentally appropriate educational practices. In addition, this position monitors staff competency and professional development requirements to align with established standards. Additionally, this role collaborates with management to plan and execute comprehensive training programs for child care personnel. Contributes to continuous improvement and consistency in child care education through structured programming and professional growth initiatives.', N'Education
• Associate degree in Early Childhood Education or Child Development Required
• Bachelor''s degree in Early Childhood Education from a post-secondary program approved by the Department of Social Services or a related field Satisfactory completion of one department-approved course in business or program administration. Preferred
Experience
• 1 year of experience as a child care teacher in a licensed child care center or kindergarten Required
• 1 year of experience as a manager or center director Preferred
Certification Registration_Licensure
• Current Infant-Adult Basic Life Support for Health Care Providers (with hands on learning) from one of the following programs; American Heart Association or American Red Cross. DESIRED Wisconsin Registry Administrator Credential Required
• Wisconsin Registry Administrator Credential Preferred
Environmental Conditions
• Exposed to infectious diseases
Physical Requirements/Demands of the Position
• Sitting Continually (67-100% or 8 hours)
• Static Standing Continually (67-100% or 8 hours)
• Stooping/Bending Frequently (34-66% or 5.5 hours)
• Squatting Frequently (34-66% or 5.5 hours)
• Lifting - Other Frequently (34-66% or 5.5 hours) Number of lbs 25-50', N'Education
• High School diploma or GED Required
• Associate''s degree in Early Childhood Education or Child Development Preferred
Experience
• 2 years of experience in child care education Required
Certification Registration_Licensure
• BLS – Basic Life Support Required
• Wisconsin Registry Administrator Credential Preferred
Environmental Conditions
• Exposed to infectious diseases
Physical Requirements/Demands of the Position
• Sitting Continually (67-100% or 8 hours)
• Static Standing Continually (67-100% or 8 hours)
• Stooping/Bending Frequently (34-66% or 5.5 hours)
• Squatting Frequently (34-66% or 5.5 hours)
• Lifting - Other Frequently (34-66% or 5.5 hours) Number of lbs 25-50'),
    (N'5072', N'The Senior Office Assistant is responsible for performing advanced clerical and administrative support for the management and staff of several departments or a division. Provides advanced administrative services for a division using a variety of computer systems and applications. Provides resolution of complex assignments/inquiries, manages follow-up activities to meet deadlines and completes special reports. Assists in divisional projects, events, or education sessions. Serves as a resource/mentor to departmental office assistants within the division.', N'Provides advanced clerical and administrative support for multiple departments and divisions to ensure efficient operations and coordination of activities. This position manages complex assignments, prepares detailed reports, and resolves inquiries requiring independent judgment and discretion. In addition, this position organizes and maintains documentation, schedules meetings, and supports communication among staff and management to facilitate accurate information flow. Additionally, this role assists in divisional projects, events, and educational sessions, contributing to smooth execution of organizational initiatives. Responsibilities for this role include serving as a resource and mentor to other office assistants within the division, promoting consistency and accuracy across administrative practices.', N'Education
• High School Diploma or equivalency + post High School training lasting a minimum of one year in a formal Business/Computer/Administrative/Secretarial/Office program, training or course work Required
• Associate degree in a related field Preferred
Experience
• 3-4 years relevant experience in office, secretarial, or administrative setting. Required
• 6 months Prior experience as an Office Assistant in the healthcare field. Preferred
Certification Registration_Licensure
• Master Certification in Microsoft Office Suite Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Continually (67-100% or 8 hours)Walking/Standing Occasionally (6-33% or 3 hours)Reaching - Below Shoulder Frequently (34-66% or 5.5 hours)Reaching - Above Shoulder Rarely (1-5% or .5 hours)Repetitive Actions - Pinch Forces Frequently (34-66% or 5.5 hours) Pounds of force 0-25Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)', N'Education
• High School diploma or GED Required
• Associate''s degree in a related field Preferred
Experience
• 2 years of experience in office, secretarial, or administrative setting Required
• 3+ years of experience in applicable experience Preferred
Certification Registration_Licensure
• MOS – Master Certification in Microsoft Office Suite Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work)
Physical Requirements/Demands of the Position
• Sitting Continually (67-100% or 8 hours)Walking/Standing Occasionally (6-33% or 3 hours)Reaching - Below Shoulder Frequently (34-66% or 5.5 hours)Reaching - Above Shoulder Rarely (1-5% or .5 hours)Repetitive Actions - Pinch Forces Frequently (34-66% or 5.5 hours) Pounds of force 0-25Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)'),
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
    (N'1863', N'1', N'Serve as the primary HR Business Partner to the President, providing strategic counsel on organizational priorities, executive talent, succession planning, and workforce strategy.'),
    (N'1863', N'2', N'Lead enterprise-wide employee relations strategy, ensuring consistent, compliant, and fair resolution of workplace matters across all business units.'),
    (N'1863', N'3', N'Oversee labor relations strategies, including collective bargaining preparation, union-management interaction, and proactive assessment of labor-related risks.'),
    (N'1863', N'4', N'Partner with senior leaders to diagnose organizational issues and develop data-informed solutions to enhance workforce performance, engagement, and culture.'),
    (N'1863', N'5', N'Develop and execute HR strategies that support growth, transformation, and operational excellence across Emplify Health.'),
    (N'1863', N'6', N'Collaborate with Total Rewards, Talent Acquisition, and HR Operations to ensure integrated and aligned HR programs.'),
    (N'1863', N'7', N'Support change management efforts for enterprise-level initiatives, fostering communication, adoption, and organizational alignment.'),
    (N'1863', N'8', N'Ensure compliance with employment laws and regulations, maintaining risk-mitigated and ethical HR practices.'),
    (N'1863', N'9', N'Act as a cultural ambassador, promoting Emplify Health’s mission, vision, and values.'),
    (N'73', N'1', N'Leading HR Business Partner & Employee Relations team, providing knowledgeable guidance.'),
    (N'73', N'2', N'Ensuring team members have the right skills, tools and talents to execute duties.  Mentor team members, ensuring professional growth.'),
    (N'73', N'3', N'Partner with leadership to develop, implement workforce strategies to achieve the organization’s vision/mission/goals; creating (HR) value to stakeholders.'),
    (N'73', N'4', N'Support and drive HR strategies to promote an environment where employees feel engaged and have a sense of belonging.'),
    (N'73', N'5', N'Ensure there is consistent adoption of approved strategies and policies throughout departments and all levels of the organization.'),
    (N'73', N'6', N'Identify ways to increase engagement and retention.'),
    (N'73', N'7', N'Consult with leadership providing partnership, guidance and support for strategic planning and alignment.'),
    (N'73', N'8', N'Work with others in gathering/learning of trends, best practices, updates.'),
    (N'73', N'9', N'Participate in forecasting, staffing, development, on-boarding, performance management, succession planning.'),
    (N'73', N'10', N'Assists with escalated items within Service Delivery Center.'),
    (N'73', N'11', N'Mitigate legal risk through proactive training and education, clear processes for managing issues and concerns, handling and investigating complaints.  Provide insight and advice on people-related issues.'),
    (N'73', N'12', N'Maintain current knowledge and application of relevant laws and regulations.  This includes educating and advising leaders on HR-related legal and regulatory matters and ensuring HR programs, practices and policies are aligned.'),
    (N'73', N'13', N'Responsible for development and implementation of policies and processes in regard to employee relations, legal compliance and recordkeeping.'),
    (N'73', N'14', N'Analyzing data and reporting on HR metrics for strategic planning'),
    (N'73', N'15', N'Data collection and research to identify gaps, assess organizational performance and propose solutions that are in support of goals. Core for all Leaders'),
    (N'73', N'16', N'Organizational Strategy and Implementation -- Recognizes market trends, judges the impact on their AOR, contributes to responsive strategic plans, develops AOR operational plans, articulates these plans, and ensures they are communicated to gain alignment and commitment of all AOR staff.'),
    (N'73', N'17', N'Fiscal Management -- Effectively uses established processes to ensure accountability for effective operations and resource management.'),
    (N'73', N'18', N'Human Resource Management -- Effectively uses established processes to: select, align, develop, motivate, manage, and retain a team of highly skilled employees.'),
    (N'73', N'19', N'Excellence in Service and Quality-- Achieves seamless delivery of quality patient care, safety, excellence in patient experience, and customer service.  Utilizes Continuous Quality Improvement principles and platform planning in decisions, improvements, and system design.'),
    (N'73', N'20', N'Organizational Leadership -- Provides leadership and accomplishes objectives by ensuring the integration of processes and initiatives while modeling collaboration.  Participates and supports in brand/service delivery teams as requested.'),
    (N'73', N'21', N'Maintains accountability for implementation of requirements of regulatory agencies'),
    (N'73', N'22', N'Serves as liaison to the community'),
    (N'73', N'23', N'Duties and responsibilities as defined by specific department (if applicable)'),
    (N'1186', N'1', N'Organizational Strategy and Implementation'),
    (N'1186', N'2', N'1.1 Collaborates with Division/Team leadership to understand external market financial, economic, and industry data, identifying market opportunities and threats.'),
    (N'1186', N'3', N'1.2 Provides leadership and actively contributes to the design and implementation of clinically and fiscally responsive program goals and objectives for their AOR.'),
    (N'1186', N'4', N'1.3 Formulates recommendations for AOR continuous improvement taking into account market demands, regulatory standards, and changes in clinical practice.'),
    (N'1186', N'5', N'1.4 Establishes clear performance standards for their AOR, and monitors established management systems to ensure that cost effectiveness and continuous quality improvement forms the basis for all activities.'),
    (N'1186', N'6', N'1.5 Collaborates with management to ensure that resources are prioritized and in place (i.e., staff, facilities, equipment, supplies, technology, data, and processes, etc.) and properly utilized to achieve AOR objectives through the most effective and efficient operations.'),
    (N'1186', N'7', N'1.6 Contributes to the development of and implementation of processes to collect relevant clinical and financial indicator data which serves as a reliable proxy for clinical effectiveness, cost, and quality.'),
    (N'1186', N'8', N'1.7 In conjunction with AOR leadership, designs and implements improvement of AOR key processes, leading to elimination of variability in cost and quality.'),
    (N'1186', N'9', N'Fiscal Management'),
    (N'1186', N'10', N'2.1 Manages AOR to meet fiscal targets, ensuring the delivery of cost-effective, quality services.'),
    (N'1186', N'11', N'2.2 Participates in financial forecasting and planning along with other members of the AOR management team.'),
    (N'1186', N'12', N'2.3 Develops and presents comprehensive analysis for financial and programmatic recommendations for AOR management.'),
    (N'1186', N'13', N'2.4 Communicates the rationale for financial decisions ensuring a high level of understanding among staff and clinicians.'),
    (N'1186', N'14', N'2.5 Evaluates AOR for potential cost-effective change and manages the implementation of approved changes.'),
    (N'1186', N'15', N'2.6 Ensures staff compliance, and monitors physician compliance, as appropriate, with financial decisions.'),
    (N'1186', N'16', N'Human Resources Management'),
    (N'1186', N'17', N'3.1 Provides vision and leadership to staff in a collaborative environment that offers job satisfaction, performance recognition, and stimulates innovative thinking to accomplish objectives.'),
    (N'1186', N'18', N'3.2 Ensures that AOR management, staff and clinicians understand their roles in accomplishing GHS, Team/Division, and AOR strategic objectives. Establishes expectations for high level of performance and holds individuals accountable for achieving them.'),
    (N'1186', N'19', N'3.3 In collaboration with other AOR leadership and the Human Resources Department, ensures the efficacy of systems/processes to recruit, retain, and develop a high-performance team that meets patient, regulatory, and fiscal requirements for their AOR.'),
    (N'1186', N'20', N'3.4 In conjunction with Team/Division leadership, ensures staff productivity by maximizing staffing efficiency and workflow patterns as well as monitoring and controlling turnover.'),
    (N'1186', N'21', N'3.5 Implements and actively supports the integration of change and conflict management.'),
    (N'1186', N'22', N'3.6 Creates a climate that ensures respect, teamwork, open communication, and professional recognition among a diverse workforce.'),
    (N'1186', N'23', N'Excellence in Service and Clinical Quality'),
    (N'1186', N'24', N'4.1 Ensures the implementation of service, quality and safety standards consistent with System policy for patient experience and internal and external customers in collaboration with AOR leadership.'),
    (N'1186', N'25', N'4.2 Identifies and analyzes trends across services in customer satisfaction and patient experience, clinical quality outcomes, patient safety and cost using data systematically to develop solutions and guide change in AOR practices.'),
    (N'1186', N'26', N'4.3 Models and ensures that AOR staff effectively uphold a customer service orientation to meet legitimate needs of patients and internal and external customers.'),
    (N'1186', N'27', N'4.4 Ensures that confidentiality of patient, staff, and appropriate management data is maintained, and delivers immediate and certain consequences when confidentiality is compromised.'),
    (N'1186', N'28', N'5.0 Organizational Leadership'),
    (N'1186', N'29', N'5.1 Promotes the organization to all constituencies by interpreting and communicating GHS’ mission and values, acting as a loyal, supportive, and informed spokesperson for AOR, Team/Division and the System.'),
    (N'1186', N'30', N'5.2 Collaborates with other internal professionals to identify, reduce, and eliminate barriers within the system which may negatively impact cost and quality of services.'),
    (N'1186', N'31', N'5.3 In the spirit of collaboration, promotes the visibility of AOR leadership throughout the organization.'),
    (N'1186', N'32', N'5.4 Takes responsibility for providing a positive learning environment for students, interns, and residents working within their AOR, collaborating with academic programs, while ensuring patient safety.'),
    (N'1186', N'33', N'5.5 Takes responsibility for identifying areas for self-development and actively seeks opportunities and resources to meet developmental objectives.'),
    (N'1186', N'34', N'KEY INTERFACES'),
    (N'1186', N'35', N'The Manager interacts primarily with the following external interfaces:'),
    (N'1186', N'36', N'Patients'),
    (N'1186', N'37', N'Families'),
    (N'1186', N'38', N'The Manager interacts secondarily with the following external interfaces:'),
    (N'1186', N'39', N'Payers* scope dependent'),
    (N'1186', N'40', N'Vendors/Suppliers* scope dependent'),
    (N'1186', N'41', N'Educational and Regulatory Organizations'),
    (N'1186', N'42', N'Charitable Organizations'),
    (N'1186', N'43', N'General Public'),
    (N'1186', N'44', N'Non-GHS clinicians, hospitals, and facilities'),
    (N'1186', N'45', N'The Manager interacts primarily with the following internal interfaces:'),
    (N'1186', N'46', N'AOR staff'),
    (N'1186', N'47', N'Other Team and Functional Managers'),
    (N'1186', N'48', N'Directors'),
    (N'1186', N'49', N'Clinicians'),
    (N'1186', N'50', N'The Manager interacts secondarily with the following internal interfaces:'),
    (N'1186', N'51', N'Other Functional Directors and Managers'),
    (N'1186', N'52', N'Other System Staff'),
    (N'1182', N'1', N'Organizational Strategy and Implementation'),
    (N'1182', N'2', N'1.1 Collaborates with Division/Team leadership to understand external market financial, economic, and industry data, identifying market opportunities and threats.'),
    (N'1182', N'3', N'1.2 Provides leadership and actively contributes to the design and implementation of clinically and fiscally responsive program goals and objectives for their AOR.'),
    (N'1182', N'4', N'1.3 Formulates recommendations for AOR continuous improvement taking into account market demands, regulatory standards, and changes in clinical practice.'),
    (N'1182', N'5', N'1.4 Establishes clear performance standards for their AOR, and monitors established management systems to ensure that cost effectiveness and continuous quality improvement forms the basis for all activities.'),
    (N'1182', N'6', N'1.5 Collaborates with management to ensure that resources are prioritized and in place (i.e., staff, facilities, equipment, supplies, technology, data, and processes, etc.) and properly utilized to achieve AOR objectives through the most effective and efficient operations.'),
    (N'1182', N'7', N'1.6 Contributes to the development of and implementation of processes to collect relevant clinical and financial indicator data which serves as a reliable proxy for clinical effectiveness, cost, and quality.'),
    (N'1182', N'8', N'1.7 In conjunction with AOR leadership, designs and implements improvement of AOR key processes, leading to elimination of variability in cost and quality.'),
    (N'1182', N'9', N'Fiscal Management'),
    (N'1182', N'10', N'2.1 Manages AOR to meet fiscal targets, ensuring the delivery of cost-effective, quality services.'),
    (N'1182', N'11', N'2.2 Participates in financial forecasting and planning along with other members of the AOR management team.'),
    (N'1182', N'12', N'2.3 Develops and presents comprehensive analysis for financial and programmatic recommendations for AOR management.'),
    (N'1182', N'13', N'2.4 Communicates the rationale for financial decisions ensuring a high level of understanding among staff and clinicians.'),
    (N'1182', N'14', N'2.5 Evaluates AOR for potential cost-effective change and manages the implementation of approved changes.'),
    (N'1182', N'15', N'2.6 Ensures staff compliance, and monitors physician compliance, as appropriate, with financial decisions.'),
    (N'1182', N'16', N'Human Resources Management'),
    (N'1182', N'17', N'3.1 Provides vision and leadership to staff in a collaborative environment that offers job satisfaction, performance recognition, and stimulates innovative thinking to accomplish objectives.'),
    (N'1182', N'18', N'3.2 Ensures that AOR management, staff and clinicians understand their roles in accomplishing GHS, Team/Division, and AOR strategic objectives. Establishes expectations for high level of performance and holds individuals accountable for achieving them.'),
    (N'1182', N'19', N'3.3 In collaboration with other AOR leadership and the Human Resources Department, ensures the efficacy of systems/processes to recruit, retain, and develop a high-performance team that meets patient, regulatory, and fiscal requirements for their AOR.'),
    (N'1182', N'20', N'3.4 In conjunction with Team/Division leadership, ensures staff productivity by maximizing staffing efficiency and workflow patterns as well as monitoring and controlling turnover.'),
    (N'1182', N'21', N'3.5 Implements and actively supports the integration of change and conflict management.'),
    (N'1182', N'22', N'3.6 Creates a climate that ensures respect, teamwork, open communication, and professional recognition among a diverse workforce.'),
    (N'1182', N'23', N'Excellence in Service and Clinical Quality'),
    (N'1182', N'24', N'4.1 Ensures the implementation of service, quality and safety standards consistent with System policy for patient experience and internal and external customers in collaboration with AOR leadership.'),
    (N'1182', N'25', N'4.2 Identifies and analyzes trends across services in customer satisfaction and patient experience, clinical quality outcomes, patient safety and cost using data systematically to develop solutions and guide change in AOR practices.'),
    (N'1182', N'26', N'4.3 Models and ensures that AOR staff effectively uphold a customer service orientation to meet legitimate needs of patients and internal and external customers.'),
    (N'1182', N'27', N'4.4 Ensures that confidentiality of patient, staff, and appropriate management data is maintained, and delivers immediate and certain consequences when confidentiality is compromised.'),
    (N'1182', N'28', N'5.0 Organizational Leadership'),
    (N'1182', N'29', N'5.1 Promotes the organization to all constituencies by interpreting and communicating GHS’ mission and values, acting as a loyal, supportive, and informed spokesperson for AOR, Team/Division and the System.'),
    (N'1182', N'30', N'5.2 Collaborates with other internal professionals to identify, reduce, and eliminate barriers within the system which may negatively impact cost and quality of services.'),
    (N'1182', N'31', N'5.3 In the spirit of collaboration, promotes the visibility of AOR leadership throughout the organization.'),
    (N'1182', N'32', N'5.4 Takes responsibility for providing a positive learning environment for students, interns, and residents working within their AOR, collaborating with academic programs, while ensuring patient safety.'),
    (N'1182', N'33', N'5.5 Takes responsibility for identifying areas for self-development and actively seeks opportunities and resources to meet developmental objectives.'),
    (N'1182', N'34', N'KEY INTERFACES'),
    (N'1182', N'35', N'The Manager interacts primarily with the following external interfaces:'),
    (N'1182', N'36', N'Patients'),
    (N'1182', N'37', N'Families'),
    (N'1182', N'38', N'The Manager interacts secondarily with the following external interfaces:'),
    (N'1182', N'39', N'Payers* scope dependent'),
    (N'1182', N'40', N'Vendors/Suppliers* scope dependent'),
    (N'1182', N'41', N'Educational and Regulatory Organizations'),
    (N'1182', N'42', N'Charitable Organizations'),
    (N'1182', N'43', N'General Public'),
    (N'1182', N'44', N'Non-GHS clinicians, hospitals, and facilities'),
    (N'1182', N'45', N'The Manager interacts primarily with the following internal interfaces:'),
    (N'1182', N'46', N'AOR staff'),
    (N'1182', N'47', N'Other Team and Functional Managers'),
    (N'1182', N'48', N'Directors'),
    (N'1182', N'49', N'Clinicians'),
    (N'1182', N'50', N'The Manager interacts secondarily with the following internal interfaces:'),
    (N'1182', N'51', N'Other Functional Directors and Managers'),
    (N'1182', N'52', N'Other System Staff'),
    (N'1184', N'1', N'Organizational Strategy and Implementation'),
    (N'1184', N'2', N'1.1 Collaborates with Division/Team leadership to understand external market financial, economic, and industry data, identifying market opportunities and threats.'),
    (N'1184', N'3', N'1.2 Provides leadership and actively contributes to the design and implementation of clinically and fiscally responsive program goals and objectives for their AOR.'),
    (N'1184', N'4', N'1.3 Formulates recommendations for AOR continuous improvement taking into account market demands, regulatory standards, and changes in clinical practice.'),
    (N'1184', N'5', N'1.4 Establishes clear performance standards for their AOR, and monitors established management systems to ensure that cost effectiveness and continuous quality improvement forms the basis for all activities.'),
    (N'1184', N'6', N'1.5 Collaborates with management to ensure that resources are prioritized and in place (i.e., staff, facilities, equipment, supplies, technology, data, and processes, etc.) and properly utilized to achieve AOR objectives through the most effective and efficient operations.'),
    (N'1184', N'7', N'1.6 Contributes to the development of and implementation of processes to collect relevant clinical and financial indicator data which serves as a reliable proxy for clinical effectiveness, cost, and quality.'),
    (N'1184', N'8', N'1.7 In conjunction with AOR leadership, designs and implements improvement of AOR key processes, leading to elimination of variability in cost and quality.'),
    (N'1184', N'9', N'Fiscal Management'),
    (N'1184', N'10', N'2.1 Manages AOR to meet fiscal targets, ensuring the delivery of cost-effective, quality services.'),
    (N'1184', N'11', N'2.2 Participates in financial forecasting and planning along with other members of the AOR management team.'),
    (N'1184', N'12', N'2.3 Develops and presents comprehensive analysis for financial and programmatic recommendations for AOR management.'),
    (N'1184', N'13', N'2.4 Communicates the rationale for financial decisions ensuring a high level of understanding among staff and clinicians.'),
    (N'1184', N'14', N'2.5 Evaluates AOR for potential cost-effective change and manages the implementation of approved changes.'),
    (N'1184', N'15', N'2.6 Ensures staff compliance, and monitors physician compliance, as appropriate, with financial decisions.'),
    (N'1184', N'16', N'Human Resources Management'),
    (N'1184', N'17', N'3.1 Provides vision and leadership to staff in a collaborative environment that offers job satisfaction, performance recognition, and stimulates innovative thinking to accomplish objectives.'),
    (N'1184', N'18', N'3.2 Ensures that AOR management, staff and clinicians understand their roles in accomplishing GHS, Team/Division, and AOR strategic objectives. Establishes expectations for high level of performance and holds individuals accountable for achieving them.'),
    (N'1184', N'19', N'3.3 In collaboration with other AOR leadership and the Human Resources Department, ensures the efficacy of systems/processes to recruit, retain, and develop a high-performance team that meets patient, regulatory, and fiscal requirements for their AOR.'),
    (N'1184', N'20', N'3.4 In conjunction with Team/Division leadership, ensures staff productivity by maximizing staffing efficiency and workflow patterns as well as monitoring and controlling turnover.'),
    (N'1184', N'21', N'3.5 Implements and actively supports the integration of change and conflict management.'),
    (N'1184', N'22', N'3.6 Creates a climate that ensures respect, teamwork, open communication, and professional recognition among a diverse workforce.'),
    (N'1184', N'23', N'Excellence in Service and Clinical Quality'),
    (N'1184', N'24', N'4.1 Ensures the implementation of service, quality and safety standards consistent with System policy for patient experience and internal and external customers in collaboration with AOR leadership.'),
    (N'1184', N'25', N'4.2 Identifies and analyzes trends across services in customer satisfaction and patient experience, clinical quality outcomes, patient safety and cost using data systematically to develop solutions and guide change in AOR practices.'),
    (N'1184', N'26', N'4.3 Models and ensures that AOR staff effectively uphold a customer service orientation to meet legitimate needs of patients and internal and external customers.'),
    (N'1184', N'27', N'4.4 Ensures that confidentiality of patient, staff, and appropriate management data is maintained, and delivers immediate and certain consequences when confidentiality is compromised.'),
    (N'1184', N'28', N'5.0 Organizational Leadership'),
    (N'1184', N'29', N'5.1 Promotes the organization to all constituencies by interpreting and communicating GHS’ mission and values, acting as a loyal, supportive, and informed spokesperson for AOR, Team/Division and the System.'),
    (N'1184', N'30', N'5.2 Collaborates with other internal professionals to identify, reduce, and eliminate barriers within the system which may negatively impact cost and quality of services.'),
    (N'1184', N'31', N'5.3 In the spirit of collaboration, promotes the visibility of AOR leadership throughout the organization.'),
    (N'1184', N'32', N'5.4 Takes responsibility for providing a positive learning environment for students, interns, and residents working within their AOR, collaborating with academic programs, while ensuring patient safety.'),
    (N'1184', N'33', N'5.5 Takes responsibility for identifying areas for self-development and actively seeks opportunities and resources to meet developmental objectives.'),
    (N'1184', N'34', N'KEY INTERFACES'),
    (N'1184', N'35', N'The Manager interacts primarily with the following external interfaces:'),
    (N'1184', N'36', N'Patients'),
    (N'1184', N'37', N'Families'),
    (N'1184', N'38', N'The Manager interacts secondarily with the following external interfaces:'),
    (N'1184', N'39', N'Payers* scope dependent'),
    (N'1184', N'40', N'Vendors/Suppliers* scope dependent'),
    (N'1184', N'41', N'Educational and Regulatory Organizations'),
    (N'1184', N'42', N'Charitable Organizations'),
    (N'1184', N'43', N'General Public'),
    (N'1184', N'44', N'Non-GHS clinicians, hospitals, and facilities'),
    (N'1184', N'45', N'The Manager interacts primarily with the following internal interfaces:'),
    (N'1184', N'46', N'AOR staff'),
    (N'1184', N'47', N'Other Team and Functional Managers'),
    (N'1184', N'48', N'Directors'),
    (N'1184', N'49', N'Clinicians'),
    (N'1184', N'50', N'The Manager interacts secondarily with the following internal interfaces:'),
    (N'1184', N'51', N'Other Functional Directors and Managers'),
    (N'1184', N'52', N'Other System Staff'),
    (N'145', N'1', N'Provides leadership to the HR Business Partner Team.'),
    (N'145', N'2', N'Works with Director in development and implementation of HR strategic plan.'),
    (N'145', N'3', N'Partners with leaders to align organizational and HR strategies.'),
    (N'145', N'4', N'Assists in conducting effective, thorough and objective investigations utilizing policies/practices and government regulations.'),
    (N'145', N'5', N'Works with leaders in decision making process for performance management and termination process.'),
    (N'145', N'6', N'May provide input and guidance in compensation process and practices.'),
    (N'145', N'7', N'Responsible for the development of HR documents as needed, with input from the HR Team.'),
    (N'145', N'8', N'Participates and leads in organizational design work.'),
    (N'145', N'9', N'Provides input to leadership development and succession planning.'),
    (N'145', N'10', N'Establishes and maintains a strong working relationship with leadership using various communication methods to provide excellent services and enhance the image of the HR Team.'),
    (N'145', N'11', N'Works with leaders as needed in providing guidance with employee issues/concerns.'),
    (N'145', N'12', N'Interprets legal regulations/laws and internal policies/practices concerning employee personnel actions providing input to leadership and employees, working with legal consultants as needed.'),
    (N'145', N'13', N'Leading the regular activities of the HR Business Partner team. (i.e., recruitment, training, audits, performance feedback and development plans) Core for all Leaders'),
    (N'145', N'14', N'Organizational Strategy and Implementation -- Recognizes market trends, judges the impact on their AOR, contributes to responsive strategic plans, develops AOR operational plans, articulates these plans, and ensures they are communicated to gain alignment and commitment of all AOR staff.'),
    (N'145', N'15', N'Fiscal Management -- Effectively uses established processes to ensure accountability for effective operations and resource management.'),
    (N'145', N'16', N'Human Resource Management -- Effectively uses established processes to: select, align, develop, motivate, manage, and retain a team of highly skilled employees.'),
    (N'145', N'17', N'Excellence in Service and Quality-- Achieves seamless delivery of quality patient care, safety, excellence in patient experience, and customer service.  Utilizes Continuous Quality Improvement principles and platform planning in decisions, improvements, and system design.'),
    (N'145', N'18', N'Organizational Leadership -- Provides leadership and accomplishes objectives by ensuring the integration of processes and initiatives while modeling collaboration.  Participates and supports in brand/service delivery teams as requested.'),
    (N'145', N'19', N'Maintains accountability for implementation of requirements of regulatory agencies'),
    (N'145', N'20', N'Serves as liaison to the community'),
    (N'145', N'21', N'Duties and responsibilities as defined by specific department (if applicable)'),
    (N'2381', N'1', (CAST(N'' AS NVARCHAR(MAX)) + N'Supports the HR initiatives to help improve the employee experience, including performing routine administrative tasks to execute human resource programs such as compensation, payroll, benefits, and leave; disciplinary matters; performance and talent management; recognition, and morale; and training and development.2. Develops and supports staff and leadership. Assists leadership in developing a culture consistent with the organization’s mission, vision, and values. 3. Maintains policies and procedures, employee records, and regulatory compliance with local, state and federal employment laws, benefit laws, and regulations.4. In partnership with GHS Recruitment staff, assists with recruitment, job descriptions, job postings, background and license checks, and pre-hire activities.  Provides new employee orientation, on-boarding, and training programs.5. Answers employee questions and addresses employee concerns with company; including recruitment, benefits, payroll, employee relations, employee safety, policies, wellness and health. 6. Participates in developing department goals, objectives, and systems. Assists with monitoring the performance evaluation program and revises as necessary. 7.  In partnership with GHS HR provides general employee relations, referring complex and/or sensitive employee relations concerns to GHS Employee and Labor Relations team or GHS Clinician Employee and Labor Relations team for provider concerns. 8. Recommends new approaches and procedures to co' + N'ntinually improve efficiency of the services performed. 9. Maintains human resource information system records and compiles reports from the database. 10. Adheres to regular and predictable attendance.11. Other duties as assigned.')),
    (N'9011', N'1', (CAST(N'' AS NVARCHAR(MAX)) + N'Plan, schedule, and implement the daily program of developmentally appropriate experiences for a classroom group of children, stimulating children’s cognitive, social/emotional, language and health and wellness development using different approaches to learning. Utilize a wide range of theory- and research-based approaches, strategies, and environments, including the integration of the Wisconsin Model Early Learning Standards, to set the stage for developmentally appropriate practices within the classroom.2. Maintain a physical environment conducive to children''s growth and development and arrange the classroom to promote optimal program functioning in accordance with appropriate environment rating scales.3. Promote positive self-esteem of children through positive guidance, body language and tone of voice.4. Create and implement developmentally appropriate lesson plans using resources, assessments, and goals of individual children, focusing on the development of individual strengths.5. Facilitate culturally appropriate and inclusive programs and activities. Utilize family goals, traditions, and cultural considerations in planning environments and programming to enrich children’s health, relationships, and experiences.6. Maintain regulatory compliance with WI DCF Licensing Rules. Demonstrate best practices in childcare7. Maintain individual child portfolios, demonstrating developmentally appropriate goal-setting, observations, and achievements.8. Communicate effectively with ' + N'children and adults. Express ideas, thoughts, and observations appropriately in writing and verbally.9. Develop meaningful and responsive relationships with children and families, focusing on a family-centered environment that encourages family involvement in a child’s development and learning.10. Schedule and facilitate parent conferences to discuss children’s development; collaborate with families to devise learning and development strategies as appropriate.11. Observe and evaluate children’s cognition and general knowledge, learning approaches, social and emotional development, language development and communication, and physical health. Analyze, interpret, and communicate assessment results accurately and effectively, with the goal of obtaining valid, useful quantitative and qualitative information.12. Ensure the safety and security of the children at all times. Follow regulations and professional standards as they apply to health, safety, physical activity, and nutrition.13. Follow hospital and departmental policies and procedures in compliance with federal, state, and local regulations.14. Direct the work of co-teachers, student teachers, and volunteers. Provide oversight to student teachers, working collaboratively with university or college staff to ensure a positive and rewarding student placement.15. Certificate from the Registry, the Wisconsin early childhood professional recognition system, within 3 months after assuming the position, as evidence of meeting the ed' + N'ucation and experience qualifications.16. For those working in a teacher capacity or with children under the age of 2, additional coursework may be required, which will be directed by the Child Care Center Manager. If required, the Manager will discuss timelines and required coursework with the child care teacher. These materials will then be submitted in a timely manner to the state registry.17. Complete required continuing education on an annual basis.18. Adheres to regular and predictable attendance.19. Perform other job-related responsibilities as requested.')),
    (N'2365', N'1', N'Works with Gundersen Health System employees and family members to assess, refer and provide short-term counseling in a timely and cost-effective manner.2. Works with employees and family members of businesses holding EAP contracts with Gundersen Health System to assess, refer and provide short-term counseling in a timely and cost-effective manner.3. Works with human resource management and other groups within Gundersen Health System(Human Resource Development as appropriate) to design, develop, and implement management and employee training that addresses organizational and employee issues. Develops utilization strategies that promote EAP.4. Works with new and existing businesses to design, develop, and implement employee training that addresses organizational and employee issues. Provides organizational assessment, conducts diagnostic evaluation, and develops utilization strategies that promote EAP within the contract company.5. Works with Gundersen Health System and outside contracts to provide group facilitation services (i.e. CISM debriefing, Grief Group work, etc.), when deemed appropriate and based upon specific need, in order to help impacted employees return to normal levels of functioning.6. Works with contract companies complying with DOT drug and alcohol testing programs to provide Substance Abuse Professional (SAP) services in order to assure company compliance with DOT regulations.7. Adheres to regular and predictable attendance.'),
    (N'115', N'1', (CAST(N'' AS NVARCHAR(MAX)) + N'GENERALUses various computer programs to prepare, maintain, and update documentsGreets and assists customersManages special projects, as neededAnswers various forms of communication responding to requests for information or referring inquiries appropriately.Provides input to updating human resource documents, as needed.RECRUITMENT/EMPLOYMENTEstablishes the recruiting and hiring practice and procedure to recruit and hire a superior workforceCoordinates recruitment process working with leaders to determine open position qualifications researching and recommending sources for active recruiting; screening applicants utilizing leader input; interviews/coordinates interview process and in collaboration with leader, makes job offer beginning employment processReviews requisition for open position for accuracy, contacting leader if neededInforms job applicants of details such as duties and responsibilities, compensation, benefits, schedules, working conditions, and/or promotion opportunitiesCoordinates assessment process, sending invite to applicant, scoring, and sending to leaderAssists leader with sign-on bonus for new employees, if applicableCloses out open position by contacting appropriate applicants and documenting interview notes in the applicant tracking systemReviews status changes, making appropriate changes as neededCOMMUNICATIONEstablishes and maintains strong working relationship with HRM staff utilizing individual skills to establish and maintain a high performance team' + N'Establishes and maintains a strong working relationship with Leadership using various communication methods to provide excellent services and enhance the image of the HRM teamProvides positive working relationships with all internal and external customers to ensure Bellin is perceived in a positive mannerEMPLOYEE RELATIONSWorks with leader in decision-making process during disciplinary and termination process assisting in conducting effective, thorough, and objective investigation utilizing Bellin policies/practices and government regulationsWorks with employee who has brought forth a complaint relating to job, environment, harassment, etc., ensuring an effective, thorough, and objective investigation is conducted,utilizing Bellin policies/practices and government regulationsWorks with leaders as needed in providing guidance with department employee concernsAdvises HRM Director and/or Team Leader of progressive discipline steps with employees, as neededInvolves HRM Director and/or Team Leader of all decision involving termination of employee, working with legal consultants as neededIs an expert in internal policies, practices, and procedures related to employment with ability to act as consultant to leaders and HRM staffIs an expert in the knowledge of HRM employment-related legal regulations (EEO, ADA, etc.) pertaining to day-to-day operations reducing risk and ensuring complianceIs an expert in legal regulations/laws, and internal policies/practices concerning employee pers' + N'onnel actions, providing input to Leadership, HRM staff, and employees; working with legal consultants as neededResponsible for process in creating and maintaining employee files and HRM filing system, prepares and/or maintains employment records related to events, such as hiring, termination, leaves, transfers, promotions, etc.Responsible for the development of new employee orientation program; and annual mandatories with input from HRM staffPromotes health care careersWorks with leaders in development or revision of job descriptionsIs a member of the HRM team providing information to new employees at time of orientationParticipates in and utilizes compensation surveys analyzing results for possible specific position application and determines impact on current staff and organizationParticipates in the annual increase processIs an expert in understanding compensation philosophy/practices in applying new employee wage and/or adjustments to current employees with ability to explain to leaders, employees, and applicantsWorks with HRM Director and Team Leader in development of HRM strategic planPartners with leaders to align organizational and human resource strategiesProvides leadership to HRM staffResponsible for the development of Human Resource documents as needed with input from HRM staffProvides input to leadership development and succession management processTakes responsibility, in partnership with Leadership, for development, implementation, distribution, and administra' + N'tion of policies and procedures, making appropriate changes, as neededResponsible for the development of human resource documents, with input from HRM staffProvides age-appropriate care/service as applicable to roleAssures reliable, predictable outcomes and no needless waitsUses Information Systems to their full capabilityDuties as defined by specific department (if applicable)Attends regularly-scheduled and assigned shifts')),
    (N'1718', N'1', N'Provides consultative guidance and coaching to leaders and employees on human resources-related matters, ensuring alignment with corporate policies, goals, and objectives2. Partners with business unit leaders to align Human Resources practices with business strategy and identify potential barriers to goal attainment.3. Handles complex issues and problems and refers only the most complex issues to higher-level staff.4. Possesses comprehensive knowledge of subject matter.5. Provides counsel and support to leaders and/or employees in the administration of Human Resources policies and procedures.6. May provide resolution of employee relations and performance issues.7. Partners with business unit leaders in the process of performance management, employee engagement survey interpretation and action planning, patient satisfaction strategies, and training and development needs in order to develop a culture that supports achievement of objectives.8. Uses knowledge of Human Resources, legal, and regulatory requirements in conjunction with market best practice to ensure business unit compliance and competitiveness.9. Collects and analyzes HR data and develops recommendations and action plans to address issues.10. Supports the implementation of HR programs, communications, and initiatives.11. Adheres to regular and predictable attendance.1. Performs other duties as assigned.'),
    (N'2256', N'1', N'Major Responsibilities'),
    (N'2256', N'2', N'Research changes in laws and regulations.  Analyze the impact on the organization.  Communicate findings to stakeholders.'),
    (N'2256', N'3', N'Works with key stakeholders across the HR teams to communicate requirements associated with compliance programs.'),
    (N'2256', N'4', N'Responsible for drafting policy, process and procedure to improve on the compliance position of the organization.'),
    (N'2256', N'5', N'Monitor and ensure most recent and correct policies and procedures are available.'),
    (N'2256', N'6', N'Responsible for preparing and delivering compliance-related training and communications to employees.'),
    (N'2256', N'7', N'Develop and implement improvement plans.  Partner with leaders and teams on how to improve continuously.'),
    (N'2256', N'8', N'Identify potential areas of compliance vulnerability and risk.  Develop action plans for mitigation.'),
    (N'2256', N'9', N'Coordinates and conducts timely process to ensure staff maintains current job requirements to include license (professional/technical), registration and certification as appropriate.'),
    (N'2256', N'10', N'Develop audit parameters and conduct comprehensive audits to ensure compliance with applicable state and federal HR regulations.  Complete organization wide internal and external audits, including providing consulting services, conducting and/or overseeing of audits for the enterprise, for the purpose of monitoring and detecting any misconduct or non-compliance.'),
    (N'2256', N'11', N'Analyzing data and reporting on metrics for compliance planning.'),
    (N'2256', N'12', N'Adheres to regular and predictable attendance.'),
    (N'2256', N'13', N'Performs other duties as assigned.'),
    (N'2256', N'14', N'OSHA Category:'),
    (N'2256', N'15', N'Category III - No employees in this job title have a reasonably anticipated risk of occupational exposure to blood and/or other potentially infectious materials.'),
    (N'2380', N'1', N'Collaborates with human resource leaders to plan and implement a wide range of programs and processes including those related areas such as core HR systems such as job descriptions and performance reviews, regulatory issues, employee engagement, reward and recognition, education and learning, and a wide range of other programs and processes.2. Supports human resource leaders by collaborating to move conceptual ideas to implementation plans. Collaborates with other human resources colleagues to implement the plans through to final completion.3. Contributes to creative problem solving to create efficiencies in how high quality can be established and maintained.4. Collaborates with human resource leaders and communication development resources to create effective approaches for communicating with all staff on programs related to work that is handled in the program consultant role.5. Uses project management skills to implement projects and programs that are at an intermediate level of complication.6. May consult with managers on issues specific to a learning or human resource related project or process.7. Maintains a consistent, organized and deliberate approach to implementation of projects and processes developing and maintaining high quality standards in all aspects of work particularly in follow up and maintenance of programs.8. Adheres to regular and predictable attendance.9. Performs other duties as assigned.'),
    (N'1621', N'1', N'Work with clinician leadership to determine key organizational performance metrics, benchmarks, and targets.2. Act as an organizational change agent by identifying and communicating the need for improvements and design aggressive approaches for improvement to clinician leadership.3. Serve as a consulting resource to the Human Resources leadership to plan and implement efforts to change organizational culture or management style to improve employee satisfaction/engagement.4. Serve as a consulting resource to the VP, Human Resources, Chief Nursing Officer, and the Director of Service Excellence to plan and implement efforts to improve the experience of the patient. This involves planning the direction of patient satisfaction and supporting surveys, and making presentations to engage management, medical, and support staff in this work.5. Effectively communicate the results of research to both clinical and administrative leadership using strong skills in research methodology, statistics, and presentation.6. Facilitate and lead performance improvement teams.7. Provide guidance in leadership practices, process improvement methodologies and performance.8. Serve as a consulting resource to any of the Clinician leaders for other strategic projects in the organization.9. Adheres to regular and predictable attendance.10. Perform other job-related duties as assigned.'),
    (N'1717', N'1', N'Partners with business unit leaders to develop and deliver strategic HR solutions to achieve business unit goals.2. Partners with business unit leaders to align HR practices with business strategy and identify potential barriers to goal attainment.3. Provides counsel and support to leaders and/or employees in the administration of HR policies and procedures.4. May provide resolution of employee relations and performance issues.5. Partners with business unit leaders in the process of performance management, associate engagement survey interpretation and action planning, patient satisfaction strategies and training and development needs in order to develop a culture that supports achievement of objectives.6. Uses knowledge of Human Resources, legal and regulatory requirements in conjunction with market best practice to ensure business unit compliance and competitiveness.7. Collects and analyzes HR data and develops recommendations and action plans to address issues.8. Supports the implementation of HR programs, communications and initiatives.9. A thought-leader in HR administration.10. Adheres to regular and predictable attendance.11. Performs other duties as assigned.'),
    (N'9050', N'1', N'Follow State Licensing rules and regulations regarding food preparation and serving to children2. Set-up food insuring appropriate portion sizes of food to children3. Ensure all areas are clean and organized before, during, and after snacks and meals4. Serve, or assist in serving 5. Store, wrap and properly label any leftover food6. Work cooperatively with staff members7. Participate in training8. May assist in ordering food and preparing meal plans9. Adheres to regular and predictable attendance10. Other duties as assigned'),
    (N'5171', N'1', N'Provides support to the Human Resources Department in multiple HR disciplines by coordinating multiple projects including assisting in project development, project implementation and project maintenance.2. Performs customer service functions by answering employee requests and questions.3. Assists with the coordination of various leadership development programs including large event planning including working closely with vendors, coordinating media support and equipment, conducting on-line surveys to measure success, managing logistics for the day of the event.4. Supports Human Resources staff with meeting scheduling, planning and other administrative duties.5. Supports organization-wide systems such as meeting room management and other data management.6. Adheres to regular and predictable attendance.7. Performs other job-related responsibilities as requested.'),
    (N'5202', N'1', (CAST(N'' AS NVARCHAR(MAX)) + N'Ensures that all services offered meet or exceed internal/external quality assurance guidelines and ensures compliance with regulatory standards (Wisconsin Registry, child care licensing, YoungStar). Works with manager and supervisor on areas that do not exceed and areas of non-compliance.2. Develops and disseminates resources and best practices for the process of implementing quality improvement efforts. Promotes continuous quality improvement efforts for the center, specifically related to classroom operations.3. Observes teachers in the classroom and works with the manager and supervisor to identify additional professional development needs and provide feedback related to the classroom environment, transitions, routines, and program structure.4. Reviews weekly lesson plans and child portfolios to ensure accuracy, compliance, and developmentally appropriate practices. Provides technical assistance when necessary.5. Provides support to staff with implementation of curriculum, individualized plans, and ongoing assessments of the children.6. Assists the manager and supervisor with orientation of new teachers and serves as a mentor to new teachers during their first year of employment. Provides support to staff in building skills and competence.7. Assists the manager and supervisor with the planning of monthly staff meetings and, specifically, facilitates training and education at staff meetings as needed.8. Collaborates with the manager and supervisor to develop mechanisms to ' + N'ensure communication and exchange of information between leadership, families, staff and volunteers.9. Seeks out any new programs or training opportunities that will enhance the education of staff and/or children.10. Maintains the continuing education binder for all staff, ensuring all staff members are meeting educational requirements. Notifies the manager and supervisor when staff members have lapsed in continuing education.11. Pursues relevant educational opportunities to maintain or enhance professional knowledge and meet department needs.12. Adheres to regular and predictable attendance.13. Performs other job-related responsibilities as requested.')),
    (N'5072', N'1', (CAST(N'' AS NVARCHAR(MAX)) + N'Uses advanced functions of a variety of computer systems and applications to support the work of the management and staff of several departments or a division. Functions may include maintaining data or databases; running reports; designing/creating spreadsheets containing complex formulas and advanced formatting; writing or designing correspondence, documents, or communication; creating a mail merge; designing or maintaining a newsletter; inserting graphics, tables, or spreadsheets into newsletters and other word documents; or developing macros and templates.2. Independently researches, designs, formats, and prepares advanced reports, letter, correspondence, or documents. Creates, formats, and maintains spreadsheets to support the division''s operations. Reviews and updates documents to keep information current and in proper format and grammar.3. Providing customer service to division and/or internal/external customers. Work typically involves advanced problem solving, independent thinking and judgment, coordinating complex services and addressing competing needs of several departments. May coordinate work of others within department or provide follow-up to staff within the organization to meet divisional goals.4. Performs high volume calendar management for division, coordinating schedules and maintaining a number of calendars within the division. Schedules appointments, meetings, and travel arrangements for management and staff of the division.5. Coordinates divisional proje' + N'cts, educational sessions and event planning as determined by management of the division.6. Serves internal/external customers with complex requests by telephone, email, and in person.7. Leads or manages workload, project follow-up, creates timelines, and adheres to deadline to complete divisional assignments or project work, which is often confidential, sensitive, or critical to achieving department or divisional outcomes.8. Views, documents, or prints from the patients electronic health record to assist with coordination of patient care.9. Adheres to regular and predictable attendance.10. Performs other job-related duties as assigned.')),
    (N'1559', N'1', N'Transformational LeadershipAccountable to the organization''s workforce processes, mature the HR function, provide customer service, and create business value – by driving operational excellence and strategic impact. This includes inspiring employees to strive beyond required expectations and to work towards a shared vision.'),
    (N'1559', N'2', N'HR Service Delivery CenterAccountable for developing and driving high-quality HR services to employees, managers, and stakeholders while driving efficiency and continuous improvement in HR operations. This includes delivering relevant, timely, and active service across end-to-end processes in various self-service, phone, and chat channels.'),
    (N'1559', N'3', N'HR TechnologyAccountable for aligning HR technology strategies and operations to support the organization''s top business priorities. This includes building and deploying digital solutions with solid end-user adoption—creation, and evaluation of business cases with a strong return on investment.Active participation in external forums to influence product roadmaps and benchmarks ensuring internal relevancy is an expectation.'),
    (N'1559', N'4', N'HR AnalyticsAccountable for establishing and driving our workforce analytics strategy, providing valuable and actionable data-driven insights to inform our HR initiatives. This includes collaborating with cross-functional teams to ensure relevant information is available, there is high data quality, and leaders can make timely decisions.'),
    (N'1559', N'5', N'HR Process ManagementAccountable for establishing clearly defined, well-documented HR processes and policies maintained and embedded in service delivery operating procedures. This includes:• Promptly addressing any process concerns.• Ensuring changes are effectively communicated.• Ensuring service delivery remains consistent and relevant.'),
    (N'1559', N'6', N'Team ManagementExpectations are to build a high-performing team by developing, attracting, and engaging existing and new team members with a commitment to employee experience and service delivery. Teams have a culture of inclusivity and respect while remaining committed to innovation and change.Cross-Functional Collaboration'),
    (N'1559', N'7', N'Success will require strong working relationships with various partners across support functions and regional leaders. This includes but is not limited to HR peers, Information Technology & Digital Solutions (ITDS), Finance, Bellin and Gundersen Operations & Clinical Leaders, Corporate Communications, and Legal.');

INSERT INTO #SeedAiDuties (job_code, sort_order, function_text) VALUES
    (N'1863', N'1', N'Serve as the strategic HR advisor to the President and executive leadership, providing counsel on organizational priorities, talent strategy, succession planning, and workforce initiatives.'),
    (N'1863', N'2', N'Lead enterprise-wide employee relations programs to ensure consistent, compliant, and equitable resolution of workplace issues across all entities.'),
    (N'1863', N'3', N'Direct labor relations strategy, overseeing collective bargaining, union engagement, and proactive management of labor risks.'),
    (N'1863', N'4', N'Partner with senior leaders to assess organizational needs and design data-driven solutions that strengthen performance, engagement, and workplace culture.'),
    (N'1863', N'5', N'Develop and implement HR strategies that advance organizational growth, transformation, and operational excellence.'),
    (N'1863', N'6', N'Collaborate with HR functional leaders in Total Rewards, Talent Acquisition, and HR Operations to create integrated and cohesive programs.'),
    (N'1863', N'7', N'Drive enterprise-level change management efforts that support effective communication, adoption, and alignment during strategic initiatives.'),
    (N'1863', N'8', N'Ensure compliance with all employment laws, regulations, and ethical standards through proactive risk management and policy oversight.'),
    (N'1863', N'9', N'Champion organizational culture by promoting the mission, vision, and values throughout the workforce.'),
    (N'1863', N'10', N'Adheres to regular and predictable attendance.'),
    (N'1863', N'11', N'Other duties as assigned.'),
    (N'73', N'1', N'Lead the Human Resources Business Partner and Employee Relations team by providing strategic direction, guidance, and support to drive performance and organizational results.'),
    (N'73', N'2', N'Partner with senior leadership to design and implement workforce strategies that align with the organization’s mission, vision, and goals.'),
    (N'73', N'3', N'Mentor, coach, and develop team members to strengthen professional growth and ensure capabilities align with organizational needs.'),
    (N'73', N'4', N'Drive employee engagement and retention initiatives that foster a culture of belonging, collaboration, and empowerment.'),
    (N'73', N'5', N'Develop, communicate, and implement HR policies and processes ensuring consistency, equity, and compliance across all departments and levels.'),
    (N'73', N'6', N'Provide consultative support to leaders on strategic planning, organizational alignment, and people-related decisions rooted in data and best practices.'),
    (N'73', N'7', N'Oversee workforce planning including forecasting, recruitment, onboarding, performance management, and succession planning to meet current and future organizational needs.'),
    (N'73', N'8', N'Manage employee relations matters, leading investigations and resolving escalated issues while mitigating legal risks through proactive training and education.'),
    (N'73', N'9', N'Maintain current knowledge of employment laws and regulations, advising leaders to ensure HR programs and practices remain compliant and effective.'),
    (N'73', N'10', N'Analyze HR data and metrics to assess organizational performance, identify gaps, and propose strategic solutions that support business goals.'),
    (N'73', N'11', N'Utilize sound fiscal management practices to responsibly allocate resources and ensure accountability for effective operations.'),
    (N'73', N'12', N'Adheres to regular and predictable attendance.'),
    (N'73', N'13', N'Other duties as assigned.'),
    (N'1186', N'1', N'Collaborates with leadership to analyze external market and industry data to identify opportunities and challenges influencing program goals.'),
    (N'1186', N'2', N'Designs, implements, and evaluates clinically and fiscally responsive programs that align with strategic objectives and regulatory standards.'),
    (N'1186', N'3', N'Develops and monitors performance standards to ensure cost-effectiveness, quality improvement, and achievement of operational goals.'),
    (N'1186', N'4', N'Allocates and manages resources including staff, facilities, equipment, and supplies to maximize efficiency and support program objectives.'),
    (N'1186', N'5', N'Leads financial forecasting, budgeting, and analysis to drive informed decisions that meet fiscal targets and improve cost-effectiveness.'),
    (N'1186', N'6', N'Directs recruitment, retention, and development of high-performing staff, fostering collaboration, accountability, and continuous professional growth.'),
    (N'1186', N'7', N'Enhances workflow and productivity by optimizing staffing patterns and managing organizational changes and conflicts constructively.'),
    (N'1186', N'8', N'Implements and monitors service, quality, and safety standards to improve patient experience, outcomes, and organizational performance.'),
    (N'1186', N'9', N'Analyzes service and clinical data to identify trends and guide evidence-based improvements in cost, quality, and patient satisfaction.'),
    (N'1186', N'10', N'Represents the organization with integrity by communicating mission and values, promoting collaboration, and strengthening internal and external relationships.'),
    (N'1186', N'11', N'Supports educational partnerships by providing a positive learning environment for students and interns while maintaining patient safety.'),
    (N'1186', N'12', N'Adheres to regular and predictable attendance.'),
    (N'1186', N'13', N'Other duties as assigned.'),
    (N'1182', N'1', N'Collaborate with leadership to analyze market, financial, and industry data to identify opportunities and guide strategic program development for assigned areas of responsibility.'),
    (N'1182', N'2', N'Design, implement, and monitor performance standards and management systems that drive cost effectiveness, quality improvement, and operational efficiency.'),
    (N'1182', N'3', N'Develop and execute processes to collect and analyze financial and clinical data to inform decisions on program effectiveness, cost, and quality.'),
    (N'1182', N'4', N'Manage fiscal planning and forecasting, develop financial analyses, and implement cost‑effective strategies that support departmental goals and organizational objectives.'),
    (N'1182', N'5', N'Lead and develop high‑performing staff through effective recruitment, retention, coaching, and performance management aligned with organizational and regulatory requirements.'),
    (N'1182', N'6', N'Partner with leaders to maximize staff productivity, support workflow improvements, and apply change and conflict management strategies within a collaborative environment.'),
    (N'1182', N'7', N'Uphold and model service, safety, and clinical quality standards while analyzing data on patient experience and satisfaction to guide improvements and best practices.'),
    (N'1182', N'8', N'Protect confidentiality of patient, staff, and organizational information and take prompt action when breaches occur.'),
    (N'1182', N'9', N'Represent the organization’s mission and values to internal and external partners, promoting positive relationships and organizational visibility.'),
    (N'1182', N'10', N'Collaborate across departments to eliminate operational barriers, enhance quality, and create an integrated system of patient‑centered care.'),
    (N'1182', N'11', N'Support educational partnerships by fostering a safe and effective learning environment for students, interns, and residents.'),
    (N'1182', N'12', N'Pursue ongoing professional growth by identifying personal development needs and seeking relevant learning opportunities.'),
    (N'1182', N'13', N'Adheres to regular and predictable attendance.'),
    (N'1182', N'14', N'Other duties as assigned.'),
    (N'1184', N'1', N'Collaborates with division and team leadership to analyze market, financial, and industry data and develop responsive program goals and strategies aligned with organizational priorities.'),
    (N'1184', N'2', N'Leads the design, implementation, and continuous improvement of programs that meet market demands, regulatory standards, and clinical practice changes.'),
    (N'1184', N'3', N'Establishes and monitors management systems and performance standards to ensure operational efficiency, cost-effectiveness, and continuous quality improvement.'),
    (N'1184', N'4', N'Oversees financial forecasting, planning, and performance to achieve fiscal targets and deliver cost-effective, high-quality services.'),
    (N'1184', N'5', N'Develops, analyzes, and presents financial and programmatic recommendations to support informed decision-making and effective resource utilization.'),
    (N'1184', N'6', N'Provides leadership and direction to staff by fostering collaboration, accountability, and innovation in alignment with organizational objectives.'),
    (N'1184', N'7', N'Partners with Human Resources to recruit, retain, and develop a high-performing team that meets clinical, regulatory, and fiscal requirements.'),
    (N'1184', N'8', N'Promotes staff productivity and engagement by optimizing workflow patterns, controlling turnover, and supporting change and conflict management.'),
    (N'1184', N'9', N'Implements and monitors service, quality, and safety standards to enhance patient experience and clinical outcomes while ensuring confidentiality and data integrity.'),
    (N'1184', N'10', N'Collaborates across departments to identify barriers, streamline processes, and improve cost and quality of services within the system.'),
    (N'1184', N'11', N'Represents the organization’s mission and values as a visible, informed spokesperson while fostering partnerships with internal and external stakeholders.'),
    (N'1184', N'12', N'Adheres to regular and predictable attendance.'),
    (N'1184', N'13', N'Other duties as assigned.'),
    (N'145', N'1', N'Lead and develop the HR Business Partner team to deliver strategic and operational human resource services across the organization.'),
    (N'145', N'2', N'Collaborate with the HR Director to design, implement, and execute the HR strategic plan in alignment with organizational goals.'),
    (N'145', N'3', N'Partner with organizational leaders to align HR initiatives with business objectives and drive effective organizational design and workforce planning.'),
    (N'145', N'4', N'Conduct thorough, objective investigations and provide guidance on employee relations matters, performance management, and termination decisions in compliance with policies and legal standards.'),
    (N'145', N'5', N'Provide input and consultation on compensation strategies, leadership development, and succession planning to support talent growth and retention.'),
    (N'145', N'6', N'Develop, review, and update HR documents, policies, and procedures in collaboration with the HR team to ensure consistency and compliance.'),
    (N'145', N'7', N'Serve as a trusted advisor to leaders by interpreting employment laws, regulations, and internal policies and coordinating with legal counsel when required.'),
    (N'145', N'8', N'Oversee core HR functions including recruitment, training, audits, and performance management to promote employee engagement and organizational effectiveness.'),
    (N'145', N'9', N'Manage fiscal and operational responsibilities within the HR function to ensure effective resource utilization and accountability.'),
    (N'145', N'10', N'Drive a culture of service excellence, continuous improvement, and quality outcomes that enhance employee and patient experiences.'),
    (N'145', N'11', N'Represent the organization as a liaison within the community and ensure compliance with relevant regulatory and accreditation requirements.'),
    (N'145', N'12', N'Adheres to regular and predictable attendance.'),
    (N'145', N'13', N'Other duties as assigned.'),
    (N'2381', N'1', N'Support human resources initiatives by performing administrative tasks related to compensation, benefits, leave, performance management, employee recognition, morale, and training and development.'),
    (N'2381', N'2', N'Partner with leadership to foster a workplace culture aligned with the organization’s mission, vision, and values while supporting staff development and engagement.'),
    (N'2381', N'3', N'Maintain accurate and compliant employee records, policies, and procedures in accordance with local, state, and federal employment laws and regulations.'),
    (N'2381', N'4', N'Collaborate with recruitment teams to assist with job postings, pre-hire activities, background and license checks, onboarding, and new employee orientation.'),
    (N'2381', N'5', N'Respond to employee inquiries and address concerns related to recruitment, benefits, payroll, employee relations, safety, and wellness programs.'),
    (N'2381', N'6', N'Contribute to developing department goals, objectives, and systems, and assist in administering and evaluating performance management programs.'),
    (N'2381', N'7', N'Partner with HR colleagues to support employee relations and refer complex or sensitive cases to the appropriate Employee and Labor Relations teams.'),
    (N'2381', N'8', N'Recommend and implement process improvements to enhance HR program effectiveness and service delivery.'),
    (N'2381', N'9', N'Manage and update human resource information system data, generating and analyzing reports to support organizational needs.'),
    (N'2381', N'10', N'Collaborate with leaders and employees to support a positive work environment and continuous improvement in HR practices.'),
    (N'2381', N'11', N'Participate in employee engagement, recognition, and retention initiatives to strengthen workforce commitment and satisfaction.'),
    (N'2381', N'12', N'Adheres to regular and predictable attendance.'),
    (N'2381', N'13', N'Other duties as assigned.'),
    (N'9011', N'1', N'Plan, schedule, and implement developmentally appropriate experiences that foster children’s cognitive, social, emotional, language, and physical development using varied research-based approaches aligned with the Wisconsin Model Early Learning Standards.'),
    (N'9011', N'2', N'Create and maintain a physical classroom environment that supports children’s growth, learning, and well-being while adhering to quality and environment rating standards.'),
    (N'9011', N'3', N'Design and deliver individualized lesson plans based on assessments and children’s goals, promoting positive self-esteem through supportive guidance, language, and interactions.'),
    (N'9011', N'4', N'Facilitate inclusive, culturally relevant learning experiences that incorporate family traditions, values, and goals to enrich each child’s development and health.'),
    (N'9011', N'5', N'Observe, assess, and document children’s developmental progress across all domains and use assessment results to inform planning, communication, and goal-setting.'),
    (N'9011', N'6', N'Develop and sustain collaborative and trusting relationships with children and families to encourage participation and strengthen the family’s role in each child’s learning journey.'),
    (N'9011', N'7', N'Communicate effectively and professionally with children, families, and colleagues through clear verbal and written communication.'),
    (N'9011', N'8', N'Schedule and lead parent conferences to discuss developmental progress and collaborate on strategies to support learning and growth at home and in the classroom.'),
    (N'9011', N'9', N'Direct and support co-teachers, student teachers, and volunteers, providing mentorship and coordination to ensure consistency and quality in classroom practices.'),
    (N'9011', N'10', N'Follow all licensing and regulatory standards, including those related to health, safety, supervision, and nutritional practices, maintaining full compliance with institutional and governmental requirements.'),
    (N'9011', N'11', N'Complete and maintain all required professional certifications, coursework, and continuing education within designated timelines to sustain eligibility and competency.'),
    (N'9011', N'12', N'Adheres to regular and predictable attendance.'),
    (N'9011', N'13', N'Other duties as assigned.'),
    (N'2365', N'1', N'Assess, counsel, and refer Gundersen Health System employees and their family members for short-term support in a timely and cost-effective manner.'),
    (N'2365', N'2', N'Assess, counsel, and refer employees and family members of contracted businesses for short-term assistance while promoting cost-effective interventions.'),
    (N'2365', N'3', N'Design, develop, and implement training programs for management and employees that address organizational and workforce issues and promote EAP utilization.'),
    (N'2365', N'4', N'Collaborate with contract companies to deliver organizational assessments, diagnostic evaluations, and customized employee training that enhance performance and engagement.'),
    (N'2365', N'5', N'Facilitate group intervention services, including crisis debriefings and grief support, to help affected employees restore normal levels of functioning.'),
    (N'2365', N'6', N'Provide professional services for substance abuse cases within DOT-regulated programs to ensure company compliance with federal requirements.'),
    (N'2365', N'7', N'Adheres to regular and predictable attendance.'),
    (N'2365', N'8', N'Other duties as assigned.'),
    (N'115', N'1', N'Partner with organizational leaders to align human resource strategies with business goals and drive workforce planning and performance improvement.'),
    (N'115', N'2', N'Coordinate full-cycle recruitment by developing hiring practices, sourcing candidates, screening applicants, facilitating interviews, and managing job offers.'),
    (N'115', N'3', N'Advise leadership on employee relations matters, including performance management, disciplinary issues, and terminations, ensuring compliance with internal policies and employment regulations.'),
    (N'115', N'4', N'Conduct objective investigations into employee complaints or workplace issues, applying organizational policy and legal standards to ensure fair resolution.'),
    (N'115', N'5', N'Develop, implement, and maintain HR policies, procedures, and documents, collaborating with leaders to ensure consistency and regulatory compliance across departments.'),
    (N'115', N'6', N'Manage employee records and the HR filing system, maintaining accurate documentation for employment actions such as hiring, transfers, promotions, and separations.'),
    (N'115', N'7', N'Lead orientation and onboarding programs and coordinate annual mandatory training to support employee development and organizational engagement.'),
    (N'115', N'8', N'Analyze compensation surveys and apply findings to recommend equitable pay practices, wage adjustments, and strategic compensation decisions.'),
    (N'115', N'9', N'Provide leadership and consultation to HR staff, fostering teamwork, developing capabilities, and promoting a high-performance HR environment.'),
    (N'115', N'10', N'Establish and maintain strong communication and working relationships with internal and external stakeholders to strengthen HR’s service reputation and organizational effectiveness.'),
    (N'115', N'11', N'Support leadership development and succession planning initiatives by contributing HR expertise to identify and prepare future organizational leaders.'),
    (N'115', N'12', N'Adheres to regular and predictable attendance.'),
    (N'115', N'13', N'Other duties as assigned.'),
    (N'1718', N'1', N'Partner with business unit leaders to align human resources strategies with organizational goals and identify barriers to achieving objectives.'),
    (N'1718', N'2', N'Provide consultative guidance and coaching to leaders and employees on human resources-related issues to promote effective decision-making and compliance.'),
    (N'1718', N'3', N'Advise leaders and employees on the interpretation and administration of human resources policies and procedures.'),
    (N'1718', N'4', N'Resolve employee relations and performance issues by applying sound judgment and established policies.'),
    (N'1718', N'5', N'Lead performance management processes and support action planning based on engagement survey results to reinforce a culture of accountability and growth.'),
    (N'1718', N'6', N'Collaborate with leaders to identify training and development needs that enhance employee skills and organizational effectiveness.'),
    (N'1718', N'7', N'Apply knowledge of legal, regulatory, and market best practices to ensure compliance and competitiveness in all human resources activities.'),
    (N'1718', N'8', N'Collect, analyze, and interpret human resources data to develop recommendations and implement action plans addressing workforce trends and issues.'),
    (N'1718', N'9', N'Support the execution of human resources programs, initiatives, and communications that drive organizational effectiveness and employee engagement.'),
    (N'1718', N'10', N'Manage moderately to highly complex human resources issues, referring only the most complex matters to senior-level staff.'),
    (N'1718', N'11', N'Demonstrate comprehensive knowledge of human resources principles and practices to guide decisions and recommendations.'),
    (N'1718', N'12', N'Adheres to regular and predictable attendance.'),
    (N'1718', N'13', N'Other duties as assigned.'),
    (N'2256', N'1', N'Research and analyze changes in federal and state employment laws and regulations to determine organizational impact and communicate findings to stakeholders.'),
    (N'2256', N'2', N'Collaborate with HR teams and key stakeholders to communicate compliance requirements and support the implementation of organizational compliance programs.'),
    (N'2256', N'3', N'Draft, update, and implement policies, processes, and procedures to strengthen organizational compliance with applicable regulations.'),
    (N'2256', N'4', N'Monitor and ensure availability of current and accurate HR policies and procedures across the organization.'),
    (N'2256', N'5', N'Develop, deliver, and evaluate compliance-related training programs and communications for employees at all levels.'),
    (N'2256', N'6', N'Identify and assess potential compliance risks and develop effective mitigation and improvement plans in partnership with leaders and teams.'),
    (N'2256', N'7', N'Coordinate and track employee licensure, registration, and certification requirements to ensure staff maintain current professional credentials.'),
    (N'2256', N'8', N'Design and conduct internal and external audits to evaluate compliance with HR-related laws, regulations, and internal policies, and provide consultative support on findings.'),
    (N'2256', N'9', N'Analyze and interpret compliance data and metrics to identify trends, measure effectiveness, and support continuous improvement.'),
    (N'2256', N'10', N'Partner with leadership to develop and implement strategies that drive ongoing compliance and operational excellence.'),
    (N'2256', N'11', N'Adheres to regular and predictable attendance.'),
    (N'2256', N'12', N'Other duties as assigned.'),
    (N'2380', N'1', N'Collaborates with human resources leaders to design, develop, and implement programs and processes related to job descriptions, performance reviews, regulatory compliance, employee engagement, rewards and recognition, and learning initiatives.'),
    (N'2380', N'2', N'Translates conceptual ideas into actionable implementation plans in partnership with human resources leaders and colleagues.'),
    (N'2380', N'3', N'Leads and supports project management activities for moderately complex human resources initiatives, meeting quality, scope, and timeline expectations.'),
    (N'2380', N'4', N'Partners with communication and human resources teams to develop and deliver effective communication strategies for programs and initiatives.'),
    (N'2380', N'5', N'Consults with managers on human resources or learning-related projects, providing guidance and expertise to support organizational goals.'),
    (N'2380', N'6', N'Applies creative problem-solving to improve the efficiency, quality, and consistency of human resources programs and processes.'),
    (N'2380', N'7', N'Establishes and maintains organized systems and procedures to ensure the consistent execution, follow-up, and sustainability of projects and initiatives.'),
    (N'2380', N'8', N'Adheres to regular and predictable attendance.'),
    (N'2380', N'9', N'Performs other duties as assigned.'),
    (N'1621', N'1', N'Collaborate with clinician leadership to establish key organizational performance metrics, benchmarks, and targets that drive clinical and operational excellence.'),
    (N'1621', N'2', N'Lead organizational change initiatives by identifying improvement opportunities, developing strategic approaches, and communicating plans to clinician leadership.'),
    (N'1621', N'3', N'Consult with Human Resources leadership to design and implement strategies that enhance organizational culture, management effectiveness, and employee engagement.'),
    (N'1621', N'4', N'Partner with Human Resources, Nursing, and Service Excellence leaders to plan and execute initiatives that improve the patient experience, including survey strategies and presentations to clinical and support teams.'),
    (N'1621', N'5', N'Analyze and present research findings to clinical and administrative leadership using advanced statistical and methodological expertise to inform decisions and drive improvement.'),
    (N'1621', N'6', N'Facilitate and lead cross-functional performance improvement teams to identify issues, develop solutions, and achieve established goals.'),
    (N'1621', N'7', N'Advise leaders on effective leadership practices, process improvement methodologies, and strategies to optimize organizational performance.'),
    (N'1621', N'8', N'Provide consultative support to clinician leaders on strategic projects that align with organizational priorities and clinical objectives.'),
    (N'1621', N'9', N'Adheres to regular and predictable attendance.'),
    (N'1621', N'10', N'Other duties as assigned.'),
    (N'1717', N'1', N'Partner with business unit leaders to design and implement strategic HR solutions that align with organizational goals and business priorities.'),
    (N'1717', N'2', N'Collaborate with leaders to align HR practices with business strategies and identify potential barriers to achieving objectives.'),
    (N'1717', N'3', N'Advise leaders and employees on the interpretation and application of HR policies, procedures, and practices.'),
    (N'1717', N'4', N'Investigate and resolve complex employee relations and performance management issues to promote a positive and productive workplace.'),
    (N'1717', N'5', N'Guide leaders through performance management processes, engagement survey analysis, and action planning to foster an engaged and high-performing culture.'),
    (N'1717', N'6', N'Recommend and implement training and development strategies that enhance leadership capability and support organizational objectives.'),
    (N'1717', N'7', N'Apply comprehensive knowledge of HR, legal, and regulatory requirements to ensure compliance and maintain competitive organizational practices.'),
    (N'1717', N'8', N'Analyze HR metrics and workforce data to identify trends, evaluate outcomes, and develop targeted action plans for improvement.'),
    (N'1717', N'9', N'Support the design, communication, and execution of HR programs and initiatives across the organization.'),
    (N'1717', N'10', N'Serve as a trusted HR thought partner providing strategic insight and leadership to influence organizational effectiveness.'),
    (N'1717', N'11', N'Collaborate with cross-functional teams to promote patient satisfaction strategies and employee engagement initiatives consistent with organizational values.'),
    (N'1717', N'12', N'Adheres to regular and predictable attendance.'),
    (N'1717', N'13', N'Other duties as assigned.'),
    (N'9050', N'1', N'Follow state licensing rules and regulations for safe preparation and serving of food to children.'),
    (N'9050', N'2', N'Prepare and set up meals and snacks while ensuring appropriate portion sizes for children.'),
    (N'9050', N'3', N'Maintain cleanliness and organization of food preparation and serving areas before, during, and after meals.'),
    (N'9050', N'4', N'Serve or assist in serving meals and snacks to children.'),
    (N'9050', N'5', N'Store, wrap, and label leftover food properly to ensure freshness and safety.'),
    (N'9050', N'6', N'Collaborate and communicate effectively with staff members to support daily food service operations.'),
    (N'9050', N'7', N'Participate in ongoing training to maintain knowledge of food safety and child nutrition standards.'),
    (N'9050', N'8', N'Assist in ordering food supplies and developing meal plans that meet program requirements.'),
    (N'9050', N'9', N'Adheres to regular and predictable attendance.'),
    (N'9050', N'10', N'Other duties as assigned.'),
    (N'5171', N'1', N'Coordinate and support multiple Human Resources projects through development, implementation, and ongoing maintenance.'),
    (N'5171', N'2', N'Respond to employee inquiries and provide timely, accurate information regarding Human Resources policies and procedures.'),
    (N'5171', N'3', N'Organize and support leadership development programs, including event planning, vendor coordination, logistics management, and post-event evaluation.'),
    (N'5171', N'4', N'Schedule and plan meetings, prepare related materials, and provide comprehensive administrative support to Human Resources staff.'),
    (N'5171', N'5', N'Manage data and systems related to organizational operations, including room scheduling and other administrative databases.'),
    (N'5171', N'6', N'Adheres to regular and predictable attendance.'),
    (N'5171', N'7', N'Other duties as assigned.'),
    (N'5202', N'1', N'Monitor and evaluate child care services to ensure compliance with all quality assurance and regulatory standards, addressing areas of non-compliance with leadership.'),
    (N'5202', N'2', N'Develop, implement, and share best practices that promote continuous quality improvement in classroom operations and overall program effectiveness.'),
    (N'5202', N'3', N'Observe and assess classroom environments and teacher performance to identify professional development needs and provide actionable feedback for improvement.'),
    (N'5202', N'4', N'Review lesson plans and child portfolios to verify accuracy, developmental appropriateness, and adherence to program standards, offering technical guidance as needed.'),
    (N'5202', N'5', N'Support staff in implementing curriculum, individualized learning plans, and developmental assessments for children.'),
    (N'5202', N'6', N'Mentor new teachers during their onboarding period and provide guidance to enhance teaching practices and professional competence.'),
    (N'5202', N'7', N'Plan and conduct staff meetings and trainings in collaboration with leadership to support staff education and program goals.'),
    (N'5202', N'8', N'Collaborate with leadership to strengthen communication and information exchange among staff, families, and volunteers.'),
    (N'5202', N'9', N'Research and recommend new educational programs or training initiatives that enhance instructional quality and child learning outcomes.'),
    (N'5202', N'10', N'Maintain accurate records of staff continuing education and notify leadership of any lapses in required training.'),
    (N'5202', N'11', N'Pursue ongoing professional development to enhance knowledge, skills, and departmental effectiveness.'),
    (N'5202', N'12', N'Adhere to regular and predictable attendance.'),
    (N'5202', N'13', N'Perform other duties as assigned.'),
    (N'5072', N'1', N'Utilize advanced functions of various computer systems to create, manage, and maintain data, reports, correspondence, and complex documents supporting multiple departments or divisions.'),
    (N'5072', N'2', N'Research, design, and prepare professional reports, letters, and documents, ensuring accuracy, consistency, and proper formatting.'),
    (N'5072', N'3', N'Provide exceptional customer service to internal and external stakeholders by resolving complex issues, coordinating services, and addressing competing priorities across departments.'),
    (N'5072', N'4', N'Coordinate calendars, schedule meetings, and arrange travel logistics for management and divisional staff to optimize workflow and efficiency.'),
    (N'5072', N'5', N'Plan and execute divisional projects, training sessions, and events in alignment with management objectives and organizational priorities.'),
    (N'5072', N'6', N'Manage workload and project timelines, track progress, and ensure completion of sensitive or confidential divisional assignments within required deadlines.'),
    (N'5072', N'7', N'Access and document information from electronic health records to support administrative coordination of patient care.'),
    (N'5072', N'8', N'Communicate effectively through various mediums, including phone, email, and in-person interactions, to support division operations and customer needs.'),
    (N'5072', N'9', N'Draft and maintain newsletters, templates, and formatted materials incorporating graphics, tables, and other design elements to support divisional communications.'),
    (N'5072', N'10', N'Review, edit, and update departmental documents to ensure information remains current, accurate, and aligned with organizational standards.'),
    (N'5072', N'11', N'Collaborate with colleagues and leadership to streamline administrative processes and improve overall divisional efficiency.'),
    (N'5072', N'12', N'Adheres to regular and predictable attendance.'),
    (N'5072', N'13', N'Other duties as assigned.'),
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
    (N'1863', N'Renee Fraser'),
    (N'1863', N'Debbie Thompson'),
    (N'73', N'Renee Fraser'),
    (N'73', N'Debbie Thompson'),
    (N'1186', N'Renee Fraser'),
    (N'1186', N'Debbie Thompson'),
    (N'1182', N'Renee Fraser'),
    (N'1182', N'Debbie Thompson'),
    (N'1184', N'Renee Fraser'),
    (N'1184', N'Debbie Thompson'),
    (N'145', N'Renee Fraser'),
    (N'145', N'Debbie Thompson'),
    (N'2381', N'Renee Fraser'),
    (N'2381', N'Debbie Thompson'),
    (N'9011', N'Renee Fraser'),
    (N'9011', N'Debbie Thompson'),
    (N'2365', N'Renee Fraser'),
    (N'2365', N'Debbie Thompson'),
    (N'115', N'Renee Fraser'),
    (N'115', N'Debbie Thompson'),
    (N'1718', N'Renee Fraser'),
    (N'1718', N'Debbie Thompson'),
    (N'2256', N'Renee Fraser'),
    (N'2256', N'Debbie Thompson'),
    (N'2380', N'Renee Fraser'),
    (N'2380', N'Debbie Thompson'),
    (N'1621', N'Renee Fraser'),
    (N'1621', N'Debbie Thompson'),
    (N'1717', N'Renee Fraser'),
    (N'1717', N'Debbie Thompson'),
    (N'9050', N'Renee Fraser'),
    (N'9050', N'Debbie Thompson'),
    (N'5171', N'Renee Fraser'),
    (N'5171', N'Debbie Thompson'),
    (N'5202', N'Renee Fraser'),
    (N'5202', N'Debbie Thompson'),
    (N'5072', N'Renee Fraser'),
    (N'5072', N'Debbie Thompson'),
    (N'1559', N'Collin Schreck'),
    (N'1559', N'Dave Anders');

    IF EXISTS (
        SELECT 1 FROM dbo.jobs AS j WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN #SeedJobs AS s ON s.job_code = j.job_code
    )
    BEGIN
        DECLARE @ExistingJobCodes NVARCHAR(MAX);
        DECLARE @DuplicateJobMessage NVARCHAR(2048);

        SELECT @ExistingJobCodes = STUFF((
            SELECT N', ' + j.job_code
            FROM dbo.jobs AS j
            INNER JOIN #SeedJobs AS s ON s.job_code = j.job_code
            ORDER BY j.job_code
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 2, N'');

        SELECT j.id, j.job_code, j.job_title
        FROM dbo.jobs AS j
        INNER JOIN #SeedJobs AS s ON s.job_code = j.job_code
        ORDER BY j.job_code;

        SET @DuplicateJobMessage = N'Existing job codes: ' + @ExistingJobCodes
            + N'. Nothing seeded; existing jobs are untouched. See the results for IDs and titles.';
        THROW 51010, @DuplicateJobMessage, 1;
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

    IF (SELECT COUNT(*) FROM #InsertedJobs) <> 20
        THROW 51012, 'Expected exactly 20 inserted jobs. All inserts rolled back.', 1;

    INSERT INTO dbo.job_descriptions (
        id, job_id, job_summary_original, job_summary_ai,
        other_job_description, other_job_description_ai,
        is_active, is_critical, last_updated_date, created_at
    )
    SELECT j.job_id, j.job_id, s.summary_original, s.summary_ai,
        s.blob_original, s.blob_ai, 1, 0, @Now, @Now
    FROM #SeedDescriptions AS s
    INNER JOIN #InsertedJobs AS j ON j.job_code = s.job_code;

    IF @@ROWCOUNT <> 20
        THROW 51013, 'Description row-count verification failed. All inserts rolled back.', 1;

    INSERT INTO dbo.essential_functions_original (job_id, function_text, sort_order, created_at)
    SELECT j.job_id, s.function_text, s.sort_order, @Now
    FROM #SeedOriginalDuties AS s INNER JOIN #InsertedJobs AS j ON j.job_code = s.job_code;
    IF @@ROWCOUNT <> 243
        THROW 51014, 'Original-duty row-count verification failed. All inserts rolled back.', 1;

    INSERT INTO dbo.essential_functions_ai (job_id, function_text, sort_order, created_at)
    SELECT j.job_id, s.function_text, s.sort_order, @Now
    FROM #SeedAiDuties AS s INNER JOIN #InsertedJobs AS j ON j.job_code = s.job_code;
    IF @@ROWCOUNT <> 237
        THROW 51015, 'AI-duty row-count verification failed. All inserts rolled back.', 1;

    INSERT INTO dbo.job_reviewers (job_id, reviewer, assigned_at)
    SELECT j.job_id, s.reviewer, @Now
    FROM #SeedReviewers AS s INNER JOIN #InsertedJobs AS j ON j.job_code = s.job_code;
    IF @@ROWCOUNT <> 40
        THROW 51016, 'Reviewer row-count verification failed. All inserts rolled back.', 1;

    COMMIT TRANSACTION;

    SELECT @FamiliesCreated AS job_families_created, 20 AS jobs_inserted,
        20 AS descriptions_inserted, 243 AS original_duties_inserted,
        237 AS ai_duties_inserted, 40 AS functional_leader_assignments_inserted;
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
