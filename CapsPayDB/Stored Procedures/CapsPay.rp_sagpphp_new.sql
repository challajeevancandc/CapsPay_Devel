SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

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
            SET @P_Eor_Id = 57;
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

      SELECT     NULL AS contributionReport,
                 CASE
                   WHEN un.union_id = 'SAG-AFTRA' THEN
                     'SAGPH'
                   WHEN un.union_id = 'AFTRA' THEN
                     'AFTRHR'
                   ELSE
                     un.union_id
                 END AS [union],
                 CONVERT(DATE, GETDATE()) AS fileDate,
                 'CAPS' AS payorName,
                 166245 AS payorId,
                 NULL AS payorState,
                 NULL AS totalSignatories,
                 NULL AS totalProjects,
                 NULL AS totalPerformers,
                 NULL AS totalNumberPayments,
                 NULL AS grossAmountPaid,
                 1 AS totalChecks,
                 NULL AS grossSubject,
                 cl.client_name AS signatoryName,
                 cbg.benefit_grp_id AS signatoryId,
                 NULL AS signatoryEmployerType,
                 cont_type.contract_type AS contract,
                 NULL AS subContract,
                 NULL AS contractYear,
                 NULL AS contractRange,
                 proj.job_number AS productNumber,
                 NULL AS ISAN,
                 NULL AS EIDR,
                 NULL AS SagId,
                 proj.proj_name AS title,
                 NULL AS episodeNumber,
                 NULL AS episodeTitle,
                 NULL AS episodeSeason,
                 NULL AS pilotPresentationStatus,
                 NULL AS tvType,
                 ISNULL(proj.principal_photo_start_date, pb.work_start_date) AS principalPhotoDate,
                 NULL AS madeFor,
                 NULL AS length,
                 ig.pay_date AS PPE,
                 NULL AS sessionDateTV,
                 NULL AS reuseDateTV,
                 NULL AS marketPaid,
                 NULL AS payTVInitialExhibition,
                 NULL AS payTVPaymentTriggerDate,
                 NULL AS sideLetter,
                 NULL AS ADID,
                 NULL AS ISCI,
                 cl.client_name AS sponsor,
                 NULL AS sponsorCode,
                 NULL AS product,
                 NULL AS productCode,
                 proj.proj_name AS commercialTitle,
                 NULL AS MSC,
                 ISNULL(proj.principal_photo_start_date, pb.work_start_date) AS sessionDate,
                 NULL AS renegotiatedDate,
                 NULL AS cyclePeriod,
                 NULL AS cyclePeriodUnit,
                 NULL AS cycleBegin,
                 NULL AS cycleEnd,
                 NULL AS firstFixed,
                 NULL AS firstAir,
                 NULL AS mediaCode,
                 NULL AS mediaType,
                 NULL AS comLength,
                 NULL AS liftID,
                 NULL AS liftLength,
                 NULL AS dubDate,
                 NULL AS majorCities,
                 NULL AS units,
                 NULL AS unitsUpgrade,
                 NULL AS upgradeCode,
                 NULL AS filmDate,
                 NULL AS filmCity,
                 NULL AS filmState,
                 NULL AS filmStudio,
                 NULL AS recordDate,
                 NULL AS recordCity,
                 NULL AS recordState,
                 NULL AS recordStudio,
                 NULL AS addendumState,
                 NULL AS locationUK,
                 NULL AS locationIreland,
                 NULL AS locationEurope,
                 NULL AS locationJapan,
                 NULL AS locationAsia,
                 NULL AS locationWorld,
                 NULL AS spanish,
                 NULL AS useType,
                 NULL AS useDetail,
                 NULL AS trackID,
                 NULL AS trackLength,
                 NULL AS classAFrom,
                 NULL AS classATo,
                 NULL AS fromUse,
                 NULL AS toUse,
                 NULL AS classANumber,
                 NULL AS classADate,
                 NULL AS programCode,
                 NULL AS programName,
                 NULL AS networkCode,
                 NULL AS castLift,
                 NULL AS dmaCityCode,
                 NULL AS dmaCity,
                 NULL AS cableCode,
                 NULL AS cableName,
                 NULL AS payrollTaxes,
                 NULL AS handling,
                 NULL AS canadianTax,
                 NULL AS estimateNumber,
                 NULL AS PO,
                 NULL AS AFM1,
                 NULL AS AFM2,
                 NULL AS castVersion,
                 NULL AS multiTracking,
                 NULL AS sweetening,
                 NULL AS spots,
                 ps.ssn AS employeeNumber,
                 ps.ssn AS ssn,
                 ps.first_name AS firstname,
                 ps.middle_initial AS middleName,
                 ps.last_name AS lastName,
                 loc.fed_id AS loanOutNumber,
                 loc.corp_name AS loanOutName,
                 IIF(sched_occ.is_talent = 1, 'Principal', 'Background') AS performerType,
                 NULL AS performerCategory,
                 NULL AS cameraCode,
                 NULL AS useFrom,
                 NULL AS useTo,
                 NULL AS minor,
                 NULL AS stateCode,
                 NULL AS localCode,
                 NULL AS agentCode,
                 NULL AS beneficiaryName,
                 NULL AS beneficiaryID,
                 NULL AS beneficiaryEntityName,
                 NULL AS beneficiaryEntityNumber,
                 inv.invoice_num AS invoiceNumber,
                 ig.pay_date AS invoiceDate,
                 NULL AS invoiceType,
                 NULL AS creditInvoice,
                 NULL AS invoiceComments,
                 NULL AS apply,
                 NULL AS include,
                 NULL AS hoursWorked,
                 NULL AS daysWorked,
                 NULL AS paymentCode,
                 NULL AS paymentDescription,
                 NULL AS numberTags,
                 '1' AS paymentType,
                 '3' AS activityCode,
                 tcf.fringe_quantity AS wages,
                 NULL AS miscAmount,
                 NULL AS percentageOverScale,
                 tcf.fringe_quantity AS subjecttoPH,
                 tcf.fringe_amount AS pHContrib,
                 tcf.fringe_rate AS contribPercent,
                 NULL AS pensionContrib,
                 NULL AS pensionPercent,
                 NULL AS healthContrib,
                 NULL AS healthPercent,
                 NULL AS iacContrib,
                 NULL AS iacPercent,
                 NULL AS amfContrib,
                 NULL AS amfPercent,
                 NULL AS ldPercent,
                 NULL AS ldAmount,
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
