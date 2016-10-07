CREATE PROCEDURE [CapsPay].[rp_fringe_recap_xls] @pOffice                 VARCHAR(50),
                                             @pClient_from              VARCHAR(50),
									@pClient_to         VARCHAR(50),
                                             @pProject_from             VARCHAR(50),
									@pProject_to        VARCHAR(50),
                                             @pCPJob_from VARCHAR(50),
									@pCPJob_to          VARCHAR(50),
                                             @pInvoiceGroup_from     VARCHAR(50),
                                             @pInvoiceGroup_to       VARCHAR(50),
                                             @pInvoice_from           VARCHAR(50),
                                             @pInvoice_to             VARCHAR(50),
                                             @pBatch_from             VARCHAR(20),
                                             @pBatch_to               VARCHAR(20),
                                             @pInvoiceDate_from      VARCHAR(30),
                                             @pInvoiceDate_to        VARCHAR(30),
                                             @pWorkDate_from         VARCHAR(30),
                                             @pWorkDate_to           VARCHAR(30),
                                             @pSSN_from               VARCHAR(50),
                                             @pSSN_to                 VARCHAR(50),
                                             @pWorkState             VARCHAR(50),
                                             @pResState              VARCHAR(50),
                                             @pAggregateBy            VARCHAR(50),
                                             @peor                    BIGINT,
                                             @pUserId                BIGINT
AS
    SPROC:

    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      SET Nocount ON;

      --DECLARE @pOffice VARCHAR(8000) --VARBINARY(8000)
      DECLARE @Username VARCHAR(8000) --VARBINARY(8000)
      DECLARE @Eor VARCHAR(8000) --VARBINARY(8000)
      DECLARE @Logo_Path VARCHAR(8000) --VARBINARY(8000)
      DECLARE @Sql NVARCHAR(Max);

      IF isnull(CONVERT(VARCHAR, @peor), '') = '' -- running from dev IDE, not Application
        BEGIN
            SET @pOffice = NULL
            SET @pClient_from = NULL
            SET @pProject_from = NULL
            SET @pCPJob_from = NULL
            SET @pInvoiceGroup_from = NULL
            SET @pInvoiceGroup_to = NULL
            SET @pInvoice_from = NULL
            SET @pInvoice_to = NULL
            SET @pBatch_from = 80515
            SET @pBatch_to = 80515
            SET @pSSN_from = NULL
            SET @pSSN_to = NULL
            SET @pInvoiceDate_from = NULL
            SET @pInvoiceDate_to = NULL
            SET @pWorkDate_from = NULL
            SET @pWorkDate_to = NULL
            SET @pAggregateBy= 'Invoice'
            SET @peor = '1'
            SET @pUserId = 1799
        END

	   --Handling empty string and zeoroes
        IF @pOffice = ''
            SET @pOffice = NULL;
        IF @pClient_from = ''
            SET @pClient_from = NULL;
        IF @pClient_to = ''
            SET @pClient_to = NULL;
        IF @pProject_from = ''
            SET @pProject_from = NULL;
        IF @pProject_to = ''
            SET @pProject_to = NULL;
        IF @pCPJob_from = ''
            SET @pCPJob_from = NULL;
        IF @pCPJob_to = ''
            SET @pCPJob_to = NULL;
        IF @pInvoiceGroup_from = ''
            SET @pInvoiceGroup_from = NULL;
        IF @pInvoiceGroup_to = ''
            SET @pInvoiceGroup_to = NULL;
        IF @pInvoice_from = ''
            SET @pInvoice_from = NULL;
        IF @pInvoice_to = ''
            SET @pInvoice_to = NULL;
        IF @pBatch_from = ''
            SET @pBatch_from = NULL;
        IF @pBatch_to = ''
            SET @pBatch_to = NULL;
        IF @pInvoiceDate_from = ''
            SET @pInvoiceDate_from = NULL;
        IF @pInvoiceDate_to = ''
            SET @pInvoiceDate_to = NULL;
        IF @pWorkDate_from = ''
            SET @pWorkDate_from = NULL;
        IF @pWorkDate_to = ''
            SET @pWorkDate_to = NULL;
        IF @pSSN_from = ''
            SET @pSSN_from = NULL;
        IF @pSSN_to = ''
            SET @pSSN_to = NULL;
        IF @pWorkState = ''
            SET @pWorkState = NULL;
        IF @pResState = ''
            SET @pResState = NULL;

	   --Handling empty to parameter
	   IF @pInvoiceGroup_to IS NULL SET @pInvoiceGroup_to=@pInvoiceGroup_from
	   IF @pInvoice_to IS NULL SET @pInvoice_to=@pInvoice_from
	   IF @pBatch_to IS NULL SET @pBatch_to=@pBatch_from
	   IF @pSSN_to IS NULL SET @pSSN_to=@pSSN_from

      --  ---------------------------
      --  check parameters
      --  ---------------------------
      IF isnull((@pAggregateBy), '') = ''
        SET @pAggregateBy= 'Invoice'

      IF isnull((@pCPJob_from), '') != ''
        SET @pAggregateBy= 'CPJN'

      --
      --  Variables 
      ----
      --SET @pOffice =(SELECT office_id
      --                FROM   Capspay.Ax_Office
      --                WHERE  process_center_name = @pOffice
      --                       AND is_deleted = 0)
      SET @Username =(SELECT concat(isnull((usr.first_name), ''), ' ', isnull((usr.last_name), ''))
                      FROM   Capspay.Sys_Security_User usr
                      WHERE  usr.security_user_id = @pUserId)
      SET @Eor =(SELECT corp_name
                 FROM   Capspay.Aa_Eor
                 WHERE  eor_id = @peor
                        AND is_deleted = 0)

      --  ---------------------------
      --  Temp tables
      --  ---------------------------
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#FRAgg') IS NOT NULL
        DROP TABLE #fragg

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice

      IF OBJECT_ID('tempdb..#tmpBilling') IS NOT NULL
        DROP TABLE #tmpbilling

      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross

      IF OBJECT_ID('tempdb..#tmpBatchFees') IS NOT NULL
        DROP TABLE #tmpbatchfees

      IF OBJECT_ID('tempdb..#tmpKeysBatch') IS NOT NULL
        DROP TABLE #tmpkeysbatch

      IF OBJECT_ID('tempdb..#tmpTCDef') IS NOT NULL
        DROP TABLE #tmptcdef

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmp_Client_Id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_Client_Prod_Job_Num_Id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id

      CREATE TABLE #tmpkeys
        (
           idclient              BIGINT,
           idinvoice             BIGINT,
           idbatch               BIGINT,
           idclient_prod_job_num BIGINT,
           idtimecard_header     BIGINT,
           idunionlocal          BIGINT,
		 --idScheduleOccupation  INT,
           min_work_date         DATE,
           max_work_date         DATE,
           idproject_employee    BIGINT,
           ideor_employee        BIGINT,
           ssn                   VARCHAR(20),
           payee                 VARCHAR(255),
           ideor_loan_out_corp   BIGINT
        )

      CREATE TABLE #tmptcdef
        (
           idtimecard_header     BIGINT,
           idclient_prod_job_num BIGINT
        )

      CREATE TABLE #tmpbilling
        (
           idtimecard_header     BIGINT,
           idclient_prod_job_num BIGINT,
           idunionlocal          BIGINT,
           billing_state         VARCHAR(1000),
           tax_fica              DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_medi              DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_fui               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_sui               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_other             DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_wcomp             DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_phw               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_vac               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_adv               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_other             DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_handling          DECIMAL(18, 2) DEFAULT '0.00' NOT NULL
        )

      CREATE TABLE #fragg
        (
           idclient           BIGINT,
           client_name        VARCHAR(100),
           am_customer_num    VARCHAR(50),
           client_type        VARCHAR(8000),
           aggregate_by       VARCHAR(50),
           aggregate_by_value VARCHAR(100),
           min_work_date      DATE,
           max_work_date      DATE,
           proj_name          VARCHAR(8000),
           job_number         VARCHAR(8000),
           invoice_numbers    VARCHAR(8000),
           batches            VARCHAR(8000)
        )

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(15)
        )

      SET @Sql='INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
               + REPLACE(@pCPJob_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      --
      -- Keys
      --
      INSERT #tmpkeys
      SELECT idclient,
             idinvoice,
             idbatch,
             idclient_prod_job_num,
             idtimecard_header,
             idunionlocal,
		   --idScheduleOccupation,
             MIN(min_work_date) min_work_date,
             MAX(max_work_date) max_work_date,
             idproject_employee,
             ideor_employee,
             ssn,
             payee,
             ideor_loan_out_corp
      FROM   (SELECT     cli.client_id AS idclient,
                         inv.invoice_id AS idInvoice,
                         batch.batch_id AS idbatch,
                         isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                         tcHed.timecard_header_id AS idtimecard_header,
                         tcHed.union_local_id AS idunionlocal,
					--gross.schedule_occupation_id AS idScheduleOccupation,
                         MIN(iif(tcAdjust.is_negative_adjustment = 1, NULL, gross.work_start_date)) AS min_work_date,
                         MAX(iif(tcAdjust.is_negative_adjustment = 1, NULL, gross.work_end_date)) AS max_work_date,
                         tcHed.project_employee_id AS idproject_employee,
                         sheet.eor_employee_id AS ideor_employee,
                         sheet.ssn AS SSN,
                         concat(isnull(concat(sheet.last_name, ', '), ''), isnull(sheet.first_name, ''), isnull(concat(' ', sheet.middle_initial), ''), iif(sheet.is_paper_less = 1, '*', '')) AS payee,
                         sheet.eor_loan_out_corp_id AS ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Gross gross ON tcHed.timecard_header_id = gross.timecard_header_id
                                                            AND gross.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcAdjust ON tcHed.timecard_header_id = tcAdjust.timecard_header_id
                                                                           AND tcAdjust.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(gross.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = cliProd.client_prod_job_num_id
              LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp ON sheet.eor_employee_address_res_id = eor_emp.eor_employee_address_id
              WHERE      (inv_grp.eor_id = @peor
                          AND (@pInvoiceGroup_from IS NULL
                                OR (inv_grp.invoice_group_id >= @pInvoiceGroup_from
                                    AND inv_grp.invoice_group_id <= @pInvoiceGroup_to))
                          AND (@pInvoice_from IS NULL
                                OR (inv.invoice_num >= @pInvoice_from
                                    AND inv.invoice_num <= @pInvoice_to))
                          AND (@pOffice IS NULL
                                OR (batch.office_id = @pOffice))
                          AND (@pClient_from IS NULL
                                OR (cli.client_id IN (SELECT *
                                                      FROM   #tmp_client_id)))
                          AND (@pProject_from IS NULL
                                OR (@pProject_from IS NULL
                                     OR (Proj.project_id IN (SELECT *
                                                             FROM   #tmp_project_id))))
                          AND (@pCPJob_from IS NULL
                                OR (cliProd.prod_job_num IN (SELECT *
                                                             FROM   #tmp_client_prod_job_num_id)))
                          AND (@pBatch_from IS NULL
                                OR (batch.batch_id >= @pBatch_from
                                    AND batch.batch_id <= @pBatch_to))
                          AND (@pInvoiceDate_from IS NULL
                                OR (inv_grp.pay_date >= @pInvoiceDate_from
                                    AND inv_grp.pay_date <= @pInvoiceDate_to))
                          AND (@pWorkDate_from IS NULL
                                OR (gross.work_start_date >= @pWorkDate_from
                                    AND gross.work_start_date <= @pWorkDate_to))
                          AND (@pSSN_from IS NULL
                                OR (sheet.ssn >= @pSSN_from
                                    AND sheet.ssn <= @pSSN_to))
                          AND (@pWorkState IS NULL
                                OR (gross.work_state = @pWorkState))
                          AND (@pResState IS NULL
                                OR (eor_emp.state = @pResState))
                          AND (inv_grp.is_sent_to_accounting = 1
                                OR ((@pInvoiceGroup_from IS NOT NULL
                                     AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                                     OR (@pInvoice_from IS NOT NULL
                                         AND @pInvoice_from = @pInvoice_to)
                                     OR (@pBatch_from IS NOT NULL
                                         AND @pBatch_from = @pBatch_to)))
                          AND inv_grp.is_deleted = 0)
              GROUP      BY
                cli.client_id,
                inv.invoice_id,
                batch.batch_id,
                isnull(cliProd.client_prod_job_num_id, 0),
                tcHed.timecard_header_id,
                tcHed.union_local_id,
			 --gross.schedule_occupation_id,
                tcHed.project_employee_id,
                sheet.eor_employee_id,
                sheet.ssn,
                concat(isnull(concat(sheet.last_name, ', '), ''), isnull(sheet.first_name, ''), isnull(concat(' ', sheet.middle_initial), ''), iif(sheet.is_paper_less = 1, '*', '')),
                sheet.eor_loan_out_corp_id
              UNION ALL
              --Expenses
              SELECT     cli.client_id AS idclient,
                         inv.invoice_id AS idInvoice,
                         batch.batch_id AS idbatch,
                         isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,                         
					tcHed.timecard_header_id AS idtimecard_header,
                         tcHed.union_local_id AS idunionlocal,
					--expense.schedule_occupation_id AS idScheduleOccupation,
                         MIN(iif(tcAdjust.is_negative_adjustment = 1, NULL, expense.expense_date)) AS min_work_date,
                         MAX(iif(tcAdjust.is_negative_adjustment = 1, NULL, expense.expense_date)) AS max_work_date,
                         tcHed.project_employee_id AS idproject_employee,
                         sheet.eor_employee_id AS ideor_employee,
                         sheet.ssn AS SSN,
                         concat(isnull(concat(sheet.last_name, ', '), ''), isnull(sheet.first_name, ''), isnull(concat(' ', sheet.middle_initial), ''), iif(sheet.is_paper_less = 1, '*', '')) AS payee,
                         sheet.eor_loan_out_corp_id AS ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Tc_Expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                       AND expense.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcAdjust ON tcHed.timecard_header_id = tcAdjust.timecard_header_id
                                                                           AND tcAdjust.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp ON sheet.eor_employee_address_res_id = eor_emp.eor_employee_address_id
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(expense.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) =
                                                                   cliProd.client_prod_job_num_id
              WHERE      (inv_grp.eor_id = @peor
                          AND (@pInvoiceGroup_from IS NULL
                                OR (inv_grp.invoice_group_id >= @pInvoiceGroup_from
                                    AND inv_grp.invoice_group_id <= @pInvoiceGroup_to))
                          AND (@pInvoice_from IS NULL
                                OR (inv.invoice_num >= @pInvoice_from
                                    AND inv.invoice_num <= @pInvoice_to))
                          AND (@pOffice IS NULL
                                OR (batch.office_id = @pOffice))
                          AND (@pClient_from IS NULL
                                OR (Cli.client_id IN (SELECT *
                                                      FROM   #tmp_client_id)))
                          AND (@pProject_from IS NULL
                                OR (Proj.project_id IN (SELECT *
                                                        FROM   #tmp_project_id)))
                          AND (@pCPJob_from IS NULL
                                OR (cliProd.prod_job_num IN (SELECT *
                                                             FROM   #tmp_client_prod_job_num_id)))
                          AND (@pBatch_from IS NULL
                                OR (batch.batch_id >= @pBatch_from
                                    AND batch.batch_id <= @pBatch_to))
                          AND (@pInvoiceDate_from IS NULL
                                OR (inv_grp.pay_date >= @pInvoiceDate_from
                                    AND inv_grp.pay_date <= @pInvoiceDate_to))
                          AND (@pWorkDate_from IS NULL
                                OR (expense.expense_date >= @pWorkDate_from
                                    AND expense.expense_date <= @pWorkDate_to))
                          AND (@pSSN_from IS NULL
                                OR (sheet.ssn >= @pSSN_from
                                    AND sheet.ssn <= @pSSN_to))
                          AND (@pWorkState IS NULL
                                OR (expense.work_state = @pWorkState))
                          AND (@pResState IS NULL
                                OR (eor_emp.state = @pResState))
                          AND (inv_grp.is_sent_to_accounting = 1
                                OR ((@pInvoiceGroup_from IS NOT NULL
                                     AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                                     OR (@pInvoice_from IS NOT NULL
                                         AND @pInvoice_from = @pInvoice_to)
                                     OR (@pBatch_from IS NOT NULL
                                         AND @pBatch_from = @pBatch_to)))
                          AND inv_grp.is_deleted = 0)
              GROUP      BY
                cli.client_id,
                inv.invoice_id,
                batch.batch_id,
                isnull(cliProd.client_prod_job_num_id, 0),
                tcHed.timecard_header_id,
                tcHed.union_local_id,
			 --expense.schedule_occupation_id,
                tcHed.project_employee_id,
                sheet.eor_employee_id,
                sheet.ssn,
                concat(isnull(concat(sheet.last_name, ', '), ''), isnull(sheet.first_name, ''), isnull(concat(' ', sheet.middle_initial), ''), iif(sheet.is_paper_less = 1, '*', '')),
                sheet.eor_loan_out_corp_id
              UNION ALL
              --Other Pay
              SELECT     cli.client_id AS idclient,
                         inv.invoice_id AS idInvoice,
                         batch.batch_id AS idbatch,
                         '' AS idclient_prod_job_num,
                         tcHed.timecard_header_id AS idtimecard_header,
                         tcHed.union_local_id AS idunionlocal,
					--other.schedule_occupation_id AS idScheduleOccupation,
                         MIN(iif(tcAdjust.is_negative_adjustment = 1, NULL, other.other_pay_date)) AS min_work_date,
                         MAX(iif(tcAdjust.is_negative_adjustment = 1, NULL, other.other_pay_date)) AS max_work_date,
                         tcHed.project_employee_id AS idproject_employee,
                         sheet.eor_employee_id AS ideor_employee,
                         sheet.ssn AS SSN,
                         concat(isnull(concat(sheet.last_name, ', '), ''), isnull(sheet.first_name, ''), isnull(concat(' ', sheet.middle_initial), ''), iif(sheet.is_paper_less = 1, '*', '')) AS payee,
                         sheet.eor_loan_out_corp_id AS ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN Capspay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                       AND other.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcAdjust ON tcHed.timecard_header_id = tcAdjust.timecard_header_id
                                                                           AND tcAdjust.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp ON sheet.eor_employee_address_res_id = eor_emp.eor_employee_address_id
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = cliProd.client_prod_job_num_id
              WHERE      (inv_grp.eor_id = @peor
                          AND (@pInvoiceGroup_from IS NULL
                                OR (inv_grp.invoice_group_id >= @pInvoiceGroup_from
                                    AND inv_grp.invoice_group_id <= @pInvoiceGroup_to))
                          AND (@pInvoice_from IS NULL
                                OR (inv.invoice_num >= @pInvoice_from
                                    AND inv.invoice_num <= @pInvoice_to))
                          AND (@pOffice IS NULL
                                OR (batch.office_id = @pOffice))
                          AND (@pClient_from IS NULL
                                OR (Cli.client_id IN (SELECT *
                                                      FROM   #tmp_client_id)))
                          AND (@pProject_from IS NULL
                                OR (Proj.project_id IN (SELECT *
                                                        FROM   #tmp_project_id)))
                          AND (@pCPJob_from IS NULL
                                OR (cliProd.prod_job_num >= @pCPJob_from))
                          AND (@pBatch_from IS NULL
                                OR (batch.batch_id >= @pBatch_from
                                    AND batch.batch_id <= @pBatch_to))
                          AND (@pInvoiceDate_from IS NULL
                                OR (inv_grp.pay_date >= @pInvoiceDate_from
                                    AND inv_grp.pay_date <= @pInvoiceDate_to))
                          AND (@pWorkDate_from IS NULL
                                OR (other.other_pay_date >= @pWorkDate_from
                                    AND other.other_pay_date <= @pWorkDate_to))
                          AND (@pSSN_from IS NULL
                                OR (sheet.ssn >= @pSSN_from
                                    AND sheet.ssn <= @pSSN_to))
                          AND (@pWorkState IS NULL
                                OR (other.work_state = @pWorkState))
                          AND (@pResState IS NULL
                                OR (eor_emp.state = @pResState))
                          AND (inv_grp.is_sent_to_accounting = 1
                                OR ((@pInvoiceGroup_from IS NOT NULL
                                     AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                                     OR (@pInvoice_from IS NOT NULL
                                         AND @pInvoice_from = @pInvoice_to)
                                     OR (@pBatch_from IS NOT NULL
                                         AND @pBatch_from = @pBatch_to)))
                          AND inv_grp.is_deleted = 0)
              GROUP      BY
                cli.client_id,
                inv.invoice_id,
                batch.batch_id,
                tcHed.timecard_header_id,
                tcHed.union_local_id,
			 --other.schedule_occupation_id,
                tcHed.project_employee_id,
                sheet.eor_employee_id,
                sheet.ssn,
                concat(isnull(concat(sheet.last_name, ', '), ''), isnull(sheet.first_name, ''), isnull(concat(' ', sheet.middle_initial), ''), iif(sheet.is_paper_less = 1, '*', '')),
                sheet.eor_loan_out_corp_id)zz
      GROUP  BY
        idclient,
        idinvoice,
        idbatch,
        idclient_prod_job_num,
        idtimecard_header,
        idunionlocal,
	   --idScheduleOccupation,
        idproject_employee,
        ideor_employee,
        ssn,
        payee,
        ideor_loan_out_corp
      UNION ALL
      --fee only batches
      SELECT     clc.client_id AS idclient,
                 inv.invoice_id AS idInvoice,
                 batch.batch_id AS idbatch,
                 isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                 NULL AS idtimecard_header,
                 NULL AS idunionlocal,
			  --NULL AS idScheduleOccupation,
                 NULL AS min_work_date,
                 NULL AS max_work_date,
                 NULL AS idproject_employee,
                 NULL AS ideor_employee,
                 NULL AS ssn,
                 NULL AS payee,
                 NULL AS ideor_loan_out_corp
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client clc ON inv_grp.client_id = clc.client_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = cliProd.client_prod_job_num_id
      WHERE      (inv_grp.eor_id = @peor
                  AND (@pInvoiceGroup_from IS NULL
                        OR (inv_grp.invoice_group_id >= @pInvoiceGroup_from
                            AND inv_grp.invoice_group_id <= @pInvoiceGroup_to))
                  AND (@pInvoice_from IS NULL
                        OR (inv.invoice_num >= @pInvoice_from
                            AND inv.invoice_num <= @pInvoice_to))
                  AND (@pOffice IS NULL
                        OR (batch.office_id = @pOffice))
                  AND (@pClient_from IS NULL
                        OR (clc.client_id IN (SELECT *
                                              FROM   #tmp_client_id)))
                  AND (@pProject_from IS NULL
                        OR (Proj.project_id IN (SELECT *
                                                FROM   #tmp_project_id)))
                  AND (@pCPJob_from IS NULL
                        OR (cliProd.prod_job_num IN (SELECT *
                                                     FROM   #tmp_client_prod_job_num_id)))
                  AND (@pBatch_from IS NULL
                        OR (batch.batch_id >= @pBatch_from
                            AND batch.batch_id <= @pBatch_to))
                  AND (@pInvoiceDate_from IS NULL
                        OR (inv_grp.pay_date >= @pInvoiceDate_from
                            AND inv_grp.pay_date <= @pInvoiceDate_to))
                  AND (inv_grp.is_sent_to_accounting = 1
                        OR ((@pInvoiceGroup_from IS NOT NULL
                             AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                             OR (@pInvoice_from IS NOT NULL
                                 AND @pInvoice_from = @pInvoice_to)
                             OR (@pBatch_from IS NOT NULL
                                 AND @pBatch_from = @pBatch_to)))
                  AND (@pSSN_from IS NULL
                       AND @pWorkState IS NULL
                       AND @pResState IS NULL)
                  AND inv_grp.is_deleted = 0)

      --
      -- Earnings
      --
      -- Gross
      --
      SELECT idinvoice,
             idtimecard_header,
             idclient_prod_job_num,
             idunionlocal,
		   --idScheduleOccupation,
             min_work_date,
             max_work_date,
             SUM(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN isnull(is_corp, 0) = 0
                                                AND isnull(is_taxable, 1) = 1
                                                AND NOT(isnull(is_holiday, 0) = 1
                                                         OR isnull(is_vacation, 0) = 1) THEN
                                             isnull(pay_amount, 0)
                                           ELSE
                                             0
                                         END)) AS taxable_gross,
             SUM(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN isnull(is_taxable, 1) = 0
                                                AND NOT(isnull(is_holiday, 0) = 1
                                                         OR isnull(is_vacation, 0) = 1) THEN
                                             isnull(pay_amount, 0)
                                           ELSE
                                             0
                                         END)) AS nontaxable_gross,
             SUM(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN isnull(is_corp, 0) = 1
                                                AND isnull(is_taxable, 1) = 1
                                                AND NOT(isnull(is_holiday, 0) = 1
                                                         OR isnull(is_vacation, 0) = 1) THEN
                                             isnull(pay_amount, 0)
                                           ELSE
                                             0
                                         END)) AS corp_gross,
             SUM(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN isnull(is_holiday, 0) = 1
                                                 OR isnull(is_vacation, 0) = 1 THEN
                                             isnull(pay_amount, 0)
                                           ELSE
                                             0
                                         END)) AS vac_gross,
             SUM(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN NOT(isnull(is_holiday, 0) = 1
                                                     OR isnull(is_vacation, 0) = 1) THEN
                                             isnull(pay_amount, 0)
                                           ELSE
                                             0
                                         END)) AS total_gross
      INTO   #tmpgross
      FROM   (SELECT     #tmpkeys.idinvoice,
                         #tmpkeys.idtimecard_header,
                         COALESCE(tcgross.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                         #tmpkeys.idunionlocal,
                         --tcgross.Schedule_Occupation_Id AS idScheduleOccupation,
					#tmpkeys.min_work_date,
                         #tmpkeys.max_work_date,
                         iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                         payType.is_holiday,
                         payType.is_vacation,
                         payType.is_taxable,
                         SUM(tcgross.g_gross) pay_amount
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tched ON #tmpkeys.idtimecard_header = tched.timecard_header_id
                                                             AND tched.is_deleted = 0
              LEFT JOIN Capspay.Tc_Timecard_Gross tcgross ON #tmpkeys.idtimecard_header = tcgross.timecard_header_id
                                                              AND tcgross.is_deleted = 0
												  AND ISNULL(#tmpkeys.idclient_prod_job_num,0)=ISNULL(tcgross.Client_Prod_Job_Num_Id,0)
												  --AND ISNULL(#tmpkeys.idScheduleOccupation,0)=ISNULL(tcgross.Schedule_Occupation_Id,0)
												  AND tcgross.Is_Deleted=0
		    INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                        AND eor.is_deleted = 0
              LEFT JOIN Capspay.Pr_Pay_Type payType ON tcgross.pay_type_id = payType.pay_type_id
		    WHERE (@pWorkState IS NULL OR tcgross.work_state=@pWorkState)

              GROUP      BY
                #tmpkeys.idinvoice,
                #tmpkeys.idtimecard_header,
                COALESCE(tcgross.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
                #tmpkeys.idunionlocal,
			 --tcgross.Schedule_Occupation_Id,
                #tmpkeys.min_work_date,
                #tmpkeys.max_work_date,
                iif(eor.employee_type_id = 2, 1, 0),
                payType.is_holiday,
                payType.is_vacation,
                payType.is_taxable
              UNION ALL
              SELECT     #tmpkeys.idinvoice,
                         #tmpkeys.idtimecard_header,
                         COALESCE(#tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                         #tmpkeys.idunionlocal,
					--tce.Schedule_Occupation_Id AS idScheduleOccupation,
                         #tmpkeys.min_work_date,
                         #tmpkeys.max_work_date,
                         iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                         tce.is_holiday,
                         tce.is_vacation,
                         tce.is_taxable,
                         SUM(tce.expense_amount) pay_amount
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tched ON #tmpkeys.idtimecard_header = tched.timecard_header_id
                                                             AND tched.is_deleted = 0
              INNER JOIN Capspay.Tc_Expense tce ON #tmpkeys.idtimecard_header = tce.timecard_header_id
		    										  AND ISNULL(#tmpkeys.idclient_prod_job_num,0)=ISNULL(tce.Client_Prod_Job_Num_Id,0)
												  --AND ISNULL(#tmpkeys.idScheduleOccupation,0)=ISNULL(tce.Schedule_Occupation_Id,0)
                                                   AND tce.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                        AND eor.is_deleted = 0
              WHERE (@pWorkState IS NULL OR tce.work_state=@pWorkState)
		    GROUP      BY
                #tmpkeys.idinvoice,
                #tmpkeys.idtimecard_header,
                COALESCE(#tmpkeys.idclient_prod_job_num, 0),
                #tmpkeys.idunionlocal,
			 --tce.Schedule_Occupation_Id,
                #tmpkeys.min_work_date,
                #tmpkeys.max_work_date,
                iif(eor.employee_type_id = 2, 1, 0),
                tce.is_holiday,
                tce.is_vacation,
                tce.is_taxable
              UNION ALL
              SELECT     #tmpkeys.idinvoice,
                         #tmpkeys.idtimecard_header,
                         COALESCE(#tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                         #tmpkeys.idunionlocal,
					--tco.Schedule_Occupation_Id AS idScheduleOccupation,
                         #tmpkeys.min_work_date,
                         #tmpkeys.max_work_date,
                         iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                         tco.is_holiday,
                         tco.is_vacation,
                         tco.is_taxable,
                         SUM(tco.other_pay_total_gross) pay_amount
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tched ON #tmpkeys.idtimecard_header = tched.timecard_header_id
                                                             AND tched.is_deleted = 0
              INNER JOIN Capspay.Tc_Other_Pay tco ON #tmpkeys.idtimecard_header = tco.timecard_header_id
		    										  AND ISNULL(#tmpkeys.idclient_prod_job_num,0)=ISNULL(tched.Client_Prod_Job_Num_Id,0)
												  --AND ISNULL(#tmpkeys.idScheduleOccupation,0)=ISNULL(tco.Schedule_Occupation_Id,0)
                                                     AND tco.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                        AND eor.is_deleted = 0
              WHERE (@pWorkState IS NULL OR tco.work_state=@pWorkState)
		    GROUP      BY
                #tmpkeys.idinvoice,
                #tmpkeys.idtimecard_header,
                COALESCE(#tmpkeys.idclient_prod_job_num, 0),
                #tmpkeys.idunionlocal,
			 --tco.Schedule_Occupation_Id,
                #tmpkeys.min_work_date,
                #tmpkeys.max_work_date,
                iif(eor.employee_type_id = 2, 1, 0),
                tco.is_holiday,
                tco.is_vacation,
                tco.is_taxable)tmp
      GROUP  BY
        idinvoice,
        idtimecard_header,
        idclient_prod_job_num,
        idunionlocal,
	   --idScheduleOccupation,
        min_work_date,
        max_work_date

      --
      -- billed taxes
      --
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              billing_state,
              tax_fica,
              tax_medi,
              tax_fui,
              tax_sui,
              tax_other,
              fee_wcomp,
              fee_phw,
              fee_vac,
              fee_adv,
              fee_other,
              fee_handling)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(taxes.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                 #tmpkeys.idunionlocal,
                 CASE
                   WHEN taxes.tk_work_state != '' THEN
                     taxes.tk_work_state
                   ELSE
                     (CASE
                        WHEN taxes.work_state != '' THEN
                          taxes.work_state
                        ELSE
                          taxes.state
                      END)
                 END AS billing_state,
                 SUM(CASE
                       WHEN isnull(taxType.overhead_type, 'OTHER') = 'FICA' THEN
                         isnull(taxes.amount, 0)
                       ELSE
                         0
                     END) AS tax_FICA,
                 SUM(CASE
                       WHEN isnull(taxType.overhead_type, 'OTHER') = 'MED' THEN
                         isnull(taxes.amount, 0)
                       ELSE
                         0
                     END) AS tax_MED,
                 SUM(CASE
                       WHEN isnull(taxType.overhead_type, 'OTHER') = 'FUI' THEN
                         isnull(taxes.amount, 0)
                       ELSE
                         0
                     END) AS tax_FUI,
                 SUM(CASE
                       WHEN isnull(taxType.overhead_type, 'OTHER') = 'SUI' THEN
                         isnull(taxes.amount, 0)
                       ELSE
                         0
                     END) AS tax_SUI,
                 SUM(CASE
                       WHEN NOT (isnull(taxType.overhead_type, 'OTHER') IN ('FICA', 'MED', 'FUI', 'SUI')) THEN
                         isnull(taxes.amount, 0)
                       ELSE
                         0
                     END) AS tax_OTHER,
                 0 AS fee_wcomp,
                 0 AS fee_phw,
                 0 AS fee_vac,
                 0 AS fee_adv,
                 0 AS fee_other,
                 0 AS fee_handling
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Billing_Tax taxes ON #tmpkeys.idtimecard_header = taxes.timecard_header_id
                                                          AND #tmpkeys.idclient_prod_job_num = COALESCE(taxes.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                                          AND taxes.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON taxes.tax_type_id = taxType.tax_type_id
      WHERE      (@pWorkState IS NULL
                       OR (CASE
                             WHEN isnull(taxes.tk_work_state, '') != '' THEN
                               taxes.tk_work_state
                             ELSE
                               (CASE
                                  WHEN isnull(taxes.work_state, '') != '' THEN
                                    taxes.work_state
                                  ELSE
                                    taxes.state
                                END)
                           END = @pWorkState))
	 GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(taxes.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        CASE
          WHEN taxes.tk_work_state != '' THEN
            taxes.tk_work_state
          ELSE
            (CASE
               WHEN taxes.work_state != '' THEN
                 taxes.work_state
               ELSE
                 taxes.state
             END)
        END

      --
      -- Workers Comp
      --
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              billing_state,
              fee_wcomp)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(wc.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                 #tmpkeys.idunionlocal,
                 CASE
                   WHEN wc.tk_work_state != '' THEN
                     wc.tk_work_state
                   ELSE
                     (CASE
                        WHEN wc.work_state != '' THEN
                          wc.work_state
                        ELSE
                          wc.state
                      END)
                 END AS billing_state,
                 SUM(isnull(wc.amount, 0)) AS fee_wcomp
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp wc ON #tmpkeys.idtimecard_header = wc.timecard_header_id
                                                                AND #tmpkeys.idclient_prod_job_num = COALESCE(wc.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                                                AND wc.is_deleted = 0
      WHERE      (@pWorkState IS NULL
                  OR CASE
                       WHEN ISNULL(wc.tk_work_state,'') != '' THEN
                         wc.tk_work_state
                       ELSE
                         (CASE
                            WHEN ISNULL(wc.work_state,'') != '' THEN
                              wc.work_state
                            ELSE
                              wc.state
                          END)
                     END = @pWorkState)
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(wc.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        CASE
          WHEN wc.tk_work_state != '' THEN
            wc.tk_work_state
          ELSE
            (CASE
               WHEN wc.work_state != '' THEN
                 wc.work_state
               ELSE
                 wc.state
             END)
        END

      --
      -- Billable Deductions
      --
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              billing_state,
              fee_adv)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(ded.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                 #tmpkeys.idunionlocal AS idUnionLocal,
                 CASE
                   WHEN ded.tk_work_state != '' THEN
                     ded.tk_work_state
                   ELSE
                     (CASE
                        WHEN ded.work_state != '' THEN
                          ded.work_state
                        ELSE
                          ded.state
                      END)
                 END AS billing_state,
                 SUM(isnull(ded.amount, 0)) AS fee_adv
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction ded ON #tmpkeys.idtimecard_header = ded.timecard_header_id
                                                              AND #tmpkeys.idclient_prod_job_num = COALESCE(ded.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                                              AND ded.is_deleted = 0
      WHERE      (@pWorkState IS NULL
                  OR CASE
                       WHEN ISNULL(ded.tk_work_state,'') != '' THEN
                         ded.tk_work_state
                       ELSE
                         (CASE
                            WHEN ISNULL(ded.work_state,'') != '' THEN
                              ded.work_state
                            ELSE
                              ded.state
                          END)
                     END = @pWorkState)
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(ded.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        CASE
          WHEN ded.tk_work_state != '' THEN
            ded.tk_work_state
          ELSE
            (CASE
               WHEN ded.work_state != '' THEN
                 ded.work_state
               ELSE
                 ded.state
             END)
        END

      --
      -- FEES
      --
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              billing_state,
              tax_fica,
              tax_medi,
              tax_fui,
              tax_sui,
              tax_other,
              fee_wcomp,
              fee_phw,
              fee_vac,
              fee_adv,
              fee_other,
              fee_handling)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(fee.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                 #tmpkeys.idunionlocal,
                 CASE
                   WHEN fee.tk_work_state != '' THEN
                     fee.tk_work_state
                   ELSE
                     (CASE
                        WHEN fee.work_state != '' THEN
                          fee.work_state
                        ELSE
                          fee.state
                      END)
                 END AS billing_state,
                 0 AS tax_FICA,
                 0 AS tax_MEDI,
                 0 AS tax_FUI,
                 0 AS tax_SUI,
                 0 AS tax_other,
                 0 AS fee_wcomp,
                 0 AS fee_phw,
                 0 AS fee_vac,
                 0 AS fee_adv,
                 SUM(CASE
                       WHEN NOT(isnull(OHType.overhead_type, 'OTHER') IN ('FICA', 'MED', 'FUI', 'SUI',
                                                                          'WC', 'PW', 'VAC', 'HAND')) THEN
                         isnull(fee.amount, 0)
                       ELSE
                         0
                     END) AS fee_other,
                 SUM(CASE
                       WHEN isnull(OHType.overhead_type, 'OTHER') = 'HAND' THEN
                         isnull(fee.amount, 0)
                       ELSE
                         0
                     END) AS fee_handling
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Billing_Fee fee ON #tmpkeys.idtimecard_header = fee.timecard_header_id
                                                        AND #tmpkeys.idclient_prod_job_num = COALESCE(fee.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                                        AND fee.is_deleted = 0
      INNER JOIN Capspay.Cf_Fee_Type feeType ON fee.fee_type_id = feeType.fee_type_id
      INNER JOIN Capspay.Cc_Overhead_Type OHType ON feeType.overhead_type_id = OHType.overhead_type_id
      WHERE      (@pWorkState IS NULL
                  OR CASE
                       WHEN ISNULL(fee.tk_work_state,'') != '' THEN
                         fee.tk_work_state
                       ELSE
                         (CASE
                            WHEN ISNULL(fee.work_state,'') != '' THEN
                              fee.work_state
                            ELSE
                              fee.state
                          END)
                     END = @pWorkState)
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(fee.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        CASE
          WHEN fee.tk_work_state != '' THEN
            fee.tk_work_state
          ELSE
            (CASE
               WHEN fee.work_state != '' THEN
                 fee.work_state
               ELSE
                 fee.state
             END)
        END

      --
      -- UNION FRINGES
      --
      INSERT #tmpbilling
             (idtimecard_header,
              idclient_prod_job_num,
              idunionlocal,
              billing_state,
              fee_phw,
              fee_vac)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(fringe.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                 #tmpkeys.idunionlocal,
                 loc.loc_state,
                 SUM(CASE
                       WHEN (frType.is_vacation = 0
                             AND frType.is_holiday = 0) THEN
                         isnull(fringe.fringe_amount, 0)
                       ELSE
                         0
                     END) AS fee_phw,
                 0 AS fee_vac
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Day tcDay ON #tmpkeys.idtimecard_header = tcDay.timecard_header_id
      INNER JOIN Capspay.Tc_Fringe fringe ON tcDay.timecard_header_id = fringe.timecard_header_id
                                             AND #tmpkeys.idclient_prod_job_num = COALESCE(fringe.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)
                                             AND fringe.timecard_day_id = tcDay.timecard_day_id
                                             AND fringe.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON fringe.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frline.fr_fringe_type_id = frType.fr_fringe_type_id
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.idtimecard_header = tcHed.timecard_header_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Su_Location loc ON ISNULL(tcDay.Location_Id,tcHed.location_id) = loc.location_id
                                            AND loc.is_deleted = 0
      WHERE      (@pWorkState IS NULL
                   OR (loc.loc_state = @pWorkState))
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(fringe.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0),
        #tmpkeys.idunionlocal,
        loc.loc_state

      --
      --Batch Fees
      --
      SELECT DISTINCT
             idbatch
             --idclient_prod_job_num
      INTO   #tmpkeysbatch
      FROM   #tmpkeys;

      SELECT     inv_grp.client_id AS idclient,
                 batch.invoice_id AS idinvoice,
                 @pAggregateBy AS aggregate_by,
                 CASE
                   WHEN @pAggregateBy = 'Invoice' THEN
                     CONVERT(VARCHAR,inv.invoice_num)
                   WHEN @pAggregateBy = 'CPJN' THEN
                     isnull(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                             + cliProd.description), '')
                   WHEN @pAggregateBy = 'Project' THEN
                     proj.proj_name
                   ELSE
                     CONVERT(VARCHAR,inv.invoice_num)
                 END AS aggregate_by_value,
                 isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                 feeType.fee_type AS fee_type,
                 feeType.description AS fee_description,
                 SUM(CASE
                       WHEN isnull(OHType.overhead_type, 'OTHER') = 'FICA' THEN
                         isnull(batchfee.amount, 0)
                       ELSE
                         0
                     END) AS tax_FICA,
                 SUM(CASE
                       WHEN isnull(OHType.overhead_type, 'OTHER') = 'MED' THEN
                         isnull(batchfee.amount, 0)
                       ELSE
                         0
                     END) AS tax_MEDI,
                 SUM(CASE
                       WHEN isnull(OHType.overhead_type, 'OTHER') = 'FUI' THEN
                         isnull(batchfee.amount, 0)
                       ELSE
                         0
                     END) AS tax_FUI,
                 SUM(CASE
                       WHEN isnull(OHType.overhead_type, 'OTHER') = 'SUI' THEN
                         isnull(batchfee.amount, 0)
                       ELSE
                         0
                     END) AS tax_SUI,
                 0 AS tax_other,
                 SUM(CASE
                       WHEN isnull(OHType.overhead_type, 'OTHER') = 'WC' THEN
                         isnull(batchfee.amount, 0)
                       ELSE
                         0
                     END) AS fee_wcomp,
                 SUM(CASE
                       WHEN isnull(OHType.overhead_type, 'OTHER') = 'PW' THEN
                         isnull(batchfee.amount, 0)
                       ELSE
                         0
                     END) AS fee_phw,
                 SUM(CASE
                       WHEN isnull(OHType.overhead_type, 'OTHER') = 'VAC' THEN
                         isnull(batchfee.amount, 0)
                       ELSE
                         0
                     END) AS fee_vac,
                 0 AS fee_adv,
                 SUM(CASE
                       WHEN NOT(isnull(OHType.overhead_type, 'OTHER') IN('FICA', 'MED', 'FUI', 'SUI',
                                                                         'WC', 'PW', 'VAC', 'HAND')) THEN
                         isnull(batchfee.amount, 0)
                       ELSE
                         0
                     END) AS fee_other,
                 SUM(CASE
                       WHEN isnull(OHType.overhead_type, 'OTHER') = 'HAND' THEN
                         isnull(batchfee.amount, 0)
                       ELSE
                         0
                     END) AS fee_handling
      INTO       #tmpbatchfees
      FROM       #tmpkeysbatch
      INNER JOIN Capspay.Pa_Batch batch ON #tmpkeysbatch.idbatch = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Pa_Batch_Billing batchfee ON batch.batch_id = batchfee.batch_id
                                                      AND batchfee.is_deleted = 0
      INNER JOIN Capspay.Cf_Fee_Type feeType ON batchfee.fee_type_id = feeType.fee_type_id
      INNER JOIN Capspay.Cc_Overhead_Type OHType ON feeType.overhead_type_id = OHType.overhead_type_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) =
                                                           cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0
      WHERE      @pAggregateBy != 'Employee'
      GROUP      BY
        inv_grp.client_id,
        batch.invoice_id,
        CASE
          WHEN @pAggregateBy = 'Invoice' THEN
            CONVERT(VARCHAR,inv.invoice_num)
          WHEN @pAggregateBy = 'CPJN' THEN
            isnull(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                    + cliProd.description), '')
          WHEN @pAggregateBy = 'Project' THEN
            proj.proj_name
          ELSE
            CONVERT(VARCHAR,inv.invoice_num)
        END,
        isnull(cliProd.client_prod_job_num_id, 0),
        feeType.fee_type,
        feeType.description

      --
      -- Invoice Work Dates
      --
      SELECT idinvoice,
             MIN(min_work_date) AS inv_min_work_date,
             MAX(max_work_date) AS inv_max_work_date
      INTO   #tmpinvoice
      FROM   #tmpgross
      GROUP  BY
        idinvoice

      --
      --Final Result
      --
      -- Aggregates
      --
      INSERT #fragg
      SELECT     inv_cli.client_id,
                 CASE
                   WHEN isnull(clAddr.production_company, '') != '' THEN
                     clAddr.production_company
                   ELSE
                     cli.client_name
                 END AS Client_Name,
                 COALESCE(inv_cli.am_customer_num, cli.am_customer_num) AS am_customer_num,
                 STUFF((SELECT     DISTINCT
                                   ',' + hType.contract_type
                        FROM       Capspay.Cl_Project proj2
                        INNER JOIN Capspay.Hg_Contract_Type hType ON proj2.contract_type_id = hType.contract_type_id
                        WHERE      MAX(batch.project_id) = proj2.project_id
                        FOR Xml Path ('')), 1, 1, '') AS client_type,
                 @pAggregateBy AS aggregate_by,
                 CASE
                   WHEN @pAggregateBy = 'Invoice' THEN
                     CAST(inv.invoice_num AS VARCHAR(20))
                   WHEN @pAggregateBy = 'CPJN' THEN
                     isnull(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                             + cliProd.description), '')
                   WHEN @pAggregateBy = 'Project' THEN
                     proj.proj_name
                   WHEN @pAggregateBy = 'Employee' THEN
                     #tmpkeys.ssn
                   ELSE
                     CAST(inv.invoice_num AS VARCHAR(20))
                 END AS aggregate_by_value,
                 MIN(#tmpkeys.min_work_date) AS min_work_date,
                 MAX(#tmpkeys.max_work_date) AS max_work_date,
                 MAX(proj.proj_name) AS Proj_Name,
                 CASE
                   WHEN @pAggregateBy = 'Project'
                         OR @pAggregateBy = 'Invoice' THEN
                     STUFF((SELECT DISTINCT
                                   ',' + job_number
                            FROM   Capspay.Cl_Project proj2
                            WHERE  MAX(batch.project_id) = proj2.project_id
                            FOR Xml Path ('')), 1, 1, '')
                   ELSE
                     ''
                 END AS job_number,
                 CASE
                   WHEN @pAggregateBy = 'Invoice' THEN
                     Capspay.fn_group_concat_invoices(MAX(inv_grp.invoice_group_id))
                   ELSE
                     ''
                 END AS invoice_numbers,
                 CASE
                   WHEN @pAggregateBy = 'Invoice' THEN
                     Capspay.fn_group_concat_batches(MAX(inv_grp.invoice_group_id))
                   ELSE
                     ''
                 END AS batches
      FROM       #tmpkeys
      INNER JOIN Capspay.Pa_Batch batch ON #tmpkeys.idbatch = batch.batch_id
                                           AND batch.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project inv_proj ON inv_grp.project_id = inv_proj.project_id
      LEFT JOIN  Capspay.Cl_Client inv_cli ON inv_grp.client_id = inv_cli.client_id
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cli.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON #tmpkeys.idclient_prod_job_num = cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0
      GROUP      BY
        inv_cli.client_id,
        CASE
          WHEN isnull(clAddr.production_company, '') != '' THEN
            clAddr.production_company
          ELSE
            cli.client_name
        END,
        COALESCE(inv_cli.am_customer_num, cli.am_customer_num),
        CASE
          WHEN @pAggregateBy = 'Invoice' THEN
            CAST(inv.invoice_num AS VARCHAR(20))
          WHEN @pAggregateBy = 'CPJN' THEN
            isnull(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                    + cliProd.description), '')
          WHEN @pAggregateBy = 'Project' THEN
            proj.proj_name
          WHEN @pAggregateBy = 'Employee' THEN
            #tmpkeys.ssn
          ELSE
            CAST(inv.invoice_num AS VARCHAR(20))
        END
      ORDER      BY
        aggregate_by_value

      --  ------------------
      --  output table
      --  ------------------
      CREATE TABLE #tresult
        (
           aggregate_by        VARCHAR(50),
           aggregate_by_value  VARCHAR(100),
           process_center_name VARCHAR(50),
           addr_line_1         VARCHAR(50),
           addr_line_2         VARCHAR(50),
           addr_city           VARCHAR(50),
           addr_state          VARCHAR(50),
           addr_zip            VARCHAR(50),
           addr_country        VARCHAR(50),
           phone               VARCHAR(50),
           idclient            BIGINT,
           am_customer_num     VARCHAR(50),
           client_name         VARCHAR(100),
           client_type         VARCHAR(3000),
           proj_name           VARCHAR(3000),
           job_number          VARCHAR(3000),
           inv_min_work_date   DATE,
           inv_max_work_date   DATE,
           ideor_employee      BIGINT,
           ssn                 VARCHAR(20),
           ssn_masked          VARCHAR(20),
           payee               VARCHAR(150),
           corp_name           VARCHAR(150),
           corp_number         VARCHAR(20),
           batches             VARCHAR(3000),
           idinvoice_group     BIGINT,
           pay_date            DATE,
           invoice_numbers     VARCHAR(3000),
           union_id            VARCHAR(3000),
           prod_job_num        VARCHAR(50),
           prod_job_desc       VARCHAR(50),
           min_work_date       DATE,
           max_work_date       DATE,
           taxable_gross       DECIMAL(18, 2),
           nontaxable_gross    DECIMAL(18, 2),
           corp_gross          DECIMAL(18, 2),
           total_gross         DECIMAL(18, 2),
           tax_fica            DECIMAL(18, 2),
           tax_medi            DECIMAL(18, 2),
           tax_fui             DECIMAL(18, 2),
           tax_sui             DECIMAL(18, 2),
           fee_wcomp           DECIMAL(18, 2),
           fee_phw             DECIMAL(18, 2),
           fee_vac             DECIMAL(18, 2),
           fee_adv             DECIMAL(18, 2),
           fee_other           DECIMAL(18, 2),
           fee_handling        DECIMAL(18, 2),
           username            VARCHAR(150),
           order_by_1          VARCHAR(150),
           order_by_2          VARCHAR(150),
           eor_name            VARCHAR(150),
           logo_path           VARCHAR(8000)
        )

      INSERT #tresult
      SELECT     @pAggregateBy AS aggregate_by,
                 #fragg.aggregate_by_value,
                 office.process_center_name,
                 isnull(CONVERT(VARCHAR, office.addr_line_1), '') AS Addr_Line_1,
                 isnull(CONVERT(VARCHAR, office.addr_line_2), '') AS Addr_Line_2,
                 isnull((MAX(office.addr_city)), '') AS Addr_City,
                 isnull(office.addr_state, '') AS Addr_State,
                 isnull(office.addr_zip, '') AS Addr_Zip,
                 isnull(office.addr_country, '') AS Addr_Country,
                 isnull(CONVERT(VARCHAR, office.phone), '') AS phone,
                 #fragg.idclient,
                 #fragg.am_customer_num,
                 #fragg.client_name,
                 #fragg.client_type,
                 #fragg.proj_name,
                 #fragg.job_number,
                 MIN(#fragg.min_work_date) AS inv_min_work_date,
                 MAX(#fragg.max_work_date) AS inv_max_work_date,
                 #tmpkeys.ideor_employee,
                 #tmpkeys.ssn,
                 concat('x-', SUBSTRING(#tmpkeys.ssn, 6, 4)) AS SSN_masked,
                 #tmpkeys.payee,
                 loan_out.corp_name,
                 loan_out.fed_id AS corp_number,
                 #fragg.batches,
                 CASE
                   WHEN @pAggregateBy = 'Invoice'
                         OR @pAggregateBy = 'CPJN' THEN
                     MIN(inv_grp.invoice_group_id)
                   ELSE
                     NULL
                 END AS idInvoice_group,
                 CASE
                   WHEN @pAggregateBy = 'Invoice'
                         OR @pAggregateBy = 'CPJN' THEN
                     MIN(inv_grp.pay_date)
                   ELSE
                     NULL
                 END AS pay_date,
                 MAX(#fragg.invoice_numbers) AS invoice_numbers,
                 CASE
                   WHEN @pAggregateBy = 'Invoice' THEN
                     MAX(unionLocal.union_id)
                   WHEN @pAggregateBy = 'CPJN' THEN
                     STUFF((SELECT     DISTINCT
                                       concat(',', au.union_id)
                            FROM       Capspay.Ax_Union_Local au
                            INNER JOIN #tmpkeys tk ON tk.idunionlocal = au.union_local_id
                                                      AND au.is_deleted = 0
                            INNER JOIN Capspay.Cl_Client client ON client.client_id = tk.idclient
                            INNER JOIN #tmpinvoice tInv ON tk.idinvoice = tInv.idinvoice
                            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON cliProd.client_prod_job_num_id = tk.idclient_prod_job_num
                                                                                 AND cliProd.is_deleted = 0
                            LEFT JOIN  #fragg fragg ON fragg.idclient = client.client_id
                                                       AND fragg.aggregate_by_value = isnull(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                                                                                              + cliProd.description), '')
                            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out_corp ON tk.ideor_loan_out_corp = loan_out_corp.eor_loan_out_corp_id
                            WHERE      tk.ssn = #tmpkeys.ssn
                                       AND client.client_id = cli.client_id
                                       AND (#fragg.aggregate_by_value IS NULL
                                             OR fragg.aggregate_by_value = #fragg.aggregate_by_value)
                                       AND (loan_out.fed_id IS NULL
                                             OR loan_out_corp.fed_id = loan_out.fed_id)
                            ORDER      BY
                             concat(',', au.union_id)
                            FOR Xml Path ('')), 1, 1, '')
                   WHEN @pAggregateBy = 'Project' THEN
                     STUFF((SELECT     DISTINCT
                                       concat(',', au.union_id)
                            FROM       Capspay.Ax_Union_Local au
                            INNER JOIN #tmpkeys tk ON tk.idunionlocal = au.union_local_id
                                                      AND au.is_deleted = 0
                            INNER JOIN Capspay.Pa_Batch batch1 ON tk.idbatch = batch1.batch_id
                                                                  AND batch1.is_deleted = 0
                            INNER JOIN Capspay.Cl_Project project ON batch1.project_id = project.project_id
                            INNER JOIN Capspay.Cl_Client client ON tk.idclient = client.client_id
                            INNER JOIN #tmpinvoice tInv ON tk.idinvoice = tInv.idinvoice
                            LEFT JOIN  #fragg fragg ON fragg.idclient = client.client_id
                                                       AND fragg.aggregate_by_value = project.proj_name
                            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out_corp ON tk.ideor_loan_out_corp = loan_out_corp.eor_loan_out_corp_id
                            WHERE      tk.ssn = #tmpkeys.ssn
                                       AND client.client_id = cli.client_id
                                       AND (#fragg.aggregate_by_value IS NULL
                                             OR fragg.aggregate_by_value = #fragg.aggregate_by_value)
                                       AND (loan_out.fed_id IS NULL
                                             OR loan_out_corp.fed_id = loan_out.fed_id)
                            ORDER      BY
                             concat(',', au.union_id)
                            FOR Xml Path ('')), 1, 1, '')
                   WHEN @pAggregateBy = 'Employee' THEN
                     STUFF((SELECT     DISTINCT
                                       concat(',', au.union_id)
                            FROM       Capspay.Ax_Union_Local au
                            INNER JOIN #tmpkeys tk ON tk.idunionlocal = au.union_local_id
                                                      AND au.is_deleted = 0
                            INNER JOIN Capspay.Cl_Client client ON tk.idclient = client.client_id
                            LEFT JOIN  #fragg fragg ON fragg.idclient = client.client_id
                                                       AND fragg.aggregate_by_value = tk.ssn
                            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out_corp ON tk.ideor_loan_out_corp = loan_out_corp.eor_loan_out_corp_id
                            WHERE      tk.ssn = #tmpkeys.ssn
                                       AND client.client_id = cli.client_id
                                       AND (#fragg.aggregate_by_value IS NULL
                                             OR fragg.aggregate_by_value = #fragg.aggregate_by_value)
                                       AND (loan_out.fed_id IS NULL
                                             OR loan_out_corp.fed_id = loan_out.fed_id)
                            ORDER      BY
                             concat(',', au.union_id)
                            FOR Xml Path ('')), 1, 1, '')
                 END AS union_id,
                 IIF(@pAggregateBy='CPJN',ISNULL(cliProd.prod_job_num, ''),'') AS prod_job_num,
                 IIF(@pAggregateBy='CPJN',isnull(cliProd.description, ''),'') AS prod_job_desc,
                 MIN(pcGross.min_work_date) AS min_work_date,
                 MAX(pcGross.max_work_date) AS max_work_date,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(pcGross.taxable_gross, 0))) AS taxable_gross,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(pcGross.corp_gross, 0))) AS corp_gross,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(pcGross.total_gross, 0))) AS total_gross,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_fica, 0))) AS tax_FICA,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_medi, 0))) AS tax_MEDI,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_fui, 0))) AS tax_FUI,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_sui, 0))) AS tax_SUI,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_wcomp, 0))) AS fee_wcomp,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_phw, 0))) AS fee_phw,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(pcGross.vac_gross, 0)))
                 + SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_vac, 0))) AS fee_vac,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_adv, 0))) AS fee_adv,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_other, 0))) AS fee_other,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_handling, 0))) AS fee_handling,
                 MAX(@Username) AS UserName,
                 #fragg.aggregate_by_value AS order_by_1,
                 MAX(#tmpkeys.payee) AS order_by_2,
                 MAX(eor.corp_name) AS eor_name,
                 CASE
                   WHEN MAX(eor.logo_path) IS NULL
                         OR MAX(eor.logo_path) = '' THEN
                     ''
                   ELSE
                     MAX(eor.logo_path)
                 END AS logo_path
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.idtimecard_header = tcHed.timecard_header_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
      INNER JOIN Capspay.Ax_Office office ON COALESCE(inv_grp.invoice_office_id, batch.invoice_office_id) = office.office_id
      INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON #tmpkeys.idclient_prod_job_num = cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON #tmpkeys.idunionlocal = unionlocal.union_local_id
                                                      AND unionlocal.is_deleted = 0
      LEFT JOIN  (SELECT billing.idtimecard_header,
                         billing.idclient_prod_job_num,
                         billing.idunionlocal,
                         NULL AS billing_states,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_fica, 0))) AS tax_FICA,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_medi, 0))) AS tax_MEDI,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_fui, 0))) AS tax_FUI,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_sui, 0))) AS tax_SUI,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_wcomp, 0))) AS fee_wcomp,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_phw, 0))) AS fee_phw,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_vac, 0))) AS fee_vac,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_adv, 0))) AS fee_adv,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_other, 0)))
                         + SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_other, 0))) AS fee_other,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_handling, 0))) AS fee_handling
                  FROM   #tmpbilling billing
                  GROUP  BY
                   billing.idtimecard_header,
                   billing.idclient_prod_job_num,
                   billing.idunionlocal) billing ON #tmpkeys.idtimecard_header = billing.idtimecard_header
                                                    AND ISNULL(#tmpkeys.idclient_prod_job_num,0) = ISNULL(billing.idclient_prod_job_num,0)
                                                    AND ISNULL(#tmpkeys.idunionlocal,0) = ISNULL(billing.idunionlocal,0)
      LEFT JOIN  (SELECT pcGross.idtimecard_header,
                         pcGross.idclient_prod_job_num,
                         pcGross.idunionlocal,
					--pcGross.idScheduleOccupation,
                         MIN(pcGross.min_work_date) AS min_work_date,
                         MAX(pcGross.max_work_date) AS max_work_date,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(pcGross.taxable_gross, 0))) AS taxable_gross,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(pcGross.corp_gross, 0))) AS corp_gross,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(pcGross.vac_gross, 0))) AS vac_gross,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(pcGross.total_gross, 0))) AS total_gross
                  FROM   #tmpgross pcGross
                  GROUP  BY
                   pcGross.idtimecard_header,
                   pcGross.idclient_prod_job_num,
                   pcGross.idunionlocal
			    --pcGross.idScheduleOccupation
				) pcGross ON #tmpkeys.idtimecard_header = pcGross.idtimecard_header
                                                    AND ISNULL(#tmpkeys.idclient_prod_job_num,0) = ISNULL(pcGross.idclient_prod_job_num,0)
                                                    AND ISNULL(#tmpkeys.idunionlocal,0) = ISNULL(pcGross.idunionlocal,0)
										  --AND ISNULL(#tmpkeys.idScheduleOccupation,0) = ISNULL(pcGross.idScheduleOccupation,0)
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON #tmpkeys.ideor_loan_out_corp = loan_out.eor_loan_out_corp_id
      INNER JOIN #tmpinvoice ON inv.invoice_id = #tmpinvoice.idinvoice
      LEFT JOIN  #fragg ON inv_grp.client_id = #fragg.idclient
                           AND ((CASE
                                   WHEN @pAggregateBy = 'Invoice' THEN
                                     CAST(inv.invoice_num AS VARCHAR(20))
                                   WHEN @pAggregateBy = 'CPJN' THEN
                                     isnull(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                                             + cliProd.description), '')
                                   WHEN @pAggregateBy = 'Project' THEN
                                     proj.proj_name
                                   WHEN @pAggregateBy = 'Employee' THEN
                                     #tmpkeys.ssn
                                   ELSE
                                     CAST(inv.invoice_num AS VARCHAR(20))
                                 END) = #fragg.aggregate_by_value)
      GROUP      BY
        #fragg.aggregate_by_value,
        office.process_center_name,
        isnull(CONVERT(VARCHAR, office.addr_line_1), ''),
        isnull(CONVERT(VARCHAR, office.addr_line_2), ''),
        --isnull((MAX(office.Addr_City)), ''),
        isnull(office.addr_state, ''),
        isnull(office.addr_zip, ''),
        isnull(office.addr_country, ''),
        isnull(CONVERT(VARCHAR, office.phone), ''),
        #fragg.idclient,
        #fragg.am_customer_num,
        #fragg.client_name,
        #fragg.client_type,
        #fragg.proj_name,
        #fragg.job_number,
        #tmpkeys.ideor_employee,
        #tmpkeys.ssn,
        concat('x-', SUBSTRING(#tmpkeys.ssn, 6, 4)),
        #tmpkeys.payee,
        loan_out.corp_name,
        loan_out.fed_id,
        #fragg.batches,
                 IIF(@pAggregateBy='CPJN',ISNULL(cliProd.prod_job_num, ''),''),
                 IIF(@pAggregateBy='CPJN',isnull(cliProd.description, ''),''),
        cli.client_id

      INSERT #tresult
      SELECT     billing.aggregate_by AS aggregate_by,
                 billing.aggregate_by_value,
                 office.process_center_name,
                 isnull(office.addr_line_1, '') AS Addr_Line_1,
                 isnull(office.addr_line_2, '') AS Addr_Line_2,
                 isnull(office.addr_city, '') AS Addr_City,
                 isnull(office.addr_state, '') AS Addr_State,
                 isnull(office.addr_zip, '') AS Addr_Zip,
                 isnull(office.addr_country, '') AS Addr_Country,
                 isnull(office.phone, '') AS phone,
                 #fragg.idclient,
                 #fragg.am_customer_num,
                 #fragg.client_name,
                 #fragg.client_type,
                 #fragg.proj_name,
                 #fragg.job_number,
                 MIN(#fragg.min_work_date) AS inv_min_work_date,
                 MAX(#fragg.max_work_date) AS inv_max_work_date,
                 0 AS ideor_employee,
                 NULL AS SSN,
                 NULL AS SSN_masked,
                 billing.fee_description,
                 NULL AS corp_name,
                 NULL AS corp_number,
                 #fragg.batches,
                 CASE
                   WHEN @pAggregateBy = 'Invoice'
                         OR @pAggregateBy = 'CPJN' THEN
                     inv_grp.invoice_group_id
                   ELSE
                     NULL
                 END AS idInvoice_group,
                 CASE
                   WHEN @pAggregateBy = 'Invoice'
                         OR @pAggregateBy = 'CPJN' THEN
                     inv_grp.pay_date
                   ELSE
                     NULL
                 END AS pay_date,
                 #fragg.invoice_numbers,
                 NULL AS union_id,
                 CASE
                   WHEN @pAggregateBy = 'CPJN' THEN
                     isnull(CONVERT(VARCHAR, cliProd.prod_job_num), '')
                   ELSE
                     ''
                 END AS prod_job_num,
                 CASE
                   WHEN @pAggregateBy = 'CPJN' THEN
                     isnull(CONVERT(VARCHAR, cliProd.description), '')
                   ELSE
                     ''
                 END AS prod_job_desc,
                 MIN(#fragg.min_work_date) AS min_work_date,
                 MAX(#fragg.max_work_date) AS max_work_date,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS corp_gross,
                 0 AS total_gross,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_fica, 0))) AS tax_FICA,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_medi, 0))) AS tax_MEDI,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_fui, 0))) AS tax_FUI,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_sui, 0))) AS tax_SUI,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_wcomp, 0))) AS fee_wcomp,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_phw, 0))) AS fee_phw,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_vac, 0))) AS fee_vac,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_adv, 0))) AS fee_adv,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_other, 0))) AS fee_other,
                 SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_handling, 0))) AS fee_handling,
                 @Username AS UserName,
                 billing.aggregate_by_value AS order_by_1,
                 'ZZZZ' AS order_by_2,
                 eor.corp_name AS eor_name,
                 CASE
                   WHEN eor.logo_path IS NULL
                         OR eor.logo_path = '' THEN
                     ''
                   ELSE
                     eor.logo_path
                 END AS logo_path
      FROM       (SELECT billing.idinvoice,
                         billing.idclient_prod_job_num,
                         billing.aggregate_by,
                         billing.aggregate_by_value,
                         billing.fee_description,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_fica, 0))) AS tax_FICA,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_medi, 0))) AS tax_MEDI,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_fui, 0))) AS tax_FUI,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_sui, 0))) AS tax_SUI,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_wcomp, 0))) AS fee_wcomp,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_phw, 0))) AS fee_phw,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_vac, 0))) AS fee_vac,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_adv, 0))) AS fee_adv,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_other, 0)))
                         + SUM(CONVERT(DECIMAL(18, 2), isnull(billing.tax_other, 0))) AS fee_other,
                         SUM(CONVERT(DECIMAL(18, 2), isnull(billing.fee_handling, 0))) AS fee_handling
                  FROM   #tmpbatchfees billing
                  GROUP  BY
                   billing.idinvoice,
                   billing.idclient_prod_job_num,
                   billing.fee_description,
                   billing.aggregate_by,
                   billing.aggregate_by_value) billing
      INNER JOIN Capspay.Pr_Invoice inv ON billing.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON inv_grp.invoice_office_id = office.office_id
      INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON billing.idclient_prod_job_num = cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0
      INNER JOIN #fragg ON inv_grp.client_id = #fragg.idclient
                           AND billing.aggregate_by_value = #fragg.aggregate_by_value
      GROUP      BY
        billing.aggregate_by,
        billing.aggregate_by_value,
        office.process_center_name,
        isnull(office.addr_line_1, ''),
        isnull(office.addr_line_2, ''),
        isnull(office.addr_city, ''),
        isnull(office.addr_state, ''),
        isnull(office.addr_zip, ''),
        isnull(office.addr_country, ''),
        isnull(office.phone, ''),
        #fragg.idclient,
        #fragg.am_customer_num,
        #fragg.client_name,
        #fragg.client_type,
        #fragg.proj_name,
        #fragg.job_number,
        billing.fee_description,
        #fragg.batches,
        CASE
          WHEN @pAggregateBy = 'Invoice'
                OR @pAggregateBy = 'CPJN' THEN
            inv_grp.invoice_group_id
          ELSE
            NULL
        END,
        CASE
          WHEN @pAggregateBy = 'Invoice'
                OR @pAggregateBy = 'CPJN' THEN
            inv_grp.pay_date
          ELSE
            NULL
        END,
        #fragg.invoice_numbers,
        CASE
          WHEN @pAggregateBy = 'CPJN' THEN
            isnull(CONVERT(VARCHAR, cliProd.prod_job_num), '')
          ELSE
            ''
        END,
        CASE
          WHEN @pAggregateBy = 'CPJN' THEN
            isnull(CONVERT(VARCHAR, cliProd.description), '')
          ELSE
            ''
        END,
        eor.corp_name,
        CASE
          WHEN eor.logo_path IS NULL
                OR eor.logo_path = '' THEN
            ''
          ELSE
            eor.logo_path
        END;

      SELECT aggregate_by,
             aggregate_by_value,
             process_center_name,
             addr_line_1,
             addr_line_2,
             addr_city,
             addr_state,
             addr_zip,
             addr_country,
             phone,
             idclient,
             am_customer_num,
             client_name,
             client_type,
             proj_name,
             job_number,
             CAST(inv_min_work_date AS DATETIME) AS inv_min_work_date,
             CAST(inv_max_work_date AS DATETIME) AS inv_max_work_date,
             ideor_employee,
             ssn,
             ssn_masked,
             payee,
             corp_name,
             corp_number,
             batches,
             idinvoice_group,
             CAST(pay_date AS DATETIME) AS pay_date,
             invoice_numbers,
             union_id,
             prod_job_num,
             prod_job_desc,
             CAST(min_work_date AS DATETIME) AS min_work_date,
             CAST(max_work_date AS DATETIME) AS max_work_date,
             taxable_gross,
             nontaxable_gross,
             corp_gross,
             total_gross,
             tax_fica,
             tax_medi,
             tax_fui,
             tax_sui,
             fee_wcomp,
             fee_phw,
             fee_vac,
             fee_adv,
             fee_other,
             fee_handling,
             username,
             order_by_1,
             order_by_2,
             eor_name,
             logo_path
      FROM   #tresult
      ORDER  BY
        client_name,
        CASE
          WHEN @pAggregateBy = 'Employee' THEN
            payee
          ELSE
            order_by_1
        END,
        order_by_1,
        order_by_2

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#FRAgg') IS NOT NULL
        DROP TABLE #fragg

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice

      IF OBJECT_ID('tempdb..#tmpBilling') IS NOT NULL
        DROP TABLE #tmpbilling

      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross

      IF OBJECT_ID('tempdb..#tmpBatchFees') IS NOT NULL
        DROP TABLE #tmpbatchfees

      IF OBJECT_ID('tempdb..#tmpKeysBatch') IS NOT NULL
        DROP TABLE #tmpkeysbatch

      IF OBJECT_ID('tempdb..#tmpTCDef') IS NOT NULL
        DROP TABLE #tmptcdef

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmp_Client_Id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_Client_Prod_Job_Num_Id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id
  END 

