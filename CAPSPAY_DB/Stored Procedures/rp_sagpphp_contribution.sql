SET QUOTED_IDENTIFIER OFF

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_sagpphp_contribution] @P_Office_Id         INT,
                                                     @P_Client_Id         VARCHAR(MAX),
                                                     @P_Union_Local_Id    VARCHAR(MAX),
                                                     @P_Contract_Id       VARCHAR(MAX),
                                                     @P_Project_Id        VARCHAR(MAX),
                                                     @P_Job_Num           VARCHAR(MAX),
                                                     @P_Invoice_Num_From  BIGINT,
                                                     @P_Invoice_Num_To    BIGINT,
                                                     @P_Batch_Id_From     BIGINT,
                                                     @P_Batch_Id_To       BIGINT,
                                                     @P_Invoice_Date_From DATE,
                                                     @P_Invoice_Date_To   DATE,
                                                     @P_Check_Date_From   DATE,
                                                     @P_Check_Date_To     DATE,
                                                     @P_Period_End_Date   DATE,
                                                     @P_Eor_Id            SMALLINT,
                                                     @P_User_Id           INTEGER
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      /*
      EXECUTE CapsPay.rp_sagpphp_contribution
      @P_Office_Id = NULL, -- int
      @P_Client_Id = NULL, -- varchar(max)
      @P_Union_Local_Id = NULL, -- varchar(max)
      @P_Contract_Id = NULL, -- varchar(max)
      @P_Project_Id = NULL, -- varchar(max)
      @P_Job_Num = NULL, -- varchar(max)
      @P_Invoice_Num_From = NULL, -- bigint
      @P_Invoice_Num_To = NULL, -- bigint
      @P_Batch_Id_From = NULL, -- bigint
      @P_Batch_Id_To = NULL, -- bigint
      @P_Invoice_Date_From = NULL, -- date
      @P_Invoice_Date_To = NULL, -- date
      @P_Check_Date_From = '2015-01-05', -- date
      @P_Check_Date_To = '2015-01-15', -- date
      @P_Period_End_Date = NULL, -- date
      @P_Eor_Id = 1, -- smallint
      @P_User_Id = 6737 -- int
      */
      DECLARE @Swgv_Benefit_Group_Id SMALLINT
      DECLARE @Swgv_Benefit_Group VARCHAR(50)
      DECLARE @Sql NVARCHAR(MAX);

      IF ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Office_Id = NULL
            SET @P_Client_Id = NULL
            SET @P_Union_Local_Id = NULL
            SET @P_Contract_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Job_Num = NULL
            SET @P_Invoice_Num_From = NULL
            SET @P_Invoice_Num_To = NULL
            SET @P_Batch_Id_From = NULL
            SET @P_Batch_Id_To = NULL
            SET @P_Invoice_Date_From = '2013-02-01'
            SET @P_Invoice_Date_To = '2013-03-31'
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Period_End_Date = NULL
            SET @P_Eor_Id = 57
            SET @P_User_Id = 8
        END

      --  ---------------------------------
      --  check parameters/variables
      --  ---------------------------------
      IF @P_Period_End_Date IS NULL
        SET @P_Period_End_Date = GETDATE()

      SET @Swgv_Benefit_Group_Id = 0
      SET @Swgv_Benefit_Group = 'SAGPPHP'
      SET @Swgv_Benefit_Group_Id = (SELECT TOP(1) benefit_group_id
                                    FROM   Capspay.Cc_Benefit_Group
                                    WHERE  benefit_group = @Swgv_Benefit_Group
                                           AND is_deleted = 0)

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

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

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      /*Read Contract*/
      CREATE TABLE #tmp_job_num
        (
           job_num VARCHAR(50)
        );

      SET @Sql = 'INSERT INTO #tmp_job_Num Select '
                 + REPLACE(@P_Job_Num, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmp_fringe_data') IS NOT NULL
        DROP TABLE #tmp_fringe_data

      IF OBJECT_ID('tempdb..#tmp_data') IS NOT NULL
        DROP TABLE #tmp_data

      IF OBJECT_ID('tempdb..#tmp_rpt_contrib') IS NOT NULL
        DROP TABLE #tmp_rpt_contrib

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmp_rpt_contrib
        (
           cunioncode   VARCHAR(20),
           earning_type VARCHAR(50),-- replaces lsession
           djobstart    DATE,
           nwages       DECIMAL(18, 2),
           nrate        DECIMAL(10, 2),
           namount      DECIMAL(18, 2),
           -- additional columns for AM variables
           am_ccompany  VARCHAR(150),
           am_ctitle    VARCHAR(150)
        )

      --  ----------------------------------
      --  look for fringe transactions based
      --  on check date, invoice, batch...
      --  ----------------------------------
      SELECT     MAX(cli.client_id) AS idClient,
                 MAX(proj.project_id) AS idProject,
                 inv_grp.invoice_group_id AS idinvoice_group,
                 MAX(batch.work_start_date) AS Work_Start_Date,
                 sheet.pay_sheet_id,
                 NULL AS idpay_card,
                 billing.timecard_header_id,
                 MAX(unLocal.union_local_id) AS idUnionLocal,
                 COALESCE(billing.schedule_occupation_id, tcDay.schedule_occupation_id) AS idScheduleOccupation,
                 MAX(CASE
                       WHEN tcDay.g_date > tch.start_of_week THEN
                         tcDay.g_date
                       ELSE
                         tch.start_of_week
                     END) AS payroll_end_date,
                 MAX(unContBenefit.union_code) AS union_code,
                 SUM(ISNULL(billing.fringe_quantity, 0)) AS gross_wages,
                 CASE
                   WHEN MAX(lu.description) = '%' THEN
                     (billing.fringe_rate * 100)
                   ELSE
                     billing.fringe_rate
                 END AS fringe_rate,
                 MAX(unContBenefit.production_code) AS production_code,
                 ISNULL(MAX(hgScheduleOcc.occ_code), '') AS occ_code,
                 MAX(tcDay.g_date) AS work_date,
                 MAX(tcDay.hourly_pay_rate) AS hourly_pay_rate,
                 SUM(ISNULL(billing.fringe_amount, 0)) AS fringe_amount
      INTO       #tmp_fringe_data
      FROM       Capspay.Ps_Pay_Sheet sheet
      INNER JOIN Capspay.Tc_Timecard_Header tch ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
                                                   AND sheet.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON tch.batch_id = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Tc_Fringe billing ON tch.timecard_header_id = billing.timecard_header_id
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Day tcDay ON tch.timecard_header_id = tcDay.timecard_header_id
                                                  AND billing.timecard_day_id = tcDay.timecard_day_id
                                                  AND tcDay.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
      -- *D            AND frLine.Is_Deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      -- *D            AND frType.Is_Deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON COALESCE(billing.schedule_occupation_id, tcDay.schedule_occupation_id) = hgScheduleOcc.schedule_occupation_id
      -- *D            AND hgScheduleOcc.Is_Deleted = 0 
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      -- *D            AND hgSchedule.Is_Deleted = 0 
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      -- *D            AND unCont.Is_Deleted = 0 
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      -- *D            AND unLocal.Is_Deleted = 0
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      -- *D            AND cont.Is_Deleted = 0 
      LEFT JOIN  Capspay.Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
                                                                          AND unContBenefit.is_deleted = 0
      LEFT JOIN  Capspay.Cc_Benefit_Group benrfit_group ON unContBenefit.benefit_group_id = benrfit_group.benefit_group_id
                                                           AND benrfit_group.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = billing.calc_by
      WHERE      inv_grp.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Num_From IS NULL
                       OR inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_From)
                 AND (@P_Batch_Id_From IS NULL
                       OR tch.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To)
                 AND (@P_Invoice_Date_From IS NULL
                       OR inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                 AND (@P_Check_Date_From IS NULL
                       OR sheet.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                 AND (@P_Union_Local_Id IS NULL
                       OR unLocal.union_id IN (SELECT union_local_id
                                               FROM   #tmp_union_id))
                 AND (@P_Contract_Id IS NULL
                       OR cont.contract_id IN (SELECT contract_id
                                               FROM   #tmp_contract_id))
                 AND (cont.contract_name LIKE '%SAG%'
                       OR benrfit_group.benefit_group = @Swgv_Benefit_Group
                       OR unLocal.description LIKE '%SAG%'
                       OR unLocal.union_id LIKE '%SAG%')
                 AND inv_grp.is_sent_to_accounting = 1
      GROUP      BY
        inv_grp.invoice_group_id,
        sheet.pay_sheet_id,
        billing.timecard_header_id,
        COALESCE(billing.schedule_occupation_id, tcDay.schedule_occupation_id),
        billing.fringe_rate

      --ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  ---------------------------------
      --  initial resultset
      --  ---------------------------------
      SELECT     ISNULL(cbg.benefit_grp_id, '') AS bene_employer_code,
                 MAX(ISNULL(proj.principal_photo_start_date, #tmp_Fringe_Data.work_start_date)) AS photo_start_date,
                 --    proj.principal_photo_start_date AS photo_start_date,
                 MAX(#tmp_Fringe_Data.payroll_end_date) AS payroll_end_date,
                 MAX(#tmp_Fringe_Data.union_code) AS union_code,
                 SUM(ISNULL(#tmp_Fringe_Data.gross_wages, 0)) AS gross_wages,
                 #tmp_Fringe_Data.fringe_rate,
                 SUM(ISNULL(#tmp_Fringe_Data.fringe_amount, 0)) AS contrib_amount,
                 'Session' AS earning_type,
                 MAX(eor.corp_name) AS AM_cCompany,
                 'SAG Producers Pension and Health Plans' AS AM_cTitle
      INTO       #tmp_data
      FROM       #tmp_fringe_data
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON #tmp_Fringe_Data.idinvoice_group = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      --INNER JOIN Pc_Pay_Card payCard ON #tmp_Fringe_Data.idpay_card = tch.Idpay_card
      --                                  AND tch.Is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
      -- *D            AND office.Is_Deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON #tmp_Fringe_Data.idproject = proj.project_id
      -- *D            AND proj.Is_Deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON #tmp_Fringe_Data.idclient = cli.client_id
      -- *D            AND cli.Is_Deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Benefit_Grp cbg ON cli.client_id = cbg.client_id
                                                      AND cbg.benefit_group_id = @Swgv_Benefit_Group_Id
                                                      AND cbg.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
      -- *D            AND eor.Is_Deleted = 0
      WHERE      office.office_id = ISNULL(@P_Office_Id, office.office_id)
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Job_Num IS NULL
                       OR (proj.job_number IN (SELECT job_num
                                               FROM   #tmp_job_num)))
      GROUP      BY
        ISNULL((cbg.benefit_grp_id), ''),
        cli.am_customer_num,
        #tmp_Fringe_Data.union_code,
        #tmp_Fringe_Data.fringe_rate

      --  ---------------------------------
      --  output 
      --  ---------------------------------
      INSERT #tmp_rpt_contrib
             (cunioncode,
              earning_type,
              djobstart,
              nwages,
              nrate,
              namount,
              am_ccompany,
              am_ctitle)
      SELECT union_code,
             earning_type,
             photo_start_date,
             SUM(ISNULL(gross_wages, 0)),
             fringe_rate,
             SUM(ISNULL(contrib_amount, 0)),
             MAX(am_ccompany) AS AM_cCompany,
             CONCAT(MAX(am_ctitle), ' Contribution Report')
      FROM   #tmp_data
      GROUP  BY
        union_code,
        earning_type,
        photo_start_date,
        fringe_rate

      --,AM_cCompany
      SELECT cunioncode,
             earning_type,
             djobstart,
             nwages,
             nrate,
             namount,
             am_ccompany,
             am_ctitle
      FROM   #tmp_rpt_contrib
      ORDER  BY
        cunioncode,
        earning_type,
        djobstart,
        nrate

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_union_id') IS NOT NULL
        DROP TABLE #tmp_union_id;

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmp_job_num') IS NOT NULL
        DROP TABLE #tmp_job_num;

      IF OBJECT_ID('tempdb..#tmp_fringe_data') IS NOT NULL
        DROP TABLE #tmp_fringe_data

      IF OBJECT_ID('tempdb..#tmp_data') IS NOT NULL
        DROP TABLE #tmp_data

      IF OBJECT_ID('tempdb..#tmp_rpt_contrib') IS NOT NULL
        DROP TABLE #tmp_rpt_contrib
  ----------------------------------------------------------------------------------------------------
  END

GO 
