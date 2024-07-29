SET QUOTED_IDENTIFIER ON;

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_sagpphp_file_summary] @Poffice                  TINYINT,
                                                    @P_Client_Id              VARCHAR(Max),
                                                    @P_Union_Local_Id         VARCHAR(Max),
                                                    @P_Contract_Id            VARCHAR(Max),
                                                    @P_Project_Id             VARCHAR(Max),
                                                    @P_Client_Prod_Job_Num_Id VARCHAR(Max),
                                                    @P_Invoice_From           BIGINT,
                                                    @P_Invoice_To             BIGINT,
                                                    @P_Batch_From             BIGINT,
                                                    @P_Batch_To               BIGINT,
                                                    @P_Invoicedate_From       DATE,
                                                    @P_Invoicedate_To         DATE,
                                                    @P_Checkdate_From         DATE,
                                                    @P_Checkdate_To           DATE,
                                                    @P_Period_End_Date        DATE,
                                                    @P_Eor_Id                 TINYINT,
                                                    @P_User_Id                INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- Development
      DECLARE @V_Benefit_Group_Id VARCHAR(8000)
      DECLARE @V_Benefit_Group VARCHAR(8000)
      DECLARE @Sql NVARCHAR(Max);

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_Client_Prod_Job_Num_Id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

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

      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id BIGINT
        )

      SET @Sql='INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
               + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      /*Read union*/
      CREATE TABLE #tmp_union_id
        (
           union_local_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_union_id Select '
                 + REPLACE(@P_Union_Local_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      /*Read Contract*/
      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_contract_id Select '
                 + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @Poffice = NULL
            SET @P_Client_Id = NULL
            SET @P_Union_Local_Id = NULL
            SET @P_Contract_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Client_Prod_Job_Num_Id = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Batch_From = NULL
            SET @P_Batch_To = NULL
            SET @P_Invoicedate_From = '2013-08-12'
            SET @P_Invoicedate_To = '2013-08-13'
            SET @P_Checkdate_From = NULL
            SET @P_Checkdate_To = NULL
            SET @P_Period_End_Date = NULL
            --    SET pShowAdjustment = 1;    -- 0 - exclude, 1 - include (default), 2 - adjustments only
            SET @P_Eor_Id = '1' -- set to 57 when finished Dev - used for faster 'Database Verify'    
            SET @P_User_Id = 8
        END

      --  ---------------------------------
      --  check parameters/variables
      --  ---------------------------------
      IF @P_Period_End_Date IS NULL
        SET @P_Period_End_Date = GETDATE()

      SET @V_Benefit_Group_Id = 0
      SET @V_Benefit_Group = 'SAGPPHP'
      SET @V_Benefit_Group_Id = (SELECT TOP(1) benefit_group_id
                                 FROM   Capspay.Cc_Benefit_Group
                                 WHERE  benefit_group = @V_Benefit_Group
                                        AND is_deleted = 0)

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#fringe_data') IS NOT NULL
        DROP TABLE #fringe_data

      IF OBJECT_ID('tempdb..#tmpData') IS NOT NULL
        DROP TABLE #tmpdata

      IF OBJECT_ID('tempdb..#rptFile') IS NOT NULL
        DROP TABLE #rptfile

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #rptfile
        (
           cbenegrpid  VARCHAR(50),
           dend        VARCHAR(20),
           nrecs       INT,
           nwages      DECIMAL(18, 2),
           namount     DECIMAL(18, 2),
           -- additional columns for AM variables
           am_ccompany VARCHAR(50),
           am_ctitle   VARCHAR(150)
        )

      --  ----------------------------------
      --  look for fringe transactions based
      --  on check date, invoice, batch...
      --  ----------------------------------
      SELECT     cli.client_id AS idClient,
                 MAX(proj.project_id) AS idProject,
                 ig.invoice_group_id,
                 ps.pay_sheet_id,
                 billing.timecard_header_id,
                 MAX(unLocal.union_local_id) AS idUnionLocal,
                 COALESCE(billing.schedule_occupation_id, tcd.schedule_occupation_id) AS idScheduleOccupation,
                 MAX(unContBenefit.union_code) AS union_code,
                 SUM(isnull(billing.fringe_quantity, 0)) AS gross_wages,
                 CASE
                   WHEN MAX(lu.description) = '%' THEN
                     (billing.fringe_rate * 100)
                   ELSE
                     billing.fringe_rate
                 END AS fringe_rate,
                 MAX(unContBenefit.production_code) AS production_code,
                 isnull(CONVERT(VARCHAR, MAX(hgScheduleOcc.occ_code)), '') AS occ_code,
                 MAX(tcd.g_date) AS work_date,
                 MAX(tcd.hourly_pay_rate) AS hourly_pay_rate,
                 SUM(isnull(billing.fringe_amount, 0)) AS fringe_amount
      INTO       #fringe_data
      FROM       Capspay.Ps_Pay_Sheet ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
                                                   AND ps.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Tc_Fringe billing ON tch.timecard_header_id = billing.timecard_header_id
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Day tcd ON billing.timecard_day_id = tcd.timecard_day_id
                                                AND tcd.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id AND frLine.Is_Info_Only=0
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON COALESCE(billing.schedule_occupation_id, tcd.schedule_occupation_id) = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      LEFT JOIN  Capspay.Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
                                                                          AND unContBenefit.is_deleted = 0
      LEFT JOIN  Capspay.Cc_Benefit_Group bg ON unContBenefit.benefit_group_id = bg.benefit_group_id
                                                AND bg.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = billing.calc_by
      WHERE      ig.eor_id = @P_Eor_Id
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
                 AND (@P_Union_Local_Id IS NULL
                       OR (unLocal.Union_Local_Id IN (SELECT * FROM #tmp_union_id)))
                 AND (@P_Contract_Id IS NULL
                       OR (cont.Contract_Id IN (SELECT * FROM #tmp_contract_id)))
                 AND (cont.contract_name LIKE '%SAG%'
                       OR bg.benefit_group = @V_Benefit_Group
                       OR unLocal.description LIKE '%SAG%'
                       OR unLocal.union_id LIKE '%SAG%')
                 AND ig.is_sent_to_accounting = 1
      GROUP      BY
        cli.client_id,
        ig.invoice_group_id,
        ps.pay_sheet_id,
        billing.timecard_header_id,
        COALESCE(billing.schedule_occupation_id, tcd.schedule_occupation_id),
        billing.fringe_rate

      --  ---------------------------------
      --  initial resultset
      --  ---------------------------------
      SELECT     CASE
                   WHEN isnull(CONVERT(VARCHAR, MAX(pbg.benefit_grp_id)), '') != '' THEN
                     MAX(pbg.benefit_grp_id)
                   WHEN isnull(CONVERT(VARCHAR, MAX(cbg.benefit_grp_id)), '') != '' THEN
                     MAX(cbg.benefit_grp_id)
                   ELSE
                     ''
                 END AS bene_employer_code,
                 COALESCE(MAX(proj.principal_photo_start_date), (SELECT     MIN(tcg.work_start_date)
                                                                 FROM       CapsPay.tc_timecard_gross tcg
                                                                 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                                 INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                                 WHERE      pb.project_id = MAX(ig.project_id))) AS dateStartOfPhoto,
                 MAX(proj.principal_photo_start_date) AS photo_start_date,
                 #fringe_Data.union_code,
                 SUM(isnull(#fringe_Data.gross_wages, 0)) AS gross_wages,
                 #fringe_Data.fringe_rate,
                 SUM(isnull(#fringe_Data.fringe_amount, 0)) AS contrib_amount,
                 COUNT(DISTINCT #fringe_Data.pay_sheet_id) AS recCount,
                 'Session' AS earning_type,
                 MAX(eor.corp_name) AS AM_cCompany,
                 'SAG Producers Pension and Health Plans' AS AM_cTitle
      INTO       #tmpdata
      FROM       #fringe_data
      INNER JOIN Capspay.Pr_Invoice_Group ig ON #fringe_Data.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #fringe_Data.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON ig.office_id = office.office_id
      INNER JOIN Capspay.Cl_Project proj ON #fringe_Data.idproject = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON #fringe_Data.idclient = cli.client_id
      LEFT JOIN  Capspay.Cl_Client_Benefit_Grp cbg ON cli.client_id = cbg.client_id
                                                      AND cbg.benefit_group_id = @V_Benefit_Group_Id
                                                      AND cbg.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project_Benefit_Grp pbg ON proj.project_id = pbg.project_id
                                                       AND pbg.benefit_group_id = @V_Benefit_Group_Id
                                                       AND pbg.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
      WHERE      office.Office_Id = isnull(@Poffice, office.Office_Id)
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Client_Prod_Job_Num_Id IS NULL
                       OR (proj.job_number IN (SELECT client_prod_job_num_id
                                               FROM   #tmp_client_prod_job_num_id)))
      GROUP      BY
        cli.am_customer_num,
        #fringe_Data.union_code,
        #fringe_Data.fringe_rate

      --  ---------------------------------
      --  output (based on the report)
      --  ---------------------------------
      INSERT #rptfile
             (cbenegrpid,
              dend,
              nrecs,
              nwages,
              namount,
              am_ccompany,
              am_ctitle)
      SELECT bene_employer_code,
             format(CONVERT(DATETIME, @P_Period_End_Date), 'MM/dd/yyyy'),
             SUM(reccount),
             SUM(isnull(gross_wages, 0)),
             SUM(isnull(contrib_amount, 0)),
             MAX(am_ccompany) AS AM_cCompany,
             concat(MAX(am_ctitle), ' File Summary Report')
      FROM   #tmpdata
      GROUP  BY
        bene_employer_code

      --,AM_cCompany
      SELECT *
      FROM   #rptfile
      ORDER  BY
        cbenegrpid

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#fringe_data') IS NOT NULL
        DROP TABLE #fringe_data

      IF OBJECT_ID('tempdb..#tmpData') IS NOT NULL
        DROP TABLE #tmpdata

      IF OBJECT_ID('tempdb..#rptFile') IS NOT NULL
        DROP TABLE #rptfile
  ----------------------------------------------------------------------------------------------------
  END 
