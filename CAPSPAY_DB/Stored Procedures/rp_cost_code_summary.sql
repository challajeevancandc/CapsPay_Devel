SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

CREATE PROCEDURE [CapsPay].[rp_cost_code_summary] @P_Office             VARCHAR(50),
                                                 @P_Client_Id          VARCHAR(50),
                                                 @P_Project_Id         VARCHAR(50),
                                                 @P_Invoice_Group_From VARCHAR(50),
                                                 @P_Invoice_Group_To   VARCHAR(50),
                                                 @P_Invoice_From       VARCHAR(50),
                                                 @P_Invoice_To         VARCHAR(50),
                                                 @P_Cpjob_Id           VARCHAR(50),
                                                 @P_Batch_From         VARCHAR(50),
                                                 @P_Batch_To           VARCHAR(50),
                                                 @P_Invoice_Date_From  VARCHAR(50),
                                                 @P_Invoice_Date_To    VARCHAR(50),
                                                 @P_Work_Date_From     VARCHAR(50),
                                                 @P_Work_Date_To       VARCHAR(50),
                                                 @P_Aggregate_By       VARCHAR(50),
                                                 @P_Print_Params       VARCHAR(1),
                                                 @P_Eor                BIGINT,
                                                 @P_User_Id            BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      /* 
      
      EXEC [CapsPay].[rp_cost_code_summary] @P_Office            = null,
                                                 @P_Client_Id       = null,
                                                 --@P_Client_To         = null,
                                                 @P_Project_Id      = null,
                                                 --@P_Project_To        = null,
                                                 @P_Invoice_Group_From = null,
                                                 @P_Invoice_Group_To   = null,
                                                 @P_Invoice_From      = '1000599302',
                                                 @P_Invoice_To        = '1000599302',
                                                 @P_Cpjob_Id        = null,
                                                 --@P_Cpjob_To          = null,
                                                 @P_Batch_From        = null,
                                                 @P_Batch_To          = null,
                                                 @P_Invoice_Date_From  = null,
                                                 @P_Invoice_Date_To    = null,
                                                 @P_Work_Date_From     = null,
                                                 @P_Work_Date_To       = null,
                                                 @P_Aggregate_By       = 'Invoice',
                                                 @P_Print_Params       = 0,
                                                 @P_Eor               = 1,
                                                 @P_User_Id            = 7003
      
      
      
      */
      DECLARE @V_Param_Str VARCHAR(8000)
      DECLARE @V_Office_Id VARCHAR(50)
      DECLARE @V_User_Name VARCHAR(50)
      DECLARE @V_Eor_Name VARCHAR(50)
      DECLARE @V_Logo_Path VARCHAR(50)
      DECLARE @V_Report_Title VARCHAR(50)
      DECLARE @V_Timecard_Header_Id AS Capspay.UTP_TBL_ID
      DECLARE @V_Gross_Lines AS Capspay.UTP_TBL_GROSS_LINES
      DECLARE @V_Sql NVARCHAR(Max);

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      CREATE TABLE #tmp_cpjn_id
        (
           cpjn_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_cpjn_id Select '
                 + REPLACE(@P_Cpjob_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from report design, not Application
        BEGIN
            SET @P_Office = NULL
            SET @P_Client_Id = NULL
            --SET @P_Client_To = NULL
            SET @P_Project_Id = NULL
            --SET @P_Project_To = NULL
            SET @P_Invoice_Group_From = 323
            SET @P_Invoice_Group_To = 323
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Cpjob_Id = NULL
            --SET @P_Cpjob_To = NULL
            SET @P_Batch_From = NULL
            SET @P_Batch_To = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Eor = '57' -- set to 57 when finished with dev
            SET @P_User_Id = 8
        END

      --  -----------------------------------
      --  check for valid parameters
      --  -----------------------------------
      --  default to 'Invoice'
      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Invoice' -- 'Invoice', 'Project' or 'CPJN' 
      IF isnull(@P_Cpjob_Id, '') != ''
         AND ((SELECT COUNT(cpjn_id)
               FROM   #tmp_cpjn_id) = 1)
        SET @P_Aggregate_By = 'CPJN'

      --  Parameter/criteria string
      SET @V_Param_Str = ''

      IF @P_Office IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Office: ', @P_Office, ';    ')

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client: ', @P_Client_Id, ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Project: ', @P_Project_Id, ';    ')
        END

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Group: ', @P_Invoice_Group_From)

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @V_Param_Str =concat(@V_Param_Str, ';    ')
        END

      IF @P_Cpjob_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client Production Job: ', @P_Cpjob_Id, ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Batch: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Date: ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Invoice_Date_From), 100))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Invoice_Date_To), 100), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Work Date: ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Work_Date_From), 100))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Work_Date_To), 100), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      --  Variables/Temp tables 
      SET @V_Office_Id = (SELECT office_id
                          FROM   Capspay.Ax_Office
                          WHERE  process_center_name = @P_Office
                                 AND is_deleted = 0)
      SET @V_User_Name = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)
      SET @V_Eor_Name = (SELECT corp_name
                         FROM   Capspay.Aa_Eor
                         WHERE  eor_id = @P_Eor
                                AND is_deleted = 0)
      SET @V_Logo_Path = (SELECT isnull(CONVERT(VARCHAR, logo_path), '')
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor
                                 AND is_deleted = 0)
      SET @V_Report_Title = 'COST CODE SUMMARY REPORT'

      --  -----------------------------------
      --  temp tables and variables
      --  -----------------------------------
      IF OBJECT_ID('tempdb..#tmp_CR_Keys') IS NOT NULL
        DROP TABLE #tmp_cr_keys

      IF OBJECT_ID('tempdb..#tmp_CR_Keys2') IS NOT NULL
        DROP TABLE #tmp_cr_keys2

      IF OBJECT_ID('tempdb..#tmp_CR_Keys0') IS NOT NULL
        DROP TABLE #tmp_cr_keys0

      IF OBJECT_ID('tempdb..#tmp_CR_Tx') IS NOT NULL
        DROP TABLE #tmp_cr_tx

      IF OBJECT_ID('tempdb..#tmp_CR_Agg') IS NOT NULL
        DROP TABLE #tmp_cr_agg

      IF OBJECT_ID('tempdb..#tmp_Pivot') IS NOT NULL
        DROP TABLE #tmp_pivot

      IF OBJECT_ID('tempdb..#tmp_Invoice') IS NOT NULL
        DROP TABLE #tmp_invoice

      IF OBJECT_ID('tempdb..#tmp_CR_Register') IS NOT NULL
        DROP TABLE #tmp_cr_register

      IF OBJECT_ID('tempdb..#tmp_Result') IS NOT NULL
        DROP TABLE #tmp_result

      IF OBJECT_ID('tempdb..#wc_State_effective') IS NOT NULL
        DROP TABLE #wc_state_effective

      IF OBJECT_ID('tempdb..#tmp_CC') IS NOT NULL
        DROP TABLE #tmp_cc

      CREATE TABLE #tmp_cr_tx
        (
           idtable               BIGINT IDENTITY,
           idtimecard_header     BIGINT,
           idinvoice             BIGINT,
           idpay_sheet           BIGINT,
           tx_type               CHAR(2),
           tx_col                VARCHAR(50),
           tx_occ_code           VARCHAR(50),
           tx_occ_description    VARCHAR(100),
           tx_work_state         VARCHAR(50),
           tx_union_name         VARCHAR(100),
           idclient_prod_job_num BIGINT,
           tk1_val               VARCHAR(50),
           tk2_val               VARCHAR(50),
           tk3_val               VARCHAR(50),
           tk4_val               VARCHAR(50),
           tk5_val               VARCHAR(50),
           tk6_val               VARCHAR(50),
           tk7_val               VARCHAR(50),
           tk8_val               VARCHAR(50),
           tk9_val               VARCHAR(50),
           tk10_val              VARCHAR(50),
           tx_cost_code          VARCHAR(100),
           tx_work_start         DATE,
           tx_work_end           DATE,
           tx_description        VARCHAR(100),
           tx_units              DECIMAL(18, 2),
           tx_rate               DECIMAL(20, 6),
           tx_rate_type          VARCHAR(20),
           tx_scale              DECIMAL(18, 2),
           tx_amount             DECIMAL(20, 2),
           tx_sort               VARCHAR(50),
           rownum                BIGINT NULL,
           PRIMARY KEY(idtable)
        )

      CREATE INDEX Idx_tmpcrtx_idtimecard_header
        ON #tmp_cr_tx(idtimecard_header)

      CREATE INDEX Idx_tmpcrtx_idpay_sheet
        ON #tmp_cr_tx(idpay_sheet)

      CREATE TABLE #tmp_cr_agg
        (
           idtable               BIGINT IDENTITY,
           idclient              BIGINT,
           idinvoice             BIGINT,
           idclient_prod_job_num BIGINT,
           category_code         VARCHAR(50),
           category_desc         VARCHAR(100),
           cost_code             VARCHAR(50),
           cost_code_desc        VARCHAR(100),
           idpay_sheet           BIGINT,
           tx_type               CHAR(2),
           tx_col                VARCHAR(50),
           tx_occ_code           VARCHAR(50),
           tx_occ_description    VARCHAR(150),
           tx_cc_occupation      VARCHAR(150),
           tx_work_state         VARCHAR(50),
           tx_union_name         VARCHAR(50),
           tx_cost_code          VARCHAR(100),
           tx_work_start         DATE,
           tx_work_end           DATE,
           tk1_val               VARCHAR(50),
           tk2_val               VARCHAR(50),
           tk3_val               VARCHAR(50),
           tk4_val               VARCHAR(50),
           tk5_val               VARCHAR(50),
           tk6_val               VARCHAR(50),
           tk7_val               VARCHAR(50),
           tk8_val               VARCHAR(50),
           tk9_val               VARCHAR(50),
           tk10_val              VARCHAR(50),
           tx_description        VARCHAR(100),
           tx_units              DECIMAL(18, 2),
           tx_rate               DECIMAL(20, 6),
           tx_rate_type          VARCHAR(20),
           tx_scale              DECIMAL(18, 2),
           tx_amount             DECIMAL(20, 2),
           tx_sort               VARCHAR(50),
           rownum                BIGINT NULL,
           totalrownum           BIGINT NULL,
           PRIMARY KEY(idtable)
        )

      CREATE INDEX Idx_tmpcragg_idpay_sheet
        ON #tmp_cr_agg(idpay_sheet)

      CREATE TABLE #tmp_cr_keys
        (
           idtimecard_header     BIGINT,
           ideor                 BIGINT,
           idclient              BIGINT,
           idcost_group          BIGINT,
           idinvoice             BIGINT,
           idpay_sheet           BIGINT,
           idclient_prod_job_num BIGINT,
           occ_code              VARCHAR(50),
           occ_description       VARCHAR(100),
           work_state            VARCHAR(50),
           union_name            VARCHAR(100),
           idtracking_key_set    BIGINT,
           work_start_date       DATE,
           work_end_date         DATE,
           is_feature            SMALLINT
        )

      CREATE INDEX Idx_tmpcrkeys_idtimecard_header
        ON #tmp_cr_keys(idtimecard_header)

      CREATE INDEX Idx_tmpcrkeys_idpay_sheet
        ON #tmp_cr_keys(idpay_sheet)

      --  -----------------------------------
      --  Grab the keys
      --  -----------------------------------
      INSERT #tmp_cr_keys
      SELECT     tcg.timecard_header_id,
                 inv_grp.eor_id AS ideor,
                 cli.client_id AS idClient,
                 COALESCE(proj.cost_group_id, cli.cost_group_id) AS idCost_group,
                 batch.invoice_id AS idInvoice,
                 sheet.pay_sheet_id AS idpay_sheet,
                 isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                 MIN(schOcc.occ_code) AS occ_code,
                 MIN(schOcc.description) AS occ_description,
                 MAX(tcg.work_state) AS work_state,
                 unionlocal.description AS union_name,
                 COALESCE(proj.tracking_key_set_id, cli.tracking_key_set_id) AS idTracking_key_set,
                 MIN(tcg.work_start_date) AS work_start_date,
                 MAX(tcg.work_end_date) AS work_end_date,
                 CASE
                   WHEN clType.client_type = 'FEATURE' THEN
                     1
                   ELSE
                     0
                 END AS is_feature
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                   AND tch.batch_id = batch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                  AND tcg.timecard_day_id IS NULL
                                                  AND tcg.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation schOcc ON schOcc.schedule_occupation_id = tcg.schedule_occupation_id
      LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON tcg.union_local_id = unionlocal.union_local_id
                                                      AND unionlocal.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Cl_Client_Type clType ON cli.client_type_id = clType.client_type_id
                                                  AND cltype.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(tcg.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      WHERE      (inv_grp.eor_id = @P_Eor
                  AND (@V_Office_Id IS NULL
                        OR (batch.office_id = @V_Office_Id))
                  AND (@P_Invoice_From IS NULL
                        OR (inv.invoice_num >= @P_Invoice_From
                            AND inv.invoice_num <= @P_Invoice_To))
                  AND (@P_Invoice_Group_From IS NULL
                        OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                            AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                  AND (@P_Client_Id IS NULL
                        OR (cli.client_id IN (SELECT client_id
                                              FROM   #tmp_client_id)))
                  AND (@P_Project_Id IS NULL
                        OR (proj.project_id IN (SELECT project_id
                                                FROM   #tmp_project_id)))
                  AND (@P_Cpjob_Id IS NULL
                        OR (cliProd.client_prod_job_num_id IN (SELECT cpjn_id
                                                               FROM   #tmp_cpjn_id)))
                  AND (@P_Batch_From IS NULL
                        OR (batch.batch_id >= @P_Batch_From
                            AND batch.batch_id <= @P_Batch_To))
                  AND (@P_Invoice_Date_From IS NULL
                        OR (inv_grp.pay_date >= @P_Invoice_Date_From
                            AND inv_grp.pay_date <= @P_Invoice_Date_To))
                  AND (@P_Work_Date_From IS NULL
                        OR (tcg.work_start_date >= @P_Work_Date_From
                            AND tcg.work_start_date <= @P_Work_Date_To))
                  AND (inv_grp.is_sent_to_accounting = 1
                        OR ((@P_Invoice_Group_From IS NOT NULL
                             AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                             OR (@P_Invoice_From IS NOT NULL
                                 AND @P_Invoice_From = @P_Invoice_To)
                             OR (@P_Batch_From IS NOT NULL
                                 AND @P_Batch_From = @P_Batch_To)))
                  AND inv_grp.is_deleted = 0)
      GROUP      BY
        tcg.timecard_header_id,
        inv_grp.eor_id,
        cli.client_id,
        proj.cost_group_id,
        cli.cost_group_id,
        batch.invoice_id,
        sheet.pay_sheet_id,
        cliProd.client_prod_job_num_id,
        unionlocal.description,
        proj.tracking_key_set_id,
        cli.tracking_key_set_id,
        clType.client_type
      UNION ALL
      SELECT     tcg.timecard_header_id,
                 inv_grp.eor_id AS ideor,
                 cli.client_id AS idClient,
                 COALESCE(proj.cost_group_id, cli.cost_group_id) AS idCost_group,
                 batch.invoice_id AS idInvoice,
                 sheet.pay_sheet_id AS idpay_sheet,
                 isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                 MIN(schOcc.occ_code) AS occ_code,
                 MIN(schOcc.description) AS occ_description,
                 MAX(tcg.work_state) AS work_state,
                 unionlocal.description AS union_name,
                 COALESCE(proj.tracking_key_set_id, cli.tracking_key_set_id) AS idTracking_key_set,
                 MIN(tcg.work_start_date) AS work_start_date,
                 MAX(tcg.work_end_date) AS work_end_date,
                 CASE
                   WHEN clType.client_type = 'FEATURE' THEN
                     1
                   ELSE
                     0
                 END AS is_feature
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                   AND tch.batch_id = batch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Day tcd ON tch.timecard_header_id = tcd.timecard_header_id
                                                AND tcd.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                  AND tcg.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation schOcc ON schOcc.schedule_occupation_id = tcg.schedule_occupation_id
      LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON tcg.union_local_id = unionlocal.union_local_id
                                                      AND unionlocal.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Cl_Client_Type clType ON cli.client_type_id = clType.client_type_id
                                                  AND cltype.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(tcg.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      WHERE      (inv_grp.eor_id = @P_Eor
                  AND (@V_Office_Id IS NULL
                        OR (batch.office_id = @V_Office_Id))
                  AND (@P_Invoice_From IS NULL
                        OR (inv.invoice_num >= @P_Invoice_From
                            AND inv.invoice_num <= @P_Invoice_To))
                  AND (@P_Invoice_Group_From IS NULL
                        OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                            AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                  AND (@P_Client_Id IS NULL
                        OR (cli.client_id IN (SELECT client_id
                                              FROM   #tmp_client_id)))
                  AND (@P_Project_Id IS NULL
                        OR (proj.project_id IN (SELECT project_id
                                                FROM   #tmp_project_id)))
                  AND (@P_Cpjob_Id IS NULL
                        OR (cliProd.client_prod_job_num_id IN (SELECT cpjn_id
                                                               FROM   #tmp_cpjn_id)))
                  AND (@P_Batch_From IS NULL
                        OR (batch.batch_id >= @P_Batch_From
                            AND batch.batch_id <= @P_Batch_To))
                  AND (@P_Invoice_Date_From IS NULL
                        OR (inv_grp.pay_date >= @P_Invoice_Date_From
                            AND inv_grp.pay_date <= @P_Invoice_Date_To))
                  AND (@P_Work_Date_From IS NULL
                        OR (tcg.work_start_date >= @P_Work_Date_From
                            AND tcg.work_start_date <= @P_Work_Date_To))
                  AND (inv_grp.is_sent_to_accounting = 1
                        OR ((@P_Invoice_Group_From IS NOT NULL
                             AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                             OR (@P_Invoice_From IS NOT NULL
                                 AND @P_Invoice_From = @P_Invoice_To)
                             OR (@P_Batch_From IS NOT NULL
                                 AND @P_Batch_From = @P_Batch_To)))
                  AND inv_grp.is_deleted = 0)
      GROUP      BY
        tcg.timecard_header_id,
        inv_grp.eor_id,
        cli.client_id,
        proj.cost_group_id,
        cli.cost_group_id,
        batch.invoice_id,
        sheet.pay_sheet_id,
        cliProd.client_prod_job_num_id,
        unionlocal.description,
        proj.tracking_key_set_id,
        cli.tracking_key_set_id,
        clType.client_type
      UNION ALL
      SELECT     tce.timecard_header_id,
                 inv_grp.eor_id AS ideor,
                 cli.client_id AS idClient,
                 COALESCE(proj.cost_group_id, cli.cost_group_id) AS idCost_group,
                 batch.invoice_id AS idInvoice,
                 sheet.pay_sheet_id AS idpay_sheet,
                 isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                 MIN(schOcc.occ_code) AS occ_code,
                 MIN(schOcc.description) AS occ_description,
                 MAX(loc.loc_state) AS work_state,
                 unionlocal.description AS union_name,
                 COALESCE(proj.tracking_key_set_id, cli.tracking_key_set_id) AS idTracking_key_set,
                 MIN(tce.expense_date) AS work_start_date,
                 MAX(tce.expense_date) AS work_end_date,
                 CASE
                   WHEN clType.client_type = 'FEATURE' THEN
                     1
                   ELSE
                     0
                 END AS is_feature
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                   AND tch.batch_id = batch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                           AND tce.is_deleted = 0
      INNER JOIN Capspay.Su_Location loc ON loc.location_id = tce.location_id
      INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
      INNER JOIN Capspay.Hg_Schedule_Occupation schOcc ON schOcc.schedule_occupation_id = occ.schedule_occupation_id
      LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON tch.union_local_id = unionlocal.union_local_id
                                                      AND unionlocal.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Cl_Client_Type clType ON cli.client_type_id = clType.client_type_id
                                                  AND cltype.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(tce.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      WHERE      (inv_grp.eor_id = @P_Eor
                  AND (@V_Office_Id IS NULL
                        OR (batch.office_id = @V_Office_Id))
                  AND (@P_Invoice_From IS NULL
                        OR (inv.invoice_num >= @P_Invoice_From
                            AND inv.invoice_num <= @P_Invoice_To))
                  AND (@P_Invoice_Group_From IS NULL
                        OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                            AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                  AND (@P_Client_Id IS NULL
                        OR (cli.client_id IN (SELECT client_id
                                              FROM   #tmp_client_id)))
                  AND (@P_Project_Id IS NULL
                        OR (proj.project_id IN (SELECT project_id
                                                FROM   #tmp_project_id)))
                  AND (@P_Cpjob_Id IS NULL
                        OR (cliProd.client_prod_job_num_id IN (SELECT cpjn_id
                                                               FROM   #tmp_cpjn_id)))
                  AND (@P_Batch_From IS NULL
                        OR (batch.batch_id >= @P_Batch_From
                            AND batch.batch_id <= @P_Batch_To))
                  AND (@P_Invoice_Date_From IS NULL
                        OR (inv_grp.pay_date >= @P_Invoice_Date_From
                            AND inv_grp.pay_date <= @P_Invoice_Date_To))
                  AND (@P_Work_Date_From IS NULL
                        OR (tce.expense_date >= @P_Work_Date_From
                            AND tce.expense_date <= @P_Work_Date_To))
                  AND (inv_grp.is_sent_to_accounting = 1
                        OR ((@P_Invoice_Group_From IS NOT NULL
                             AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                             OR (@P_Invoice_From IS NOT NULL
                                 AND @P_Invoice_From = @P_Invoice_To)
                             OR (@P_Batch_From IS NOT NULL
                                 AND @P_Batch_From = @P_Batch_To)))
                  AND inv_grp.is_deleted = 0)
      GROUP      BY
        tce.timecard_header_id,
        inv_grp.eor_id,
        cli.client_id,
        proj.cost_group_id,
        cli.cost_group_id,
        batch.invoice_id,
        sheet.pay_sheet_id,
        cliProd.client_prod_job_num_id,
        unionlocal.description,
        proj.tracking_key_set_id,
        cli.tracking_key_set_id,
        clType.client_type
      UNION ALL
      SELECT     tco.timecard_header_id,
                 inv_grp.eor_id AS ideor,
                 cli.client_id AS idClient,
                 COALESCE(proj.cost_group_id, cli.cost_group_id) AS idCost_group,
                 batch.invoice_id AS idInvoice,
                 sheet.pay_sheet_id AS idpay_sheet,
                 isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                 MIN(schOcc.occ_code) AS occ_code,
                 MIN(schOcc.description) AS occ_description,
                 MAX(loc.loc_state) AS work_state,
                 unionlocal.description AS union_name,
                 COALESCE(proj.tracking_key_set_id, cli.tracking_key_set_id) AS idTracking_key_set,
                 MIN(tco.other_pay_date) AS work_start_date,
                 MAX(tco.other_pay_date) AS work_end_date,
                 CASE
                   WHEN clType.client_type = 'FEATURE' THEN
                     1
                   ELSE
                     0
                 END AS is_feature
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                   AND tch.batch_id = batch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                             AND tco.is_deleted = 0
      INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
      INNER JOIN Capspay.Hg_Schedule_Occupation schOcc ON schOcc.schedule_occupation_id = occ.schedule_occupation_id
      INNER JOIN Capspay.Su_Location loc ON loc.location_id = tch.location_id
      LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON tch.union_local_id = unionlocal.union_local_id
                                                      AND unionlocal.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Cl_Client_Type clType ON cli.client_type_id = clType.client_type_id
                                                  AND cltype.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(tch.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      WHERE      (inv_grp.eor_id = @P_Eor
                  AND (@V_Office_Id IS NULL
                        OR (batch.office_id = @V_Office_Id))
                  AND (@P_Invoice_From IS NULL
                        OR (inv.invoice_num >= @P_Invoice_From
                            AND inv.invoice_num <= @P_Invoice_To))
                  AND (@P_Invoice_Group_From IS NULL
                        OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                            AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                  AND (@P_Client_Id IS NULL
                        OR (cli.client_id IN (SELECT client_id
                                              FROM   #tmp_client_id)))
                  AND (@P_Project_Id IS NULL
                        OR (proj.project_id IN (SELECT project_id
                                                FROM   #tmp_project_id)))
                  AND (@P_Cpjob_Id IS NULL
                        OR (cliProd.client_prod_job_num_id IN (SELECT cpjn_id
                                                               FROM   #tmp_cpjn_id)))
                  AND (@P_Batch_From IS NULL
                        OR (batch.batch_id >= @P_Batch_From
                            AND batch.batch_id <= @P_Batch_To))
                  AND (@P_Invoice_Date_From IS NULL
                        OR (inv_grp.pay_date >= @P_Invoice_Date_From
                            AND inv_grp.pay_date <= @P_Invoice_Date_To))
                  AND (@P_Work_Date_From IS NULL
                        OR (tco.other_pay_date >= @P_Work_Date_From
                            AND tco.other_pay_date <= @P_Work_Date_To))
                  AND (inv_grp.is_sent_to_accounting = 1
                        OR ((@P_Invoice_Group_From IS NOT NULL
                             AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                             OR (@P_Invoice_From IS NOT NULL
                                 AND @P_Invoice_From = @P_Invoice_To)
                             OR (@P_Batch_From IS NOT NULL
                                 AND @P_Batch_From = @P_Batch_To)))
                  AND inv_grp.is_deleted = 0)
      GROUP      BY
        tco.timecard_header_id,
        inv_grp.eor_id,
        cli.client_id,
        proj.cost_group_id,
        cli.cost_group_id,
        batch.invoice_id,
        sheet.pay_sheet_id,
        cliProd.client_prod_job_num_id,
        unionlocal.description,
        proj.tracking_key_set_id,
        cli.tracking_key_set_id,
        clType.client_type

      --  create dummy pay_sheet (id = -1)row for each invoice (used for batch fees)
      SELECT TOP 0 *
      INTO   #tmp_cr_keys0
      FROM   #tmp_cr_keys

      INSERT #tmp_cr_keys0
      SELECT *
      FROM   #tmp_cr_keys

      INSERT #tmp_cr_keys
             (ideor,
              idclient,
              idcost_group,
              idinvoice,
              idpay_sheet,
              idtimecard_header,
              occ_description,
              work_state,
              union_name,
              idtracking_key_set,
              is_feature)
      SELECT ideor,
             idclient,
             idcost_group,
             idinvoice,
             -1 AS idPay_sheet,
             -1 AS idTimecard_header,
             '' AS occ_description,
             '' AS work_state,
             '' AS union_name,
             MAX(idtracking_key_set) AS idTracking_key_set,
             MAX(is_feature) AS is_feature
      FROM   #tmp_cr_keys0
      GROUP  BY
        ideor,
        idclient,
        idcost_group,
        idinvoice

      --	invoice work dates
      SELECT idinvoice,
             MIN(#tmp_Cr_Keys.work_start_date) AS work_start_date,
             MAX(#tmp_Cr_Keys.work_end_date) AS work_end_date
      INTO   #tmp_invoice
      FROM   #tmp_cr_keys
      GROUP  BY
        idinvoice

      --	extra work table   
      SELECT TOP 0 *
      INTO   #tmp_cr_keys2
      FROM   #tmp_cr_keys

      INSERT #tmp_cr_keys2
      SELECT *
      FROM   #tmp_cr_keys

      INSERT INTO @V_Timecard_Header_Id
      SELECT DISTINCT
             idtimecard_header
      FROM   #tmp_cr_keys
      WHERE  idtimecard_header > 0

      INSERT INTO @V_Gross_Lines
      EXEC Capspay.[rp_gross_lines]
        @V_Timecard_Header_Id

      --  -------------------------------
      --  Transactions
      --  -------------------------------
      --  Gross Pay
      INSERT #tmp_cr_tx
             (idinvoice,
              idtimecard_header,
              idpay_sheet,
              tx_type,
              tx_col,
              tx_occ_code,
              tx_occ_description,
              tx_work_state,
              tx_union_name,
              idclient_prod_job_num,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              tk8_val,
              tk9_val,
              tk10_val,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort)
      SELECT     #tmp_Cr_Keys.idinvoice AS idInvoice,
                 #tmp_Cr_Keys.idtimecard_header,
                 #tmp_Cr_Keys.idpay_sheet AS idPay_sheet,
                 'aG' AS tx_type,
                 CASE
                   WHEN payType.is_regular_pay = 1
                        AND isnull(payType.is_vacation, 0) <> 1
                        AND isnull(payType.is_holiday, 0) <> 1 THEN
                     'REG'
                   WHEN payType.is_overtime_pay = 1
                        AND isnull(payType.is_vacation, 0) <> 1
                        AND isnull(payType.is_holiday, 0) <> 1 THEN
                     'OT'
                   WHEN payType.is_vacation = 1 THEN
                     'VAC PAID'
                   WHEN payType.is_holiday = 1 THEN
                     'HOL PAID'
                   WHEN payType.is_expense = 1 THEN
                     'EXP'
                   ELSE
                     'MISC'
                 END AS tx_col,
                 COALESCE(hgScheduleOcc.occ_code, #tmp_Cr_Keys.occ_code, '') AS tx_occ_code,
                 COALESCE(hgScheduleOcc.description, pcGross.occ_desc, '') AS tx_occ_description,
                 loc.loc_state AS tx_state,
                 unionlocal.description AS tx_union_name,
                 COALESCE(pcGross.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                 pcGross.tk1_val AS tk1_val,
                 pcGross.tk2_val AS tk2_val,
                 pcGross.tk3_val AS tk3_val,
                 pcGross.tk4_val AS tk4_val,
                 pcGross.tk5_val AS tk5_val,
                 pcGross.tk6_val AS tk6_val,
                 pcGross.tk7_val AS tk7_val,
                 pcGross.tk8_val AS tk8_val,
                 pcGross.tk9_val AS tk9_val,
                 pcGross.tk10_val AS tk10_val,
                 CASE WHEN pcGross.tk1_val = '' THEN '000' ELSE pcGross.tk1_val END + CASE WHEN isnull((pcGross.tk2_val), '') > '' THEN ' | '+pcGross.tk2_val ELSE '' END + CASE WHEN isnull ( CONVERT(
                 VARCHAR,
                 pcGross.tk3_val), '') > '' THEN ' | '+pcGross.tk3_val ELSE '' END + CASE WHEN isnull((pcGross.tk4_val), '') > '' THEN ' | '+pcGross.tk4_val ELSE '' END + CASE WHEN isnull(
                 (pcGross.tk5_val), '') > ''
                 THEN
                 ' |'+pcGross.tk5_val ELSE '' END + CASE WHEN isnull((pcGross.tk6_val), '') > '' THEN ' | '+pcGross.tk6_val ELSE '' END + CASE WHEN isnull((pcGross.tk7_val), '') > '' THEN
                 ' | '+pcGross.tk7_val ELSE ''
                 END + CASE WHEN isnull((pcGross.tk8_val), '') > '' THEN ' | '+pcGross.tk8_val ELSE '' END + CASE WHEN isnull((pcGross.tk9_val), '') > '' THEN ' | '+pcGross.tk9_val ELSE '' END + CASE
                 WHEN
                 isnull((
                 pcGross.tk10_val), '') > '' THEN ' | '+pcGross.tk10_val ELSE '' END AS tx_cost_code,
                 MIN(pcGross.work_start_date) AS tx_work_start,
                 MAX(pcGross.work_end_date) AS tx_work_end,
                 payType.description AS tx_description,
                 SUM(pcGross.actual_work_hours) AS tx_units,
                 pcGross.calc_rate AS tx_rate,
                 NULL AS tx_rate_type,
                 (CONVERT(DECIMAL, pcGross.multiplier) / 100) AS tx_scale,
                 SUM(pcGross.pay_amount) AS tx_amount,
                 payType.sort_order AS tx_sort
      FROM       #tmp_cr_keys
      INNER JOIN @V_Gross_Lines pcGross ON #tmp_Cr_Keys.idtimecard_header = pcGross.timecard_header_id
      INNER JOIN Capspay.Pr_Pay_Type payType ON pcGross.pay_type_id = payType.pay_type_id
      LEFT JOIN  Capspay.Hg_Schedule_Occupation hgScheduleOcc ON pcGross.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      LEFT JOIN  Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      LEFT JOIN  Capspay.Hg_Union_Contract hgUnionContract ON hgSchedule.union_contract_id = hgUnionContract.union_contract_id
      LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON hgUnionContract.union_local_id = unionlocal.union_local_id
      LEFT JOIN  Capspay.Su_Location loc ON pcGross.location_id = loc.location_id
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tks ON #tmp_Cr_Keys.idtracking_key_set = tks.tracking_key_set_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(pcGross.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0) = cliProd.client_prod_job_num_id
      WHERE      (@P_Cpjob_Id IS NULL
                   OR (cliProd.client_prod_job_num_id IN (SELECT cpjn_id
                                                          FROM   #tmp_cpjn_id)))
      GROUP      BY
        #tmp_Cr_Keys.idinvoice,
        #tmp_Cr_Keys.idtimecard_header,
        #tmp_Cr_Keys.idpay_sheet,
        CASE
          WHEN payType.is_regular_pay = 1
               AND isnull(payType.is_vacation, 0) <> 1
               AND isnull(payType.is_holiday, 0) <> 1 THEN
            'REG'
          WHEN payType.is_overtime_pay = 1
               AND isnull(payType.is_vacation, 0) <> 1
               AND isnull(payType.is_holiday, 0) <> 1 THEN
            'OT'
          WHEN payType.is_vacation = 1 THEN
            'VAC PAID'
          WHEN payType.is_holiday = 1 THEN
            'HOL PAID'
          WHEN payType.is_expense = 1 THEN
            'EXP'
          ELSE
            'MISC'
        END,
        COALESCE(hgScheduleOcc.occ_code, #tmp_Cr_Keys.occ_code, ''),
        COALESCE(hgScheduleOcc.description, pcGross.occ_desc, ''),
        COALESCE(pcGross.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0),
        loc.loc_state,
        unionlocal.description,
        pcGross.tk1_val,
        pcGross.tk2_val,
        pcGross.tk3_val,
        pcGross.tk4_val,
        pcGross.tk5_val,
        pcGross.tk6_val,
        pcGross.tk7_val,
        pcGross.tk8_val,
        pcGross.tk9_val,
        pcGross.tk10_val,
        CASE WHEN pcGross.tk1_val = '' THEN '000' ELSE pcGross.tk1_val END + CASE WHEN isnull((pcGross.tk2_val), '') > '' THEN ' | '+pcGross.tk2_val ELSE '' END + CASE WHEN isnull( CONVERT( VARCHAR,
        pcGross.tk3_val), '') > '' THEN ' | '+pcGross.tk3_val ELSE '' END + CASE WHEN isnull((pcGross.tk4_val), '') > '' THEN ' | '+pcGross.tk4_val ELSE '' END + CASE WHEN isnull( (pcGross.tk5_val),
      '')
      >
      ''
        THEN
        ' |'+pcGross.tk5_val ELSE '' END + CASE WHEN isnull((pcGross.tk6_val), '') > '' THEN ' | '+pcGross.tk6_val ELSE '' END + CASE WHEN isnull((pcGross.tk7_val), '') > '' THEN ' | '+pcGross.tk7_val
      ELSE
      ''
        END + CASE WHEN isnull((pcGross.tk8_val), '') > '' THEN ' | '+pcGross.tk8_val ELSE '' END + CASE WHEN isnull((pcGross.tk9_val), '') > '' THEN ' | '+pcGross.tk9_val ELSE '' END + CASE WHEN
      isnull
      ((
        pcGross.tk10_val), '') > '' THEN ' | '+pcGross.tk10_val ELSE '' END,
        payType.description,
        pcGross.calc_rate,
        (CONVERT(DECIMAL, pcGross.multiplier) / 100),
        payType.sort_order
      ORDER      BY
        #tmp_Cr_Keys.idpay_sheet,
        #tmp_Cr_Keys.idtimecard_header,
        tx_cost_code,
        tx_sort,
        tx_description

      --  Fringes (Billing, excl WC)
      INSERT #tmp_cr_tx
             (idinvoice,
              idtimecard_header,
              idpay_sheet,
              tx_type,
              tx_col,
              tx_occ_code,
              tx_occ_description,
              tx_work_state,
              tx_union_name,
              idclient_prod_job_num,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              tk8_val,
              tk9_val,
              tk10_val,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort)
      SELECT     #tmp_Cr_Keys.idinvoice AS idInvoice,
                 #tmp_Cr_Keys.idtimecard_header,
                 #tmp_Cr_Keys.idpay_sheet AS idPay_sheet,
                 'bF' AS tx_type,
                 CASE
                   WHEN billing.line_type = 'T'
                        AND isnull((taxType.tax_type), '') LIKE '%ER_FICA%' THEN
                     'FICA'
                   WHEN billing.line_type = 'T'
                        AND isnull((taxType.tax_type), '') LIKE '%ER_MEDI%' THEN
                     'MED'
                   WHEN billing.line_type = 'T'
                        AND isnull((taxType.tax_type), '') LIKE '%ER_FUTA%' THEN
                     'FUI'
                   WHEN billing.line_type = 'T'
                        AND isnull((taxType.tax_type), '') LIKE '%ER_SUTA%' THEN
                     'SUI'
                   WHEN billing.line_type = 'T'
                        AND (isnull((taxType.tax_type), '') NOT LIKE '%ER_FICA%'
                             AND isnull((taxType.tax_type), '') NOT LIKE '%ER_MEDI%'
                             AND isnull((taxType.tax_type), '') NOT LIKE '%ER_FUTA%'
                             AND isnull((taxType.tax_type), '') NOT LIKE '%ER_SUTA%') THEN
                     'TAX OTH'
                   WHEN billing.line_type = 'D' THEN
                     'DED'
                   WHEN billing.line_type = 'W' THEN
                     'WC'
                   WHEN (billing.line_type = 'F'
                         AND OHType.overhead_type = 'HAND')
                         OR billing.line_type = 'R' THEN
                     'HAND'
                   ELSE
                     'FEE OTH'
                 END AS tx_col,
                 COALESCE(MIN(hgScheduleOcc.occ_code), MIN(#tmp_Cr_Keys.occ_code), '') AS tx_occ_code,
                 COALESCE(hgScheduleOcc.description, #tmp_Cr_Keys.occ_description, '') AS tx_occ_description,
                 COALESCE(CASE
                            WHEN billing.work_state = '' THEN
                              NULL
                            ELSE
                              billing.work_state
                          END, #tmp_Cr_Keys.work_state) AS tx_work_state,
                 COALESCE(unionlocal.description, #tmp_Cr_Keys.union_name) AS tx_union_name,
                 COALESCE(billing.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                 billing.tk1_val AS TK1_val,
                 billing.tk2_val AS tk2_val,
                 billing.tk3_val AS tk3_val,
                 billing.tk4_val AS tk4_val,
                 billing.tk5_val AS tk5_val,
                 billing.tk6_val AS tk6_val,
                 billing.tk7_val AS tk7_val,
                 billing.tk8_val AS tk8_val,
                 billing.tk9_val AS tk9_val,
                 billing.tk10_val AS tk10_val,
                 COALESCE(NULL, CASE WHEN billing.tk1_val = '' THEN '000' ELSE billing.tk1_val END + CASE WHEN isnull((billing.tk2_val), '') > '' THEN ' | '+billing.tk2_val ELSE '' END + CASE WHEN
                                isnull (
                                CONVERT(
                                VARCHAR,
                                billing.tk3_val), '') > '' THEN ' | '+billing.tk3_val ELSE '' END + CASE WHEN isnull((billing.tk4_val), '') > '' THEN ' | '+billing.tk4_val ELSE '' END + CASE WHEN
                                isnull
                                (
                                (billing.tk5_val),
                                '' ) > '' THEN ' |'+billing.tk5_val ELSE '' END + CASE WHEN isnull((billing.tk6_val), '') > '' THEN ' | '+billing.tk6_val ELSE '' END + CASE WHEN
                                isnull((billing.tk7_val), ''
                                ) > ''
                                THEN ' | '+billing.tk7_val ELSE '' END + CASE WHEN isnull((billing.tk8_val), '') > '' THEN ' | '+billing.tk8_val ELSE '' END + CASE WHEN isnull((billing.tk9_val), '') >
                                ''
                                THEN ' | '+
                                billing.tk9_val ELSE '' END + CASE WHEN isnull(( billing.tk10_val), '') > '' THEN ' | '+billing.tk10_val ELSE '' END) AS tx_cost_code,
                 MAX(#tmp_Cr_Keys.work_start_date) AS tx_work_start,
                 MAX(#tmp_Cr_Keys.work_end_date) AS tx_work_end,
                 billing.description AS tx_description,
                 SUM(isnull(billing.amount_billed_on, 0)) AS tx_units,
                 COALESCE(CASE
                            WHEN clientfee.rate != 0 THEN
                              clientfee.rate
                            ELSE
                              NULL
                          END, CASE
                                 WHEN isnull((feeType.fee_type), '') = '' THEN
                                   billing.tax_rate
                                 ELSE
                                   feeType.rate
                               END) AS tx_rate,
                 COALESCE(feeType.rate_type, billing.calc_by, '') AS tx_rate_type,
                 NULL AS tx_scale,
                 SUM(billing.amount) AS tx_amount,
                 'a' AS tx_sort
      FROM       #tmp_cr_keys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmp_Cr_Keys.idtimecard_header = tcHeader.timecard_header_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Vw_Timecard_Billing billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                        AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Tax_Type taxType ON billing.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
                                                AND feeType.is_deleted = 0
      LEFT JOIN  Capspay.Cc_Overhead_Type OHType ON feeType.overhead_type_id = OHType.overhead_type_id
      LEFT JOIN  Capspay.Cl_Client_Fee clientfee ON #tmp_Cr_Keys.idclient = clientfee.client_id
                                                    AND billing.fee_type_id = clientfee.fee_type_id
                                                    AND clientfee.is_deleted = 0
      LEFT JOIN  Capspay.Hg_Schedule_Occupation hgScheduleOcc ON billing.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      LEFT JOIN  Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      LEFT JOIN  Capspay.Hg_Union_Contract hgUnionContract ON hgSchedule.union_contract_id = hgUnionContract.union_contract_id
      LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON hgUnionContract.union_local_id = unionlocal.union_local_id
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tks ON #tmp_Cr_Keys.idtracking_key_set = tks.tracking_key_set_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(billing.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0) = cliProd.client_prod_job_num_id
      WHERE      isnull(billing.line_type, '') != 'W'
                 AND (@P_Cpjob_Id IS NULL
                       OR (cliProd.client_prod_job_num_id IN (SELECT cpjn_id
                                                              FROM   #tmp_cpjn_id)))
      GROUP      BY
        #tmp_Cr_Keys.idinvoice,
        #tmp_Cr_Keys.idtimecard_header,
        #tmp_Cr_Keys.idpay_sheet,
        COALESCE(billing.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0),
        COALESCE(NULL, CASE WHEN billing.tk1_val = '' THEN '000' ELSE billing.tk1_val END + CASE WHEN isnull((billing.tk2_val), '') > '' THEN ' | '+billing.tk2_val ELSE '' END + CASE WHEN isnull(
                       CONVERT(
                       VARCHAR,
                       billing.tk3_val), '') > '' THEN ' | '+billing.tk3_val ELSE '' END + CASE WHEN isnull((billing.tk4_val), '') > '' THEN ' | '+billing.tk4_val ELSE '' END + CASE WHEN isnull(
                       (billing.tk5_val), ''
                       ) > '' THEN ' |'+billing.tk5_val ELSE '' END + CASE WHEN isnull((billing.tk6_val), '') > '' THEN ' | '+billing.tk6_val ELSE '' END + CASE WHEN isnull((billing.tk7_val), '') > ''
                       THEN
                       ' | '+billing.tk7_val ELSE '' END + CASE WHEN isnull((billing.tk8_val), '') > '' THEN ' | '+billing.tk8_val ELSE '' END + CASE WHEN isnull((billing.tk9_val), '') > '' THEN
                       ' | '+billing.tk9_val ELSE '' END + CASE WHEN isnull (( billing.tk10_val), '') > '' THEN ' | '+billing.tk10_val ELSE '' END),
        COALESCE(hgScheduleOcc.description, #tmp_Cr_Keys.occ_description, ''),
        COALESCE(CASE
                   WHEN billing.work_state = '' THEN
                     NULL
                   ELSE
                     billing.work_state
                 END, #tmp_Cr_Keys.work_state),
        COALESCE(unionlocal.description, #tmp_Cr_Keys.union_name),
        CASE
          WHEN billing.line_type = 'T'
               AND isnull((taxType.tax_type), '') LIKE '%ER_FICA%' THEN
            'FICA'
          WHEN billing.line_type = 'T'
               AND isnull((taxType.tax_type), '') LIKE '%ER_MEDI%' THEN
            'MED'
          WHEN billing.line_type = 'T'
               AND isnull((taxType.tax_type), '') LIKE '%ER_FUTA%' THEN
            'FUI'
          WHEN billing.line_type = 'T'
               AND isnull((taxType.tax_type), '') LIKE '%ER_SUTA%' THEN
            'SUI'
          WHEN billing.line_type = 'T'
               AND (isnull((taxType.tax_type), '') NOT LIKE '%ER_FICA%'
                    AND isnull((taxType.tax_type), '') NOT LIKE '%ER_MEDI%'
                    AND isnull((taxType.tax_type), '') NOT LIKE '%ER_FUTA%'
                    AND isnull((taxType.tax_type), '') NOT LIKE '%ER_SUTA%') THEN
            'TAX OTH'
          WHEN billing.line_type = 'D' THEN
            'DED'
          WHEN billing.line_type = 'W' THEN
            'WC'
          WHEN (billing.line_type = 'F'
                AND OHType.overhead_type = 'HAND')
                OR billing.line_type = 'R' THEN
            'HAND'
          ELSE
            'FEE OTH'
        END,
        billing.tk1_val,
        billing.tk2_val,
        billing.tk3_val,
        billing.tk4_val,
        billing.tk5_val,
        billing.tk6_val,
        billing.tk7_val,
        billing.tk8_val,
        billing.tk9_val,
        billing.tk10_val,
        billing.description,
        billing.line_type,
        COALESCE(CASE
                   WHEN clientfee.rate != 0 THEN
                     clientfee.rate
                   ELSE
                     NULL
                 END, CASE
                        WHEN isnull((feeType.fee_type), '') = '' THEN
                          billing.tax_rate
                        ELSE
                          feeType.rate
                      END),
        COALESCE(feeType.rate_type, billing.calc_by, '')
      ORDER      BY
        #tmp_Cr_Keys.idtimecard_header,
        tx_cost_code,
        billing.line_type DESC,
        tx_description

      --  Fringes (WC)
      --  effective dated WC rates
      SELECT     #tmp_Cr_Keys.idinvoice,
                 ws.wc_group_id AS idwc_group,
                 ws.wc_code_id AS idwc_code,
                 ws.state,
                 MAX(ws.effective_date) AS effective_date
      INTO       #wc_state_effective
      FROM       #tmp_cr_keys
      INNER JOIN Capspay.Pr_Invoice inv ON #tmp_Cr_Keys.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Cf_Wc_State ws ON COALESCE(inv_grp.wc_group_id, proj.wc_group_id, cli.wc_group_id) = ws.wc_group_id
      WHERE      CONVERT(DATE, ws.effective_date) <= inv_grp.pay_date
                 AND ws.is_employee_workers_comp = 0
      GROUP      BY
        #tmp_Cr_Keys.idinvoice,
        ws.wc_group_id,
        ws.wc_code_id,
        ws.state

      INSERT #tmp_cr_tx
             (idinvoice,
              idtimecard_header,
              idpay_sheet,
              tx_type,
              tx_col,
              tx_occ_code,
              tx_occ_description,
              tx_work_state,
              tx_union_name,
              idclient_prod_job_num,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              tk8_val,
              tk9_val,
              tk10_val,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort)
      SELECT     #tmp_Cr_Keys.idinvoice AS idInvoice,
                 #tmp_Cr_Keys.idtimecard_header,
                 #tmp_Cr_Keys.idpay_sheet AS idPay_sheet,
                 'bF' AS tx_type,
                 'WC' AS tx_col,
                 COALESCE(MIN(hgScheduleOcc.occ_code), MIN(#tmp_Cr_Keys.occ_code), '') AS tx_occ_code,
                 COALESCE(hgScheduleOcc.description, #tmp_Cr_Keys.occ_description, '') AS tx_occ_description,
                 COALESCE(CASE
                            WHEN billing.work_state = '' THEN
                              NULL
                            ELSE
                              billing.work_state
                          END, #tmp_Cr_Keys.work_state) AS tx_work_state,
                 COALESCE(unionlocal.description, #tmp_Cr_Keys.union_name) AS tx_union_name,
                 COALESCE(billing.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                 billing.tk1_val AS TK1_val,
                 billing.tk2_val AS tk2_val,
                 billing.tk3_val AS tk3_val,
                 billing.tk4_val AS tk4_val,
                 billing.tk5_val AS tk5_val,
                 billing.tk6_val AS tk6_val,
                 billing.tk7_val AS tk7_val,
                 billing.tk8_val AS tk8_val,
                 billing.tk9_val AS tk9_val,
                 billing.tk10_val AS tk10_val,
                 COALESCE(NULL, CASE WHEN billing.tk1_val = '' THEN '000' ELSE billing.tk1_val END + CASE WHEN isnull((billing.tk2_val), '') > '' THEN ' | '+billing.tk2_val ELSE '' END + CASE WHEN
                                isnull (
                                CONVERT(
                                VARCHAR,
                                billing.tk3_val), '') > '' THEN ' | '+billing.tk3_val ELSE '' END + CASE WHEN isnull((billing.tk4_val), '') > '' THEN ' | '+billing.tk4_val ELSE '' END + CASE WHEN
                                isnull
                                (
                                (billing.tk5_val),
                                '' ) > '' THEN ' |'+billing.tk5_val ELSE '' END + CASE WHEN isnull((billing.tk6_val), '') > '' THEN ' | '+billing.tk6_val ELSE '' END + CASE WHEN
                                isnull((billing.tk7_val), ''
                                ) > ''
                                THEN ' | '+billing.tk7_val ELSE '' END + CASE WHEN isnull((billing.tk8_val), '') > '' THEN ' | '+billing.tk8_val ELSE '' END + CASE WHEN isnull((billing.tk9_val), '') >
                                ''
                                THEN ' | '+
                                billing.tk9_val ELSE '' END + CASE WHEN isnull(( billing.tk10_val), '') > '' THEN ' | '+billing.tk10_val ELSE '' END) AS tx_cost_code,
                 MAX(#tmp_Cr_Keys.work_start_date) AS tx_work_start,
                 MAX(#tmp_Cr_Keys.work_end_date) AS tx_work_end,
                 billing.description AS tx_description,
                 SUM(isnull(billing.amount_billed_on, 0)) AS tx_units,
                 wcState.rate AS tx_rate,
                 MAX(billing.calc_by) AS tx_rate_type,
                 NULL AS tx_scale,
                 SUM(billing.amount) AS tx_amount,
                 'b' AS tx_sort
      FROM       #tmp_cr_keys
      INNER JOIN Capspay.Pr_Invoice inv ON #tmp_Cr_Keys.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON #tmp_Cr_Keys.idclient = cli.client_id
                                          AND cli.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmp_Cr_Keys.idtimecard_header = tcHeader.timecard_header_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                                     AND billing.is_deleted = 0
      INNER JOIN Capspay.Cf_Wc_Code wcType ON billing.wc_code_id = wcType.wc_code_id
      LEFT JOIN  #wc_state_effective ON #tmp_Cr_Keys.idinvoice = #wc_State_Effective.idinvoice
                                        AND COALESCE(inv_grp.wc_group_id, cli.wc_group_id) = #wc_State_Effective.idwc_group
                                        AND billing.wc_code_id = #wc_State_Effective.idwc_code
                                        AND billing.work_state = #wc_State_Effective.state
      LEFT JOIN  Capspay.Cf_Wc_State wcState ON #wc_State_Effective.idwc_group = wcState.wc_group_id
                                                AND #wc_State_Effective.idwc_code = wcState.wc_code_id
                                                AND #wc_State_Effective.state = wcState.state
                                                AND #wc_State_Effective.effective_date = wcState.effective_date
                                                AND wcState.is_deleted = 0
                                                AND wcState.is_employee_workers_comp = 0
      LEFT JOIN  Capspay.Hg_Schedule_Occupation hgScheduleOcc ON billing.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      LEFT JOIN  Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      LEFT JOIN  Capspay.Hg_Union_Contract hgUnionContract ON hgSchedule.union_contract_id = hgUnionContract.union_contract_id
      LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON hgUnionContract.union_local_id = unionlocal.union_local_id
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tks ON #tmp_Cr_Keys.idtracking_key_set = tks.tracking_key_set_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(billing.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0) = cliProd.client_prod_job_num_id
      WHERE      @P_Cpjob_Id IS NULL
                  OR (cliProd.client_prod_job_num_id IN (SELECT cpjn_id
                                                         FROM   #tmp_cpjn_id))
      GROUP      BY
        #tmp_Cr_Keys.idinvoice,
        #tmp_Cr_Keys.idtimecard_header,
        #tmp_Cr_Keys.idpay_sheet,
        COALESCE(billing.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0),
        billing.tk1_val,
        billing.tk2_val,
        billing.tk3_val,
        billing.tk4_val,
        billing.tk5_val,
        billing.tk6_val,
        billing.tk7_val,
        billing.tk8_val,
        billing.tk9_val,
        billing.tk10_val,
        COALESCE(NULL, CASE WHEN billing.tk1_val = '' THEN '000' ELSE billing.tk1_val END + CASE WHEN isnull((billing.tk2_val), '') > '' THEN ' | '+billing.tk2_val ELSE '' END + CASE WHEN isnull(
                       CONVERT(
                       VARCHAR,
                       billing.tk3_val), '') > '' THEN ' | '+billing.tk3_val ELSE '' END + CASE WHEN isnull((billing.tk4_val), '') > '' THEN ' | '+billing.tk4_val ELSE '' END + CASE WHEN isnull(
                       (billing.tk5_val), ''
                       ) > '' THEN ' |'+billing.tk5_val ELSE '' END + CASE WHEN isnull((billing.tk6_val), '') > '' THEN ' | '+billing.tk6_val ELSE '' END + CASE WHEN isnull((billing.tk7_val), '') > ''
                       THEN
                       ' | '+billing.tk7_val ELSE '' END + CASE WHEN isnull((billing.tk8_val), '') > '' THEN ' | '+billing.tk8_val ELSE '' END + CASE WHEN isnull((billing.tk9_val), '') > '' THEN
                       ' | '+billing.tk9_val ELSE '' END + CASE WHEN isnull (( billing.tk10_val), '') > '' THEN ' | '+billing.tk10_val ELSE '' END),
        COALESCE(hgScheduleOcc.description, #tmp_Cr_Keys.occ_description, ''),
        COALESCE(CASE
                   WHEN billing.work_state = '' THEN
                     NULL
                   ELSE
                     billing.work_state
                 END, #tmp_Cr_Keys.work_state),
        COALESCE(unionlocal.description, #tmp_Cr_Keys.union_name),
        billing.description,
        wcState.rate

      --  Fringes (Union)
      INSERT #tmp_cr_tx
             (idinvoice,
              idtimecard_header,
              idpay_sheet,
              tx_type,
              tx_col,
              tx_occ_code,
              tx_occ_description,
              tx_work_state,
              tx_union_name,
              idclient_prod_job_num,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              tk8_val,
              tk9_val,
              tk10_val,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort)
      SELECT     #tmp_Cr_Keys.idinvoice AS idInvoice,
                 #tmp_Cr_Keys.idtimecard_header,
                 #tmp_Cr_Keys.idpay_sheet AS idPay_sheet,
                 'bF' AS tx_type,
                 CASE
                   WHEN frType.is_holiday = 1
                        AND frLine.is_pay_to_employee = 0 THEN
                     'HOL'
                   WHEN frType.is_vacation = 1
                        AND frLine.is_pay_to_employee = 0 THEN
                     'VAC'
                   ELSE
                     'PW'
                 END AS tx_col,
                 COALESCE(MIN(hgScheduleOcc.occ_code), MIN(#tmp_Cr_Keys.occ_code), '') AS tx_occ_code,
                 COALESCE(hgScheduleOcc.description, #tmp_Cr_Keys.occ_description, '') AS tx_occ_description,
                 #tmp_Cr_Keys.work_state AS tx_state,
                 COALESCE(unionlocal.description, #tmp_Cr_Keys.union_name) AS tx_union_name,
                 COALESCE(billing.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                 billing.tk1_val,
                 billing.tk2_val,
                 billing.tk3_val,
                 billing.tk4_val,
                 billing.tk5_val,
                 billing.tk6_val,
                 billing.tk7_val,
                 billing.tk8_val,
                 billing.tk9_val,
                 billing.tk10_val,
                 COALESCE(NULL, CASE WHEN billing.tk1_val = '' THEN '000' ELSE billing.tk1_val END + CASE WHEN isnull((billing.tk2_val), '') > '' THEN ' | '+billing.tk2_val ELSE '' END + CASE WHEN
                                isnull (
                                CONVERT(
                                VARCHAR,
                                billing.tk3_val), '') > '' THEN ' | '+billing.tk3_val ELSE '' END + CASE WHEN isnull((billing.tk4_val), '') > '' THEN ' | '+billing.tk4_val ELSE '' END + CASE WHEN
                                isnull
                                (
                                (billing.tk5_val),
                                '' ) > '' THEN ' |'+billing.tk5_val ELSE '' END + CASE WHEN isnull((billing.tk6_val), '') > '' THEN ' | '+billing.tk6_val ELSE '' END + CASE WHEN
                                isnull((billing.tk7_val), ''
                                ) > ''
                                THEN ' | '+billing.tk7_val ELSE '' END + CASE WHEN isnull((billing.tk8_val), '') > '' THEN ' | '+billing.tk8_val ELSE '' END + CASE WHEN isnull((billing.tk9_val), '') >
                                ''
                                THEN ' | '+
                                billing.tk9_val ELSE '' END + CASE WHEN isnull(( billing.tk10_val), '') > '' THEN ' | '+billing.tk10_val ELSE '' END) AS tx_cost_code,
                 MAX(#tmp_Cr_Keys.work_start_date) AS tx_work_start,
                 MAX(#tmp_Cr_Keys.work_end_date) AS tx_work_end,
                 COALESCE(isnull((frType.fringe_sub_type), ''), isnull(concat(' - ', frType.description), '')) AS tx_description,
                 SUM(isnull(billing.fringe_quantity, 0)) AS tx_units,
                 CASE
                   WHEN billing.calc_by = '%' THEN
                     (billing.fringe_rate * 100)
                   ELSE
                     billing.fringe_rate
                 END AS tx_rate,
                 MAX(billing.calc_by) AS tx_rate_type,
                 NULL AS tx_scale,
                 SUM(isnull(billing.fringe_amount, 0)) AS tx_amount,
                 'c' AS tx_sort
      FROM       #tmp_cr_keys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmp_Cr_Keys.idtimecard_header = tcHeader.timecard_header_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      LEFT JOIN  Capspay.Hg_Schedule_Occupation hgScheduleOcc ON billing.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      LEFT JOIN  Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      LEFT JOIN  Capspay.Hg_Union_Contract hgUnionContract ON hgSchedule.union_contract_id = hgUnionContract.union_contract_id
      LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON hgUnionContract.union_local_id = unionlocal.union_local_id
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tks ON #tmp_Cr_Keys.idtracking_key_set = tks.tracking_key_set_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(billing.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0) = cliProd.client_prod_job_num_id
      WHERE      (frType.is_holiday = 0
                  AND frType.is_vacation = 0)
                  OR ((frType.is_holiday = 1
                       AND frLine.is_pay_to_employee = 0)
                       OR (frType.is_vacation = 1
                           AND frLine.is_pay_to_employee = 0))
                     AND (@P_Cpjob_Id IS NULL
                           OR (cliProd.client_prod_job_num_id IN (SELECT cpjn_id
                                                                  FROM   #tmp_cpjn_id)))
      GROUP      BY
        #tmp_Cr_Keys.idinvoice,
        #tmp_Cr_Keys.idtimecard_header,
        #tmp_Cr_Keys.idpay_sheet,
        CASE
          WHEN frType.is_holiday = 1
               AND frLine.is_pay_to_employee = 0 THEN
            'HOL'
          WHEN frType.is_vacation = 1
               AND frLine.is_pay_to_employee = 0 THEN
            'VAC'
          ELSE
            'PW'
        END,
        COALESCE(hgScheduleOcc.description, #tmp_Cr_Keys.occ_description, ''),
        COALESCE(billing.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0),
        billing.tk1_val,
        billing.tk2_val,
        billing.tk3_val,
        billing.tk4_val,
        billing.tk5_val,
        billing.tk6_val,
        billing.tk7_val,
        billing.tk8_val,
        billing.tk9_val,
        billing.tk10_val,
        COALESCE(NULL, CASE WHEN billing.tk1_val = '' THEN '000' ELSE billing.tk1_val END + CASE WHEN isnull((billing.tk2_val), '') > '' THEN ' | '+billing.tk2_val ELSE '' END + CASE WHEN isnull(
                       CONVERT(
                       VARCHAR,
                       billing.tk3_val), '') > '' THEN ' | '+billing.tk3_val ELSE '' END + CASE WHEN isnull((billing.tk4_val), '') > '' THEN ' | '+billing.tk4_val ELSE '' END + CASE WHEN isnull(
                       (billing.tk5_val), ''
                       ) > '' THEN ' |'+billing.tk5_val ELSE '' END + CASE WHEN isnull((billing.tk6_val), '') > '' THEN ' | '+billing.tk6_val ELSE '' END + CASE WHEN isnull((billing.tk7_val), '') > ''
                       THEN
                       ' | '+billing.tk7_val ELSE '' END + CASE WHEN isnull((billing.tk8_val), '') > '' THEN ' | '+billing.tk8_val ELSE '' END + CASE WHEN isnull((billing.tk9_val), '') > '' THEN
                       ' | '+billing.tk9_val ELSE '' END + CASE WHEN isnull (( billing.tk10_val), '') > '' THEN ' | '+billing.tk10_val ELSE '' END),
        #tmp_Cr_Keys.work_state,
        COALESCE(unionlocal.description, #tmp_Cr_Keys.union_name),
        COALESCE(isnull((frType.fringe_sub_type), ''), isnull(concat(' - ', frType.description), '')),
        CASE
          WHEN billing.calc_by = '%' THEN
            (billing.fringe_rate * 100)
          ELSE
            billing.fringe_rate
        END
      ORDER      BY
        #tmp_Cr_Keys.idtimecard_header,
        tx_cost_code,
        tx_description

      --  Batch Fees
      INSERT #tmp_cr_tx
             (idinvoice,
              idtimecard_header,
              idpay_sheet,
              tx_type,
              tx_col,
              tx_occ_code,
              tx_occ_description,
              tx_work_state,
              tx_union_name,
              idclient_prod_job_num,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              tk8_val,
              tk9_val,
              tk10_val,
              tx_cost_code,
              tx_work_start,
              tx_work_end,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_scale,
              tx_amount,
              tx_sort)
      SELECT     #tmp_Cr_Keys.idinvoice,
                 MAX(#tmp_Cr_Keys.idtimecard_header) AS idTimecard_header,
                 #tmp_Cr_Keys.idpay_sheet,
                 'bF' AS tx_type,
                 CASE
                   WHEN isnull(MAX(OHType.overhead_type), 'OTHER') = 'OTHER' THEN
                     'FEE OTH'
                   ELSE
                     MAX(OHType.overhead_type)
                 END AS tx_col,
                 MIN(#tmp_Cr_Keys.occ_code) AS tx_occ_code,
                 #tmp_Cr_Keys.occ_description AS tx_occ_description,
                 #tmp_Cr_Keys.work_state AS tx_state,
                 #tmp_Cr_Keys.union_name AS tx_union_name,
                 COALESCE(#tmp_Cr_Keys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                 billing.tk1_val AS tk1_val,
                 billing.tk2_val AS tk2_val,
                 billing.tk3_val AS tk3_val,
                 billing.tk4_val AS tk4_val,
                 billing.tk5_val AS tk5_val,
                 billing.tk6_val AS tk6_val,
                 billing.tk7_val AS tk7_val,
                 billing.tk8_val AS tk8_val,
                 billing.tk9_val AS tk9_val,
                 billing.tk10_val AS tk10_val,
                 CASE WHEN billing.tk1_val = '' THEN '000' ELSE billing.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, billing.tk2_val), '') > '' THEN ' | '+billing.tk2_val ELSE '' END + CASE WHEN
                 isnull (
                 CONVERT(
                 VARCHAR, billing.tk3_val), '') > '' THEN ' | '+billing.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, billing.tk4_val), '') > '' THEN ' | '+billing.tk4_val ELSE '' END + CASE
                 WHEN
                 isnull(
                 CONVERT(VARCHAR, billing.tk5_val), '') > '' THEN ' |'+billing.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, billing.tk6_val), '') > '' THEN ' | '+billing.tk6_val ELSE '' END
                 +
                 CASE WHEN
                 isnull(CONVERT(VARCHAR, billing.tk7_val), '') > '' THEN ' | '+billing.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, billing.tk8_val), '') > '' THEN ' | '+billing.tk8_val
                 ELSE
                 ''
                 END + CASE
                 WHEN isnull(CONVERT(VARCHAR, billing.tk9_val), '') > '' THEN ' | '+billing.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, billing.tk10_val), '') > '' THEN
                 ' | '+billing.tk10_val
                 ELSE '' END
                 AS tx_cost_code,
                 MAX(#tmp_Cr_Keys.work_start_date) AS tx_work_start,
                 MAX(#tmp_Cr_Keys.work_end_date) AS tx_work_end,
                 COALESCE(billing.description, isnull(CONVERT(VARCHAR, feeType.description), '')) AS tx_description,
                 0 AS tx_units,
                 COALESCE(clientfee.rate, feeType.rate) AS tx_rate,
                 COALESCE(feeType.rate_type, billing.calc_by) AS tx_rate_type,
                 NULL AS tx_scale,
                 SUM(isnull(billing.amount, 0)) AS tx_amount,
                 'd' AS tx_sort
      FROM       #tmp_cr_keys
      INNER JOIN Capspay.Pa_Batch batch ON #tmp_Cr_Keys.idinvoice = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch_Billing billing ON batch.batch_id = billing.batch_id
                                                     AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
      LEFT JOIN  Capspay.Cc_Overhead_Type OHType ON feeType.overhead_type_id = OHType.overhead_type_id
                                                    AND OHType.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      LEFT JOIN  Capspay.Cl_Client_Fee clientfee ON proj.client_id = clientfee.client_id
                                                    AND billing.fee_type_id = clientfee.fee_type_id
                                                    AND clientfee.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(batch.client_prod_job_num_id, #tmp_Cr_Keys.idclient_prod_job_num, 0) = cliProd.client_prod_job_num_id
      WHERE      #tmp_Cr_Keys.idpay_sheet = -1
                 AND (@P_Cpjob_Id IS NULL
                       OR (cliProd.client_prod_job_num_id IN (SELECT cpjn_id
                                                              FROM   #tmp_cpjn_id)))
      GROUP      BY
        #tmp_Cr_Keys.idinvoice,
        #tmp_Cr_Keys.idpay_sheet,
        #tmp_Cr_Keys.occ_description,
        billing.tk1_val,
        billing.tk2_val,
        billing.tk3_val,
        billing.tk4_val,
        billing.tk5_val,
        billing.tk6_val,
        billing.tk7_val,
        billing.tk8_val,
        billing.tk9_val,
        billing.tk10_val,
        COALESCE(#tmp_Cr_Keys.idclient_prod_job_num, 0),
        CASE WHEN billing.tk1_val = '' THEN '000' ELSE billing.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, billing.tk2_val), '') > '' THEN ' | '+billing.tk2_val ELSE '' END + CASE WHEN isnull(
      CONVERT(
        VARCHAR, billing.tk3_val), '') > '' THEN ' | '+billing.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, billing.tk4_val), '') > '' THEN ' | '+billing.tk4_val ELSE '' END + CASE WHEN
      isnull(
        CONVERT(VARCHAR, billing.tk5_val), '') > '' THEN ' |'+billing.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, billing.tk6_val), '') > '' THEN ' | '+billing.tk6_val ELSE '' END + CASE
      WHEN
        isnull(CONVERT(VARCHAR, billing.tk7_val), '') > '' THEN ' | '+billing.tk7_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, billing.tk8_val), '') > '' THEN ' | '+billing.tk8_val ELSE '' END
      +
      CASE
        WHEN isnull(CONVERT(VARCHAR, billing.tk9_val), '') > '' THEN ' | '+billing.tk9_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, billing.tk10_val), '') > '' THEN ' | '+billing.tk10_val ELSE
      ''
      END
      ,
        #tmp_Cr_Keys.work_state,
        #tmp_Cr_Keys.union_name,
        COALESCE(feeType.rate_type, billing.calc_by),
        COALESCE(billing.description, isnull(CONVERT(VARCHAR, feeType.description), '')),
        COALESCE(clientfee.rate, feeType.rate)
      ORDER      BY
        #tmp_Cr_Keys.idinvoice,
        #tmp_Cr_Keys.idpay_sheet,
        tx_cost_code,
        tx_description

      --  ---------------------------------
      --  create aggregate table and 
      --  roll-ups 
      --  ---------------------------------
      --	aggr CC
      SELECT     cli.idclient,
                 ct.cat_type AS category_code,
                 ct.description AS category_desc,
                 MAX(cgd.description) AS cost_code_desc,
                 CASE WHEN cc.tk1_val = '' THEN '000' ELSE cc.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk2_val), '') > '' THEN ' | '+cc.tk2_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR
                 ,
                 cc.tk3_val), ''
                 ) > '' THEN ' | '+cc.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk4_val), '') > '' THEN ' | '+cc.tk4_val ELSE '' END + CASE WHEN isnull( CONVERT( VARCHAR, cc.tk5_val),
                 '') >
                 '' THEN
                 ' |'+cc.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk6_val), '') > '' THEN ' | '+cc.tk6_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk7_val), '') > '' THEN
                 ' | '+
                 cc.tk7_val
                 ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk8_val), '') > '' THEN ' | '+cc.tk8_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk9_val), '') > '' THEN ' | '+cc.tk9_val
                 ELSE
                 '' END +
                 CASE WHEN isnull(CONVERT(VARCHAR, cc.tk10_val), '') > '' THEN ' | '+cc.tk10_val ELSE '' END AS cost_code,
                 MAX(cgd.description) AS cost_code_occupation
      INTO       #tmp_cc
      FROM       #tmp_cr_keys2 cli
      INNER JOIN Capspay.Cc_Cost_Group cg ON cli.ideor = cg.eor_id
                                             AND cli.idcost_group = cg.cost_group_id
                                             AND cg.is_deleted = 0
      INNER JOIN Capspay.Cc_Cost_Group_Detail cgd ON cg.cost_group_id = cgd.cost_group_id
                                                     AND cgd.is_deleted = 0
      INNER JOIN Capspay.Cc_Cost_Code cc ON cgd.cost_code_id = cc.cost_code_id
                                            AND cli.ideor = cc.eor_id
                                            AND cc.is_deleted = 0
      INNER JOIN Capspay.Cc_Cat_Type ct ON cgd.cat_type_id = ct.cat_type_id
                                           AND cli.ideor = ct.eor_id
                                           AND ct.is_deleted = 0
      GROUP      BY
        cli.idclient,
        ct.cat_type,
        ct.description,
        CASE WHEN cc.tk1_val = '' THEN '000' ELSE cc.tk1_val END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk2_val), '') > '' THEN ' | '+cc.tk2_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR,
      cc.tk3_val),
      ''
        ) > '' THEN ' | '+cc.tk3_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk4_val), '') > '' THEN ' | '+cc.tk4_val ELSE '' END + CASE WHEN isnull( CONVERT ( VARCHAR, cc.tk5_val), '') >
      ''
      THEN
        ' |'+cc.tk5_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk6_val), '') > '' THEN ' | '+cc.tk6_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk7_val), '') > '' THEN
      ' | '+cc.tk7_val
        ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk8_val), '') > '' THEN ' | '+cc.tk8_val ELSE '' END + CASE WHEN isnull(CONVERT(VARCHAR, cc.tk9_val), '') > '' THEN ' | '+cc.tk9_val ELSE ''
      END +
        CASE WHEN isnull(CONVERT(VARCHAR, cc.tk10_val), '') > '' THEN ' | '+cc.tk10_val ELSE '' END

      CREATE INDEX Idx_tmpcc_idclient
        ON #tmp_cc(idclient)

      CREATE INDEX Idx_tmpcc_cost_code
        ON #tmp_cc(cost_code)

      --  base agg (tx plus category and CC)
      INSERT #tmp_cr_agg
             (idclient,
              idinvoice,
              idclient_prod_job_num,
              category_code,
              category_desc,
              cost_code,
              cost_code_desc,
              idpay_sheet,
              tx_type,
              tx_col,
              tx_occ_code,
              tx_occ_description,
              tx_cc_occupation,
              tx_work_state,
              tx_union_name,
              tx_work_start,
              tx_work_end,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              tk8_val,
              tk9_val,
              tk10_val,
              tx_description,
              tx_units,
              tx_rate,
              tx_rate_type,
              tx_amount,
              tx_scale,
              tx_sort)
      SELECT     #tmp_Cr_Keys.idclient,
                 #tmp_Cr_Keys.idinvoice,
                 #tmp_Cr_Tx.idclient_prod_job_num,
                 isnull((cc.category_code), '') AS category_code,
                 isnull((cc.category_desc), '') AS category_desc,
                 isnull((cc.cost_code), '') AS cost_code,
                 isnull((cc.cost_code_desc), '') AS cost_code_desc,
                 #tmp_Cr_Tx.idpay_sheet,
                 #tmp_Cr_Tx.tx_type,
                 #tmp_Cr_Tx.tx_col,
                 #tmp_Cr_Tx.tx_occ_code,
                 #tmp_Cr_Tx.tx_occ_description,
                 cc.cost_code_occupation AS tx_cc_occupation,
                 #tmp_Cr_Tx.tx_work_state,
                 #tmp_Cr_Tx.tx_union_name,
                 #tmp_Cr_Tx.tx_work_start,
                 #tmp_Cr_Tx.tx_work_end,
                 #tmp_Cr_Tx.tk1_val,
                 #tmp_Cr_Tx.tk2_val,
                 #tmp_Cr_Tx.tk3_val,
                 #tmp_Cr_Tx.tk4_val,
                 #tmp_Cr_Tx.tk5_val,
                 #tmp_Cr_Tx.tk6_val,
                 #tmp_Cr_Tx.tk7_val,
                 #tmp_Cr_Tx.tk8_val,
                 #tmp_Cr_Tx.tk9_val,
                 #tmp_Cr_Tx.tk10_val,
                 #tmp_Cr_Tx.tx_description,
                 #tmp_Cr_Tx.tx_units,
                 #tmp_Cr_Tx.tx_rate,
                 #tmp_Cr_Tx.tx_rate_type,
                 #tmp_Cr_Tx.tx_amount,
                 #tmp_Cr_Tx.tx_scale,
                 #tmp_Cr_Tx.tx_sort
      FROM       #tmp_cr_tx
      INNER JOIN #tmp_cr_keys ON #tmp_Cr_Tx.idinvoice = #tmp_Cr_Keys.idinvoice
                                 AND #tmp_Cr_Tx.idtimecard_header = #tmp_Cr_Keys.idtimecard_header
      LEFT JOIN  #tmp_cc cc ON #tmp_Cr_Keys.idclient = cc.idclient
                               AND #tmp_Cr_Tx.tx_cost_code = cc.cost_code
      ORDER      BY
        #tmp_Cr_Tx.idclient_prod_job_num,
        category_code,
        cost_code,
        #tmp_Cr_Tx.idpay_sheet,
        #tmp_Cr_Tx.tx_type,
        #tmp_Cr_Tx.tx_occ_description,
        cost_code_occupation,
        #tmp_Cr_Tx.tx_work_state,
        #tmp_Cr_Tx.tx_union_name,
        #tmp_Cr_Tx.tx_work_start,
        #tmp_Cr_Tx.tx_work_end,
        #tmp_Cr_Tx.tx_col,
        #tmp_Cr_Tx.tx_sort,
        #tmp_Cr_Tx.tx_description,
        #tmp_Cr_Tx.tx_units

      --	pivot aggregate on pay sheet, cpjn, category, cc, occ, work state, union
      SELECT agg.idclient AS idClient,
             agg.idpay_sheet,
             agg.idclient_prod_job_num,
             agg.category_code,
             agg.category_desc AS category_desc,
             agg.cost_code,
             agg.cost_code_desc AS cost_code_desc,
             agg.idinvoice,
             agg.tx_occ_code,
             MIN(agg.tx_occ_description) AS tx_occ_description,
             MIN(agg.tx_cc_occupation) AS tx_cc_occupation,
             agg.tx_work_state,
             agg.tx_union_name,
             MIN(agg.tx_work_start) AS tx_work_start,
             MAX(agg.tx_work_end) AS tx_work_end,
             agg.tk1_val AS tk1_val,
             agg.tk2_val AS tk2_val,
             agg.tk3_val AS tk3_val,
             agg.tk4_val AS tk4_val,
             agg.tk5_val AS tk5_val,
             agg.tk6_val AS tk6_val,
             agg.tk7_val AS tk7_val,
             agg.tk8_val AS tk8_val,
             agg.tk9_val AS tk9_val,
             agg.tk10_val AS tk10_val,
             SUM(CASE
                   WHEN agg.tx_col = 'REG' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS reg_gross,
             SUM(CASE
                   WHEN agg.tx_col = 'REG' THEN
                     isnull(agg.tx_units, 0)
                   ELSE
                     0
                 END) AS reg_hours,
             SUM(CASE
                   WHEN agg.tx_col = 'OT' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS ot_gross,
             SUM(CASE
                   WHEN agg.tx_col = 'OT' THEN
                     isnull(agg.tx_units, 0)
                   ELSE
                     0
                 END) AS ot_hours,
             SUM(CASE
                   WHEN agg.tx_col = 'MISC' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS misc_gross,
             SUM(CASE
                   WHEN agg.tx_col = 'MISC' THEN
                     isnull(agg.tx_units, 0)
                   ELSE
                     0
                 END) AS misc_hours,
             SUM(CASE
                   WHEN agg.tx_col = 'EXP' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS exp_gross,
             SUM(CASE
                   WHEN agg.tx_col = 'EXP' THEN
                     isnull(agg.tx_units, 0)
                   ELSE
                     0
                 END) AS exp_units,
             SUM(CASE
                   WHEN agg.tx_type = 'aG'
                        AND agg.tx_col != 'EXP' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS total_gross,
             SUM(CASE
                   WHEN agg.tx_type = 'aG'
                        AND agg.tx_col != 'EXP' THEN
                     isnull(agg.tx_units, 0)
                   ELSE
                     0
                 END) AS total_hours,
             SUM(CASE
                   WHEN agg.tx_col = 'FICA' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS tax_FICA,
             SUM(CASE
                   WHEN agg.tx_col = 'MED' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS tax_MEDI,
             SUM(CASE
                   WHEN agg.tx_col = 'FUI' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS tax_FUI,
             SUM(CASE
                   WHEN agg.tx_col = 'SUI' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS tax_SUI,
             SUM(CASE
                   WHEN agg.tx_col = 'TAX OTH' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS tax_other,
             SUM(CASE
                   WHEN agg.tx_col = 'WC' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS fee_wcomp,
             SUM(CASE
                   WHEN agg.tx_col = 'DED' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS billable_ded,
             SUM(CASE
                   WHEN agg.tx_col = 'PW' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS fee_phw,
             SUM(CASE
                   WHEN agg.tx_col = 'VAC PAID' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS vac_paid,
             SUM(CASE
                   WHEN agg.tx_col = 'HOL PAID' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS hol_paid,
             SUM(CASE
                   WHEN agg.tx_col = 'VAC' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS vac_acc,
             SUM(CASE
                   WHEN agg.tx_col = 'HOL' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS hol_acc,
             SUM(CASE
                   WHEN agg.tx_col = 'FEE OTH' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS fee_other,
             SUM(CASE
                   WHEN agg.tx_col = 'HAND' THEN
                     isnull(agg.tx_amount, 0)
                   ELSE
                     0
                 END) AS fee_handling
      INTO   #tmp_pivot
      FROM   #tmp_cr_agg agg
      GROUP  BY
        agg.idclient,
        agg.idinvoice,
        agg.idpay_sheet,
        agg.idclient_prod_job_num,
        agg.category_code,
        agg.category_desc,
        agg.cost_code,
        agg.tk1_val,
        agg.tk2_val,
        agg.tk3_val,
        agg.tk4_val,
        agg.tk5_val,
        agg.tk6_val,
        agg.tk7_val,
        agg.tk8_val,
        agg.tk9_val,
        agg.tk10_val,
        agg.cost_code_desc,
        agg.tx_occ_code,
        agg.tx_work_state,
        agg.tx_union_name

      --  ---------------------------------
      --  Client/Project/Employee data
      --  ---------------------------------
      SELECT     #tmp_Cr_Keys.idinvoice,
                 #tmp_Cr_Keys.idpay_sheet,
                 MAX(cli.am_customer_num) AS am_customer_num,
                 MAX(cli.client_id) AS idClient,
                 MAX(#tmp_Cr_Keys.idtracking_key_set) AS idTracking_key_set,
                 STUFF((SELECT DISTINCT
                               concat(',', cli1.client_name)
                        FROM   Capspay.Cl_Client cli1
                        WHERE  MAX(proj.client_id) = cli1.client_id
                        ORDER  BY
                         concat(',', cli1.client_name)
                        FOR Xml Path ('')), 1, 1, '') AS Client_Name,
                 STUFF((SELECT     DISTINCT
                                   concat(',', conType.contract_type)
                        FROM       Capspay.Cl_Project proj3
                        INNER JOIN Capspay.Hg_Contract_Type conType ON conType.contract_type_id = proj3.contract_type_id
                        WHERE      MAX(batch.project_id) = proj3.project_id
                        ORDER      BY
                         concat(',', conType.contract_type)
                        FOR Xml Path ('')), 1, 1, '') AS client_type,
                 REPLACE(STUFF((SELECT     DISTINCT
                                           concat(',', proj11.proj_name)
                                FROM       #tmp_cr_keys tmpCRKeys11
                                INNER JOIN Capspay.Pr_Invoice inv11 ON tmpCRKeys11.idinvoice = inv11.invoice_id
                                                                       AND inv11.is_deleted = 0
                                INNER JOIN Capspay.Pr_Invoice_Group inv_grp11 ON inv11.invoice_group_id = inv_grp11.invoice_group_id
                                                                                 AND inv_grp11.is_deleted = 0
                                INNER JOIN Capspay.Pa_Batch batch11 ON inv11.invoice_id = batch11.invoice_id
                                                                       AND batch11.is_deleted = 0
                                INNER JOIN Capspay.Cl_Project proj11 ON batch11.project_id = proj11.project_id
                                WHERE      #tmp_Cr_Keys.idinvoice = tmpCRKeys11.idinvoice
                                           AND #tmp_Cr_Keys.idpay_sheet = tmpCRKeys11.idpay_sheet
                                ORDER      BY
                                 concat(',', proj11.proj_name)
                                FOR Xml Path ('')), 1, 1, ''), '&amp;', '&') AS Proj_Name,
                 STUFF((SELECT DISTINCT
                               concat(',', proj2.job_number)
                        FROM   Capspay.Cl_Project proj2
                        WHERE  MAX(batch.project_id) = proj2.project_id
                        ORDER  BY
                         concat(',', proj2.job_number)
                        FOR Xml Path ('')), 1, 1, '') AS job_number,
                 inv.invoice_num AS invoice_num,
                 STUFF((SELECT DISTINCT
                               concat(',', batch1.batch_id)
                        FROM   Capspay.Pa_Batch batch1
                        WHERE  MAX(inv.invoice_id) = batch1.invoice_id
                               AND batch1.is_deleted = 0
                        ORDER  BY
                         concat(',', batch1.batch_id)
                        FOR Xml Path ('')), 1, 1, '') AS batches,
                 sheet.project_employee_id AS idproject_employee,
                 sheet.eor_employee_id AS ideor_employee,
                 CASE
                   WHEN LEN(isnull(CONVERT(VARCHAR, sheet.ssn), '')) > 8 THEN
                     STUFF((STUFF(sheet.ssn, 4, 0, '-')), 7, 0, '-')
                   ELSE
                     sheet.ssn
                 END AS SSN,
                 concat((isnull(concat(sheet.last_name, ', '), '')), isnull((sheet.first_name), ''), (isnull(concat(' ', sheet.middle_initial), ''))) AS payee,
                 CASE
                   WHEN sheet.eor_loan_out_corp_id IS NULL THEN
                     0
                   ELSE
                     1
                 END AS is_corp,
                 loan_out.corp_name AS corp_name,
                 loan_out.fed_id AS fed_id,
                 inv_grp.invoice_group_id AS idInvoice_group,
                 inv_grp.pay_date AS pay_date,
                 #tmp_Invoice.work_start_date AS work_start_date,
                 #tmp_Invoice.work_end_date AS work_end_date,
                 MAX(office.process_center_name) AS Process_Center_Name,
                 isnull((MAX(office.addr_line_1)), '') AS pc_Addr_Line_1,
                 isnull((MAX(office.addr_line_2)), '') AS pc_Addr_Line_2,
                 isnull((MAX(office.addr_city)), '') AS pc_Addr_City,
                 isnull((MAX(office.addr_state)), '') AS pc_Addr_State,
                 isnull((MAX(office.addr_zip)), '') AS pc_Addr_Zip,
                 isnull((MAX(office.addr_country)), '') AS pc_Country,
                 isnull((MAX(office.phone)), '') AS pc_phone
      INTO       #tmp_cr_register
      FROM       #tmp_cr_keys
      INNER JOIN Capspay.Pr_Invoice inv ON #tmp_Cr_Keys.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
      LEFT JOIN  Capspay.Ps_Pay_Sheet sheet ON #tmp_Cr_Keys.idpay_sheet = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON sheet.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
      INNER JOIN #tmp_invoice ON inv.invoice_id = #tmp_Invoice.idinvoice
      GROUP      BY
        #tmp_Cr_Keys.idinvoice,
        inv.invoice_num,
        #tmp_Cr_Keys.idpay_sheet,
        sheet.project_employee_id,
        sheet.eor_employee_id,
        CASE
          WHEN LEN(isnull(CONVERT(VARCHAR, sheet.ssn), '')) > 8 THEN
            STUFF((STUFF(sheet.ssn, 4, 0, '-')), 7, 0, '-')
          ELSE
            sheet.ssn
        END,
        concat((isnull(concat(sheet.last_name, ', '), '')), isnull((sheet.first_name), ''), (isnull(concat(' ', sheet.middle_initial), ''))),
        CASE
          WHEN sheet.eor_loan_out_corp_id IS NULL THEN
            0
          ELSE
            1
        END,
        loan_out.corp_name,
        loan_out.fed_id,
        inv_grp.invoice_group_id,
        inv_grp.pay_date,
        #tmp_Invoice.work_start_date,
        #tmp_Invoice.work_end_date
      ORDER      BY
        #tmp_Cr_Keys.idinvoice,
        #tmp_Cr_Keys.idpay_sheet

      --  --------------------------
      --  combine pivot and client/proj/emp
      --  --------------------------
      CREATE TABLE #tmp_result
        (
           idclient              BIGINT,
           am_customer_num       VARCHAR(50),
           client_name           VARCHAR(1050),
           client_type           VARCHAR(50),
           aggregate_by          VARCHAR(150),
           prod_job_num          VARCHAR(50),
           prod_job_num_desc     VARCHAR(150),
           category_code         VARCHAR(50),
           category_desc         VARCHAR(150),
           cost_code             VARCHAR(50),
           cost_code_desc        VARCHAR(150),
           idpay_sheet           BIGINT,
           project_name          VARCHAR(1050),
           job_number            VARCHAR(1050),
           invoice_number        VARCHAR(50),
           batch_number          VARCHAR(1050),
           idproject_employee    BIGINT,
           ideor_employee        BIGINT,
           ssn                   VARCHAR(50),
           employee_name         VARCHAR(250),
           is_corp               SMALLINT,
           corp_name             VARCHAR(150),
           fed_id                VARCHAR(50),
           idinvoice_group       BIGINT,
           invoice_date          DATETIME,
           min_invoice_work_date DATETIME,
           max_invoice_work_date DATETIME,
           occ_code              VARCHAR(50),
           occupation            VARCHAR(150),
           cc_occupation         VARCHAR(50),
           work_state            VARCHAR(50),
           union_name            VARCHAR(50),
           work_date_first       DATETIME,
           work_date_last        DATETIME,
           tk1_name              VARCHAR(50),
           tk2_name              VARCHAR(50),
           tk3_name              VARCHAR(50),
           tk4_name              VARCHAR(50),
           tk5_name              VARCHAR(50),
           tk6_name              VARCHAR(50),
           tk7_name              VARCHAR(50),
           tk8_name              VARCHAR(50),
           tk9_name              VARCHAR(50),
           tk10_name             VARCHAR(50),
           tk1_val               VARCHAR(50),
           tk2_val               VARCHAR(50),
           tk3_val               VARCHAR(50),
           tk4_val               VARCHAR(50),
           tk5_val               VARCHAR(50),
           tk6_val               VARCHAR(50),
           tk7_val               VARCHAR(50),
           tk8_val               VARCHAR(50),
           tk9_val               VARCHAR(50),
           tk10_val              VARCHAR(50),
           regular_amount        DECIMAL(20, 2),
           regular_unit          DECIMAL(20, 2),
           overtime_amount       DECIMAL(20, 2),
           overtime_unit         DECIMAL(20, 2),
           other_amount          DECIMAL(20, 2),
           other_unit            DECIMAL(20, 2),
           earnings_amount       DECIMAL(20, 2),
           earnings_hours        DECIMAL(20, 2),
           reimbursable_amount   DECIMAL(20, 2),
           reimbursable_unit     DECIMAL(20, 2),
           total_amount          DECIMAL(20, 2),
           fica                  DECIMAL(20, 2),
           medicare              DECIMAL(20, 2),
           fui                   DECIMAL(20, 2),
           sui                   DECIMAL(20, 2),
           other_tax             DECIMAL(20, 2),
           wc                    DECIMAL(20, 2),
           billable_ded          DECIMAL(20, 2),
           phw                   DECIMAL(20, 2),
           vacation_paid         DECIMAL(20, 2),
           holiday_paid          DECIMAL(20, 2),
           vacation_acc          DECIMAL(20, 2),
           holiday_acc           DECIMAL(20, 2),
           other_fee             DECIMAL(20, 2),
           handling_fee          DECIMAL(20, 2),
           total_fringe          DECIMAL(20, 2),
           line_total            DECIMAL(20, 2),
           process_center_name   VARCHAR(50),
           pc_addr_line_1        VARCHAR(50),
           pc_addr_line_2        VARCHAR(50),
           pc_addr_city          VARCHAR(50),
           pc_addr_state         VARCHAR(50),
           pc_addr_zip           VARCHAR(50),
           pc_country            VARCHAR(50),
           pc_phone              VARCHAR(50),
           user_name             VARCHAR(50),
           eor_name              VARCHAR(150),
           logo_path             VARCHAR(200),
           parameters            VARCHAR(1050)
        )

      INSERT #tmp_result
      SELECT     #tmp_Cr_Register.idclient,
                 #tmp_Cr_Register.am_customer_num,
                 #tmp_Cr_Register.client_name,
                 #tmp_Cr_Register.client_type,
                 #tmp_Cr_Register.invoice_num AS aggregate_by,
                 cliProd.prod_job_num,
                 cliProd.description AS prod_job_num_description,
                 agg.category_code,
                 agg.category_desc,
                 agg.cost_code,
                 agg.cost_code_desc,
                 #tmp_Cr_Register.idpay_sheet,
                 #tmp_Cr_Register.proj_name,
                 #tmp_Cr_Register.job_number,
                 #tmp_Cr_Register.invoice_num,
                 #tmp_Cr_Register.batches,
                 #tmp_Cr_Register.idproject_employee,
                 #tmp_Cr_Register.ideor_employee,
                 #tmp_Cr_Register.ssn,
                 #tmp_Cr_Register.payee,
                 #tmp_Cr_Register.is_corp,
                 #tmp_Cr_Register.corp_name,
                 #tmp_Cr_Register.fed_id,
                 #tmp_Cr_Register.idinvoice_group,
                 #tmp_Cr_Register.pay_date,
                 #tmp_Cr_Register.work_start_date,
                 #tmp_Cr_Register.work_end_date,
                 agg.tx_occ_code,
                 agg.tx_occ_description,
                 agg.tx_cc_occupation,
                 agg.tx_work_state,
                 agg.tx_union_name,
                 agg.tx_work_start,
                 agg.tx_work_end,
                 tks.tk1_name,
                 tks.tk2_name,
                 tks.tk3_name,
                 tks.tk4_name,
                 tks.tk5_name,
                 tks.tk6_name,
                 tks.tk7_name,
                 tks.tk8_name,
                 tks.tk9_name,
                 tks.tk10_name,
                 agg.tk1_val,
                 agg.tk2_val,
                 agg.tk3_val,
                 agg.tk4_val,
                 agg.tk5_val,
                 agg.tk6_val,
                 agg.tk7_val,
                 agg.tk8_val,
                 agg.tk9_val,
                 agg.tk10_val,
                 agg.reg_gross,
                 agg.reg_hours,
                 agg.ot_gross,
                 agg.ot_hours,
                 agg.misc_gross,
                 agg.misc_hours,
                 (agg.reg_gross + agg.ot_gross + agg.misc_gross) AS earnings_amount,
                 (agg.reg_hours + agg.ot_hours + agg.misc_hours) AS earnings_hours,
                 agg.exp_gross,
                 agg.exp_units,
                 agg.total_gross,
                 agg.tax_fica,
                 agg.tax_medi,
                 agg.tax_fui,
                 agg.tax_sui,
                 agg.tax_other,
                 agg.fee_wcomp,
                 agg.billable_ded,
                 agg.fee_phw,
                 agg.vac_paid,
                 agg.hol_paid,
                 agg.vac_acc,
                 agg.hol_acc,
                 agg.fee_other,
                 agg.fee_handling,
                 (agg.tax_fica + agg.tax_medi + agg.tax_fui
                  + agg.tax_sui + agg.tax_other + agg.fee_wcomp
                  + agg.fee_phw + agg.vac_paid + agg.hol_paid
                  + agg.vac_acc + agg.hol_acc + agg.fee_other
                  + agg.fee_handling) AS total_fringe,
                 ((agg.reg_gross + agg.ot_gross + agg.misc_gross
                   + agg.exp_gross) + (agg.tax_fica + agg.tax_medi + agg.tax_fui
                                       + agg.tax_sui + agg.tax_other + agg.fee_wcomp
                                       + agg.billable_ded + agg.fee_phw + agg.vac_paid
                                       + agg.hol_paid + agg.vac_acc + agg.hol_acc
                                       + agg.fee_other + agg.fee_handling)) AS line_total,
                 #tmp_Cr_Register.process_center_name,
                 #tmp_Cr_Register.pc_addr_line_1,
                 #tmp_Cr_Register.pc_addr_line_2,
                 #tmp_Cr_Register.pc_addr_city,
                 #tmp_Cr_Register.pc_addr_state,
                 #tmp_Cr_Register.pc_addr_zip,
                 #tmp_Cr_Register.pc_country,
                 #tmp_Cr_Register.pc_phone,
                 @V_User_Name,
                 @V_Eor_Name,
                 @V_Logo_Path,
                 @V_Param_Str
      FROM       #tmp_pivot agg
      INNER JOIN #tmp_cr_register ON agg.idinvoice = #tmp_Cr_Register.idinvoice
                                     AND agg.idpay_sheet = #tmp_Cr_Register.idpay_sheet
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tks ON #tmp_Cr_Register.idtracking_key_set = tks.tracking_key_set_id
                                                    AND tks.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON agg.idclient_prod_job_num = cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0

      --  --------------------------
      --  final aggregated, sorted output
      --  --------------------------
      SELECT MAX(idclient) AS idClient,
             MAX(am_customer_num) AS am_customer_num,
             REPLACE(client_name, '&amp;', '&') AS client_name,
             MAX(client_type) AS client_type,
             MAX(aggregate_by) AS aggregate_by,
             prod_job_num,
             MAX(prod_job_num_desc) AS prod_job_num_desc,
             isnull(MAX(category_code), 'N/A') AS category_code,
             isnull(MAX(category_desc), 'N/A') AS category_desc,
             isnull(cost_code, 'N/A') AS cost_code,
             isnull(MAX(cost_code_desc), 'N/A') AS cost_code_desc,
             MAX(idpay_sheet) AS idPay_sheet,
             REPLACE(project_name, '&amp;', '&') AS project_name,
             MAX(job_number) AS job_number,
             invoice_number,
             MAX(batch_number) AS batch_number,
             MAX(idproject_employee) AS idProject_employee,
             MAX(ideor_employee) AS ideor_employee,
             MAX(ssn) AS ssn,
             MAX(employee_name) AS employee_name,
             MAX(is_corp) AS is_corp,
             MAX(corp_name) AS corp_name,
             MAX(fed_id) AS fed_id,
             MAX(idinvoice_group) AS idInvoice_group,
             MAX(invoice_date) AS invoice_date,
             MIN(min_invoice_work_date) AS min_invoice_work_date,
             MAX(max_invoice_work_date) AS max_invoice_work_date,
             isnull(occ_code, 'N/A') AS occ_code,
             isnull(occupation, 'N/A') AS occupation,
             isnull(cc_occupation, 'N/A') AS cc_occupation,
             MAX(work_state) AS work_state,
             MAX(union_name) AS union_name,
             MAX(work_date_first) AS work_date_first,
             MAX(work_date_last) AS work_date_last,
             MAX(tk1_name) AS TK1_name,
             MAX(tk2_name) AS TK2_name,
             MAX(tk3_name) AS TK3_name,
             MAX(tk4_name) AS TK4_name,
             MAX(tk5_name) AS TK5_name,
             MAX(tk6_name) AS TK6_name,
             MAX(tk7_name) AS TK7_name,
             MAX(tk8_name) AS TK8_name,
             MAX(tk9_name) AS TK9_name,
             MAX(tk10_name) AS TK10_name,
             MAX(tk1_val) AS tk1_val,
             MAX(tk2_val) AS tk2_val,
             MAX(tk3_val) AS tk3_val,
             MAX(tk4_val) AS tk4_val,
             MAX(tk5_val) AS tk5_val,
             MAX(tk6_val) AS tk6_val,
             MAX(tk7_val) AS tk7_val,
             MAX(tk8_val) AS tk8_val,
             MAX(tk9_val) AS tk9_val,
             MAX(tk10_val) AS tk10_val,
             SUM(regular_amount) AS regular_amount,
             SUM(regular_unit) AS regular_unit,
             SUM(overtime_amount) AS overtime_amount,
             SUM(overtime_unit) AS overtime_unit,
             SUM(other_amount) AS other_amount,
             SUM(other_unit) AS other_unit,
             SUM(earnings_amount) AS earnings_amount,
             SUM(earnings_hours) AS earnings_hours,
             SUM(reimbursable_amount) AS reimbursable_amount,
             SUM(reimbursable_unit) AS reimbursable_unit,
             SUM(total_amount) AS total_amount,
             SUM(fica) AS fica,
             SUM(medicare) AS medicare,
             SUM(fui) AS fui,
             SUM(sui) AS sui,
             SUM(other_tax) AS other_tax,
             SUM(wc) AS wc,
             SUM(billable_ded) AS billable_ded,
             SUM(phw) AS phw,
             SUM(vacation_paid) AS vacation_paid,
             SUM(holiday_paid) AS holiday_paid,
             SUM(vacation_acc) AS vacation_acc,
             SUM(holiday_acc) AS holiday_acc,
             SUM(other_fee) AS other_fee,
             SUM(handling_fee) AS handling_fee,
             SUM(total_fringe) AS total_fringe,
             SUM(line_total) AS line_total,
             MAX(process_center_name) AS process_center_name,
             MAX(pc_addr_line_1) AS pc_addr_line_1,
             MAX(pc_addr_line_2) AS pc_addr_line_2,
             MAX(pc_addr_city) AS pc_addr_city,
             MAX(pc_addr_state) AS pc_addr_state,
             MAX(pc_addr_zip) AS pc_addr_zip,
             MAX(pc_country) AS pc_country,
             MAX(pc_phone) AS pc_phone,
             MAX(user_name) AS user_name,
             MAX(eor_name) AS eor_name,
             MAX(logo_path) AS logo_path,
             MAX(parameters) AS parameters
      FROM   #tmp_result
      GROUP  BY
        client_name,
        prod_job_num,
        isnull(cost_code, 'N/A'),
        project_name,
        invoice_number,
        isnull(occ_code, 'N/A'),
        isnull(occupation, 'N/A'),
        isnull(cc_occupation, 'N/A')
      ORDER  BY
        client_name,
        prod_job_num,
        project_name,
        invoice_number,
        cost_code,
        occ_code,
        occupation

      IF OBJECT_ID('tempdb..#tmp_CR_Keys') IS NOT NULL
        DROP TABLE #tmp_cr_keys

      IF OBJECT_ID('tempdb..#tmp_CR_Keys2') IS NOT NULL
        DROP TABLE #tmp_cr_keys2

      IF OBJECT_ID('tempdb..#tmp_CR_Keys0') IS NOT NULL
        DROP TABLE #tmp_cr_keys0

      IF OBJECT_ID('tempdb..#tmp_CR_Tx') IS NOT NULL
        DROP TABLE #tmp_cr_tx

      IF OBJECT_ID('tempdb..#tmp_CR_Agg') IS NOT NULL
        DROP TABLE #tmp_cr_agg

      IF OBJECT_ID('tempdb..#tmp_Pivot') IS NOT NULL
        DROP TABLE #tmp_pivot

      IF OBJECT_ID('tempdb..#tmp_Invoice') IS NOT NULL
        DROP TABLE #tmp_invoice

      IF OBJECT_ID('tempdb..#tmp_CR_Register') IS NOT NULL
        DROP TABLE #tmp_cr_register

      IF OBJECT_ID('tempdb..#tmp_Result') IS NOT NULL
        DROP TABLE #tmp_result

      IF OBJECT_ID('tempdb..#wc_State_effective') IS NOT NULL
        DROP TABLE #wc_state_effective

      IF OBJECT_ID('tempdb..#tmp_CC') IS NOT NULL
        DROP TABLE #tmp_cc
  END

Go 
