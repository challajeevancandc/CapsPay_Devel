SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_fringe_recap] @P_Office            VARCHAR(50),
                                            @P_Client_Id       VARCHAR(max),
                                            @P_Project_Id      VARCHAR(max),
                                            @P_Client_Prod_Job_Num_Id   VARCHAR(max),
                                            @P_InvoiceGroup_from VARCHAR(50),
                                            @P_InvoiceGroup_to   VARCHAR(50),
                                            @pInvoice_from       VARCHAR(50),
                                            @pInvoice_to         VARCHAR(50),
                                            @pBatch_from         VARCHAR(20),
                                            @pBatch_to           VARCHAR(20),
                                            @pInvoiceDate_from   VARCHAR(30),
                                            @pInvoiceDate_to     VARCHAR(30),
                                            @pWorkDate_from      VARCHAR(30),
                                            @pWorkDate_to        VARCHAR(30),
                                            @pSSN_from           VARCHAR(50),
                                            @pSSN_to             VARCHAR(50),
                                            @P_WorkState         VARCHAR(50),
                                            @pResState           VARCHAR(50),
                                            @P_AggregateBy       VARCHAR(50),

                                            --    pPrintParams TINYINT,
                                            @peor                BIGINT,
                                            @pUserId             BIGINT
AS
    SPROC:

    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      /*exec rp_fringe_recap 
            @P_Office = null,
            @P_Client_Id = null,
            @P_Client_to = null,
            @P_Project_Id = null,
            @P_Project_to = null,
            @P_Client_Prod_Job_Num_Id = null,
            @P_CPJob_to = null,
            @P_InvoiceGroup_from = 95327,
            @P_InvoiceGroup_to = 95327,
            @pInvoice_from = null,
            @pInvoice_to = null,
            @pBatch_from = null,
            @pBatch_to = null,
            @pInvoiceDate_from = null,
            @pInvoiceDate_to = null,
            @pWorkDate_from = null,
            @pWorkDate_to = null,
            @pSSN_from = null,
            @pSSN_to = null,
            @P_WorkState = null,
            @pResState = null,
            @P_AggregateBy= 'Invoice',
         --   @pPrintParams = 1,
            @peor = 3,
            @pUserId = 707;  
        
        */
      SET NOCOUNT ON;

      DECLARE @SWGV_idoffice VARCHAR(8000) --VARBINARY(8000)
      DECLARE @SWGV_username VARCHAR(8000) --VARBINARY(8000)
      DECLARE @SWGV_eor VARCHAR(8000) --VARBINARY(8000)
      DECLARE @SWGV_logo_path VARCHAR(8000) --VARBINARY(8000)
	  DECLARE @Sql NVARCHAR(Max);

      IF Isnull(CONVERT(VARCHAR, @peor), '') = '' -- running from dev IDE, not Application
        BEGIN
            SET @P_Office = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Client_Prod_Job_Num_Id = NULL
            SET @P_InvoiceGroup_from = NULL
            SET @P_InvoiceGroup_to = NULL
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
            SET @P_AggregateBy= 'Invoice'
            SET @peor = '1'
            SET @pUserId = 1799
        END

      --  ---------------------------
      --  check parameters
      --  ---------------------------
      IF Isnull(( @P_AggregateBy ), '') = ''
        SET @P_AggregateBy= 'Invoice'

      IF Isnull(( @P_Client_Prod_Job_Num_Id ), '') != ''
        SET @P_AggregateBy= 'cliProd'

      --
      --  Variables 
      --
      SET @SWGV_idoffice =(SELECT Office_Id
                           FROM   CapsPay.Ax_Office
                           WHERE  Process_Center_Name = @P_Office
                                  AND Is_Deleted = 0)
      SET @SWGV_username =(SELECT Concat(Isnull(( usr.first_Name ), ''), ' ', Isnull(( usr.last_name ), ''))
                           FROM   CapsPay.Sys_Security_User usr
                           WHERE  usr.Security_User_Id = @pUserId)
      SET @SWGV_eor =(SELECT corp_name
                      FROM   CapsPay.Aa_Eor
                      WHERE  Eor_Id = @peor
                             AND Is_Deleted = 0)

      --SET @SWGV_logo_path =(SELECT CASE
      --                                     WHEN MAX(logo_path) IS NULL
      --                                           OR MAX(logo_path) = '' THEN ''
      --                                     ELSE MAX(logo_path)
      --                                   END
      --                            FROM   aa_eor
      --                            WHERE  ideor = @peor
      --                                   AND deleted = 0) 
      --  ---------------------------
      --  Temp tables
      --  ---------------------------
      IF Object_id('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF Object_id('tempdb..#FRAgg') IS NOT NULL
        DROP TABLE #FRAgg

      IF Object_id('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpInvoice

      IF Object_id('tempdb..#tmpBilling') IS NOT NULL
        DROP TABLE #tmpBilling

      IF Object_id('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpGross

      IF Object_id('tempdb..#tmpBatchFees') IS NOT NULL
        DROP TABLE #tmpBatchFees

      IF Object_id('tempdb..#tmpKeysBatch') IS NOT NULL
        DROP TABLE #tmpKeysBatch

      IF Object_id('tempdb..#tmpTCDef') IS NOT NULL
        DROP TABLE #tmpTCDef

      IF Object_id('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      CREATE TABLE #tmpKeys
        (
           idClient              BIGINT,
           idInvoice             BIGINT,
           idBatch               BIGINT,
           idclient_prod_job_num BIGINT,
           idTimecard_header     BIGINT,
           idUnionlocal          BIGINT,
           min_work_date         DATE,
           max_work_date         DATE,
           idProject_employee    BIGINT,
           ideor_employee        BIGINT,
           SSN                   VARCHAR(20),
           payee                 VARCHAR(255),
           ideor_loan_out_corp   BIGINT
        )

      CREATE TABLE #tmpTCDef
        (
           idTimecard_header     BIGINT,
           idclient_prod_job_num BIGINT
        )

      CREATE TABLE #tmpBilling
        (
           idTimecard_header     BIGINT,
           idclient_prod_job_num BIGINT,
           idUnionlocal          BIGINT,
           billing_state         VARCHAR(1000),
           tax_FICA              DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_MEDI              DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_FUI               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_SUI               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           tax_other             DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_wcomp             DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_phw               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_vac               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_adv               DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_other             DECIMAL(18, 2) DEFAULT '0.00' NOT NULL,
           fee_handling          DECIMAL(18, 2) DEFAULT '0.00' NOT NULL
        )

      CREATE TABLE #FRAgg
        (
           idClient           BIGINT,
           Client_Name        VARCHAR(100),
           am_customer_num    VARCHAR(50),
           client_type        VARCHAR(8000),
           aggregate_by       VARCHAR(50),
           aggregate_by_value VARCHAR(100),
           min_work_date      DATE,
           max_work_date      DATE,
           Proj_Name          VARCHAR(8000),
           job_number         VARCHAR(8000),
           invoice_numbers    VARCHAR(8000),
           batches            VARCHAR(8000)
        )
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
      --
      -- Keys
      --
      INSERT #tmpKeys
      SELECT idclient,
             idInvoice,
             idbatch,
             idclient_prod_job_num,
             idtimecard_header,
             idunionlocal,
             Min(min_work_date) min_work_date,
             Max(max_work_date) max_work_date,
             idproject_employee,
             ideor_employee,
             ssn,
             payee,
             ideor_loan_out_corp
      FROM   (SELECT cli.Client_Id                                                                                                                                                         AS idclient,
                     inv.Invoice_Id                                                                                                                                                        AS idInvoice,
                     batch.Batch_Id                                                                                                                                                        AS idbatch,
                     Isnull(cliProd.Client_Prod_Job_Num_Id, 0)                                                                                                                             AS idclient_prod_job_num,
                     tcHed.Timecard_Header_Id                                                                                                                                              AS idtimecard_header,
                     tcHed.Union_Local_Id                                                                                                                                                  AS idunionlocal,
                     Min(Iif(tcAdjust.Is_Negative_Adjustment = 1, NULL, gross.Work_Start_Date))                                                                                            AS min_work_date,
                     Max(Iif(tcAdjust.Is_Negative_Adjustment = 1, NULL, gross.Work_End_Date))                                                                                              AS max_work_date,
                     tcHed.Project_Employee_Id                                                                                                                                             AS idproject_employee,
                     sheet.Eor_Employee_Id                                                                                                                                                 AS ideor_employee,
                     sheet.SSN                                                                                                                                                             AS SSN,
                     Concat(Isnull(Concat(sheet.Last_Name, ', '), ''), Isnull(sheet.First_Name, ''), Isnull(Concat(' ', sheet.middle_initial), ''), Iif(sheet.Is_Paper_Less = 1, '*', '')) AS payee,
                     sheet.Eor_Loan_Out_Corp_Id                                                                                                                                            AS ideor_loan_out_corp
              FROM   CapsPay.Pr_Invoice_Group inv_grp
                     INNER JOIN CapsPay.Pr_Invoice inv
                             ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                                AND inv.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch
                             ON inv.Invoice_Id = batch.Invoice_Id
                                AND batch.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Project proj
                             ON batch.Project_Id = proj.Project_Id
                     INNER JOIN CapsPay.Cl_Client cli
                             ON inv_grp.Client_Id = cli.Client_Id
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                             ON batch.Batch_Id = tcHed.Batch_Id
                                AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Gross gross
                             ON tcHed.Timecard_Header_Id = gross.Timecard_Header_Id
                                AND gross.Is_Deleted = 0
                     LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
                            ON tcHed.Timecard_Header_Id = tcAdjust.Timecard_Header_Adjustment_Id
                               AND tcAdjust.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                             ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                AND sheet.Is_Deleted = 0
                     LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                            ON COALESCE(gross.Client_Prod_Job_Num_Id, batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
              WHERE  ( inv_grp.Eor_Id = @peor
                       AND ( @P_InvoiceGroup_from IS NULL
                              OR ( inv_grp.Invoice_Group_Id >= @P_InvoiceGroup_from
                                   AND inv_grp.Invoice_Group_Id <= @P_InvoiceGroup_to ) )
                       AND ( @pInvoice_from IS NULL
                              OR ( inv.invoice_num >= @pInvoice_from
                                   AND inv.invoice_num <= @pInvoice_to ) )
                       AND ( @SWGV_idoffice IS NULL
                              OR ( batch.Office_Id = @SWGV_idoffice ) )
                       AND ( @P_Client_Id IS NULL
                              OR (cli.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
                       AND ( @P_Project_Id IS NULL
                              OR (@P_Project_Id IS NULL
                                  OR (Proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id))) )
                       AND ( @P_Client_Prod_Job_Num_Id IS NULL
                              OR (cliProd.client_prod_job_num_id IN (SELECT *
                                                                      FROM   #tmp_client_prod_job_num_id)) )
                       AND ( @pBatch_from IS NULL
                              OR ( batch.Batch_Id >= @pBatch_from
                                   AND batch.Batch_Id <= @pBatch_to ) )
                       AND ( @pInvoiceDate_from IS NULL
                              OR ( inv_grp.pay_date >= @pInvoiceDate_from
                                   AND inv_grp.pay_date <= @pInvoiceDate_to ) )
                       AND ( inv_grp.is_sent_to_accounting = 1
                              OR ( ( @P_InvoiceGroup_from IS NOT NULL
                                     AND @P_InvoiceGroup_from = @P_InvoiceGroup_to )
                                    OR ( @pInvoice_from IS NOT NULL
                                         AND @pInvoice_from = @pInvoice_to )
                                    OR ( @pBatch_from IS NOT NULL
                                         AND @pBatch_from = @pBatch_to ) ) )
                       AND ( @pSSN_from IS NULL
                             AND @P_WorkState IS NULL
                             AND @pResState IS NULL )
                       AND inv_grp.Is_Deleted = 0 )
              GROUP  BY cli.Client_Id,
                        inv.Invoice_Id,
                        batch.Batch_Id,
                        Isnull(cliProd.Client_Prod_Job_Num_Id, 0),
                        tcHed.Timecard_Header_Id,
                        tcHed.Union_Local_Id,
                        tcHed.Project_Employee_Id,
                        sheet.Eor_Employee_Id,
                        sheet.SSN,
                        Concat(Isnull(Concat(sheet.Last_Name, ', '), ''), Isnull(sheet.First_Name, ''), Isnull(Concat(' ', sheet.middle_initial), ''), Iif(sheet.Is_Paper_Less = 1, '*', '')),
                        sheet.Eor_Loan_Out_Corp_Id
              UNION ALL
              --Expenses
              SELECT cli.Client_Id                                                                                                                                                         AS idclient,
                     inv.Invoice_Id                                                                                                                                                        AS idInvoice,
                     batch.Batch_Id                                                                                                                                                        AS idbatch,
                     Isnull(cliProd.Client_Prod_Job_Num_Id, 0)                                                                                                                             AS idclient_prod_job_num,
                     tcHed.Timecard_Header_Id                                                                                                                                              AS idtimecard_header,
                     tcHed.Union_Local_Id                                                                                                                                                  AS idunionlocal,
                     Min(Iif(tcAdjust.Is_Negative_Adjustment = 1, NULL, expense.Expense_Date))                                                                                             AS min_work_date,
                     Max(Iif(tcAdjust.Is_Negative_Adjustment = 1, NULL, expense.Expense_Date))                                                                                             AS max_work_date,
                     tcHed.Project_Employee_Id                                                                                                                                             AS idproject_employee,
                     sheet.Eor_Employee_Id                                                                                                                                                 AS ideor_employee,
                     sheet.SSN                                                                                                                                                             AS SSN,
                     Concat(Isnull(Concat(sheet.Last_Name, ', '), ''), Isnull(sheet.First_Name, ''), Isnull(Concat(' ', sheet.middle_initial), ''), Iif(sheet.Is_Paper_Less = 1, '*', '')) AS payee,
                     sheet.Eor_Loan_Out_Corp_Id                                                                                                                                            AS ideor_loan_out_corp
              FROM   CapsPay.Pr_Invoice_Group inv_grp
                     INNER JOIN CapsPay.Pr_Invoice inv
                             ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                                AND inv.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch
                             ON inv.Invoice_Id = batch.Invoice_Id
                                AND batch.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Project proj
                             ON batch.Project_Id = proj.Project_Id
                     INNER JOIN CapsPay.Cl_Client cli
                             ON inv_grp.Client_Id = cli.Client_Id
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                             ON batch.Batch_Id = tcHed.Batch_Id
                                AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Expense expense
                             ON tcHed.Timecard_Header_Id = expense.Timecard_Header_Id
                                AND expense.Is_Deleted = 0
                     LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
                            ON tcHed.Timecard_Header_Id = tcAdjust.Timecard_Header_Adjustment_Id
                               AND tcAdjust.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                             ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                AND sheet.Is_Deleted = 0
                     LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                            ON COALESCE(expense.Client_Prod_Job_Num_Id, batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
              WHERE  ( inv_grp.Eor_Id = @peor
                       AND ( @P_InvoiceGroup_from IS NULL
                              OR ( inv_grp.Invoice_Group_Id >= @P_InvoiceGroup_from
                                   AND inv_grp.Invoice_Group_Id <= @P_InvoiceGroup_to ) )
                       AND ( @pInvoice_from IS NULL
                              OR ( inv.invoice_num >= @pInvoice_from
                                   AND inv.invoice_num <= @pInvoice_to ) )
                       AND ( @SWGV_idoffice IS NULL
                              OR ( batch.Office_Id = @SWGV_idoffice ) )
                       AND ( @P_Client_Id IS NULL
                              OR (Cli.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
                       AND ( @P_Project_Id IS NULL
                              OR (Proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)) )
                       AND ( @P_Client_Prod_Job_Num_Id IS NULL
                              OR (cliProd.client_prod_job_num_id IN (SELECT *
                                                                      FROM   #tmp_client_prod_job_num_id)) )
                       AND ( @pBatch_from IS NULL
                              OR ( batch.Batch_Id >= @pBatch_from
                                   AND batch.Batch_Id <= @pBatch_to ) )
                       AND ( @pInvoiceDate_from IS NULL
                              OR ( inv_grp.pay_date >= @pInvoiceDate_from
                                   AND inv_grp.pay_date <= @pInvoiceDate_to ) )
                       AND ( inv_grp.is_sent_to_accounting = 1
                              OR ( ( @P_InvoiceGroup_from IS NOT NULL
                                     AND @P_InvoiceGroup_from = @P_InvoiceGroup_to )
                                    OR ( @pInvoice_from IS NOT NULL
                                         AND @pInvoice_from = @pInvoice_to )
                                    OR ( @pBatch_from IS NOT NULL
                                         AND @pBatch_from = @pBatch_to ) ) )
                       AND ( @pSSN_from IS NULL
                             AND @P_WorkState IS NULL
                             AND @pResState IS NULL )
                       AND inv_grp.Is_Deleted = 0 )
              GROUP  BY cli.Client_Id,
                        inv.Invoice_Id,
                        batch.Batch_Id,
                        Isnull(cliProd.Client_Prod_Job_Num_Id, 0),
                        tcHed.Timecard_Header_Id,
                        tcHed.Union_Local_Id,
                        tcHed.Project_Employee_Id,
                        sheet.Eor_Employee_Id,
                        sheet.SSN,
                        Concat(Isnull(Concat(sheet.Last_Name, ', '), ''), Isnull(sheet.First_Name, ''), Isnull(Concat(' ', sheet.middle_initial), ''), Iif(sheet.Is_Paper_Less = 1, '*', '')),
                        sheet.Eor_Loan_Out_Corp_Id
              UNION ALL
              --Other Pay
              SELECT cli.Client_Id                                                                                                                                                         AS idclient,
                     inv.Invoice_Id                                                                                                                                                        AS idInvoice,
                     batch.Batch_Id                                                                                                                                                        AS idbatch,
                     ''                                                                                                                                                                    AS idclient_prod_job_num,
                     tcHed.Timecard_Header_Id                                                                                                                                              AS idtimecard_header,
                     tcHed.Union_Local_Id                                                                                                                                                  AS idunionlocal,
                     Min(Iif(tcAdjust.Is_Negative_Adjustment = 1, NULL, other.Other_Pay_Date))                                                                                             AS min_work_date,
                     Max(Iif(tcAdjust.Is_Negative_Adjustment = 1, NULL, other.Other_Pay_Date))                                                                                             AS max_work_date,
                     tcHed.Project_Employee_Id                                                                                                                                             AS idproject_employee,
                     sheet.Eor_Employee_Id                                                                                                                                                 AS ideor_employee,
                     sheet.SSN                                                                                                                                                             AS SSN,
                     Concat(Isnull(Concat(sheet.Last_Name, ', '), ''), Isnull(sheet.First_Name, ''), Isnull(Concat(' ', sheet.middle_initial), ''), Iif(sheet.Is_Paper_Less = 1, '*', '')) AS payee,
                     sheet.Eor_Loan_Out_Corp_Id                                                                                                                                            AS ideor_loan_out_corp
              FROM   CapsPay.Pr_Invoice_Group inv_grp
                     INNER JOIN CapsPay.Pr_Invoice inv
                             ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                                AND inv.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch
                             ON inv.Invoice_Id = batch.Invoice_Id
                                AND batch.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Project proj
                             ON batch.Project_Id = proj.Project_Id
                     INNER JOIN CapsPay.Cl_Client cli
                             ON inv_grp.Client_Id = cli.Client_Id
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                             ON batch.Batch_Id = tcHed.Batch_Id
                                AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Other_Pay other
                             ON tcHed.Timecard_Header_Id = other.Timecard_Header_Id
                                AND other.Is_Deleted = 0
                     LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
                            ON tcHed.Timecard_Header_Id = tcAdjust.Timecard_Header_Adjustment_Id
                               AND tcAdjust.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                             ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                AND sheet.Is_Deleted = 0
                     LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                            ON COALESCE(batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
              WHERE  ( inv_grp.Eor_Id = @peor
                       AND ( @P_InvoiceGroup_from IS NULL
                              OR ( inv_grp.Invoice_Group_Id >= @P_InvoiceGroup_from
                                   AND inv_grp.Invoice_Group_Id <= @P_InvoiceGroup_to ) )
                       AND ( @pInvoice_from IS NULL
                              OR ( inv.invoice_num >= @pInvoice_from
                                   AND inv.invoice_num <= @pInvoice_to ) )
                       AND ( @SWGV_idoffice IS NULL
                              OR ( batch.Office_Id = @SWGV_idoffice ) )
                       AND ( @P_Client_Id IS NULL
                              OR (Cli.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
                       AND ( @P_Project_Id IS NULL
                              OR (Proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)) )
                       AND ( @P_Client_Prod_Job_Num_Id IS NULL
                              OR ( cliProd.prod_job_num >= @P_Client_Prod_Job_Num_Id) )
                       AND ( @pBatch_from IS NULL
                              OR ( batch.Batch_Id >= @pBatch_from
                                   AND batch.Batch_Id <= @pBatch_to ) )
                       AND ( @pInvoiceDate_from IS NULL
                              OR ( inv_grp.pay_date >= @pInvoiceDate_from
                                   AND inv_grp.pay_date <= @pInvoiceDate_to ) )
                       AND ( inv_grp.is_sent_to_accounting = 1
                              OR ( ( @P_InvoiceGroup_from IS NOT NULL
                                     AND @P_InvoiceGroup_from = @P_InvoiceGroup_to )
                                    OR ( @pInvoice_from IS NOT NULL
                                         AND @pInvoice_from = @pInvoice_to )
                                    OR ( @pBatch_from IS NOT NULL
                                         AND @pBatch_from = @pBatch_to ) ) )
                       AND ( @pSSN_from IS NULL
                             AND @P_WorkState IS NULL
                             AND @pResState IS NULL )
                       AND inv_grp.Is_Deleted = 0 )
              GROUP  BY cli.Client_Id,
                        inv.Invoice_Id,
                        batch.Batch_Id,
                        tcHed.Timecard_Header_Id,
                        tcHed.Union_Local_Id,
                        tcHed.Project_Employee_Id,
                        sheet.Eor_Employee_Id,
                        sheet.SSN,
                        Concat(Isnull(Concat(sheet.Last_Name, ', '), ''), Isnull(sheet.First_Name, ''), Isnull(Concat(' ', sheet.middle_initial), ''), Iif(sheet.Is_Paper_Less = 1, '*', '')),
                        sheet.Eor_Loan_Out_Corp_Id)zz
      GROUP  BY idclient,
                idInvoice,
                idbatch,
                idclient_prod_job_num,
                idtimecard_header,
                idunionlocal,
                idproject_employee,
                ideor_employee,
                ssn,
                payee,
                ideor_loan_out_corp
      UNION ALL
      --fee only batches
      SELECT clc.Client_Id                             AS idclient,
             inv.Invoice_Id                            AS idInvoice,
             batch.Batch_Id                            AS idbatch,
             Isnull(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
             NULL                                      AS idtimecard_header,
             NULL                                      AS idunionlocal,
             NULL                                      AS min_work_date,
             NULL                                      AS max_work_date,
             NULL                                      AS idproject_employee,
             NULL                                      AS ideor_employee,
             NULL                                      AS ssn,
             NULL                                      AS payee,
             NULL                                      AS ideor_loan_out_corp
      FROM   CapsPay.Pr_Invoice_Group inv_grp
             INNER JOIN CapsPay.Pr_Invoice inv
                     ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                        AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch
                     ON inv.Invoice_Id = batch.Invoice_Id
                        AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj
                     ON batch.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Cl_Client clc
                     ON inv_grp.Client_Id = clc.Client_Id
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                     ON batch.Batch_Id = tcHed.Batch_id
                        AND tcHed.Is_Deleted = 0
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                    ON COALESCE(batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
      WHERE  ( inv_grp.Eor_Id = @peor
               AND ( @P_InvoiceGroup_from IS NULL
                      OR ( inv_grp.Invoice_Group_Id >= @P_InvoiceGroup_from
                           AND inv_grp.Invoice_Group_Id <= @P_InvoiceGroup_to ) )
               AND ( @pInvoice_from IS NULL
                      OR ( inv.invoice_num >= @pInvoice_from
                           AND inv.invoice_num <= @pInvoice_to ) )
               AND ( @SWGV_idoffice IS NULL
                      OR ( batch.Office_Id = @SWGV_idoffice ) )
               AND ( @P_Client_Id IS NULL
                      OR (clc.client_id IN (SELECT * FROM   #tmp_client_id)) )
               AND ( @P_Project_Id IS NULL
                      OR (Proj.project_id IN (SELECT * FROM   #tmp_project_id)) )
               AND ( @P_Client_Prod_Job_Num_Id IS NULL
                      OR (cliProd.client_prod_job_num_id IN (SELECT *
                                                                      FROM   #tmp_client_prod_job_num_id)) )
               AND ( @pBatch_from IS NULL
                      OR ( batch.Batch_Id >= @pBatch_from
                           AND batch.Batch_Id <= @pBatch_to ) )
               AND ( @pInvoiceDate_from IS NULL
                      OR ( inv_grp.pay_date >= @pInvoiceDate_from
                           AND inv_grp.pay_date <= @pInvoiceDate_to ) )
               AND ( inv_grp.is_sent_to_accounting = 1
                      OR ( ( @P_InvoiceGroup_from IS NOT NULL
                             AND @P_InvoiceGroup_from = @P_InvoiceGroup_to )
                            OR ( @pInvoice_from IS NOT NULL
                                 AND @pInvoice_from = @pInvoice_to )
                            OR ( @pBatch_from IS NOT NULL
                                 AND @pBatch_from = @pBatch_to ) ) )
               AND ( @pSSN_from IS NULL
                     AND @P_WorkState IS NULL
                     AND @pResState IS NULL )
               AND inv_grp.Is_Deleted = 0 )

      --
      -- Earnings
      --
      -- Gross
      --
      SELECT idInvoice,
             idTimecard_header,
             idclient_prod_job_num,
             idUnionLocal,
             min_work_date,
             max_work_date,
             Sum(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN Isnull(is_corp, 0) = 0
                                                AND Isnull(is_taxable, 1) = 1
                                                AND NOT( Isnull(is_holiday, 0) = 1
                                                          OR Isnull(is_vacation, 0) = 1 ) THEN Isnull(pay_amount, 0)
                                           ELSE 0
                                         END)) AS taxable_gross,
             Sum(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN Isnull(is_taxable, 1) = 0
                                                AND NOT( Isnull(is_holiday, 0) = 1
                                                          OR Isnull(is_vacation, 0) = 1 ) THEN Isnull(pay_amount, 0)
                                           ELSE 0
                                         END)) AS nontaxable_gross,
             Sum(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN Isnull(is_corp, 0) = 1
                                                AND Isnull(is_taxable, 1) = 1
                                                AND NOT( Isnull(is_holiday, 0) = 1
                                                          OR Isnull(is_vacation, 0) = 1 ) THEN Isnull(pay_amount, 0)
                                           ELSE 0
                                         END)) AS corp_gross,
             Sum(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN Isnull(is_holiday, 0) = 1
                                                 OR Isnull(is_vacation, 0) = 1 THEN Isnull(pay_amount, 0)
                                           ELSE 0
                                         END)) AS vac_gross,
             Sum(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN NOT( Isnull(is_holiday, 0) = 1
                                                      OR Isnull(is_vacation, 0) = 1 ) THEN Isnull(pay_amount, 0)
                                           ELSE 0
                                         END)) AS total_gross
      INTO   #tmpGross
      FROM   (SELECT #tmpKeys.idInvoice,
                     #tmpKeys.idtimecard_header,
                     COALESCE(tcgross.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                     #tmpKeys.idunionlocal,
                     #tmpKeys.min_work_date,
                     #tmpKeys.max_work_date,
                     Iif(eor.employee_type_id = 2, 1, 0)                                         AS is_corp,
                     payType.is_holiday,
                     payType.is_vacation,
                     payType.is_taxable,
                     Sum(tcgross.g_gross)                                                        pay_amount
              FROM   #tmpKeys
                     INNER JOIN Capspay.Tc_Timecard_Header tched
                             ON #tmpKeys.idtimecard_header = tched.Timecard_header_id
                                AND tched.is_deleted = 0
                     INNER JOIN Capspay.Tc_Timecard_Gross tcgross
                             ON #tmpKeys.idtimecard_header = tcgross.timecard_header_id
                                AND tcgross.is_deleted = 0
                     INNER JOIN Capspay.Eo_Eor_Employee eor
                             ON tched.eor_employee_id = eor.eor_employee_id
                                AND eor.is_deleted = 0
                     INNER JOIN Capspay.Pr_Pay_Type payType
                             ON tcgross.pay_type_id = payType.pay_type_id
              GROUP  BY #tmpKeys.idinvoice,
                        #tmpKeys.idtimecard_header,
                        COALESCE(tcgross.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num, 0),
                        #tmpKeys.idunionlocal,
                        #tmpKeys.min_work_date,
                        #tmpKeys.max_work_date,
                        Iif(eor.employee_type_id = 2, 1, 0),
                        payType.is_holiday,
                        payType.is_vacation,
                        payType.is_taxable
              UNION ALL
              SELECT #tmpKeys.idinvoice,
                     #tmpKeys.idtimecard_header,
                     COALESCE(#tmpKeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                     #tmpKeys.idunionlocal,
                     #tmpKeys.min_work_date,
                     #tmpKeys.max_work_date,
                     Iif(eor.employee_type_id = 2, 1, 0)         AS is_corp,
                     tce.is_holiday,
                     tce.is_vacation,
                     tce.is_taxable,
                     Sum(tce.expense_amount)                     pay_amount
              FROM   #tmpKeys
                     INNER JOIN Capspay.Tc_Timecard_Header tched
                             ON #tmpKeys.idtimecard_header = tched.Timecard_Header_Id
                                AND tched.is_deleted = 0
                     INNER JOIN Capspay.Tc_Expense tce
                             ON #tmpKeys.idtimecard_header = tce.timecard_header_id
                                AND tce.is_deleted = 0
                     INNER JOIN Capspay.Eo_Eor_Employee eor
                             ON tched.eor_employee_id = eor.eor_employee_id
                                AND eor.is_deleted = 0
              GROUP  BY #tmpKeys.idinvoice,
                        #tmpKeys.idTimecard_header,
                        COALESCE(#tmpKeys.idclient_prod_job_num, 0),
                        #tmpKeys.idunionlocal,
                        #tmpKeys.min_work_date,
                        #tmpKeys.max_work_date,
                        Iif(eor.employee_type_id = 2, 1, 0),
                        tce.is_holiday,
                        tce.is_vacation,
                        tce.is_taxable
              UNION ALL
              SELECT #tmpKeys.idinvoice,
                     #tmpKeys.idtimecard_header,
                     COALESCE(#tmpKeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                     #tmpKeys.idunionlocal,
                     #tmpKeys.min_work_date,
                     #tmpKeys.max_work_date,
                     Iif(eor.employee_type_id = 2, 1, 0)         AS is_corp,
                     tco.is_holiday,
                     tco.is_vacation,
                     tco.is_taxable,
                     Sum(tco.other_pay_total_gross)              pay_amount
              FROM   #tmpKeys
                     INNER JOIN Capspay.Tc_Timecard_Header tched
                             ON #tmpKeys.idtimecard_header = tched.Timecard_Header_Id
                                AND tched.is_deleted = 0
                     INNER JOIN Capspay.Tc_Other_Pay tco
                             ON #tmpKeys.idtimecard_header = tco.timecard_header_id
                                AND tco.is_deleted = 0
                     INNER JOIN Capspay.Eo_Eor_Employee eor
                             ON tched.eor_employee_id = eor.eor_employee_id
                                AND eor.is_deleted = 0
              GROUP  BY #tmpKeys.idinvoice,
                        #tmpKeys.idtimecard_header,
                        COALESCE(#tmpKeys.idclient_prod_job_num, 0),
                        #tmpKeys.idunionlocal,
                        #tmpKeys.min_work_date,
                        #tmpKeys.max_work_date,
                        Iif(eor.employee_type_id = 2, 1, 0),
                        tco.is_holiday,
                        tco.is_vacation,
                        tco.is_taxable)tmp
      GROUP  BY idInvoice,
                idTimecard_header,
                idclient_prod_job_num,
                idUnionLocal,
                min_work_date,
                max_work_date

      --
      -- billed taxes
      --
      INSERT #tmpBilling
             (idTimecard_header,
              idclient_prod_job_num,
              idUnionlocal,
              billing_state,
              tax_FICA,
              tax_MEDI,
              tax_FUI,
              tax_SUI,
              tax_other,
              fee_wcomp,
              fee_phw,
              fee_vac,
              fee_adv,
              fee_other,
              fee_handling)
      SELECT #tmpKeys.idTimecard_Header,
             COALESCE(taxes.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
             #tmpKeys.idUnionlocal,
             CASE
               WHEN taxes.Tk_Work_State != '' THEN taxes.Tk_Work_State
               ELSE ( CASE
                        WHEN taxes.Work_State != '' THEN taxes.Work_State
                        ELSE taxes.State
                      END )
             END                                                                       AS billing_state,
             Sum(CASE
                   WHEN Isnull(taxType.Overhead_Type, 'OTHER') = 'FICA' THEN Isnull(taxes.Amount, 0)
                   ELSE 0
                 END)                                                                  AS tax_FICA,
             Sum(CASE
                   WHEN Isnull(taxType.Overhead_Type, 'OTHER') = 'MED' THEN Isnull(taxes.Amount, 0)
                   ELSE 0
                 END)                                                                  AS tax_MED,
             Sum(CASE
                   WHEN Isnull(taxType.Overhead_Type, 'OTHER') = 'FUI' THEN Isnull(taxes.Amount, 0)
                   ELSE 0
                 END)                                                                  AS tax_FUI,
             Sum(CASE
                   WHEN Isnull(taxType.Overhead_Type, 'OTHER') = 'SUI' THEN Isnull(taxes.Amount, 0)
                   ELSE 0
                 END)                                                                  AS tax_SUI,
             Sum(CASE
                   WHEN NOT ( Isnull(taxType.Overhead_Type, 'OTHER') IN ( 'FICA', 'MED', 'FUI', 'SUI' ) ) THEN Isnull(taxes.Amount, 0)
                   ELSE 0
                 END)                                                                  AS tax_OTHER,
             0                                                                         AS fee_wcomp,
             0                                                                         AS fee_phw,
             0                                                                         AS fee_vac,
             0                                                                         AS fee_adv,
             0                                                                         AS fee_other,
             0                                                                         AS fee_handling
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Billing_Tax taxes
                     ON #tmpKeys.idtimecard_Header = taxes.Timecard_Header_Id
                        AND #tmpKeys.idclient_prod_job_num = COALESCE(taxes.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num)
                        AND taxes.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Tax_Type taxType
                     ON taxes.Tax_Type_Id = taxType.Tax_Type_Id
      GROUP  BY #tmpKeys.idTimecard_Header,
                COALESCE(taxes.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num, 0),
                #tmpKeys.idUnionlocal,
                CASE
                  WHEN taxes.Tk_Work_State != '' THEN taxes.Tk_Work_State
                  ELSE ( CASE
                           WHEN taxes.Work_State != '' THEN taxes.Work_State
                           ELSE taxes.State
                         END )
                END

      --select top 100 * from capspay.tc_timecard_billing_workers_comp
      --
      -- Workers Comp
      --
      INSERT #tmpBilling
             (idTimecard_header,
              idclient_prod_job_num,
              idUnionlocal,
              billing_state,
              fee_wcomp)
      SELECT #tmpKeys.idTimecard_Header,
             COALESCE(wc.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
             #tmpKeys.idUnionlocal,
             CASE
               WHEN wc.Tk_Work_State != '' THEN wc.Tk_Work_State
               ELSE ( CASE
                        WHEN wc.Work_State != '' THEN wc.Work_State
                        ELSE wc.State
                      END )
             END                                                                    AS billing_state,
             Sum(Isnull(wc.Amount, 0))                                              AS fee_wcomp
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
                     ON #tmpKeys.idtimecard_Header = wc.Timecard_Header_Id
                        AND #tmpKeys.idclient_prod_job_num = COALESCE(wc.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num)
                        AND wc.Is_Deleted = 0
      WHERE  @P_WorkState IS NULL
              OR CASE
                   WHEN wc.Tk_Work_State != '' THEN wc.Tk_Work_State
                   ELSE ( CASE
                            WHEN wc.Work_State != '' THEN wc.Work_State
                            ELSE wc.State
                          END )
                 END = @P_WorkState
      GROUP  BY #tmpKeys.idTimecard_Header,
                COALESCE(wc.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num, 0),
                #tmpKeys.idUnionlocal,
                CASE
                  WHEN wc.Tk_Work_State != '' THEN wc.Tk_Work_State
                  ELSE ( CASE
                           WHEN wc.Work_State != '' THEN wc.Work_State
                           ELSE wc.State
                         END )
                END

      --
      -- Billable Deductions
      --
      INSERT #tmpBilling
             (idTimecard_header,
              idclient_prod_job_num,
              idUnionlocal,
              billing_state,
              fee_adv)
      SELECT #tmpKeys.idTimecard_header,
             COALESCE(ded.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
             #tmpKeys.idUnionLocal                                                   AS idUnionLocal,
             CASE
               WHEN ded.Tk_Work_State != '' THEN ded.Tk_Work_State
               ELSE ( CASE
                        WHEN ded.Work_State != '' THEN ded.Work_State
                        ELSE ded.State
                      END )
             END                                                                     AS billing_state,
             Sum(Isnull(ded.amount, 0))                                              AS fee_adv
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction ded
                     ON #tmpKeys.idTimecard_header = ded.Timecard_Header_Id
                        AND #tmpKeys.idclient_prod_job_num = COALESCE(ded.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
                        AND ded.Is_Deleted = 0
      WHERE  @P_WorkState IS NULL
              OR CASE
                   WHEN ded.Tk_Work_State != '' THEN ded.Tk_Work_State
                   ELSE ( CASE
                            WHEN ded.Work_State != '' THEN ded.Work_State
                            ELSE ded.State
                          END )
                 END = @P_WorkState
      GROUP  BY #tmpKeys.idTimecard_header,
                COALESCE(ded.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num, 0),
                #tmpKeys.idUnionLocal,
                CASE
                  WHEN ded.Tk_Work_State != '' THEN ded.Tk_Work_State
                  ELSE ( CASE
                           WHEN ded.Work_State != '' THEN ded.Work_State
                           ELSE ded.State
                         END )
                END

      --
      -- FEES
      --
      INSERT #tmpBilling
             (idTimecard_header,
              idclient_prod_job_num,
              idUnionlocal,
              billing_state,
              tax_FICA,
              tax_MEDI,
              tax_FUI,
              tax_SUI,
              tax_other,
              fee_wcomp,
              fee_phw,
              fee_vac,
              fee_adv,
              fee_other,
              fee_handling)
      SELECT #tmpKeys.idTimecard_Header,
             COALESCE(fee.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
             #tmpKeys.idUnionlocal,
             CASE
               WHEN fee.Tk_Work_State != '' THEN fee.Tk_Work_State
               ELSE ( CASE
                        WHEN fee.Work_State != '' THEN fee.Work_State
                        ELSE fee.State
                      END )
             END                                                                     AS billing_state,
             0                                                                       AS tax_FICA,
             0                                                                       AS tax_MEDI,
             0                                                                       AS tax_FUI,
             0                                                                       AS tax_SUI,
             0                                                                       AS tax_other,
             0                                                                       AS fee_wcomp,
             0                                                                       AS fee_phw,
             0                                                                       AS fee_vac,
             0                                                                       AS fee_adv,
             Sum(CASE
                   WHEN NOT( Isnull(OHType.overhead_type, 'OTHER') IN ( 'FICA', 'MED', 'FUI', 'SUI',
                                                                        'WC', 'PW', 'VAC', 'HAND' ) ) THEN Isnull(fee.amount, 0)
                   ELSE 0
                 END)                                                                AS fee_other,
             Sum(CASE
                   WHEN Isnull(OHType.overhead_type, 'OTHER') = 'HAND' THEN Isnull(fee.amount, 0)
                   ELSE 0
                 END)                                                                AS fee_handling
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Billing_Fee fee
                     ON #tmpKeys.idtimecard_header = fee.Timecard_Header_Id
                        AND #tmpKeys.idclient_prod_job_num = COALESCE(fee.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
                        AND fee.Is_Deleted = 0
             INNER JOIN CapsPay.Cf_Fee_type feeType
                     ON fee.Fee_type_Id = feeType.Fee_Type_Id
             INNER JOIN CapsPay.Cc_Overhead_Type OHType
                     ON feeType.Overhead_Type_Id = OHType.Overhead_Type_Id
      WHERE  @P_WorkState IS NULL
              OR CASE
                   WHEN fee.Tk_Work_State != '' THEN fee.Tk_Work_State
                   ELSE ( CASE
                            WHEN fee.Work_State != '' THEN fee.Work_State
                            ELSE fee.State
                          END )
                 END = @P_WorkState
      GROUP  BY #tmpKeys.idTimecard_Header,
                COALESCE(fee.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num, 0),
                #tmpKeys.idUnionlocal,
                CASE
                  WHEN fee.Tk_Work_State != '' THEN fee.Tk_Work_State
                  ELSE ( CASE
                           WHEN fee.Work_State != '' THEN fee.Work_State
                           ELSE fee.State
                         END )
                END

      --
      -- UNION FRINGES
      --
      INSERT #tmpBilling
             (idTimecard_header,
              idclient_prod_job_num,
              idUnionlocal,
              billing_state,
              fee_phw,
              fee_vac)
      SELECT #tmpKeys.idtimecard_header,
             COALESCE(fringe.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
             #tmpKeys.idUnionLocal,
             loc.loc_state,
             Sum(CASE
                   WHEN ( frType.Is_Vacation = 0
                          AND frType.Is_Holiday = 0 ) THEN Isnull(fringe.Fringe_Amount, 0)
                   ELSE 0
                 END)                                                                   AS fee_phw,
             0                                                                          AS fee_vac
      FROM   #tmpKeys

             INNER JOIN CapsPay.Tc_Timecard_Day tcDay
                     ON #tmpKeys.idtimecard_header = tcDay.Timecard_Header_Id
             INNER JOIN CapsPay.Tc_Fringe fringe
                     ON tcDay.Timecard_Header_Id = fringe.Timecard_Header_Id
                        AND #tmpKeys.idclient_prod_job_num = COALESCE(fringe.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num)
                        AND fringe.Timecard_Day_Id = tcDay.Timecard_Day_Id
                        AND fringe.Is_Deleted = 0
             INNER JOIN CapsPay.Fr_Fringe_Line frLine
                     ON fringe.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
                        AND frLine.Is_Bill_To_Client = 1
             INNER JOIN CapsPay.Fr_Fringe_Type frType
                     ON frline.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
			 INNER JOIN CapsPay.Tc_Timecard_Header tcHed 
					on #tmpKeys.idtimecard_header = tcHed.Timecard_Header_Id
					and tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Su_Location loc
                     ON tcHed.Location_Id = loc.Location_Id
                        AND loc.Is_Deleted = 0
      WHERE  ( @P_WorkState IS NULL
                OR ( loc.loc_state = @P_WorkState ) )
      GROUP  BY #tmpKeys.idtimecard_header,
                COALESCE(fringe.Client_Prod_Job_Num_Id, #tmpKeys.idclient_prod_job_num, 0),
                #tmpKeys.idUnionLocal,
                loc.loc_state

      --
      --Batch Fees
      --
      SELECT DISTINCT idbatch,
                      idclient_prod_job_num
      INTO   #tmpKeysBatch
      FROM   #tmpKeys;

      SELECT inv_grp.Client_Id                         AS idclient,
             batch.Invoice_Id                          AS idinvoice,
             @P_AggregateBy                            AS aggregate_by,
             CASE
               WHEN @P_AggregateBy = 'Invoice' THEN inv.Invoice_Num
               WHEN @P_AggregateBy = 'cliProd' THEN Isnull(CONVERT(VARCHAR, cliProd.Prod_Job_Num + ' : '
                                                                         + cliProd.Description), '')
               WHEN @P_AggregateBy = 'Project' THEN proj.proj_name
               ELSE inv.Invoice_Num
             END                                       AS aggregate_by_value,
             Isnull(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
             feeType.Fee_Type                          AS fee_type,
             feeType.Description                       AS fee_description,
             Sum(CASE
                   WHEN Isnull(OHType.overhead_type, 'OTHER') = 'FICA' THEN Isnull(batchfee.amount, 0)
                   ELSE 0
                 END)                                  AS tax_FICA,
             Sum(CASE
                   WHEN Isnull(OHType.overhead_type, 'OTHER') = 'MED' THEN Isnull(batchfee.amount, 0)
                   ELSE 0
                 END)                                  AS tax_MEDI,
             Sum(CASE
                   WHEN Isnull(OHType.overhead_type, 'OTHER') = 'FUI' THEN Isnull(batchfee.amount, 0)
                   ELSE 0
                 END)                                  AS tax_FUI,
             Sum(CASE
                   WHEN Isnull(OHType.overhead_type, 'OTHER') = 'SUI' THEN Isnull(batchfee.amount, 0)
                   ELSE 0
                 END)                                  AS tax_SUI,
             0                                         AS tax_other,
             Sum(CASE
                   WHEN Isnull(OHType.overhead_type, 'OTHER') = 'WC' THEN Isnull(batchfee.amount, 0)
                   ELSE 0
                 END)                                  AS fee_wcomp,
             Sum(CASE
                   WHEN Isnull(OHType.overhead_type, 'OTHER') = 'PW' THEN Isnull(batchfee.amount, 0)
                   ELSE 0
                 END)                                  AS fee_phw,
             Sum(CASE
                   WHEN Isnull(OHType.overhead_type, 'OTHER') = 'VAC' THEN Isnull(batchfee.amount, 0)
                   ELSE 0
                 END)                                  AS fee_vac,
             0                                         AS fee_adv,
             Sum(CASE
                   WHEN NOT( Isnull(OHType.overhead_type, 'OTHER') IN( 'FICA', 'MED', 'FUI', 'SUI',
                                                                       'WC', 'PW', 'VAC', 'HAND' ) ) THEN Isnull(batchfee.amount, 0)
                   ELSE 0
                 END)                                  AS fee_other,
             Sum(CASE
                   WHEN Isnull(OHType.overhead_type, 'OTHER') = 'HAND' THEN Isnull(batchfee.amount, 0)
                   ELSE 0
                 END)                                  AS fee_handling
      INTO   #tmpBatchFees
      FROM   #tmpKeysBatch
             INNER JOIN CapsPay.Pa_Batch batch
                     ON #tmpKeysBatch.idbatch = batch.Batch_Id
                        AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice inv
                     ON batch.Invoice_Id = inv.Invoice_Id
                        AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                     ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                        AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj
                     ON batch.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Pa_Batch_Billing batchfee
                     ON batch.Batch_Id = batchfee.Batch_Id
                        AND batchfee.Is_Deleted = 0
             INNER JOIN CapsPay.Cf_Fee_Type feeType
                     ON batchfee.Fee_Type_Id = feeType.Fee_Type_Id
             INNER JOIN CapsPay.Cc_Overhead_Type OHType
                     ON feeType.Overhead_Type_Id = OHType.Overhead_Type_Id
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                    ON COALESCE(#tmpKeysBatch.idclient_prod_job_num, batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
                       AND cliProd.Is_Deleted = 0
      WHERE  @P_AggregateBy != 'Employee'
      GROUP  BY inv_grp.Client_Id,
                batch.Invoice_Id,
                CASE
                  WHEN @P_AggregateBy = 'Invoice' THEN inv.Invoice_Num
                  WHEN @P_AggregateBy = 'cliProd' THEN Isnull(CONVERT(VARCHAR, cliProd.Prod_Job_Num + ' : '
                                                                            + cliProd.Description), '')
                  WHEN @P_AggregateBy = 'Project' THEN proj.proj_name
                  ELSE inv.Invoice_Num
                END,
                Isnull(cliProd.Client_Prod_Job_Num_Id, 0),
                feeType.Fee_Type,
                feeType.Description

      --
      -- Invoice Work Dates
      --
      SELECT idInvoice,
             Min(min_work_date) AS inv_min_work_date,
             Max(max_work_date) AS inv_max_work_date
      INTO   #tmpInvoice
      FROM   #tmpGross
      GROUP  BY idInvoice

      --
      --Final Result
      --
      -- Aggregates
      --
      INSERT #FRAgg
      SELECT inv_cli.Client_Id,
             CASE
               WHEN Isnull(clAddr.production_company, '') != '' THEN clAddr.production_company
               ELSE cli.client_name
             END                                                                                                                                                                   AS Client_Name,
             COALESCE(inv_cli.am_customer_num, cli.am_customer_num)                                                                                                                AS am_customer_num,
             Stuff((SELECT DISTINCT ',' + hType.contract_type
                    FROM   CapsPay.Cl_Project proj2
                           INNER JOIN CapsPay.Hg_Contract_Type hType
                                   ON proj2.Contract_Type_Id = hType.Contract_Type_Id
                    WHERE  Max(batch.Project_Id) = proj2.Project_Id
                    FOR XML PATH ('')), 1, 1, '') /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.contract_type ORDER BY proj.contract_type)*/ AS client_type,
             @P_AggregateBy                                                                                                                                                        AS aggregate_by,
             CASE
               WHEN @P_AggregateBy = 'Invoice' THEN inv.invoice_num
               WHEN @P_AggregateBy = 'cliProd' THEN Isnull(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                                                         + cliProd.description), '')
               WHEN @P_AggregateBy = 'Project' THEN proj.proj_name
               WHEN @P_AggregateBy = 'Employee' THEN #tmpKeys.SSN
               ELSE inv.invoice_num
             END                                                                                                                                                                   AS aggregate_by_value,
             Min(#tmpKeys.min_work_date)                                                                                                                                           AS min_work_date,
             Max(#tmpKeys.max_work_date)                                                                                                                                           AS max_work_date,
             Max(proj.proj_name)                                                                                                                                                   AS Proj_Name,
             --CASE
             --  WHEN @P_AggregateBy= 'Project'
             --        OR @P_AggregateBy= 'Invoice' THEN STUFF((SELECT DISTINCT
             --                                                        ',' + Proj_Name
             --                                                 FROM   cl_project proj2
             --                                                 WHERE  MAX(batch.idProject) = proj2.idProject AND proj2.deleted=0
             --                                                 FOR XML PATH ('')), 1, 1, '')/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.Proj_Name ORDER BY proj.Proj_Name)*/
             --  ELSE ''
             --END AS Proj_Name,
             CASE
               WHEN @P_AggregateBy = 'Project'
                     OR @P_AggregateBy = 'Invoice' THEN Stuff((SELECT DISTINCT ',' + job_number
                                                               FROM   CapsPay.Cl_Project proj2
                                                               WHERE  Max(batch.Project_Id) = proj2.Project_Id
                                                               FOR XML PATH ('')), 1, 1, '')/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.job_number ORDER BY proj.job_number)*/
               ELSE ''
             END                                                                                                                                                                   AS job_number,
             CASE
               WHEN @P_AggregateBy = 'Invoice' THEN CapsPay.Fn_group_concat_invoices(Max(inv_grp.Invoice_Group_Id)) /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT inv.invoice_num ORDER BY inv.invoice_num)*/
               ELSE ''
             END                                                                                                                                                                   AS invoice_numbers,
             CASE
               WHEN @P_AggregateBy = 'Invoice' THEN CapsPay.Fn_group_concat_batches(Max(inv_grp.Invoice_Group_Id)) /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT batch.idBatch ORDER BY batch.idBatch)*/
               ELSE ''
             END                                                                                                                                                                   AS batches
      FROM   #tmpKeys
             INNER JOIN CapsPay.Pa_Batch batch
                     ON #tmpKeys.idBatch = batch.Batch_Id
                        AND batch.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice inv
                    ON batch.Invoice_Id = inv.Invoice_Id
                       AND inv.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice_Group inv_grp
                    ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                       AND inv_grp.Is_Deleted = 0
             LEFT JOIN CapsPay.Cl_Project inv_proj
                    ON inv_grp.Project_Id = inv_proj.Project_Id
             LEFT JOIN CapsPay.Cl_Client inv_cli
                    ON inv_grp.Client_Id = inv_cli.Client_Id
             INNER JOIN CapsPay.Cl_Project proj
                     ON batch.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Cl_Client cli
                     ON proj.Client_Id = cli.Client_Id
             LEFT JOIN CapsPay.Cl_Client_Billing_Contact clAddr
                    ON cli.Client_Id = clAddr.Client_Id
                       AND clAddr.addr_type = 'P'
                       AND clAddr.Is_Deleted = 0
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                    ON #tmpKeys.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
                       AND cliProd.Is_Deleted = 0
      GROUP  BY inv_cli.Client_Id,
                CASE
                  WHEN Isnull(clAddr.production_company, '') != '' THEN clAddr.production_company
                  ELSE cli.client_name
                END,
                COALESCE(inv_cli.am_customer_num, cli.am_customer_num),
                CASE
                  WHEN @P_AggregateBy = 'Invoice' THEN inv.invoice_num
                  WHEN @P_AggregateBy = 'cliProd' THEN Isnull(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                                                            + cliProd.description), '')
                  WHEN @P_AggregateBy = 'Project' THEN proj.proj_name
                  WHEN @P_AggregateBy = 'Employee' THEN #tmpKeys.SSN
                  ELSE inv.invoice_num
                END
      ORDER  BY aggregate_by_value

      --  ------------------
      --  output table
      --  ------------------
      CREATE TABLE #tResult
        (
           aggregate_by        VARCHAR(50),
           aggregate_by_value  VARCHAR(100),
           Process_Center_Name VARCHAR(50),
           Addr_Line_1         VARCHAR(50),
           Addr_Line_2         VARCHAR(50),
           Addr_City           VARCHAR(50),
           Addr_State          VARCHAR(50),
           Addr_Zip            VARCHAR(50),
           Addr_Country        VARCHAR(50),
           phone               VARCHAR(50),
           idclient            BIGINT,
           am_customer_num     VARCHAR(50),
           Client_Name         VARCHAR(100),
           client_type         VARCHAR(3000),
           Proj_Name           VARCHAR(3000),
           job_number          VARCHAR(3000),
           inv_min_work_date   DATE,
           inv_max_work_date   DATE,
           ideor_employee      BIGINT,
           ssn                 VARCHAR(20),
           SSN_masked          VARCHAR(20),
           payee               VARCHAR(150),
           corp_name           VARCHAR(150),
           corp_number         VARCHAR(20),
           batches             VARCHAR(3000),
           idInvoice_group     BIGINT,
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
           tax_FICA            DECIMAL(18, 2),
           tax_MEDI            DECIMAL(18, 2),
           tax_FUI             DECIMAL(18, 2),
           tax_SUI             DECIMAL(18, 2),
           fee_wcomp           DECIMAL(18, 2),
           fee_phw             DECIMAL(18, 2),
           fee_vac             DECIMAL(18, 2),
           fee_adv             DECIMAL(18, 2),
           fee_other           DECIMAL(18, 2),
           fee_handling        DECIMAL(18, 2),
           UserName            VARCHAR(150),
           order_by_1          VARCHAR(150),
           order_by_2          VARCHAR(150),
           eor_name            VARCHAR(150),
           logo_path           VARCHAR(8000)
        )

      INSERT #tResult
      SELECT @P_AggregateBy                                                    AS aggregate_by,
             #FRAgg.aggregate_by_value,
             office.Process_Center_Name,
             Isnull(CONVERT(VARCHAR, office.Addr_Line_1), '')                  AS Addr_Line_1,
             Isnull(CONVERT(VARCHAR, office.Addr_Line_2), '')                  AS Addr_Line_2,
             Isnull(( Max(office.Addr_City) ), '')                             AS Addr_City,
             Isnull(office.Addr_State, '')                                     AS Addr_State,
             Isnull(office.Addr_Zip, '')                                       AS Addr_Zip,
             Isnull(office.Addr_Country, '')                                   AS Addr_Country,
             Isnull(CONVERT(VARCHAR, office.phone), '')                        AS phone,
             #FRAgg.idClient,
             #FRAgg.am_customer_num,
             #FRAgg.Client_Name,
             #FRAgg.client_type,
             #FRAgg.Proj_Name,
             #FRAgg.job_number,
             Min(#FRAgg.min_work_date)                                         AS inv_min_work_date,
             Max(#FRAgg.max_work_date)                                         AS inv_max_work_date,
             #tmpKeys.ideor_employee,
             #tmpKeys.SSN,
             Concat('x-', Substring(#tmpKeys.SSN, 6, 4))                       AS SSN_masked,
             #tmpKeys.payee,
             loan_out.corp_name,
             loan_out.fed_id                                                   AS corp_number,
             #FRAgg.batches,
             CASE
               WHEN @P_AggregateBy = 'Invoice'
                     OR @P_AggregateBy = 'cliProd' THEN Min(inv_grp.Invoice_Group_Id)
               ELSE NULL
             END                                                               AS idInvoice_group,
             CASE
               WHEN @P_AggregateBy = 'Invoice'
                     OR @P_AggregateBy = 'cliProd' THEN Min(inv_grp.pay_date)
               ELSE NULL
             END                                                               AS pay_date,
             Max(#FRAgg.invoice_numbers)                                       AS invoice_numbers,
             CASE
               WHEN @P_AggregateBy = 'Invoice' THEN Max(unionLocal.Union_Id)
               WHEN @P_AggregateBy = 'cliProd' THEN Stuff((SELECT DISTINCT Concat(',', au.union_id)
                                                        FROM   CapsPay.Ax_Union_Local au
                                                               INNER JOIN #tmpKeys tk
                                                                       ON tk.idUnionlocal = au.Union_Local_Id
                                                                          AND au.Is_Deleted = 0
                                                               INNER JOIN CapsPay.Cl_Client client
                                                                       ON client.Client_Id = tk.idClient
                                                               INNER JOIN #tmpInvoice tInv
                                                                       ON tk.idInvoice = tInv.idinvoice
                                                               LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                                                                      ON cliProd.Client_Prod_Job_Num_Id = tk.idclient_prod_job_num
                                                                         AND cliProd.Is_Deleted = 0
                                                               LEFT JOIN #FRAgg fragg
                                                                      ON fragg.idClient = client.Client_Id
                                                                         AND fragg.aggregate_by_value = Isnull(CONVERT(VARCHAR, cliProd.prod_job_num + ' : ' + cliProd.description), '')
                                                               LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out_corp
                                                                      ON tk.ideor_loan_out_corp = loan_out_corp.Eor_Loan_Out_Corp_Id
                                                        WHERE  tk.SSN = #tmpKeys.SSN
                                                               AND client.Client_Id = cli.Client_Id
                                                               AND ( #FRAgg.aggregate_by_value IS NULL
                                                                      OR fragg.aggregate_by_value = #FRAgg.aggregate_by_value )
                                                               AND ( loan_out.fed_id IS NULL
                                                                      OR loan_out_corp.fed_id = loan_out.fed_id )
                                                        ORDER  BY Concat(',', au.union_id)
                                                        FOR XML PATH ('')), 1, 1, '')
               WHEN @P_AggregateBy = 'Project' THEN Stuff((SELECT DISTINCT Concat(',', au.union_id)
                                                           FROM   CapsPay.Ax_Union_Local au
                                                                  INNER JOIN #tmpKeys tk
                                                                          ON tk.idUnionlocal = au.Union_Local_Id
                                                                             AND au.Is_Deleted = 0
                                                                  INNER JOIN CapsPay.Pa_Batch batch1
                                                                          ON tk.idBatch = batch1.Batch_Id
                                                                             AND batch1.Is_Deleted = 0
                                                                  INNER JOIN CapsPay.Cl_Project project
                                                                          ON batch1.Project_Id = project.Project_Id
                                                                  INNER JOIN CapsPay.Cl_Client client
                                                                          ON tk.idClient = client.Client_Id
                                                                  INNER JOIN #tmpInvoice tInv
                                                                          ON tk.idInvoice = tInv.idInvoice
                                                                  LEFT JOIN #FRAgg fragg
                                                                         ON fragg.idClient = client.Client_Id
                                                                            AND fragg.aggregate_by_value = project.proj_name
                                                                  LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out_corp
                                                                         ON tk.ideor_loan_out_corp = loan_out_corp.Eor_Loan_Out_Corp_Id
                                                           WHERE  tk.SSN = #tmpKeys.SSN
                                                                  AND client.Client_Id = cli.Client_Id
                                                                  AND ( #FRAgg.aggregate_by_value IS NULL
                                                                         OR fragg.aggregate_by_value = #FRAgg.aggregate_by_value )
                                                                  AND ( loan_out.fed_id IS NULL
                                                                         OR loan_out_corp.fed_id = loan_out.fed_id )
                                                           ORDER  BY Concat(',', au.union_id)
                                                           FOR XML PATH ('')), 1, 1, '')
               WHEN @P_AggregateBy = 'Employee' THEN Stuff((SELECT DISTINCT Concat(',', au.union_id)
                                                            FROM   CapsPay.Ax_Union_Local au
                                                                   INNER JOIN #tmpKeys tk
                                                                           ON tk.idUnionlocal = au.Union_Local_Id
                                                                              AND au.Is_Deleted = 0
                                                                   INNER JOIN CapsPay.Cl_Client client
                                                                           ON tk.idClient = client.Client_Id
                                                                   LEFT JOIN #FRAgg fragg
                                                                          ON fragg.idClient = client.Client_Id
                                                                             AND fragg.aggregate_by_value = tk.SSN
                                                                   LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out_corp
                                                                          ON tk.ideor_loan_out_corp = loan_out_corp.Eor_Loan_Out_Corp_Id
                                                            WHERE  tk.SSN = #tmpKeys.SSN
                                                                   AND client.Client_Id = cli.Client_Id
                                                                   AND ( #FRAgg.aggregate_by_value IS NULL
                                                                          OR fragg.aggregate_by_value = #FRAgg.aggregate_by_value )
                                                                   AND ( loan_out.fed_id IS NULL
                                                                          OR loan_out_corp.fed_id = loan_out.fed_id )
                                                            ORDER  BY Concat(',', au.union_id)
                                                            FOR XML PATH ('')), 1, 1, '')
             END                                                               AS union_id,
             /* NULL GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT unionlocal.union_id ORDER BY union_id) AS union_id,*/
             --CASE
             --  WHEN @P_AggregateBy= 'cliProd' THEN Isnull(CONVERT(VARCHAR, MAX(cliProd.prod_job_num)), '')
             --  ELSE ''
             --END AS prod_job_num,
             --CASE
             --  WHEN @P_AggregateBy= 'cliProd' THEN Isnull(CONVERT(VARCHAR, MAX(cliProd.description)), '')
             --  ELSE ''
             --END AS prod_job_desc,
             Isnull(cliProd.prod_job_num, '')                                  AS prod_job_num,
             Isnull(cliProd.description, '')                                   AS prod_job_desc,
             Min(pcGross.min_work_date)                                        AS min_work_date,
             Max(pcGross.max_work_date)                                        AS max_work_date,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(pcGross.taxable_gross, 0)))    AS taxable_gross,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(pcGross.corp_gross, 0)))       AS corp_gross,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(pcGross.total_gross, 0)))      AS total_gross,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_FICA, 0)))         AS tax_FICA,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_MEDI, 0)))         AS tax_MEDI,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_FUI, 0)))          AS tax_FUI,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_SUI, 0)))          AS tax_SUI,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_wcomp, 0)))        AS fee_wcomp,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_phw, 0)))          AS fee_phw,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(pcGross.vac_gross, 0)))
             + Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_vac, 0)))        AS fee_vac,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_adv, 0)))          AS fee_adv,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_other, 0)))        AS fee_other,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_handling, 0)))     AS fee_handling,
             Max(@SWGV_username)                                               AS UserName,
             #FRAgg.aggregate_by_value                                         AS order_by_1,
             Max(#tmpKeys.payee)                                               AS order_by_2,
             Max(eor.corp_name)                                                AS eor_name,
             CASE
               WHEN Max(eor.logo_path) IS NULL
                     OR Max(eor.logo_path) = '' THEN ''
               ELSE Max(eor.logo_path)
             END                                                               AS logo_path
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                     ON #tmpKeys.idTimecard_header = tcHed.Timecard_Header_Id
                        AND tcHed.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch
                     ON tcHed.Batch_Id = batch.Batch_Id
                        AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice inv
                     ON batch.Invoice_Id = inv.Invoice_Id
                        AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                     ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                        AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj
                     ON batch.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Cl_Client cli
                     ON inv_grp.Client_Id = cli.Client_Id
             INNER JOIN CapsPay.Ax_Office office
                     ON COALESCE(inv_grp.Invoice_Office_Id, batch.Invoice_Office_Id) = office.Office_Id
             INNER JOIN CapsPay.Aa_Eor eor
                     ON inv_grp.Eor_Id = eor.Eor_Id
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                    ON #tmpKeys.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
                       AND cliProd.Is_Deleted = 0
             LEFT JOIN CapsPay.Ax_Union_Local unionlocal
                    ON #tmpKeys.idUnionlocal = unionlocal.Union_Local_Id
                       AND unionlocal.Is_Deleted = 0
             LEFT JOIN (SELECT billing.idTimecard_header,
                               billing.idclient_prod_job_num,
                               billing.idUnionlocal,
                               NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT billing.billing_state ORDER BY billing.billing_state)*/ AS billing_states,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_FICA, 0)))                                                                                  AS tax_FICA,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_MEDI, 0)))                                                                                  AS tax_MEDI,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_FUI, 0)))                                                                                   AS tax_FUI,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_SUI, 0)))                                                                                   AS tax_SUI,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_wcomp, 0)))                                                                                 AS fee_wcomp,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_phw, 0)))                                                                                   AS fee_phw,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_vac, 0)))                                                                                   AS fee_vac,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_adv, 0)))                                                                                   AS fee_adv,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_other, 0)))
                               + Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_other, 0)))                                                                               AS fee_other,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_handling, 0)))                                                                              AS fee_handling
                        FROM   #tmpBilling billing
                        GROUP  BY billing.idTimecard_header,
                                  billing.idclient_prod_job_num,
                                  billing.idUnionlocal) billing
                    ON #tmpKeys.idTimecard_header = billing.idTimecard_header
                       AND #tmpKeys.idclient_prod_job_num = billing.idclient_prod_job_num
                       AND #tmpKeys.idUnionlocal = billing.idUnionlocal
             LEFT JOIN (SELECT pcGross.idTimecard_header,
                               pcGross.idclient_prod_job_num,
                               pcGross.idUnionlocal,
                               Min(pcGross.min_work_date)                                        AS min_work_date,
                               Max(pcGross.max_work_date)                                        AS max_work_date,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(pcGross.taxable_gross, 0)))    AS taxable_gross,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(pcGross.corp_gross, 0)))       AS corp_gross,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(pcGross.vac_gross, 0)))        AS vac_gross,
                               Sum(CONVERT(DECIMAL(18, 2), Isnull(pcGross.total_gross, 0)))      AS total_gross
                        FROM   #tmpGross pcGross
                        GROUP  BY pcGross.idTimecard_header,
                                  pcGross.idclient_prod_job_num,
                                  pcGross.idUnionlocal) pcGross
                    ON #tmpKeys.idTimecard_header = pcGross.idTimecard_header
                       AND #tmpKeys.idclient_prod_job_num = pcGross.idclient_prod_job_num
                       AND #tmpKeys.idUnionlocal = pcGross.idUnionlocal
             LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out
                    ON #tmpKeys.ideor_loan_out_corp = loan_out.Eor_Loan_Out_Corp_Id
             INNER JOIN #tmpInvoice
                     ON inv.Invoice_Id = #tmpInvoice.idInvoice
             LEFT JOIN #FRAgg
                    ON inv_grp.Client_Id = #FRAgg.idClient
                       AND ( ( CASE
                                 WHEN @P_AggregateBy = 'Invoice' THEN inv.invoice_num
                                 WHEN @P_AggregateBy = 'cliProd' THEN Isnull(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                                                                           + cliProd.description), '')
                                 WHEN @P_AggregateBy = 'Project' THEN proj.proj_name
                                 WHEN @P_AggregateBy = 'Employee' THEN #tmpKeys.SSN
                                 ELSE inv.invoice_num
                               END ) = #FRAgg.aggregate_by_value )
      GROUP  BY #FRAgg.aggregate_by_value,
                office.Process_Center_Name,
                Isnull(CONVERT(VARCHAR, office.Addr_Line_1), ''),
                Isnull(CONVERT(VARCHAR, office.Addr_Line_2), ''),
                --isnull((MAX(office.Addr_City)), ''),
                Isnull(office.Addr_State, ''),
                Isnull(office.Addr_Zip, ''),
                Isnull(office.Addr_Country, ''),
                Isnull(CONVERT(VARCHAR, office.phone), ''),
                #FRAgg.idClient,
                #FRAgg.am_customer_num,
                #FRAgg.Client_Name,
                #FRAgg.client_type,
                #FRAgg.Proj_Name,
                #FRAgg.job_number,
                #tmpKeys.ideor_employee,
                #tmpKeys.SSN,
                Concat('x-', Substring(#tmpKeys.SSN, 6, 4)),
                #tmpKeys.payee,
                loan_out.corp_name,
                loan_out.fed_id,
                #FRAgg.batches,
                --CASE
                --  WHEN @P_AggregateBy= 'Invoice' THEN
                --    unionLocal.Union_Id
                --  WHEN @P_AggregateBy= 'cliProd' THEN
                --    STUFF((SELECT     DISTINCT
                --                      concat(',', au.union_id)
                --           FROM       CapsPay.Ax_Union_Local au
                --           INNER JOIN #tmpKeys tk ON tk.idUnionlocal = au.Union_Local_Id
                --                                     AND au.Is_Deleted = 0
                --           INNER JOIN CapsPay.Cl_Client client ON client.Client_Id = tk.idClient
                --           INNER JOIN #tmpInvoice tInv ON tk.idInvoice = tInv.idInvoice
                --           LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cliProd ON cliProd.Client_Prod_Job_Num_Id = tk.idclient_prod_job_num
                --                                                     AND cliProd.Is_Deleted = 0
                --           LEFT JOIN  #FRAgg fragg ON fragg.idClient = client.Client_Id
                --                                      AND fragg.aggregate_by_value = isnull(CONVERT(VARCHAR, cliProd.prod_job_num + ' : ' + cliProd.description), '')
                --           LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loan_out_corp ON tk.ideor_loan_out_corp = loan_out_corp.Eor_Loan_Out_Corp_Id
                --           WHERE      tk.SSN = #tmpKeys.SSN
                --                      AND client.Client_Id = cli.Client_Id
                --                      AND (#FRAgg.aggregate_by_value IS NULL
                --                            OR fragg.aggregate_by_value = #FRAgg.aggregate_by_value)
                --                      AND (loan_out_corp.fed_id IS NULL
                --                            OR loan_out_corp.fed_id = loan_out_corp.fed_id)
                --           ORDER      BY
                --            concat(',', au.union_id)
                --           FOR XML PATH ('')), 1, 1, '')
                --  WHEN @P_AggregateBy= 'Project' THEN
                --    STUFF((SELECT     DISTINCT
                --                      concat(',', au.union_id)
                --           FROM       CapsPay.Ax_Union_local au
                --           INNER JOIN #tmpKeys tk ON tk.idUnionlocal = au.Union_Local_Id
                --                                     AND au.Is_Deleted = 0
                --           INNER JOIN CapsPay.Pa_Batch batch1 ON tk.idBatch = batch1.Batch_Id
                --                                         AND batch1.Is_Deleted = 0
                --           INNER JOIN CapsPay.Cl_Project project ON batch1.Project_Id = project.Project_Id
                --           INNER JOIN CapsPay.Cl_Client client ON tk.idClient = client.Client_Id
                --           INNER JOIN #tmpInvoice tInv ON tk.idInvoice = tInv.idInvoice
                --           LEFT JOIN  #FRAgg fragg ON fragg.idClient = client.Client_Id
                --                                      AND fragg.aggregate_by_value = project.proj_name
                --           LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loan_out_corp ON tk.ideor_loan_out_corp = loan_out_corp.Loan_Out_Corp_Id
                --           WHERE      tk.SSN = #tmpKeys.SSN
                --                      AND client.Client_Id = cli.Client_Id
                --                      AND (#FRAgg.aggregate_by_value IS NULL
                --                            OR fragg.aggregate_by_value = #FRAgg.aggregate_by_value)
                --                      AND (loan_out.fed_id IS NULL
                --                            OR loan_out_corp.fed_id = loan_out.fed_id)
                --           ORDER      BY
                --            concat(',', au.union_id)
                --           FOR XML PATH ('')), 1, 1, '')
                --  WHEN @P_AggregateBy= 'Employee' THEN
                --    STUFF((SELECT     DISTINCT
                --                      concat(',', au.union_id)
                --           FROM       CapsPay.Ax_Union_Local au
                --           INNER JOIN #tmpKeys tk ON tk.idUnionlocal = au.Union_Local_Id
                --                                     AND au.Is_Deleted = 0
                --           INNER JOIN CapsPay.Cl_Client client ON tk.idClient = client.Client_Id
                --           LEFT JOIN  #FRAgg fragg ON fragg.idClient = client.Client_Id
                --                                      AND fragg.aggregate_by_value = tk.SSN
                --           LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loan_out_corp ON tk.ideor_loan_out_corp = loan_out_corp.Eor_Loan_Out_Corp_Id
                --           WHERE      tk.SSN = #tmpKeys.SSN
                --                      AND client.Client_Id = cli.Client_Id
                --                      AND (#FRAgg.aggregate_by_value IS NULL
                --                            OR fragg.aggregate_by_value = #FRAgg.aggregate_by_value)
                --                      AND (loan_out.fed_id IS NULL
                --                            OR loan_out_corp.fed_id = loan_out.fed_id)
                --           ORDER      BY
                --            concat(',', au.union_id)
                --           FOR XML PATH ('')), 1, 1, '')
                --END,
                Isnull(cliProd.prod_job_num, ''),
                Isnull(cliProd.description, ''),
                cli.Client_Id
      UNION
      SELECT billing.aggregate_by                                          AS aggregate_by,
             billing.aggregate_by_value,
             office.Process_Center_Name,
             Isnull(office.Addr_Line_1, '')                                AS Addr_Line_1,
             Isnull(office.Addr_Line_2, '')                                AS Addr_Line_2,
             Isnull(office.Addr_City, '')                                  AS Addr_City,
             Isnull(office.Addr_State, '')                                 AS Addr_State,
             Isnull(office.Addr_Zip, '')                                   AS Addr_Zip,
             Isnull(office.Addr_Country, '')                               AS Addr_Country,
             Isnull(office.phone, '')                                      AS phone,
             #FRAgg.idClient,
             #FRAgg.am_customer_num,
             #FRAgg.Client_Name,
             #FRAgg.client_type,
             #FRAgg.Proj_Name,
             #FRAgg.job_number,
             Min(#FRAgg.min_work_date)                                     AS inv_min_work_date,
             Max(#FRAgg.max_work_date)                                     AS inv_max_work_date,
             0                                                             AS ideor_employee,
             NULL                                                          AS SSN,
             NULL                                                          AS SSN_masked,
             billing.fee_description,
             NULL                                                          AS corp_name,
             NULL                                                          AS corp_number,
             #FRAgg.batches,
             CASE
               WHEN @P_AggregateBy = 'Invoice'
                     OR @P_AggregateBy = 'cliProd' THEN inv_grp.Invoice_Group_Id
               ELSE NULL
             END                                                           AS idInvoice_group,
             CASE
               WHEN @P_AggregateBy = 'Invoice'
                     OR @P_AggregateBy = 'cliProd' THEN inv_grp.pay_date
               ELSE NULL
             END                                                           AS pay_date,
             #FRAgg.invoice_numbers,
             NULL                                                          AS union_id,
             CASE
               WHEN @P_AggregateBy = 'cliProd' THEN Isnull(CONVERT(VARCHAR, cliProd.prod_job_num), '')
               ELSE ''
             END                                                           AS prod_job_num,
             CASE
               WHEN @P_AggregateBy = 'cliProd' THEN Isnull(CONVERT(VARCHAR, cliProd.description), '')
               ELSE ''
             END                                                           AS prod_job_desc,
             Min(#FRAgg.min_work_date)                                     AS min_work_date,
             Max(#FRAgg.max_work_date)                                     AS max_work_date,
             0                                                             AS taxable_gross,
             0                                                             AS nontaxable_gross,
             0                                                             AS corp_gross,
             0                                                             AS total_gross,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_FICA, 0)))     AS tax_FICA,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_MEDI, 0)))     AS tax_MEDI,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_FUI, 0)))      AS tax_FUI,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_SUI, 0)))      AS tax_SUI,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_wcomp, 0)))    AS fee_wcomp,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_phw, 0)))      AS fee_phw,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_vac, 0)))      AS fee_vac,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_adv, 0)))      AS fee_adv,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_other, 0)))    AS fee_other,
             Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_handling, 0))) AS fee_handling,
             @SWGV_username                                                AS UserName,
             billing.aggregate_by_value                                    AS order_by_1,
             'ZZZZ'                                                        AS order_by_2,
             eor.corp_name                                                 AS eor_name,
             CASE
               WHEN eor.logo_path IS NULL
                     OR eor.logo_path = '' THEN ''
               ELSE eor.logo_path
             END                                                           AS logo_path
      FROM   (SELECT billing.idInvoice,
                     billing.idclient_prod_job_num,
                     billing.aggregate_by,
                     billing.aggregate_by_value,
                     billing.fee_description,
                     Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_FICA, 0)))     AS tax_FICA,
                     Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_MEDI, 0)))     AS tax_MEDI,
                     Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_FUI, 0)))      AS tax_FUI,
                     Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_SUI, 0)))      AS tax_SUI,
                     Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_wcomp, 0)))    AS fee_wcomp,
                     Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_phw, 0)))      AS fee_phw,
                     Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_vac, 0)))      AS fee_vac,
                     Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_adv, 0)))      AS fee_adv,
                     Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_other, 0)))
                     + Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.tax_other, 0)))  AS fee_other,
                     Sum(CONVERT(DECIMAL(18, 2), Isnull(billing.fee_handling, 0))) AS fee_handling
              FROM   #tmpBatchFees billing
              GROUP  BY billing.idInvoice,
                        billing.idclient_prod_job_num,
                        billing.fee_description,
                        billing.aggregate_by,
                        billing.aggregate_by_value) billing
             INNER JOIN CapsPay.Pr_Invoice inv
                     ON billing.idInvoice = inv.Invoice_Id
                        AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                     ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                        AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Ax_Office office
                     ON inv_grp.Invoice_Office_Id = office.Office_Id
             INNER JOIN CapsPay.Aa_Eor eor
                     ON inv_grp.Eor_Id = eor.Eor_Id
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                    ON billing.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
                       AND cliProd.Is_Deleted = 0
             INNER JOIN #FRAgg
                     ON inv_grp.Client_Id = #FRAgg.idClient
                        AND billing.aggregate_by_value = #FRAgg.aggregate_by_value
      GROUP  BY billing.aggregate_by,
                billing.aggregate_by_value,
                office.Process_Center_Name,
                Isnull(office.Addr_Line_1, ''),
                Isnull(office.Addr_Line_2, ''),
                Isnull(office.Addr_City, ''),
                Isnull(office.Addr_State, ''),
                Isnull(office.Addr_Zip, ''),
                Isnull(office.Addr_Country, ''),
                Isnull(office.phone, ''),
                #FRAgg.idClient,
                #FRAgg.am_customer_num,
                #FRAgg.Client_Name,
                #FRAgg.client_type,
                #FRAgg.Proj_Name,
                #FRAgg.job_number,
                billing.fee_description,
                #FRAgg.batches,
                CASE
                  WHEN @P_AggregateBy = 'Invoice'
                        OR @P_AggregateBy = 'cliProd' THEN inv_grp.Invoice_Group_Id
                  ELSE NULL
                END,
                CASE
                  WHEN @P_AggregateBy = 'Invoice'
                        OR @P_AggregateBy = 'cliProd' THEN inv_grp.pay_date
                  ELSE NULL
                END,
                #FRAgg.invoice_numbers,
                CASE
                  WHEN @P_AggregateBy = 'cliProd' THEN Isnull(CONVERT(VARCHAR, cliProd.prod_job_num), '')
                  ELSE ''
                END,
                CASE
                  WHEN @P_AggregateBy = 'cliProd' THEN Isnull(CONVERT(VARCHAR, cliProd.description), '')
                  ELSE ''
                END,
                eor.corp_name,
                CASE
                  WHEN eor.logo_path IS NULL
                        OR eor.logo_path = '' THEN ''
                  ELSE eor.logo_path
                END;

      SELECT aggregate_by,
             aggregate_by_value,
             Process_Center_Name,
             Addr_Line_1,
             Addr_Line_2,
             Addr_City,
             Addr_State,
             Addr_Zip,
             Addr_Country,
             phone,
             idclient,
             am_customer_num,
             Client_Name,
             client_type,
             Proj_Name,
             job_number,
             Cast(inv_min_work_date AS DATETIME) AS inv_min_work_date,
             Cast(inv_max_work_date AS DATETIME) AS inv_max_work_date,
             ideor_employee,
             ssn,
             SSN_masked,
             payee,
             corp_name,
             corp_number,
             batches,
             idInvoice_group,
             Cast(pay_date AS DATETIME)          AS pay_date,
             invoice_numbers,
             union_id,
             prod_job_num,
             prod_job_desc,
             Cast(min_work_date AS DATETIME)     AS min_work_date,
             Cast(max_work_date AS DATETIME)     AS max_work_date,
             taxable_gross,
             nontaxable_gross,
             corp_gross,
             total_gross,
             tax_FICA,
             tax_MEDI,
             tax_FUI,
             tax_SUI,
             fee_wcomp,
             fee_phw,
             fee_vac,
             fee_adv,
             fee_other,
             fee_handling,
             UserName,
             order_by_1,
             order_by_2,
             eor_name,
             logo_path
      FROM   #tResult
      ORDER  BY client_name,
                CASE
                  WHEN @P_AggregateBy = 'Employee' THEN payee
                  ELSE order_by_1
                END,
                order_by_1,
                order_by_2

      IF Object_id('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF Object_id('tempdb..#FRAgg') IS NOT NULL
        DROP TABLE #FRAgg

      IF Object_id('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpInvoice

      IF Object_id('tempdb..#tmpBilling') IS NOT NULL
        DROP TABLE #tmpBilling

      IF Object_id('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpGross

      IF Object_id('tempdb..#tmpBatchFees') IS NOT NULL
        DROP TABLE #tmpBatchFees

      IF Object_id('tempdb..#tmpKeysBatch') IS NOT NULL
        DROP TABLE #tmpKeysBatch

      IF Object_id('tempdb..#tmpTCDef') IS NOT NULL
        DROP TABLE #tmpTCDef

      IF Object_id('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult
  END 
  GO

