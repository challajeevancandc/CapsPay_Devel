SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[rp_sagpphp_new] @P_Office_Id              TINYINT,
                                            @P_Client_Id              VARCHAR(MAX),
                                            @P_Union_Local_Id         VARCHAR(MAX),
                                            @P_Contract_Id            VARCHAR(MAX),
                                            @P_Project_Id             VARCHAR(MAX),
                                            @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
                                            @P_Invoice_From           BIGINT,
                                            @P_Invoice_To             BIGINT,
                                            @P_Batch_From             BIGINT,
                                            @P_Batch_To               BIGINT,
                                            @P_Invoicedate_From       DATE,
                                            @P_Invoicedate_To         DATE,
                                            @P_Checkdate_From         DATE,
                                            @P_Checkdate_To           DATE,
                                            @P_Period_End_Date        VARCHAR(10),
                                            @P_Rptfmt                 VARCHAR(50),
                                            @P_User_Id                BIGINT,
                                            @P_Eor_Id                 TINYINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Sql NVARCHAR(MAX);
      DECLARE @Totalsignatories BIGINT;
      DECLARE @Totalprojects BIGINT;
      DECLARE @Totalperformers BIGINT;
      DECLARE @Totalnumberpayments BIGINT;
      DECLARE @Grosssubject DECIMAL(18, 2);
      DECLARE @Grossamountpaid DECIMAL(18, 2);
      DECLARE @V_VarDate VARCHAR(10);

      SET @V_VarDate = SUBSTRING(@P_Period_End_Date, 0, 3) + '-'
                       + SUBSTRING(@P_Period_End_Date, 3, 2) + '-'
                       + SUBSTRING(@P_Period_End_Date, 5, 4);

      IF @P_Invoice_To IS NULL
        SET @P_Invoice_To = @P_Invoice_From

      IF @P_Batch_To IS NULL
        SET @P_Batch_To = @P_Batch_From

      IF ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Office_Id = NULL;
            SET @P_Client_Id = NULL;
            SET @P_Union_Local_Id = NULL;
            SET @P_Contract_Id = NULL;
            SET @P_Project_Id = NULL;
            SET @P_Client_Prod_Job_Num_Id = NULL;
            SET @P_Invoice_From = NULL;
            SET @P_Invoice_To = NULL;
            SET @P_Batch_From = NULL;
            SET @P_Batch_To = NULL;
            SET @P_Invoicedate_From = '2013-02-01';
            SET @P_Invoicedate_To = '2013-03-31';
            SET @P_Checkdate_From = NULL;
            SET @P_Checkdate_To = NULL;
            SET @P_Period_End_Date = NULL;
            --    SET pShowAdjustment = 1;    -- 0 - exclude, 1 - include (default), 2 - adjustments only
            SET @P_Eor_Id = 57; -- set to 57 when finished Dev - used for faster 'Database Verify'    
            SET @P_User_Id = 8;
        END;

      IF OBJECT_ID('tempdb..#tmp_client_prod_job_num_id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id;

      IF OBJECT_ID('tempdb..#tmp_union_id') IS NOT NULL
        DROP TABLE #tmp_union_id;

      IF OBJECT_ID('tempdb..#tmp_sag_pphp') IS NOT NULL
        DROP TABLE #tmp_sag_pphp

      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(100)
        );

      SET @Sql = 'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '''
                 + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ''' UNION ALL Select ''')
                 + '''';

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_union_id
        (
           union_local_id VARCHAR(20)
        );

      SET @Sql = 'INSERT INTO #tmp_union_id Select '''
                 + REPLACE(@P_Union_Local_Id, ',', ''' UNION ALL Select ''')
                 + '''';

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        )

      SET @Sql='INSERT INTO #tmp_contract_id Select '
               + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      SELECT     NULL AS contributionReport,-- Contribution_Report,
                 --NULL AS Hash_Totals,/*Tag*/
                 CASE
                   WHEN un.union_id = 'SAG-AFTRA' THEN
                     'SAGPH'
                   WHEN un.union_id = 'AFTRA' THEN
                     'AFTRHR'
                   ELSE
                     un.union_id
                 END AS [union],-- [Union],
                 CONVERT(DATE, GETDATE()) AS fileDate,-- File_Date,
                 'CAPS' AS payorName,-- Payor_Name,
                 166245 AS payorId,--	Payor_ID,
                 NULL AS payorState,-- Payor_State,
                 --NULL AS Contract_Information,/*Tag*/
                 NULL AS totalSignatories,-- Total_Signatories,	   
                 NULL AS totalProjects,-- Total_Projects,		   
                 NULL AS totalPerformers,-- Total_Performers,	   
                 NULL AS totalNumberPayments,-- Total_Number_Payments,  
                 NULL AS grossAmountPaid,-- Gross_Amount_Paid,	   
                 1 AS totalChecks,-- Total_Checks,
                 NULL AS grossSubject,-- Gross_Subject,
                 cl.client_name AS signatoryName,-- Signatory_Name,
                 cbg.benefit_grp_id AS signatoryId,-- Signatory_ID,
                 NULL AS signatoryEmployerType,-- Signatory_Employer_Type,
                 cont_type.contract_type AS contract,-- [Contract],
                 NULL AS subContract,-- Subcontract,	 
                 NULL AS contractYear,-- Contract_Year,	 
                 NULL AS contractRange,-- Contract_Range,  
                 --NULL AS Product_Information,/*Tag*/
                 proj.job_number AS productNumber,-- Product_Number,
                 NULL AS ISAN,-- ISAN,  
                 NULL AS EIDR,-- EIDR,  
                 NULL AS SagId,-- SAG_ID,
                 proj.proj_name AS title,-- Title,
                 NULL AS episodeNumber,-- Episode_Number, 
                 NULL AS episodeTitle,-- Episode_Title,	 
                 NULL AS episodeSeason,-- Episode_Season, 
                 NULL AS pilotPresentationStatus,-- [Pilot/Presentation Status],
                 NULL AS tvType,-- TV_Type,
                 ISNULL(proj.principal_photo_start_date, pb.work_start_date) AS principalPhotoDate,--Principal_Photo_Date,
                 NULL AS madeFor,--Made_For,
                 NULL AS length,-- [Length],
                 ig.pay_date AS PPE,
                 NULL AS sessionDateTV,-- Session_Date_TV,			
                 NULL AS reuseDateTV,-- Reuse_Date_TV,				
                 NULL AS marketPaid,-- Market_Paid,				
                 NULL AS payTVInitialExhibition,-- PayTV_Initial_Exhibition,	
                 NULL AS payTVPaymentTriggerDate,-- PayTV_Payment_Trigger_Date,	
                 NULL AS sideLetter,-- Side_Letter,
                 --NULL AS Commercials_Information,/*Tag*/
                 NULL AS ADID,
                 NULL AS ISCI,
                 cl.client_name AS sponsor,-- Sponsor,
                 NULL AS sponsorCode,-- Sponsor_code,
                 NULL AS product,-- Product,
                 NULL AS productCode,-- Product_Code,
                 proj.proj_name AS commercialTitle,-- Commercial_Title,
                 NULL AS MSC,
                 ISNULL(proj.principal_photo_start_date, pb.work_start_date) AS sessionDate,-- Session_Date,
                 NULL AS renegotiatedDate,-- Renegotiated_Date,	
                 NULL AS cyclePeriod,-- Cycle_Period,		
                 NULL AS cyclePeriodUnit,-- Cycle_Period_Unit,	
                 NULL AS cycleBegin,-- Cycle_Begin,		
                 NULL AS cycleEnd,-- Cycle_End,		
                 NULL AS firstFixed,-- First_Fixed,		
                 NULL AS firstAir,-- First_Air,		
                 NULL AS mediaCode,-- Media_Code,		
                 NULL AS mediaType,-- Media_Type,		
                 NULL AS comLength,-- Com_Length,		
                 NULL AS liftID,-- Lift_ID,			
                 NULL AS liftLength,-- Lift_Length,		
                 NULL AS dubDate,-- Dub_Date,			
                 NULL AS majorCities,-- Major_Cities,		
                 NULL AS units,-- Units,			
                 NULL AS unitsUpgrade,-- Units_Upgrade,		
                 NULL AS upgradeCode,-- Upgrade_Code,		
                 NULL AS filmDate,-- Film_Date,		
                 NULL AS filmCity,-- Film_City,		
                 NULL AS filmState,-- Film_State,		
                 NULL AS filmStudio,-- Film_Studio,		
                 NULL AS recordDate,-- Record_Date,		
                 NULL AS recordCity,-- Record_City,		
                 NULL AS recordState,-- Record_State,		
                 NULL AS recordStudio,-- Record_Studio,		
                 NULL AS addendumState,-- Addendum_State,	
                 NULL AS locationUK,-- Location_UK,		
                 NULL AS locationIreland,-- Location_Ireland,	
                 NULL AS locationEurope,-- Location_Europe,	
                 NULL AS locationJapan,-- Location_Japan,	
                 NULL AS locationAsia,-- Location_Asia,		
                 NULL AS locationWorld,-- Location_World,	
                 NULL AS spanish,-- Spanish,			
                 NULL AS useType,-- Use_Type,			
                 NULL AS useDetail,-- Use_Detail,		
                 NULL AS trackID,-- Track_ID,			
                 NULL AS trackLength,-- Track_Length,		
                 NULL AS classAFrom,-- ClassA_From,		
                 NULL AS classATo,-- ClassA_To,		
                 NULL AS fromUse,-- From_Use,			
                 NULL AS toUse,-- To_Use,			
                 NULL AS classANumber,-- ClassA_Number,		
                 NULL AS classADate,-- ClassA_Date,		
                 NULL AS programCode,-- Program_Code,		
                 NULL AS programName,-- [Program_Name],	
                 NULL AS networkCode,-- Network_Code,		
                 NULL AS castLift,-- Cast_Lift,		
                 NULL AS dmaCityCode,-- DMA_City_Code,		
                 NULL AS dmaCity,-- DMA_City,			
                 NULL AS cableCode,-- Cable_Code,		
                 NULL AS cableName,-- Cable_Name,		
                 NULL AS payrollTaxes,-- Payroll_Taxes,		
                 NULL AS handling,-- Handling,			
                 NULL AS canadianTax,-- Canadian_Tax,		
                 NULL AS estimateNumber,-- Estimate_Number,	
                 NULL AS PO,-- PO,				
                 NULL AS AFM1,-- AFM1,			
                 NULL AS AFM2,-- AFM2,			
                 NULL AS castVersion,-- Cast_Version,		
                 NULL AS multiTracking,-- MultiTracking,		
                 NULL AS sweetening,-- Sweetening,		
                 NULL AS spots,-- Spots,	 		
                 --NULL AS Performer_Information,/*Tag*/
                 ps.ssn AS employeeNumber,-- Employee_Number,
                 ps.ssn AS ssn,-- SSN,
                 ps.first_name AS firstname,-- First_name,
                 ps.middle_initial AS middleName,-- Middle_Name,
                 ps.last_name AS lastName,-- Last_Name,
                 loc.fed_id AS loanOutNumber,-- Loan_Out_Number,
                 loc.corp_name AS loanOutName,-- Loan_Out_Name,
                 IIF(sched_occ.is_talent = 1, 'Principal', 'Background') AS performerType,-- Performer_Type,
                 NULL AS performerCategory,-- Performer_Category,		  
                 NULL AS cameraCode,-- Camera_Code,			  
                 NULL AS useFrom,-- Use_From,				  
                 NULL AS useTo,-- Use_To,				  
                 NULL AS minor,-- Minor,				  
                 NULL AS stateCode,-- State_Code,			  
                 NULL AS localCode,-- Local_Code,			  
                 NULL AS agentCode,-- Agent_Code,			  
                 NULL AS beneficiaryName,-- Beneficiary_Name,		  
                 NULL AS beneficiaryID,-- Beneficiary_ID,		  
                 NULL AS beneficiaryEntityName,-- Beneficiary_Entity_Name,	  
                 NULL AS beneficiaryEntityNumber,-- Beneficiary_Entity_Number, 
                 --NULL AS MSC,					 -- duplicated
                 --NULL AS Payment_Information,/*Tag*/
                 inv.invoice_num AS invoiceNumber,-- Invoice_Number,
                 ig.pay_date AS invoiceDate,-- Invoice_Date,
                 NULL AS invoiceType,-- Invoice_Type,	   
                 NULL AS creditInvoice,-- Credit_Invoice,   
                 NULL AS invoiceComments,-- Invoice_Comments, 
                 NULL AS apply,-- Apply,		   
                 NULL AS include,-- [Include],		   
                 NULL AS hoursWorked,-- Hours_Worked,		   
                 NULL AS daysWorked,-- Days_Worked,		   
                 NULL AS paymentCode,-- Payment_Code,		   
                 NULL AS paymentDescription,-- Payment_Description,   
                 NULL AS numberTags,-- Number_Tags,		   
                 '1' AS paymentType,-- Payment_Type,		   
                 '3' AS activityCode,-- Activity_Code,		   
                 tcf.fringe_quantity AS wages,-- Wages
                 NULL AS miscAmount,-- Misc_Amount,		   
                 NULL AS percentageOverScale,-- Percentage_Over_Scale, 
                 tcf.fringe_quantity AS subjecttoPH,-- Subject_to_PH,		   
                 tcf.fringe_amount AS pHContrib,-- PH_Contrib,		   
                 tcf.fringe_rate AS contribPercent,-- Contrib_Percent,	   
                 NULL AS pensionContrib,-- Pension_Contrib,	   
                 NULL AS pensionPercent,-- Pension_Percent,	   
                 NULL AS healthContrib,-- Health_Contrib,	   
                 NULL AS healthPercent,-- Health_Percent,	   
                 NULL AS iacContrib,-- IAC_Contrib,		   
                 NULL AS iacPercent,-- IAC_Percent,		   
                 NULL AS amfContrib,-- AMF_Contrib,		   
                 NULL AS amfPercent,-- AMF_Percent,		   
                 NULL AS ldPercent,-- LD_Percent,		   
                 NULL AS ldAmount,-- LD_Amount,
                 ps.check_number AS checkNumber
      INTO       #tmp_sag_pphp
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe tcf ON tcf.timecard_header_id = tch.timecard_header_id
                                          AND tcf.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                     AND loc.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcf.schedule_occupation_id
                                                             AND sched_occ.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                              AND sched.is_deleted = 0
      INNER JOIN Capspay.Hg_Union_Contract uncont ON uncont.union_contract_id = sched.union_contract_id
                                                     AND uncont.is_deleted = 0
      INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = uncont.contract_id
                                             AND cont.is_deleted = 0
                                             AND (@P_Contract_Id IS NULL
                                                   OR (cont.contract_id IN (SELECT *
                                                                            FROM   #tmp_contract_id)))
      INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = uncont.union_local_id
                                              AND un.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                            AND proj.is_deleted = 0
                                            AND (@P_Project_Id IS NULL
                                                  OR (proj.project_id IN (SELECT *
                                                                          FROM   #tmp_project_id)))
      INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                         AND cl.is_deleted = 0
                                         AND (@P_Client_Id IS NULL
                                               OR (cl.client_id IN (SELECT *
                                                                    FROM   #tmp_client_id)))
      LEFT JOIN  Capspay.Cl_Client_Benefit_Grp cbg ON cbg.client_id = cl.client_id
                                                      AND cbg.is_deleted = 0
      LEFT JOIN  Capspay.Cc_Benefit_Group bg ON bg.benefit_group_id = cbg.benefit_group_id
                                                AND bg.is_deleted = 0
      INNER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                       AND cont_type.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tt.timecard_type_id = tch.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
                                                                          AND unContBenefit.is_deleted = 0
                                                                          AND unContBenefit.benefit_group_id IN (SELECT DISTINCT
                                                                                                                        benefit_group_id
                                                                                                                 FROM   Capspay.Cc_Benefit_Group
                                                                                                                 WHERE  benefit_group = 'SAGPPHP'
                                                                                                                         OR benefit_group = 'AFTRA'
                                                                                                                            AND is_deleted = 0)
      INNER JOIN Capspay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                          AND ofc.is_deleted = 0
      WHERE      ig.is_deleted = 0
                 AND ig.eor_id = @P_Eor_Id
                 AND (@P_Office_Id IS NULL
                       OR ofc.office_id = @P_Office_Id)
                 AND (@P_Client_Id IS NULL
                       OR (cl.client_id IN (SELECT *
                                            FROM   #tmp_client_id)))
                 AND (@P_Contract_Id IS NULL
                       OR (cont.contract_id IN (SELECT *
                                                FROM   #tmp_contract_id)))
                 AND (@P_Union_Local_Id IS NULL
                       OR (un.union_id IN (SELECT *
                                           FROM   #tmp_union_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@P_Client_Prod_Job_Num_Id IS NULL
                       OR (proj.job_number IN (SELECT *
                                               FROM   #tmp_client_prod_job_num_id)))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_From IS NULL
                       OR (tch.batch_id >= @P_Batch_From
                           AND tch.batch_id <= @P_Batch_To))
                 AND (@P_Invoicedate_From IS NULL
                       OR (ig.pay_date >= @P_Invoicedate_From
                           AND ig.pay_date <= @P_Invoicedate_To))
                 AND (@P_Checkdate_From IS NULL
                       OR (ps.pay_date >= @P_Checkdate_From
                           AND ps.pay_date <= @P_Checkdate_To))
                 AND ig.is_sent_to_accounting = 1
                 AND (cont.contract_name LIKE '%SAG%'
                       OR un.union_id LIKE '%SAG%'
                       OR un.description LIKE '%SAG%'
                       OR cont.contract_name LIKE '%AFTRA%'
                       OR un.union_id LIKE '%AFTRA%'
                       OR un.description LIKE '%AFTRA%');

      SELECT     DISTINCT
                 ig.invoice_group_id
      INTO       #tmp_inv_num
      FROM       CapsPay.Tc_Timecard_Gross tcg
      JOIN       CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                   AND tch.is_deleted = 0
      JOIN       CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
      JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0
      JOIN       CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ps.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                             AND sched_occ.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                              AND sched.is_deleted = 0
      INNER JOIN Capspay.Hg_Union_Contract uncont ON uncont.union_contract_id = sched.union_contract_id
                                                     AND uncont.is_deleted = 0
      JOIN       CapsPay.Cl_Project proj ON proj.project_id = ig.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = uncont.contract_id
                                             AND cont.is_deleted = 0
                                             AND (@P_Contract_Id IS NULL
                                                   OR (cont.contract_id IN (SELECT *
                                                                            FROM   #tmp_contract_id)))
      INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = uncont.union_local_id
                                              AND un.is_deleted = 0
      WHERE      tcg.is_deleted = 0
                 AND (@P_Office_Id IS NULL
                       OR ig.office_id = @P_Office_Id)
                 AND (@P_Client_Id IS NULL
                       OR (ig.client_id IN (SELECT *
                                            FROM   #tmp_client_id)))
                 AND (@P_Contract_Id IS NULL
                       OR (cont.contract_id IN (SELECT *
                                                FROM   #tmp_contract_id)))
                 AND (@P_Union_Local_Id IS NULL
                       OR (un.union_id IN (SELECT *
                                           FROM   #tmp_union_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@P_Client_Prod_Job_Num_Id IS NULL
                       OR (proj.job_number IN (SELECT *
                                               FROM   #tmp_client_prod_job_num_id)))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_From IS NULL
                       OR (tch.batch_id >= @P_Batch_From
                           AND tch.batch_id <= @P_Batch_To))
                 AND (@P_Invoicedate_From IS NULL
                       OR (ig.pay_date >= @P_Invoicedate_From
                           AND ig.pay_date <= @P_Invoicedate_To))
                 AND (@P_Checkdate_From IS NULL
                       OR (ps.pay_date >= @P_Checkdate_From
                           AND ps.pay_date <= @P_Checkdate_To))
                 AND ig.is_sent_to_accounting = 1
                 AND (cont.contract_name LIKE '%SAG%'
                       OR cont.contract_name LIKE '%AFTRA%'
                       OR un.union_id LIKE '%SAG%'
                       OR un.description LIKE '%SAG%'
                       OR cont.contract_name LIKE '%AFTRA%'
                       OR un.union_id LIKE '%AFTRA%'
                       OR un.description LIKE '%AFTRA%')

      SELECT @Grosssubject = SUM(earnings_total)
      FROM   (SELECT SUM(tcg.g_gross) AS earnings_total
              FROM   CapsPay.Tc_Timecard_Gross tcg
              JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                       AND tch.is_deleted = 0
              JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND ps.is_deleted = 0
              JOIN   #tmp_inv_num inv ON inv.invoice_group_id = ps.invoice_group_id
              WHERE  tcg.is_deleted = 0
              UNION ALL
              SELECT ISNULL(SUM(tcg.other_pay_total_gross), 0) AS earnings_total
              FROM   CapsPay.Tc_Other_Pay tcg
              JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                       AND tch.is_deleted = 0
              JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND ps.is_deleted = 0
              JOIN   #tmp_inv_num inv ON inv.invoice_group_id = ps.invoice_group_id
              WHERE  tcg.is_deleted = 0) AS a

      SELECT @Grossamountpaid = SUM(ps.net_amount)
      FROM   CapsPay.Ps_Pay_Sheet ps
      JOIN   #tmp_inv_num inv ON inv.invoice_group_id = ps.invoice_group_id
      WHERE  ps.is_deleted = 0

      SELECT @Totalsignatories = COUNT(DISTINCT signatoryname),
             @Totalprojects = COUNT(DISTINCT title),
             @Totalperformers = COUNT(DISTINCT employeenumber),
             @Totalnumberpayments = COUNT(DISTINCT checknumber)
      -- @Grossamountpaid = SUM(phcontrib)
      FROM   #tmp_sag_pphp

      UPDATE #tmp_sag_pphp
      SET    totalsignatories = @Totalsignatories,
             totalprojects = @Totalprojects,
             totalperformers = @Totalperformers,
             totalnumberpayments = @Totalnumberpayments,
             grosssubject = @Grosssubject,
             grossamountpaid = @Grossamountpaid

      SELECT *
      FROM   #tmp_sag_pphp
      ORDER  BY
        contract,
        productnumber,
        employeenumber,
        invoicenumber

      IF OBJECT_ID('tempdb..#tmp_client_prod_job_num_id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id;

      IF OBJECT_ID('tempdb..#tmp_union_id') IS NOT NULL
        DROP TABLE #tmp_union_id;

      IF OBJECT_ID('tempdb..#tmp_sag_pphp') IS NOT NULL
        DROP TABLE #tmp_sag_pphp
  END;

GO 
