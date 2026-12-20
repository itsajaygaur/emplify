-- Emplify: December employee/labor relations import, SQL Server 2016 SP1+.
-- Source: Emplify - EE  Labor Relations 12.1.26_Robert.xlsx, Data Load.
-- Updates existing job 2381 in place; inserts ONLY 2901, 7346 and 4410.
-- Uses the workbook's Current Job Titles, overriding prior title updates.
-- For 2381 replaces original/AI summaries, section blobs and duties only,
-- plus its title/family. Preserves its id, status, active/critical flags,
-- reviewer edits, last-editor metadata, comments, notifications and mappings.
-- Existing reviewer assignments are retained; missing Functional Leaders added.
-- HR Leaders/Admin columns do not change AD roles. No legacy mappings invented.
-- New jobs: Not Started. Description id equals job_id.
-- Blank values and section bullets follow scripts/seed-from-excel.mjs.
-- Preserves source wording, including 7346's truncated final duty.
-- ABORTS if 2381/its description is missing or a new job already exists.
-- Not rerunnable after success: new-code collision rolls back the entire import.
-- Back up production and test on a restored copy before production use.
-- UTF-8: run the ENTIRE file as one batch in SSMS or sqlcmd -f 65001 -b.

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
    CREATE TABLE #ImportedJobs (
        job_code NVARCHAR(50) COLLATE DATABASE_DEFAULT NOT NULL PRIMARY KEY,
        job_id INT NOT NULL UNIQUE
    );
    DECLARE @Now DATETIME2(0) = SYSDATETIME();
    DECLARE @ExistingJobId INT;
    DECLARE @FamiliesCreated INT;
    DECLARE @ReviewersAdded INT;

INSERT INTO #SeedJobs (job_code, job_title, job_family) VALUES
    (N'2381', N'HR Generalist', N'Human Resources'),
    (N'2901', N'Accommodations Specialist', N'Human Resources'),
    (N'7346', N'Manager, Human Resources and Nutrition Services', N'Human Resources'),
    (N'4410', N'Human Resources Coordinator', N'Human Resources');

INSERT INTO #SeedDescriptions (job_code, summary_original, summary_ai, blob_original, blob_ai) VALUES
    (N'2381', N'In partnership with Gundersen Health System (GHS) and Affiliate Hospital Senior Leadership, the HR Generalist is responsible for applying business knowledge and human resources (HR) expertise in a wide range of HR services to a specific Gundersen affiliate. As a key role in the success of the organization, offers guidance on recruitment, benefits, leave programs, performance management, and HR best practices while facilitating a positive relationship between staff and Senior Leadership within the affiliate location and Gundersen Health System.', N'Provides professional human resources support by aligning organizational goals with workforce needs through effective administration of HR programs and practices. This position delivers guidance on recruitment, employee relations, compensation, benefits, leave programs, and performance management to ensure consistent and compliant HR operations across affiliated healthcare entities. In addition, this position collaborates with leadership and staff to interpret policies, recommend improvements, and implement standardized job classifications that promote efficiency and equity. Additionally, this role analyzes workforce data, supports organizational planning, and assists in maintaining accuracy of employee information to strengthen HR processes. Contributes to organizational effectiveness by promoting uniform HR standards that enhance collaboration, compliance, and workforce engagement across the healthcare system.', N'Education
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
• Bachelor''s degree in Human Resources, Business, Accounting or Management or related field of study Required
Experience
• 1 year of experience in Payroll, Human Resources, and/or Benefits Required
• 2+ years of experience in Human Resources Preferred
• 2+ years of experience in Benefits Preferred
Certification Registration_Licensure
• CDM – Certified Dietary Manager, HRCI – Human Resources Certification Institute, SHRM – Society for Human Resource Management, SHRM-CP Preferred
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
    (N'2901', N'The Accommodations Specialist is responsible for managing and coordinating workplace accommodations for employees in compliance with federal, state, and local laws, including the Americans with Disabilities Act (ADA). This role supports employees by facilitating the interactive accommodation process, ensuring a safe and inclusive work environment, and partnering with managers, healthcare providers, and legal counsel as needed.
Job Description', N'Manages and coordinates workplace accommodations to ensure compliance with federal, state, and local regulations, including the Americans with Disabilities Act. This position facilitates the interactive process for employees requiring accommodations to support accessibility and job performance. In addition, this position collaborates with managers, healthcare professionals, and legal counsel to develop effective accommodation solutions. Additionally, this role maintains accurate documentation and tracks accommodation requests to ensure consistency and legal compliance. Contributes to organizational inclusion efforts by promoting equitable access and fostering a supportive work environment for all employees.', N'Education
• Bachelor''s degree in Human Resources, Business Administration, Psychology, Social Work, or a related field Required
Experience
• • Minimum of 5 – 7 years of experience in human resources, employee relations, disability management, or a related area, preferably in a healthcare or hospital setting. Required
• • Minimum of 3 years experience managing workplace accommodations and knowledge of ADA and FMLA regulations. Required
• Familiarity with state-specific employment laws (especially IA, WI, MN, MI) Preferred
Certification Registration_Licensure
• Valid Driver''s License (DL) Required
• Professional HR certification (e.g., PHR, SPHR, SHRM-CP, SHRM-SCP) or disability management certification (e.g., CDMS) Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work).
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Static Standing Occasionally (6-33% or 3 hours) Walking/Standing Occasionally (6-33% or 3 hours)
• Stooping/Bending Occasionally (6-33% or 3 hours)
• Squatting Occasionally (6-33% or 3 hours) Kneeling/Half Kneel Occasionally (6-33% or 3 hours) Climbing Stair Occasionally (6-33% or 3 hours) Driving Occasionally
• Reaching - Shoulder Level Occasionally (6-33% or 3 hours) Reaching - Below Shoulder Occasionally (6-33% or 3 hours) Reaching - Above Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)', N'Education
• Bachelor''s degree in related field of study Required
Experience
• 2 years of experience in human resources, employee relations, disability management, or a related area Required
• 3+ years of experience in human resources Preferred
Certification Registration_Licensure
• DL – Driver’s License Required
• CDMS – Certified Disability Management Specialist, PHR – Professional in Human Resources, SHRM-CP – Society for Human Resource Management Certified Professional, SHRM-SCP – Society for Human Resource Management Senior Certified Professional, SPHR – Senior Professional in Human Resources Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office or administrative work).
Physical Requirements/Demands of the Position
• Sitting Frequently (34-66% or 5.5 hours)
• Static Standing Occasionally (6-33% or 3 hours) Walking/Standing Occasionally (6-33% or 3 hours)
• Stooping/Bending Occasionally (6-33% or 3 hours)
• Squatting Occasionally (6-33% or 3 hours) Kneeling/Half Kneel Occasionally (6-33% or 3 hours) Climbing Stair Occasionally (6-33% or 3 hours) Driving Occasionally
• Reaching - Shoulder Level Occasionally (6-33% or 3 hours) Reaching - Below Shoulder Occasionally (6-33% or 3 hours) Reaching - Above Shoulder Occasionally (6-33% or 3 hours)
• Repetitive Actions - Fine Manipulation Frequently (34-66% or 5.5 hours)'),
    (N'7346', N'The Manager of Human Resources and Nutrition Services provides strategic and operational leadership for human resources activities including, but not limited to, recruitment, benefits, and employee relations. The primary responsibility includes advising managers, supervisors, or administrators in HR-related practices, to provide information to employees about regulations, contract language, and policies, and to provide general support. The Manager performs a wide variety of both complex and routine administrative services. The Manager also directs the activities in the Nutrition Services department and participates in Safety and Quality Committees. The Manager also directs the efforts of the administrative assistant.', N'Provides professional human resources support by aligning organizational goals with workforce needs through effective administration of HR programs and practices. This position delivers guidance on recruitment, employee relations, compensation, benefits, leave programs, and performance management to ensure consistent and compliant HR operations across affiliated healthcare entities. In addition, this position collaborates with leadership and staff to interpret policies, recommend improvements, and implement standardized job classifications that promote efficiency and equity. Additionally, this role analyzes workforce data, supports organizational planning, and assists in maintaining accuracy of employee information to strengthen HR processes. Contributes to organizational effectiveness by promoting uniform HR standards that enhance collaboration, compliance, and workforce engagement across the healthcare system.', N'Education
• Bachelor’s degree in Business or a related field Required
Experience
• 5 years of Human Resources related experience and 3 years of Health Care related experience Required
Certification Registration_Licensure
• SHRM-CP Preferred
• Certified Dietary Manager (CDM) Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office work)
Physical Requirements/Demands of the Position
• Sitting Approximately 5.5 hours in a day
• Static Standing Approximately 30 minutes to 1.5 hours total in a day Walking/Standing Approximately 30 minutes to 1.5 hours total in a day
• Stooping/Bending Approximately 30 minutes to 1.5 hours total in a day Squatting Approximately 30 minutes to 1.5 hours total in a day Kneeling/Half Kneel Approximately 30 minutes to 1.5 hours total in a day Climbing Stairs Approximately 30 minutes to 1.5 hours total in a day
• Reaching – Shoulder Level Approximately 30 minutes to 1.5 hours total in a day Reaching – Below Shoulder Approximately 30 minutes to 1.5 hours total in a day Reaching – Above Shoulder Approximately 30 minutes to 1.5 hours total in a day Repetitive Actions – Pinch Forces 0-25lbs
• Repetitive Actions – Grip Forces 0-25lbs Repetitive Actions – Fine manipulation 0-25lbs Lifting Floor to Waist 0-25lbs
• Lifting Waist to Overhead 0-25lbs Lifting – Other 0-25lbs
• Carrying more than 50 feet 0-25lbs Carrying less than 50 feet 0-25lbs', N'Education
• Bachelor''s degree in Human Resources, Business, Accounting or Management or related field of study Required
Experience
• 1 year of experience in Payroll, Human Resources, and/or Benefits Required
• 2+ years of experience in Human Resources Preferred
• 2+ years of experience in Benefits Preferred
Certification Registration_Licensure
• CDM – Certified Dietary Manager, HRCI – Human Resources Certification Institute, SHRM – Society for Human Resource Management, SHRM-CP Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office work)
Physical Requirements/Demands of the Position
• Sitting Approximately 5.5 hours in a day
• Static Standing Approximately 30 minutes to 1.5 hours total in a day Walking/Standing Approximately 30 minutes to 1.5 hours total in a day
• Stooping/Bending Approximately 30 minutes to 1.5 hours total in a day Squatting Approximately 30 minutes to 1.5 hours total in a day Kneeling/Half Kneel Approximately 30 minutes to 1.5 hours total in a day Climbing Stairs Approximately 30 minutes to 1.5 hours total in a day
• Reaching – Shoulder Level Approximately 30 minutes to 1.5 hours total in a day Reaching – Below Shoulder Approximately 30 minutes to 1.5 hours total in a day Reaching – Above Shoulder Approximately 30 minutes to 1.5 hours total in a day Repetitive Actions – Pinch Forces 0-25lbs
• Repetitive Actions – Grip Forces 0-25lbs Repetitive Actions – Fine manipulation 0-25lbs Lifting Floor to Waist 0-25lbs
• Lifting Waist to Overhead 0-25lbs Lifting – Other 0-25lbs
• Carrying more than 50 feet 0-25lbs Carrying less than 50 feet 0-25lbs'),
    (N'4410', N'In partnership with Gundersen Health System (GHS) and Affiliate Senior Leadership, the Human Resources Coordinator is responsible for applying business knowledge and human resources (HR) expertise in a wide range of HR, payroll, and financial services to Tri-State Ambulance and Tri-State Regional Ambulance. As a key role in the success of the organization, is responsible for recruitment, benefits, leave programs, and HR best practices while facilitating a positive relationship between staff and Senior Leadership within the affiliate locations and Gundersen Health System. Offers guidance on performance management and employee relations.', N'Provides professional human resources support by aligning organizational goals with workforce needs through effective administration of HR programs and practices. This position delivers guidance on recruitment, employee relations, compensation, benefits, leave programs, and performance management to ensure consistent and compliant HR operations across affiliated healthcare entities. In addition, this position collaborates with leadership and staff to interpret policies, recommend improvements, and implement standardized job classifications that promote efficiency and equity. Additionally, this role analyzes workforce data, supports organizational planning, and assists in maintaining accuracy of employee information to strengthen HR processes. Contributes to organizational effectiveness by promoting uniform HR standards that enhance collaboration, compliance, and workforce engagement across the healthcare system.', N'Education
• Bachelors Degree in Human Resources, Accounting or Management Required
Experience
• 2 Years Payroll, Human Resources and/or Benefits Experience Required
• Experience administering benefits Preferred
Certification Registration_Licensure
• SHRM or HRCI certification Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office work)
Physical Requirements/Demands of the Position
• Sitting – Continually (67-100% or 8 hours)
• Reaching: Below Shoulder – Occasionally (6-33% or 3 hours)
• Repetitive Actions: Pinch Forces – Rarely (1-5% or 5 hours), 0-25 pounds of force Repetitive Actions: Fine Manipulation – Continually (67-100% or 8 hours)', N'Education
• Bachelor''s degree in Human Resources, Business, Accounting or Management or related field of study Required
Experience
• 1 year of experience in Payroll, Human Resources, and/or Benefits Required
• 2+ years of experience in Human Resources Preferred
• 2+ years of experience in Benefits Preferred
Certification Registration_Licensure
• CDM – Certified Dietary Manager, HRCI – Human Resources Certification Institute, SHRM – Society for Human Resource Management, SHRM-CP Preferred
Environmental Conditions
• Not substantially exposed to adverse environmental conditions (as in typical office work)
Physical Requirements/Demands of the Position
• Sitting – Continually (67-100% or 8 hours)
• Reaching: Below Shoulder – Occasionally (6-33% or 3 hours)
• Repetitive Actions: Pinch Forces – Rarely (1-5% or 5 hours), 0-25 pounds of force Repetitive Actions: Fine Manipulation – Continually (67-100% or 8 hours)');

INSERT INTO #SeedOriginalDuties (job_code, sort_order, function_text) VALUES
    (N'2381', N'1', N'Supports the HR initiatives to help improve the employee experience, including performing routine administrative tasks to execute human resource programs such as compensation, payroll, benefits, and leave; disciplinary matters; performance and talent management; recognition, and morale; and training and development.'),
    (N'2381', N'2', N'Develops and supports staff and leadership. Assists leadership in developing a culture consistent with the organization’s mission, vision, and values.'),
    (N'2381', N'3', N'Maintains policies and procedures, employee records, and regulatory compliance with local, state and federal employment laws, benefit laws, and regulations.'),
    (N'2381', N'4', N'In partnership with GHS Recruitment staff, assists with recruitment, job descriptions, job postings, background and license checks, and pre-hire activities.  Provides new employee orientation, on-boarding, and training programs.'),
    (N'2381', N'5', N'Answers employee questions and addresses employee concerns with company; including recruitment, benefits, payroll, employee relations, employee safety, policies, wellness and health.'),
    (N'2381', N'6', N'Participates in developing department goals, objectives, and systems. Assists with monitoring the performance evaluation program and revises as necessary.'),
    (N'2381', N'7', N'In partnership with GHS HR provides general employee relations, referring complex and/or sensitive employee relations concerns to GHS Employee and Labor Relations team or GHS Clinician Employee and Labor Relations team for provider concerns.'),
    (N'2381', N'8', N'Recommends new approaches and procedures to continually improve efficiency of the services performed.'),
    (N'2381', N'9', N'Maintains human resource information system records and compiles reports from the database.'),
    (N'2381', N'10', N'Adheres to regular and predictable attendance.'),
    (N'2381', N'11', N'Other duties as assigned.'),
    (N'2901', N'1', N'Coordinate and manage the interactive process for employee accommodation requests.'),
    (N'2901', N'2', N'Assess accommodation needs and identify reasonable accommodations in collaboration with employees, managers, and healthcare providers.'),
    (N'2901', N'3', N'Ensure compliance with ADA, FMLA, and applicable state and local employment laws.'),
    (N'2901', N'4', N'Maintain accurate documentation and records related to accommodation requests and decisions.'),
    (N'2901', N'5', N'Create education and training around accommodation policies and process.'),
    (N'2901', N'6', N'Provide guidance and education to managers and employees on accommodation policies and procedures.'),
    (N'2901', N'7', N'Collaborate with Employee & Labor Relations leadership and Legal to address complex accommodation cases.'),
    (N'2901', N'8', N'Monitor accommodation program effectiveness and make adjustments as necessary.'),
    (N'2901', N'9', N'Stay current on changes in employment laws and best practices related to workplace accommodations.'),
    (N'2901', N'10', N'Support diversity, equity, and inclusion initiatives related to disability and accessibility.'),
    (N'2901', N'11', N'Adheres to regular and predictable attendance.'),
    (N'2901', N'12', N'Performs other duties as assigned.'),
    (N'7346', N'1', N'The Manager is specifically responsible for:'),
    (N'7346', N'2', N'1.0 Organizational Strategy and Implementation -- Understanding market trends and the impact on their AOR, contributing to AOR strategic and operational plans, translating these plans, and ensuring the understanding, alignment and commitment of AOR staff.'),
    (N'7346', N'3', N'2.0 Fiscal Management -- Effectively using established processes to ensure accountability for effective operations and resource management.'),
    (N'7346', N'4', N'3.0 Human Resource Management -- Effectively using established processes to: select, align, engage, develop, manage, and retain a team of highly skilled staff.'),
    (N'7346', N'5', N'4.0 Excellence in Service and Clinical Quality -- Achieving seamless delivery of quality patient care and safety, excellence in patient experience and customer service.'),
    (N'7346', N'6', N'5.0 Organizational Leadership -- Providing leadership and accomplishing objectives by ensuring the integration of processes and initiatives while modeling collaboration.'),
    (N'7346', N'7', N'KEY ACCOUNTABILITIES'),
    (N'7346', N'8', N'Organizational Strategy and Implementation'),
    (N'7346', N'9', N'1.1 Collaborates with Division/Team leadership to understand external market financial, economic, and industry data, identifying market opportunities and threats.'),
    (N'7346', N'10', N'1.2 Provides leadership and actively contributes to the design and implementation of clinically and fiscally responsive program goals and objectives for their AOR.'),
    (N'7346', N'11', N'1.3 Formulates recommendations for AOR continuous improvement taking into account market demands, regulatory standards, and changes in clinical practice.'),
    (N'7346', N'12', N'1.4 Establishes clear performance standards for their AOR, and monitors established management systems to ensure that cost effectiveness and continuous quality improvement forms the basis for all activities.'),
    (N'7346', N'13', N'1.5 Collaborates with management to ensure that resources are prioritized and in place (i.e., staff, facilities, equipment, supplies, technology, data, and processes, etc.) and properly utilized to achieve AOR objectives through the most effective and efficient operations.'),
    (N'7346', N'14', N'1.6 Contributes to the development of and implementation of processes to collect relevant clinical and financial indicator data which serves as a reliable proxy for clinical effectiveness, cost, and quality.'),
    (N'7346', N'15', N'1.7 In conjunction with AOR leadership, designs and implements improvement of AOR key processes, leading to elimination of variability in cost and quality.'),
    (N'7346', N'16', N'Fiscal Management'),
    (N'7346', N'17', N'2.1 Manages AOR to meet fiscal targets, ensuring the delivery of cost-effective, quality services.'),
    (N'7346', N'18', N'2.2 Participates in financial forecasting and planning along with other members of the AOR management team.'),
    (N'7346', N'19', N'2.3 Develops and presents comprehensive analysis for financial and programmatic recommendations for AOR management.'),
    (N'7346', N'20', N'2.4 Communicates the rationale for financial decisions ensuring a high level of understanding among staff and clinicians.'),
    (N'7346', N'21', N'2.5 Evaluates AOR for potential cost-effective change and manages the implementation of approved changes.'),
    (N'7346', N'22', N'2.6 Ensures staff compliance, and monitors physician compliance, as appropriate, with financial decisions.'),
    (N'7346', N'23', N'Human Resources Management'),
    (N'7346', N'24', N'3.1 Provides vision and leadership to staff in a collaborative environment that offers job satisfaction, performance recognition, and stimulates innovative thinking to accomplish objectives.'),
    (N'7346', N'25', N'3.2 Ensures that AOR management, staff and clinicians understand their roles in accomplishing GHS, Team/Division, and AOR strategic objectives. Establishes expectations for high level of performance and holds individuals accountable for achieving them.'),
    (N'7346', N'26', N'3.3 In collaboration with other AOR leadership and the Human Resources Department, ensures the efficacy of systems/processes to recruit, retain, and develop a high-performance team that meets patient, regulatory, and fiscal requirements for their AOR.'),
    (N'7346', N'27', N'3.4 In conjunction with Team/Division leadership, ensures staff productivity by maximizing staffing efficiency and workflow patterns as well as monitoring and controlling turnover.'),
    (N'7346', N'28', N'3.5 Implements and actively supports the integration of change and conflict management.'),
    (N'7346', N'29', N'3.6 Creates a climate that ensures respect, teamwork, open communication, and professional recognition among a diverse workforce.'),
    (N'7346', N'30', N'Excellence in Service and Clinical Quality'),
    (N'7346', N'31', N'4.1 Ensures the implementation of service, quality and safety standards consistent with System policy for patient experience and internal and external customers in collaboration with AOR leadership.'),
    (N'7346', N'32', N'4.2 Identifies and analyzes trends across services in customer satisfaction and patient experience, clinical quality outcomes, patient safety and cost using data systematically to develop solutions and guide change in AOR practices.'),
    (N'7346', N'33', N'4.3 Models and ensures that AOR staff effectively uphold a customer service orientation to meet legitimate needs of patients and internal and external customers.'),
    (N'7346', N'34', N'4.4 Ensures that confidentiality of patient, staff, and appropriate management data is maintained, and delivers immediate and certain consequences when confidentiality is compromised.'),
    (N'7346', N'35', N'5.0 Organizational Leadership'),
    (N'7346', N'36', N'5.1 Promotes the organization to all constituencies by interpreting and communicating GHS’ mission and values, acting as a loyal, supportive, and informed spokesperson for AOR, Team/Division and the System.'),
    (N'7346', N'37', N'5.2 Collaborates with other internal professionals to identify, reduce, and eliminate barriers within the system which may negatively impact cost and quality of services.'),
    (N'7346', N'38', N'5.3 In the spirit of collaboration, promotes the visibility of AOR leadership throughout the organization.'),
    (N'7346', N'39', N'5.4 Takes responsibility for providing a positive learning environment for students, interns, and residents working within their AOR, collaborating with academic programs, while ensuring patient safety.'),
    (N'7346', N'40', N'5.5 Takes responsibility for identifying areas for'),
    (N'4410', N'1', N'Administers HR initiatives in a combined union/non-union environment to help improve the employee experience, including performing administrative tasks to execute human resource programs such as compensation, payroll, benefits, and leave; disciplinary matters; performance and talent management; recognition and morale; and training and development.'),
    (N'4410', N'2', N'Maintains policies and procedures, employee records, and regulatory compliance with local, state and federal employment laws, benefit laws, and regulations.'),
    (N'4410', N'3', N'Is responsible for recruitment, job descriptions, job postings, background and license checks, and pre-hire activities.'),
    (N'4410', N'4', N'Maintains human resource information system records and compiles reports from the database. Provides information to leadership, government, the union, and others as required.'),
    (N'4410', N'5', N'Answers employee questions and addresses employee concerns; to include recruitment, benefits, payroll, employee safety, policies, wellness and health. Assists in data gathering regarding employee relation issues.'),
    (N'4410', N'6', N'Administers employee benefits programs for union and non-union employees including health and welfare, PTO, retirement and other total rewards and assures compliance with all applicable state and federal regulation. Implements new benefit programs and/or change in Carriers/Benefit offering. This involves seeking out vendors and quotes, reviewing options and making recommendations to leadership, completing survey requests, retrieving census data from payroll system, developing communication materials, and conducting employee education sessions.'),
    (N'4410', N'7', N'Provides benefit plan interpretation, guidance, and counsel to employees, HRIS representatives, and managers.'),
    (N'4410', N'8', N'Educates and informs employees of rights and options under various benefit plans. Enrolls employees in benefits elected. Establishes payroll deductions.'),
    (N'4410', N'9', N'Designs and administers annual open enrollment process. Establishes open enrollment timeline to account for actual period of enrollment, data summarization, and transfer of data to Carriers to accomplish actual enrollment.'),
    (N'4410', N'10', N'Administers PTO plans. Calculates amount available for cash out on termination of employment, retirement, or in-service option. Assists employees with questions about accruals, cash out, carry-over, and required usage.'),
    (N'4410', N'11', N'Provides consultations for employees anticipating retirement to explain continuing coverage under the health and welfare plans, for beneficiaries upon employees’ deaths to complete life claim and to transition other benefits, and for injured or sick employees who need to file disability claims. Provides terminating employees and others with COBRA notices as required. Assists employees to understand their rights and options available to them.'),
    (N'4410', N'12', N'Reviews and administers Family Medical Leave Act (FMLA) leave requests, medical certifications, and tracks hours and eligibility.'),
    (N'4410', N'13', N'Tracks work related injuries and illnesses. Files workers compensation claims and works with insurance representatives and injured employee. Prepares required OSHA reports.'),
    (N'4410', N'14', N'Provides guidance and consultation to leaders on Employee Relations issues including hiring, investigations, coaching, discipline, terminations, and collective bargaining.'),
    (N'4410', N'15', N'Audits and corrects data collected in the scheduling/timecard system. Processes and distributes hourly and exempt multi-state payrolls for union and non-union employees, ensuring compliance with regulatory and taxing authorities. Reviews and resolves complex issues related to payroll processing, payroll taxes, and payroll accounting. Maintains individual payroll records, prepares year-end tax forms, files quarterly and year-end tax reports, and compiles periodic and special reports on payroll matters. Tests and implements payroll system changes, enhancements, and process improvements.'),
    (N'4410', N'16', N'Participates in system upgrades, new application implementations, system patches, process improvement, system integration, and system testing projects. Works with HRIS and management to develop and implement the automation of HR processes; identifies issues and recommends solutions.'),
    (N'4410', N'17', N'Adheres to regular and predictable attendance.'),
    (N'4410', N'18', N'Other duties as assigned.');

INSERT INTO #SeedAiDuties (job_code, sort_order, function_text) VALUES
    (N'2381', N'1', N'Administer comprehensive human resources programs encompassing compensation, payroll, benefits, leave, performance management, employee relations, training, and development across all departments.'),
    (N'2381', N'2', N'Develop, implement, and maintain compliant HR policies, procedures, and records in accordance with local, state, and federal employment and benefits regulations.'),
    (N'2381', N'3', N'Collaborate with leadership to align workforce strategies with organizational goals, fostering a positive culture that supports diversity, inclusion, and employee engagement.'),
    (N'2381', N'4', N'Coordinate full-cycle recruitment and onboarding processes including job postings, candidate screening, background checks, pre-hire activities, and orientation programs.'),
    (N'2381', N'5', N'Manage and analyze HR and payroll data to produce accurate reports for leadership and regulatory agencies, ensuring data integrity and compliance.'),
    (N'2381', N'6', N'Administer and evaluate benefit programs, coordinate plan changes, and provide counseling and education to employees and managers regarding enrollment and benefit-related issues.'),
    (N'2381', N'7', N'Oversee leave management programs including FMLA, disability, and workers’ compensation by reviewing requests, tracking eligibility, and coordinating with insurance representatives.'),
    (N'2381', N'8', N'Advise leadership and staff on employee relations matters including investigations, coaching, discipline, terminations, and collective bargaining issues.'),
    (N'2381', N'9', N'Partner with leadership to develop and monitor performance standards, fiscal planning, and workforce development initiatives that enhance operational efficiency and quality of care.'),
    (N'2381', N'10', N'Identify and implement process improvements and innovative approaches to increase the efficiency, accuracy, and quality of HR services and organizational operations.'),
    (N'2381', N'11', N'Model professionalism, confidentiality, and customer service standards that promote trust and support positive relationships across departments and with external partners.'),
    (N'2381', N'12', N'Adheres to regular and predictable attendance.'),
    (N'2381', N'13', N'Other duties as assigned.'),
    (N'2901', N'1', N'Coordinate and manage the interactive process for employee accommodation requests from initiation through resolution.'),
    (N'2901', N'2', N'Assess individual accommodation needs and determine reasonable solutions in collaboration with employees, managers, and healthcare providers.'),
    (N'2901', N'3', N'Interpret and apply federal, state, and local employment laws including ADA and FMLA to ensure compliance in accommodation decisions.'),
    (N'2901', N'4', N'Maintain comprehensive and accurate records of all accommodation requests, communications, and determinations.'),
    (N'2901', N'5', N'Develop and deliver educational resources and training programs on accommodation policies and processes.'),
    (N'2901', N'6', N'Advise managers and employees on the effective implementation of accommodation procedures and requirements.'),
    (N'2901', N'7', N'Partner with Employee & Labor Relations and Legal departments to address complex or escalated accommodation cases.'),
    (N'2901', N'8', N'Monitor the effectiveness of accommodation programs and recommend enhancements to improve efficiency and compliance.'),
    (N'2901', N'9', N'Research and integrate updates in legislation and industry best practices to maintain current knowledge of workplace accommodations.'),
    (N'2901', N'10', N'Promote diversity, equity, and inclusion through initiatives that advance disability accessibility and awareness in the workplace.'),
    (N'2901', N'11', N'Adheres to regular and predictable attendance.'),
    (N'2901', N'12', N'Other duties as assigned.'),
    (N'7346', N'1', N'Administer comprehensive human resources programs encompassing compensation, payroll, benefits, leave, performance management, employee relations, training, and development across all departments.'),
    (N'7346', N'2', N'Develop, implement, and maintain compliant HR policies, procedures, and records in accordance with local, state, and federal employment and benefits regulations.'),
    (N'7346', N'3', N'Collaborate with leadership to align workforce strategies with organizational goals, fostering a positive culture that supports diversity, inclusion, and employee engagement.'),
    (N'7346', N'4', N'Coordinate full-cycle recruitment and onboarding processes including job postings, candidate screening, background checks, pre-hire activities, and orientation programs.'),
    (N'7346', N'5', N'Manage and analyze HR and payroll data to produce accurate reports for leadership and regulatory agencies, ensuring data integrity and compliance.'),
    (N'7346', N'6', N'Administer and evaluate benefit programs, coordinate plan changes, and provide counseling and education to employees and managers regarding enrollment and benefit-related issues.'),
    (N'7346', N'7', N'Oversee leave management programs including FMLA, disability, and workers’ compensation by reviewing requests, tracking eligibility, and coordinating with insurance representatives.'),
    (N'7346', N'8', N'Advise leadership and staff on employee relations matters including investigations, coaching, discipline, terminations, and collective bargaining issues.'),
    (N'7346', N'9', N'Partner with leadership to develop and monitor performance standards, fiscal planning, and workforce development initiatives that enhance operational efficiency and quality of care.'),
    (N'7346', N'10', N'Identify and implement process improvements and innovative approaches to increase the efficiency, accuracy, and quality of HR services and organizational operations.'),
    (N'7346', N'11', N'Model professionalism, confidentiality, and customer service standards that promote trust and support positive relationships across departments and with external partners.'),
    (N'7346', N'12', N'Adheres to regular and predictable attendance.'),
    (N'7346', N'13', N'Other duties as assigned.'),
    (N'4410', N'1', N'Administer comprehensive human resources programs encompassing compensation, payroll, benefits, leave, performance management, employee relations, training, and development across all departments.'),
    (N'4410', N'2', N'Develop, implement, and maintain compliant HR policies, procedures, and records in accordance with local, state, and federal employment and benefits regulations.'),
    (N'4410', N'3', N'Collaborate with leadership to align workforce strategies with organizational goals, fostering a positive culture that supports diversity, inclusion, and employee engagement.'),
    (N'4410', N'4', N'Coordinate full-cycle recruitment and onboarding processes including job postings, candidate screening, background checks, pre-hire activities, and orientation programs.'),
    (N'4410', N'5', N'Manage and analyze HR and payroll data to produce accurate reports for leadership and regulatory agencies, ensuring data integrity and compliance.'),
    (N'4410', N'6', N'Administer and evaluate benefit programs, coordinate plan changes, and provide counseling and education to employees and managers regarding enrollment and benefit-related issues.'),
    (N'4410', N'7', N'Oversee leave management programs including FMLA, disability, and workers’ compensation by reviewing requests, tracking eligibility, and coordinating with insurance representatives.'),
    (N'4410', N'8', N'Advise leadership and staff on employee relations matters including investigations, coaching, discipline, terminations, and collective bargaining issues.'),
    (N'4410', N'9', N'Partner with leadership to develop and monitor performance standards, fiscal planning, and workforce development initiatives that enhance operational efficiency and quality of care.'),
    (N'4410', N'10', N'Identify and implement process improvements and innovative approaches to increase the efficiency, accuracy, and quality of HR services and organizational operations.'),
    (N'4410', N'11', N'Model professionalism, confidentiality, and customer service standards that promote trust and support positive relationships across departments and with external partners.'),
    (N'4410', N'12', N'Adheres to regular and predictable attendance.'),
    (N'4410', N'13', N'Other duties as assigned.');

INSERT INTO #SeedReviewers (job_code, reviewer) VALUES
    (N'2381', N'Renee Fraser'),
    (N'2381', N'Debbie Thompson'),
    (N'2901', N'Renee Fraser'),
    (N'2901', N'Debbie Thompson'),
    (N'7346', N'Renee Fraser'),
    (N'7346', N'Debbie Thompson'),
    (N'4410', N'Renee Fraser'),
    (N'4410', N'Debbie Thompson');

    IF (SELECT COUNT(*) FROM dbo.jobs WITH (UPDLOCK, HOLDLOCK) WHERE job_code = N'2381') <> 1
        THROW 51020, 'Expected exactly one existing job 2381. Nothing imported.', 1;

    SELECT @ExistingJobId = id FROM dbo.jobs WHERE job_code = N'2381';

    IF EXISTS (
        SELECT 1 FROM dbo.jobs AS j WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN #SeedJobs AS s ON s.job_code = j.job_code
        WHERE s.job_code <> N'2381'
    )
    BEGIN
        SELECT j.id, j.job_code, j.job_title
        FROM dbo.jobs AS j INNER JOIN #SeedJobs AS s ON s.job_code = j.job_code
        WHERE s.job_code <> N'2381';
        THROW 51021, 'A new source job code already exists. Entire import aborted.', 1;
    END;

    IF (SELECT COUNT(*) FROM dbo.job_descriptions WITH (UPDLOCK, HOLDLOCK)
        WHERE job_id = @ExistingJobId) <> 1
        THROW 51022, 'Expected one existing description for job 2381. Nothing imported.', 1;
    IF NOT EXISTS (
        SELECT 1 FROM dbo.job_descriptions
        WHERE job_id = @ExistingJobId AND id = @ExistingJobId
    )
        THROW 51023, 'Job 2381 description id must equal job_id. Nothing imported.', 1;

    IF EXISTS (
        SELECT f.job_family
        FROM dbo.job_families AS f WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN (SELECT DISTINCT job_family FROM #SeedJobs) AS s
            ON s.job_family = f.job_family
        GROUP BY f.job_family
        HAVING COUNT(*) > 1 OR MIN(CONVERT(INT, f.is_active)) = 0
    )
        THROW 51024, 'Source family matches duplicate or inactive families. Nothing imported.', 1;

    INSERT INTO dbo.job_families (job_family, is_active, created_at, updated_at)
    SELECT DISTINCT s.job_family, 1, @Now, @Now
    FROM #SeedJobs AS s
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.job_families AS f WITH (UPDLOCK, HOLDLOCK)
        WHERE f.job_family = s.job_family
    );
    SET @FamiliesCreated = @@ROWCOUNT;

    UPDATE j SET job_title = s.job_title, job_family_id = f.id, last_updated = @Now
    FROM dbo.jobs AS j
    INNER JOIN #SeedJobs AS s ON s.job_code = j.job_code
    INNER JOIN dbo.job_families AS f ON f.job_family = s.job_family
    WHERE j.id = @ExistingJobId;
    IF @@ROWCOUNT <> 1
        THROW 51025, 'Expected one updated job. Entire import rolled back.', 1;

    INSERT INTO dbo.jobs (job_code, job_title, job_family_id, status, is_active, last_updated, created_at)
    OUTPUT inserted.job_code, inserted.id INTO #ImportedJobs (job_code, job_id)
    SELECT s.job_code, s.job_title, f.id, N'Not Started', 1, @Now, @Now
    FROM #SeedJobs AS s
    INNER JOIN dbo.job_families AS f ON f.job_family = s.job_family
    WHERE s.job_code <> N'2381';
    IF @@ROWCOUNT <> 3
        THROW 51026, 'Expected three new jobs. Entire import rolled back.', 1;

    INSERT INTO #ImportedJobs (job_code, job_id) VALUES (N'2381', @ExistingJobId);

    UPDATE d SET
        job_summary_original = s.summary_original,
        job_summary_ai = s.summary_ai,
        other_job_description = s.blob_original,
        other_job_description_ai = s.blob_ai
    FROM dbo.job_descriptions AS d
    INNER JOIN #ImportedJobs AS j ON j.job_id = d.job_id
    INNER JOIN #SeedDescriptions AS s ON s.job_code = j.job_code
    WHERE d.job_id = @ExistingJobId;
    IF @@ROWCOUNT <> 1
        THROW 51027, 'Expected one updated description. Entire import rolled back.', 1;

    INSERT INTO dbo.job_descriptions (
        id, job_id, job_summary_original, job_summary_ai,
        other_job_description, other_job_description_ai,
        is_active, is_critical, last_updated_date, created_at
    )
    SELECT j.job_id, j.job_id, s.summary_original, s.summary_ai,
        s.blob_original, s.blob_ai, 1, 0, @Now, @Now
    FROM #SeedDescriptions AS s
    INNER JOIN #ImportedJobs AS j ON j.job_code = s.job_code
    WHERE j.job_id <> @ExistingJobId;
    IF @@ROWCOUNT <> 3
        THROW 51028, 'Expected three inserted descriptions. Entire import rolled back.', 1;

    DELETE FROM dbo.essential_functions_original WHERE job_id = @ExistingJobId;
    DELETE FROM dbo.essential_functions_ai WHERE job_id = @ExistingJobId;

    INSERT INTO dbo.essential_functions_original (job_id, function_text, sort_order, created_at)
    SELECT j.job_id, s.function_text, s.sort_order, @Now
    FROM #SeedOriginalDuties AS s INNER JOIN #ImportedJobs AS j ON j.job_code = s.job_code;
    IF @@ROWCOUNT <> 81
        THROW 51029, 'Original-duty count verification failed. Entire import rolled back.', 1;

    INSERT INTO dbo.essential_functions_ai (job_id, function_text, sort_order, created_at)
    SELECT j.job_id, s.function_text, s.sort_order, @Now
    FROM #SeedAiDuties AS s INNER JOIN #ImportedJobs AS j ON j.job_code = s.job_code;
    IF @@ROWCOUNT <> 51
        THROW 51030, 'AI-duty count verification failed. Entire import rolled back.', 1;

    INSERT INTO dbo.job_reviewers (job_id, reviewer, assigned_at)
    SELECT j.job_id, s.reviewer, @Now
    FROM #SeedReviewers AS s INNER JOIN #ImportedJobs AS j ON j.job_code = s.job_code
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.job_reviewers AS r WITH (UPDLOCK, HOLDLOCK)
        WHERE r.job_id = j.job_id AND r.reviewer = s.reviewer
    );
    SET @ReviewersAdded = @@ROWCOUNT;
    IF EXISTS (
        SELECT 1 FROM #SeedReviewers AS s
        INNER JOIN #ImportedJobs AS j ON j.job_code = s.job_code
        WHERE NOT EXISTS (
            SELECT 1 FROM dbo.job_reviewers AS r
            WHERE r.job_id = j.job_id AND r.reviewer = s.reviewer
        )
    )
        THROW 51031, 'Functional-leader assignment verification failed. Entire import rolled back.', 1;

    COMMIT TRANSACTION;

    SELECT @FamiliesCreated AS job_families_created,
        1 AS jobs_updated, 3 AS jobs_inserted,
        1 AS descriptions_updated, 3 AS descriptions_inserted,
        81 AS original_duties_loaded, 51 AS ai_duties_loaded,
        @ReviewersAdded AS functional_leader_assignments_added;
    SELECT job_code, job_id,
        CASE WHEN job_code = N'2381' THEN N'Updated' ELSE N'Inserted' END AS import_action
    FROM #ImportedJobs ORDER BY job_code;

    DROP TABLE #ImportedJobs;
    DROP TABLE #SeedReviewers;
    DROP TABLE #SeedAiDuties;
    DROP TABLE #SeedOriginalDuties;
    DROP TABLE #SeedDescriptions;
    DROP TABLE #SeedJobs;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF OBJECT_ID('tempdb..#ImportedJobs') IS NOT NULL DROP TABLE #ImportedJobs;
    IF OBJECT_ID('tempdb..#SeedReviewers') IS NOT NULL DROP TABLE #SeedReviewers;
    IF OBJECT_ID('tempdb..#SeedAiDuties') IS NOT NULL DROP TABLE #SeedAiDuties;
    IF OBJECT_ID('tempdb..#SeedOriginalDuties') IS NOT NULL DROP TABLE #SeedOriginalDuties;
    IF OBJECT_ID('tempdb..#SeedDescriptions') IS NOT NULL DROP TABLE #SeedDescriptions;
    IF OBJECT_ID('tempdb..#SeedJobs') IS NOT NULL DROP TABLE #SeedJobs;
    THROW;
END CATCH;
