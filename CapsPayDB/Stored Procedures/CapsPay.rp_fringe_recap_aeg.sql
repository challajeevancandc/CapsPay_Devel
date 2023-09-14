SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_fringe_recap_aeg] @P_Office             VARCHAR(50),
                                                 @P_Client_Ids         VARCHAR(MAX),
                                                 @P_Project_Ids        VARCHAR(MAX),
                                                 @P_Cpjob_Ids          VARCHAR(MAX),
                                                 @P_Invoice_Group_From VARCHAR(50),
                                                 @P_Invoice_Group_To   VARCHAR(50),
                                                 @P_Invoice_From       VARCHAR(50),
                                                 @P_Invoice_To         VARCHAR(50),
                                                 @P_Batch_From         VARCHAR(20),
                                                 @P_Batch_To           VARCHAR(20),
                                                 @P_Invoice_Date_From  VARCHAR(50),
                                                 @P_Invoice_Date_To    VARCHAR(50),
                                                 @P_Work_Date_From     VARCHAR(50),
                                                 @P_Work_Date_To       VARCHAR(50),
                                                 @P_Ssn_From           VARCHAR(50),
                                                 @P_Ssn_To             VARCHAR(50),
                                                 @P_Aggregate_By       VARCHAR(50),
                                                 @P_Print_Params       SMALLINT,
                                                 @P_Eor                BIGINT,
                                                 @P_User_Id            BIGINT,
												 @P_Is_Gtn			   BIT 
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- Development
      DECLARE @V_Param_Str VARCHAR(8000);
      DECLARE @V_Office_Id VARCHAR(8000);
      DECLARE @V_User_Name VARCHAR(8000);
      DECLARE @V_Eor VARCHAR(8000);
      DECLARE @V_Report_Title VARCHAR(8000);
      DECLARE @V_Sql NVARCHAR(Max);

		    DECLARE @Show_Proj_Name BIT = IIF((@P_Batch_From IS NOT NULL 
									  OR @P_Invoice_From IS NOT NULL 
									  OR @P_Invoice_Group_From IS NOT NULL
									  OR @P_Project_Ids IS NOT NULL), 1,0)

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmp_cpjn_id') IS NOT NULL
        DROP TABLE #tmp_cpjn_id;

      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By ='Invoice';

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Ids, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      CREATE TABLE #tmp_cpjn_id
        (
           cpjn_id VARCHAR(15)
        )

      SET @V_Sql='INSERT INTO #tmp_cpjn_id Select '
                 + REPLACE(@P_Cpjob_Ids, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      --  ---------------------------
      --  check parameters
      --  ---------------------------
      --  default to 'Invoice'
      --
      --  Parameter/criteria string
      --
      SET @V_Param_Str = '';

      IF @P_Office IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Office: ', @P_Office, ';    ');

      IF @P_Client_Ids IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client: ', @P_Client_Ids, ';    ');
        END;

      IF @P_Project_Ids IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Project: ', @P_Project_Ids, ';    ');
        END;

      IF @P_Cpjob_Ids IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client Production Job: ', @P_Cpjob_Ids, ';    ');
        END;

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Group: ', @P_Invoice_Group_From);

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_To, ';    ');
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ');
        END;

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice: ', @P_Invoice_From);

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_To, ';    ');
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ');
        END;

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Batch: ', @P_Batch_From);

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Batch_To, ';    ');
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ');
        END;

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Date: ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Invoice_Date_From), 100));

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Invoice_Date_To), 100), ';    ');
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ');
        END;

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Work Date: ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Work_Date_From), 100));

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Work_Date_To), 100), ';    ');
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ');
        END;

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Employee Number: ', @P_Ssn_From);

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Ssn_To, ';    ');
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ');
        END;

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Aggregate By: ', @P_Aggregate_By, ';    ');

      --
      --  Variables/Temp tables 
      --
      SET @V_Office_Id = (SELECT office_id
                          FROM   Capspay.Ax_Office
                          WHERE  process_center_name = @P_Office
                                 AND is_deleted = 0);
      SET @V_User_Name = (SELECT concat(usr.first_name, ' ', usr.last_name)
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id);
      SET @V_Eor = (SELECT corp_name
                    FROM   Capspay.Aa_Eor
                    WHERE  eor_id = @P_Eor
                           AND is_deleted = 0);
      SET @V_Report_Title = 'FRINGE RECAP REPORT';

      --  ---------------------------
      --  Temp tables
      --  ---------------------------
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpKeysBatch') IS NOT NULL
        DROP TABLE #tmpkeysbatch;

      IF OBJECT_ID('tempdb..#tmpBilling') IS NOT NULL
        DROP TABLE #tmpbilling;

      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross;

      IF OBJECT_ID('tempdb..#tmpBatch') IS NOT NULL
        DROP TABLE #tmpbatch;

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice;

      IF OBJECT_ID('tempdb..#frRecap') IS NOT NULL
        DROP TABLE #frrecap;

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport;

      --  ---------------------------
      --  Grab the keys
      --  ---------------------------
      SELECT DISTINCT
	         idclient,
             idinvoice,
             idbatch,
             idtimecard_header,
             idclient_prod_job_num,
             idproject_employee,
             ideor_employee,
             ssn,
             payee,
             ideor_loan_out_corp
      INTO   #tmpkeys
      FROM   (SELECT     proj.client_id AS idclient,
	                     inv.invoice_id AS idInvoice,
                         tch.batch_id AS idbatch,
                         tch.timecard_header_id AS idtimecard_header,
                         isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                         tch.project_employee_id AS idProject_employee,
                         tch.eor_employee_id AS ideor_employee,
                         sheet.ssn AS SSN,
                         concat(isnull(concat(sheet.last_name, ', '), ''), isnull(sheet.first_name, ''), isnull(concat(' ', sheet.middle_initial), '')) AS payee,
                         sheet.eor_loan_out_corp_id AS ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = batch.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN CapsPay.tc_timecard_gross pcGross ON pcGross.timecard_header_id = tch.timecard_header_id
                                                              AND pcGross.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = sheet.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_master.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(pcGross.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) =
                                                                   cliProd.client_prod_job_num_id
                                                                   AND cliProd.is_deleted = 0
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@V_Office_Id IS NULL
                               OR (batch.office_id = @V_Office_Id))
                         AND (@P_Invoice_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_From
                                   AND inv.invoice_num <= @P_Invoice_To))
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Client_Ids IS NULL
                               OR (cli.client_id IN (SELECT client_id
                                                     FROM   #tmp_client_id)))
                         AND (@P_Project_Ids IS NULL
                               OR (proj.project_id IN (SELECT project_id
                                                       FROM   #tmp_project_id)))
                         AND (@P_Cpjob_Ids IS NULL
                               OR (cliProd.prod_job_num IN (SELECT cpjn_id
                                                            FROM   #tmp_cpjn_id)))
                         AND (@P_Work_Date_From IS NULL
                               OR (pcGross.work_start_date >= @P_Work_Date_From
                                   AND pcGross.work_start_date <= @P_Work_Date_To))
                         AND (@P_Batch_From IS NULL
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Ssn_From IS NULL
                               OR (emp_master.ssn >= @P_Ssn_From
                                   AND emp_master.ssn <= @P_Ssn_To))
                         AND inv_grp.is_finalized = 1
                         AND inv_grp.is_deleted = 0
              UNION ALL
              SELECT     
			              proj.client_id AS idclient,
			             inv.invoice_id AS idInvoice,
                         tch.batch_id AS idbatch,
                         tch.timecard_header_id AS idtimecard_header,
                         isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                         tch.project_employee_id AS idProject_employee,
                         tch.eor_employee_id AS ideor_employee,
                         sheet.ssn AS SSN,
                         concat(isnull(concat(sheet.last_name, ', '), ''), isnull(sheet.first_name, ''), isnull(concat(' ', sheet.middle_initial), '')) AS payee,
                         sheet.eor_loan_out_corp_id AS ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = batch.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN CapsPay.tc_expense pcGross ON pcGross.timecard_header_id = tch.timecard_header_id
                                                       AND pcGross.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = sheet.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_master.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(pcGross.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) =
                                                                   cliProd.client_prod_job_num_id
                                                                   AND cliProd.is_deleted = 0
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@V_Office_Id IS NULL
                               OR (batch.office_id = @V_Office_Id))
                         AND (@P_Invoice_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_From
                                   AND inv.invoice_num <= @P_Invoice_To))
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Client_Ids IS NULL
                               OR (cli.client_id IN (SELECT client_id
                                                     FROM   #tmp_client_id)))
                         AND (@P_Project_Ids IS NULL
                               OR (proj.project_id IN (SELECT project_id
                                                       FROM   #tmp_project_id)))
                         AND (@P_Cpjob_Ids IS NULL
                               OR (cliProd.prod_job_num IN (SELECT cpjn_id
                                                            FROM   #tmp_cpjn_id)))
                         AND (@P_Work_Date_From IS NULL
                               OR (pcGross.expense_date >= @P_Work_Date_From
                                   AND pcGross.expense_date <= @P_Work_Date_To))
                         AND (@P_Batch_From IS NULL
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Ssn_From IS NULL
                               OR (emp_master.ssn >= @P_Ssn_From
                                   AND emp_master.ssn <= @P_Ssn_To))
                         AND inv_grp.is_finalized = 1
                         AND inv_grp.is_deleted = 0
              UNION ALL
              SELECT     proj.client_id AS idclient,
			             inv.invoice_id AS idInvoice,
                         tch.batch_id AS idbatch,
                         tch.timecard_header_id AS idtimecard_header,
                         isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                         tch.project_employee_id AS idProject_employee,
                         tch.eor_employee_id AS ideor_employee,
                         sheet.ssn AS SSN,
                         concat(isnull(concat(sheet.last_name, ', '), ''), isnull(sheet.first_name, ''), isnull(concat(' ', sheet.middle_initial), '')) AS payee,
                         sheet.eor_loan_out_corp_id AS ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = batch.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN CapsPay.Tc_Other_Pay pcGross ON pcGross.timecard_header_id = tch.timecard_header_id
                                                         AND pcGross.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = sheet.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_master.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(tch.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = cliProd.client_prod_job_num_id
                                                                   AND cliProd.is_deleted = 0
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@V_Office_Id IS NULL
                               OR (batch.office_id = @V_Office_Id))
                         AND (@P_Invoice_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_From
                                   AND inv.invoice_num <= @P_Invoice_To))
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Client_Ids IS NULL
                               OR (cli.client_id IN (SELECT client_id
                                                     FROM   #tmp_client_id)))
                         AND (@P_Project_Ids IS NULL
                               OR (proj.project_id IN (SELECT project_id
                                                       FROM   #tmp_project_id)))
                         AND (@P_Cpjob_Ids IS NULL
                               OR (cliProd.prod_job_num IN (SELECT cpjn_id
                                                            FROM   #tmp_cpjn_id)))
                         AND (@P_Work_Date_From IS NULL
                               OR (pcGross.other_pay_date >= @P_Work_Date_From
                                   AND pcGross.other_pay_date <= @P_Work_Date_To))
                         AND (@P_Batch_From IS NULL
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Ssn_From IS NULL
                               OR (emp_master.ssn >= @P_Ssn_From
                                   AND emp_master.ssn <= @P_Ssn_To))
                         AND inv_grp.is_finalized = 1
                         AND inv_grp.is_deleted = 0
              UNION ALL
              SELECT     proj.client_id AS idclient,
			             inv.invoice_id AS idInvoice,
                         tch.batch_id AS idbatch,
                         tch.timecard_header_id AS idtimecard_header,
                         isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                         tch.project_employee_id AS idProject_employee,
                         tch.eor_employee_id AS ideor_employee,
                         sheet.ssn AS SSN,
                         concat(isnull(concat(sheet.last_name, ', '), ''), isnull(sheet.first_name, ''), isnull(concat(' ', sheet.middle_initial), '')) AS payee,
                         sheet.eor_loan_out_corp_id AS ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = batch.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN CapsPay.tc_timecard_gross pcgross ON pcgross.timecard_header_id = tch.timecard_header_id
                                                              AND pcgross.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = sheet.eor_employee_id
                                                        AND emp.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_master.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(pcgross.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) =
                                                                   cliProd.client_prod_job_num_id
                                                                   AND cliProd.is_deleted = 0
              WHERE      inv_grp.eor_id = @P_Eor
                         AND ((inv_grp.invoice_group_id >= @P_Invoice_Group_From
                               AND inv_grp.invoice_group_id <= @P_Invoice_Group_To)
                               OR (inv.invoice_num >= @P_Invoice_From
                                   AND inv.invoice_num <= @P_Invoice_To)
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
                         AND (@P_Cpjob_Ids IS NULL
                               OR (cliProd.prod_job_num IN (SELECT cpjn_id
                                                            FROM   #tmp_cpjn_id)))
                         AND inv_grp.is_deleted = 0) AS a

      --INSERT INTO @V_Timecard_Header_Id
      --SELECT DISTINCT
      --       idtimecard_header
      --FROM   #tmpkeys
      --INSERT INTO @V_Gross_Lines
      --EXEC Capspay.rp_gross_lines
      --  @V_Timecard_Header_Id
      --  batch keys
      SELECT DISTINCT
             idbatch
      INTO   #tmpkeysbatch
      FROM   #tmpkeys
      GROUP  BY
        idbatch;

      --  ----------------------------
      --  gross earnings by timecard
      --  ----------------------------
      IF OBJECT_ID('tempdb..#tmp_gross_details') IS NOT NULL
        DROP TABLE #tmp_gross_details

      SELECT *
      INTO   #tmp_gross_details
      FROM   (SELECT     #tmpkeys.idinvoice AS idInvoice,
                         #tmpkeys.idtimecard_header,
                         COALESCE(tcg.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                         unionlocal.union_id AS union_ids,
                         tcg.work_start_date AS min_work_date,
                         tcg.work_end_date AS max_work_date,
                         CASE
                           WHEN (NOT(emp_type.employee_type = 'CORP'))
                                AND isnull(tcg.is_taxable, 1) = 1
                                AND NOT(isnull(pay_type.is_holiday, 0) = 1
                                         OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS taxable_gross,
                         CASE
                           WHEN isnull(tcg.is_taxable, 1) = 0
                                AND NOT(isnull(pay_type.is_holiday, 0) = 1
                                         OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS nontaxable_gross,
                         CASE
                           WHEN emp_type.employee_type = 'CORP'
                                AND isnull(tcg.is_taxable, 1) = 1
                                AND NOT(isnull(pay_type.is_holiday, 0) = 1
                                         OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS corp_gross,
                         CASE
                           WHEN isnull(pay_type.is_holiday, 0) = 1
                                 OR isnull(pay_type.is_vacation, 0) = 1 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS vac_gross,
                         CASE
                           WHEN NOT(isnull(pay_type.is_holiday, 0) = 1
                                     OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS total_gross
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmpkeys.idtimecard_header
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = tch.eor_employee_id
                                                            AND eor_emp.is_deleted = 0
              INNER JOIN Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = eor_emp.employee_type_id
                                                              AND emp_type.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                        AND tcd.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tcg.timecard_day_id = tcd.timecard_day_id
                                                          AND #tmpkeys.idclient_prod_job_num = COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id, 0)
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type pay_type ON tcg.pay_type_id = pay_type.pay_type_id
                                                         AND pay_type.is_deleted = 0
              LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON tcg.union_local_id = unionlocal.union_local_id
                                                              AND unionlocal.is_deleted = 0
              UNION ALL
              SELECT     #tmpkeys.idinvoice AS idInvoice,
                         #tmpkeys.idtimecard_header,
                         COALESCE(tcg.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                         unionlocal.union_id AS union_ids,
                         tcg.work_start_date AS min_work_date,
                         tcg.work_end_date AS max_work_date,
                         CASE
                           WHEN (NOT(emp_type.employee_type = 'CORP'))
                                AND isnull(tcg.is_taxable, 1) = 1
                                AND NOT(isnull(pay_type.is_holiday, 0) = 1
                                         OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS taxable_gross,
                         CASE
                           WHEN isnull(tcg.is_taxable, 1) = 0
                                AND NOT(isnull(pay_type.is_holiday, 0) = 1
                                         OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS nontaxable_gross,
                         CASE
                           WHEN emp_type.employee_type = 'CORP'
                                AND isnull(tcg.is_taxable, 1) = 1
                                AND NOT(isnull(pay_type.is_holiday, 0) = 1
                                         OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS corp_gross,
                         CASE
                           WHEN isnull(pay_type.is_holiday, 0) = 1
                                 OR isnull(pay_type.is_vacation, 0) = 1 THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS vac_gross,
                         CASE
                           WHEN NOT(isnull(pay_type.is_holiday, 0) = 1
                                     OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.g_gross, 0)
                           ELSE
                             0
                         END AS total_gross
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmpkeys.idtimecard_header
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = tch.eor_employee_id
                                                            AND eor_emp.is_deleted = 0
              INNER JOIN Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = eor_emp.employee_type_id
                                                              AND emp_type.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND #tmpkeys.idclient_prod_job_num = COALESCE(tcg.client_prod_job_num_id, tch.client_prod_job_num_id, 0)
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type pay_type ON tcg.pay_type_id = pay_type.pay_type_id
                                                         AND pay_type.is_deleted = 0
              LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON tcg.union_local_id = unionlocal.union_local_id
                                                              AND unionlocal.is_deleted = 0
              WHERE      tcg.timecard_day_id IS NULL
              UNION ALL
              SELECT     #tmpkeys.idinvoice AS idInvoice,
                         #tmpkeys.idtimecard_header,
                         COALESCE(tcg.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                         unionlocal.union_id AS union_ids,
                         tcg.expense_date AS min_work_date,
                         tcg.expense_date AS max_work_date,
                         CASE
                           WHEN (NOT(emp_type.employee_type = 'CORP'))
                                AND isnull(tcg.is_taxable, 1) = 1
                                AND NOT(isnull(pay_type.is_holiday, 0) = 1
                                         OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS taxable_gross,
                         CASE
                           WHEN isnull(tcg.is_taxable, 1) = 0
                                AND NOT(isnull(pay_type.is_holiday, 0) = 1
                                         OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS nontaxable_gross,
                         CASE
                           WHEN emp_type.employee_type = 'CORP'
                                AND isnull(tcg.is_taxable, 1) = 1
                                AND NOT(isnull(pay_type.is_holiday, 0) = 1
                                         OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS corp_gross,
                         CASE
                           WHEN isnull(pay_type.is_holiday, 0) = 1
                                 OR isnull(pay_type.is_vacation, 0) = 1 THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS vac_gross,
                         CASE
                           WHEN NOT(isnull(pay_type.is_holiday, 0) = 1
                                     OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.expense_amount, 0)
                           ELSE
                             0
                         END AS total_gross
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmpkeys.idtimecard_header
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = tch.eor_employee_id
                                                            AND eor_emp.is_deleted = 0
              INNER JOIN Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = eor_emp.employee_type_id
                                                              AND emp_type.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_expense tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                   AND #tmpkeys.idclient_prod_job_num = COALESCE(tcg.client_prod_job_num_id, tch.client_prod_job_num_id, 0)
                                                   AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type pay_type ON tcg.pay_type_id = pay_type.pay_type_id
                                                         AND pay_type.is_deleted = 0
              LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON tch.union_local_id = unionlocal.union_local_id
                                                              AND unionlocal.is_deleted = 0
              UNION ALL
              SELECT     #tmpkeys.idinvoice AS idInvoice,
                         #tmpkeys.idtimecard_header,
                         COALESCE(tch.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                         unionlocal.union_id AS union_ids,
                         tcg.other_pay_date AS min_work_date,
                         tcg.other_pay_date AS max_work_date,
                         CASE
                           WHEN (NOT(emp_type.employee_type = 'CORP'))
                                AND isnull(tcg.is_taxable, 1) = 1
                                AND NOT(isnull(pay_type.is_holiday, 0) = 1
                                         OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS taxable_gross,
                         CASE
                           WHEN isnull(tcg.is_taxable, 1) = 0
                                AND NOT(isnull(pay_type.is_holiday, 0) = 1
                                         OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS nontaxable_gross,
                         CASE
                           WHEN emp_type.employee_type = 'CORP'
                                AND isnull(tcg.is_taxable, 1) = 1
                                AND NOT(isnull(pay_type.is_holiday, 0) = 1
                                         OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS corp_gross,
                         CASE
                           WHEN isnull(pay_type.is_holiday, 0) = 1
                                 OR isnull(pay_type.is_vacation, 0) = 1 THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS vac_gross,
                         CASE
                           WHEN NOT(isnull(pay_type.is_holiday, 0) = 1
                                     OR isnull(pay_type.is_vacation, 0) = 1) THEN
                             isnull(tcg.other_pay_total_gross, 0)
                           ELSE
                             0
                         END AS total_gross
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmpkeys.idtimecard_header
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = tch.eor_employee_id
                                                            AND eor_emp.is_deleted = 0
              INNER JOIN Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = eor_emp.employee_type_id
                                                              AND emp_type.is_deleted = 0
              INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                     AND #tmpkeys.idclient_prod_job_num = isnull(tch.client_prod_job_num_id, 0)
                                                     AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type pay_type ON tcg.pay_type_id = pay_type.pay_type_id
                                                         AND pay_type.is_deleted = 0
              LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON tch.union_local_id = unionlocal.union_local_id
                                                              AND unionlocal.is_deleted = 0) AS a

      SELECT idinvoice,
             idtimecard_header,
             idclient_prod_job_num,
             STUFF((SELECT DISTINCT
                           concat(',', tcg2.union_ids)
                    FROM   #tmp_gross_details tcg2
                    WHERE  tcg.idtimecard_header = tcg2.idtimecard_header
                           AND tcg2.idclient_prod_job_num = tcg.idclient_prod_job_num
                    ORDER  BY
                     concat(',', tcg2.union_ids)
                    FOR Xml Path( '' )), 1, 1, '') AS union_ids,
             MIN(min_work_date) AS min_work_date,
             MAX(max_work_date) AS max_work_date,
             SUM(taxable_gross) AS taxable_gross,
             SUM(nontaxable_gross) AS nontaxable_gross,
             SUM(corp_gross) AS corp_gross,
             SUM(vac_gross) AS vac_gross,
             SUM(total_gross) AS total_gross
      INTO   #tmpgross
      FROM   #tmp_gross_details AS tcg
      GROUP  BY
        idinvoice,
        idtimecard_header,
        idclient_prod_job_num

      --  ----------------------------
      --  fringes billed
      --  ----------------------------
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                 STUFF((SELECT DISTINCT
                               concat(',', billing1.work_state)
                        FROM   Capspay.Vw_Timecard_Billing billing1
                        WHERE  #tmpkeys.idtimecard_header = billing1.timecard_header_id
                               AND #tmpkeys.idclient_prod_job_num = isnull(billing1.client_prod_job_num_id, 0)
                               AND billing1.is_deleted = 0
                        ORDER  BY
                         concat(',', billing1.work_state)
                        FOR Xml Path( '' )), 1, 1, '') AS billing_states,
                 SUM(CASE
                       WHEN billing.line_type = 'T'
                            AND isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%ER_FICA%' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS tax_FICA,
                 SUM(CASE
                       WHEN billing.line_type = 'T'
                            AND isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%ER_MEDI%' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS tax_MEDI,
                 SUM(CASE
                       WHEN billing.line_type = 'T'
                            AND isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%ER_FUTA%' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS tax_FUI,
                 SUM(CASE
                       WHEN billing.line_type = 'T'
                            AND isnull(CONVERT(VARCHAR, taxType.tax_type), '') LIKE '%ER_SUTA%' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS tax_SUI,
                 SUM(CASE
                       WHEN billing.line_type = 'T'
                            AND isnull(CONVERT(VARCHAR, taxType.tax_type), '') NOT LIKE '%ER_FICA%'
                            AND isnull(CONVERT(VARCHAR, taxType.tax_type), '') NOT LIKE '%ER_MEDI%'
                            AND isnull(CONVERT(VARCHAR, taxType.tax_type), '') NOT LIKE '%ER_FUTA%'
                            AND isnull(CONVERT(VARCHAR, taxType.tax_type), '') NOT LIKE '%ER_SUTA%' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS tax_other,
                 SUM(CASE
                       WHEN billing.line_type = 'W' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS fee_wcomp,
                 SUM(CASE
                       WHEN billing.line_type = '?' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS fee_phw,
                 SUM(CASE
                       WHEN billing.line_type = '?' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS fee_vac,
                 SUM(CASE
                       WHEN(billing.line_type = 'F'
                            AND OHType.overhead_type != 'HAND')
                            OR NOT(billing.line_type IN('T', 'W', 'F', 'R')) THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS fee_other,
                 SUM(CASE
                       WHEN(billing.line_type = 'F'
                            AND OHType.overhead_type = 'HAND')
                            OR billing.line_type = 'R' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS fee_handling
      INTO       #tmpbilling
      FROM       (SELECT DISTINCT
                         idtimecard_header,
                         idclient_prod_job_num
                  FROM   #tmpkeys) AS #tmpkeys
      INNER JOIN Capspay.Vw_Timecard_Billing billing ON #tmpkeys.idtimecard_header = billing.timecard_header_id
                                                        AND #tmpkeys.idclient_prod_job_num = COALESCE(billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0)
                                                        AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
      LEFT JOIN  Capspay.Cc_Overhead_Type OHType ON feeType.overhead_type_id = OHType.overhead_type_id
      LEFT JOIN  Capspay.Pr_Tax_Type taxType ON billing.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 1
      GROUP      BY
        #tmpkeys.idtimecard_header,
        #tmpkeys.idclient_prod_job_num,
        COALESCE(billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0);

      --  
      --  union fringes (hol/vac and ph&w)
      --  
      INSERT INTO #tmpbilling
                  (idtimecard_header,
                   idclient_prod_job_num,
                   fee_phw,
                   fee_vac)
      SELECT     #tmpkeys.idtimecard_header,
                 COALESCE(billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
                 SUM(CASE
                       WHEN(frType.is_vacation = 0
                            AND frType.is_holiday = 0) THEN
                         isnull(billing.fringe_amount, 0)
                       ELSE
                         0
                     END) AS fee_phw,
                 0
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Day tcDay ON #tmpkeys.idtimecard_header = tcDay.timecard_header_id
                                                  AND tcDay.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON tcDay.timecard_day_id = billing.timecard_day_id
                                              AND tcDay.timecard_header_id = billing.timecard_header_id
                                              AND #tmpkeys.idclient_prod_job_num = COALESCE(billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0)
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      GROUP      BY
        #tmpkeys.idtimecard_header,
        COALESCE(billing.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0);

      -- 
      --  Batch Fees (rolled up to invoice)
      -- 
      SELECT     CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     inv.invoice_num
                   WHEN @P_Aggregate_By = 'Job' THEN
                     MAX(cliProd.prod_job_num)
                   ELSE
                     inv.invoice_num
                 END AS aggregate_by,
                 batch.invoice_id AS idInvoice,
                 ISNULL(MAX(cliProd.client_prod_job_num_id),0) AS idclient_prod_job_num,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     inv.invoice_num
                   ELSE
                     ''
                 END AS a_invoice_num,
                 STUFF((SELECT     DISTINCT
                                   concat(',', cli1.client_name)
                        FROM       Capspay.Pa_Batch batch1
                        INNER JOIN Capspay.Cl_Project project1 ON project1.project_id = batch1.project_id
                                                                  AND project1.is_deleted = 0
                        INNER JOIN Capspay.Cl_Client cli1 ON cli1.client_id = project1.client_id
                                                             AND cli1.is_deleted = 0
                        WHERE      batch1.invoice_id = batch.invoice_id
                                   AND batch1.is_deleted = 0
                        ORDER      BY
                         concat(',', cli1.client_name)
                        FOR Xml Path( '' )), 1, 1, '') AS Client_Name,
					   ''     AS  Proj_Name,
                 STUFF((SELECT     DISTINCT
                                   concat(',', project1.job_number)
                        FROM       Capspay.Pa_Batch batch1
                        INNER JOIN Capspay.Cl_Project project1 ON project1.project_id = batch1.project_id
                                                                  AND project1.is_deleted = 0
                        WHERE      batch1.invoice_id = batch.invoice_id
                                   AND batch1.is_deleted = 0
                        ORDER      BY
                         concat(',', project1.job_number)
                        FOR Xml Path( '' )), 1, 1, '') AS job_number,
                 STUFF((SELECT     DISTINCT
                                   concat(',', pb1.batch_id)
                        FROM       #tmpkeysbatch tkbatch
                        INNER JOIN Capspay.Pa_Batch pb1 ON tkbatch.idbatch = pb1.batch_id
                                                           AND pb1.is_deleted = 0
                        WHERE      batch.invoice_id = pb1.invoice_id
                        ORDER      BY
                         concat(',', pb1.batch_id)
                        FOR Xml Path( '' )), 1, 1, '') AS batches,
                 MAX(feeType.fee_type) AS fee_type,
                 MAX(feeType.description) AS fee_description,
                 SUM(isnull(billing.amount, 0)) AS fee_amount
      INTO #tmpbatch
      FROM       #tmpkeysbatch
      INNER JOIN Capspay.Pa_Batch batch ON #tmpkeysbatch.idbatch = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      LEFT JOIN  Capspay.Pa_Batch_Billing billing ON batch.batch_id = billing.batch_id
                                                     AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        inv.invoice_num,
        inv.invoice_id;

      UPDATE #tmpbatch
      SET    a_invoice_num = ''
      WHERE  a_invoice_num = 0

      --  Invoice work dates
      SELECT idinvoice,
             MIN(min_work_date) AS inv_min_work_date,
             MAX(max_work_date) AS inv_max_work_date
      INTO   #tmpinvoice
      FROM   #tmpgross
      GROUP  BY
        idinvoice;

			DECLARE @projects_count INT;
	SELECT @projects_count=COUNT(DISTINCT batch.Project_Id)
      FROM       #tmpkeys
      INNER JOIN Capspay.Pa_Batch batch ON #tmpkeys.idbatch = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
	  WHERE @Show_Proj_Name=0

	  DROP TABLE IF EXISTS #projnames
		SELECT DISTINCT
			   CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     inv.invoice_num
                   WHEN @P_Aggregate_By = 'Job' THEN
                     cliProd.prod_job_num
                   ELSE
                     inv.invoice_num
                 END AS aggregate_by_value,
			 i.idclient,
			   STUFF(
			   (
				   SELECT DISTINCT
						  CONCAT(',', proj.Proj_Name)
				   FROM #tmpkeys t
					   JOIN CapsPay.Pa_Batch pb
						   ON t.idbatch = pb.Batch_Id
					   JOIN CapsPay.Cl_Project proj
						   ON proj.Project_Id = pb.Project_Id
				   WHERE t.idclient = i.idclient
				   FOR XML PATH('')
			   ),
			   1,
			   1,
			   ''
					) AS Proj_Name
		INTO #projnames
		FROM #tmpkeys i
			JOIN CapsPay.Pr_Invoice inv
				ON i.idinvoice = inv.Invoice_Id
			LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
				ON i.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
			JOIN CapsPay.Pa_Batch b
				ON i.idbatch = b.Batch_Id
			JOIN CapsPay.Cl_Project p
				ON p.Project_Id = b.Project_Id
		WHERE (
				  @projects_count = 1
				  OR @Show_Proj_Name = 1
			  );
      --  -----------------------
      --  detail resultset
      --  -----------------------
      SELECT     CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     inv.invoice_num
                   WHEN @P_Aggregate_By = 'Job' THEN
					   cliProd.Prod_Job_Num 
                     --#tmpbatch.job_number
                   ELSE
                     ''
                 END AS aggregate_by,
                 'a' AS sequence,-- emp-related rows 
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     inv.invoice_num
                   ELSE
                     ''
                 END AS a_invoice_num,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     inv_grp.invoice_group_id
                   ELSE
                     ''
                 END AS a_invoice_group,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     isnull(CONVERT(VARCHAR(200), #tmpbatch.batches), '')
                   ELSE
                     ''
                 END AS a_batches,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     inv_grp.pay_date
                   ELSE
                     ''
                 END AS a_invoice_date,
                 CASE
                   WHEN(@P_Aggregate_By = 'Invoice'
                         OR @P_Aggregate_By = 'Job') THEN
                     #tmpbatch.job_number
                   ELSE
                     ''
                 END AS a_job_number,
                 CASE
                   WHEN(@P_Aggregate_By = 'Invoice'
                         OR @P_Aggregate_By = 'Job') THEN
                     cli.client_name
                   ELSE
                     ''
                 END AS a_client_name,
                 projnames.Proj_Name  AS a_project_name,
                 cliProd.prod_job_num AS a_prod_job_num,
                 cliProd.description AS a_prod_description,
                 MIN(inv_min_work_date) AS inv_min_work_date,
                 MAX(inv_max_work_date) AS inv_max_work_date,
                 #tmpkeys.ideor_employee,
                 #tmpkeys.ssn,
                 concat('xxx-xx-', SUBSTRING(#tmpkeys.ssn, 6, 4)) AS SSN_masked,
                 #tmpkeys.payee AS payee,
                 loan_out.corp_name AS corp_name,
                 loan_out.fed_id AS corp_number,
                 CASE
                   WHEN(@P_Aggregate_By = 'Invoice'
                         OR @P_Aggregate_By = 'Job') THEN
                     MAX(pcGross.union_ids)
                   ELSE
                     ''
                 END AS union_id,
                 MIN(pcGross.min_work_date) AS min_work_date,
                 MAX(pcGross.max_work_date) AS max_work_date,
                 SUM(isnull(pcGross.taxable_gross, 0)) AS taxable_gross,
                 SUM(isnull(pcGross.nontaxable_gross, 0)) AS nontaxable_gross,
                 SUM(isnull(pcGross.corp_gross, 0)) AS corp_gross,
                 SUM(isnull(pcGross.total_gross, 0)) AS total_gross,
                 SUM(isnull(billing.tax_fica, 0)) AS tax_FICA,
                 SUM(isnull(billing.tax_medi, 0)) AS tax_MEDI,
                 SUM(isnull(billing.tax_fui, 0)) AS tax_FUI,
                 SUM(isnull(billing.tax_sui, 0)) AS tax_SUI,
                 SUM(isnull(billing.fee_wcomp, 0)) AS fee_wcomp,
                 SUM(isnull(billing.fee_phw, 0)) AS fee_phw,
                 SUM(isnull(pcGross.vac_gross, 0)) AS fee_vac,
                 SUM(isnull(billing.fee_other, 0)) AS fee_other,
                 SUM(isnull(billing.fee_handling, 0)) AS fee_handling,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     MAX(inv.invoice_num)
                   WHEN @P_Aggregate_By = 'Job' THEN
                     MAX(cliProd.prod_job_num)
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     #tmpkeys.ssn
                   ELSE
                     MAX(inv.invoice_num)
                 END AS order_by_1,
                 #tmpkeys.payee AS order_by_2
      INTO       #frrecap
      FROM       #tmpkeys
      INNER JOIN Capspay.Pa_Batch batch ON #tmpkeys.idbatch = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON #tmpkeys.idclient_prod_job_num = cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0
      LEFT JOIN  (SELECT billing.idtimecard_header,
                         billing.idclient_prod_job_num,
                         SUM(isnull(billing.tax_fica, 0)) AS tax_FICA,
                         SUM(isnull(billing.tax_medi, 0)) AS tax_MEDI,
                         SUM(isnull(billing.tax_fui, 0)) AS tax_FUI,
                         SUM(isnull(billing.tax_sui, 0)) AS tax_SUI,
                         SUM(isnull(billing.fee_wcomp, 0)) AS fee_wcomp,
                         SUM(isnull(billing.fee_phw, 0)) AS fee_phw,
                         SUM(isnull(billing.fee_other, 0))
                         + SUM(isnull(billing.tax_other, 0)) AS fee_other,
                         SUM(isnull(billing.fee_handling, 0)) AS fee_handling
                  FROM   #tmpbilling billing
                  GROUP  BY
                   billing.idtimecard_header,
                   billing.idclient_prod_job_num) billing ON #tmpkeys.idtimecard_header = billing.idtimecard_header
                                                             AND #tmpkeys.idclient_prod_job_num = billing.idclient_prod_job_num
      LEFT JOIN  (SELECT pcGross.idtimecard_header,
                         pcGross.idclient_prod_job_num,
                         pcGross.union_ids AS union_ids,
                         MIN(pcGross.min_work_date) AS min_work_date,
                         MAX(pcGross.max_work_date) AS max_work_date,
                         SUM(isnull(pcGross.taxable_gross, 0)) AS taxable_gross,
                         SUM(isnull(pcGross.nontaxable_gross, 0)) AS nontaxable_gross,
                         SUM(isnull(pcGross.corp_gross, 0)) AS corp_gross,
                         SUM(isnull(pcGross.vac_gross, 0)) AS vac_gross,
                         SUM(isnull(pcGross.total_gross, 0)) AS total_gross
                  FROM   #tmpgross pcGross
                  GROUP  BY
                   pcGross.idtimecard_header,
                   pcGross.idclient_prod_job_num,
                   pcGross.union_ids) pcGross ON #tmpkeys.idtimecard_header = pcGross.idtimecard_header
                                                 AND #tmpkeys.idclient_prod_job_num = pcGross.idclient_prod_job_num
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON #tmpkeys.ideor_loan_out_corp = loan_out.eor_loan_out_corp_id
                                                          AND loan_out.is_deleted = 0
      INNER JOIN #tmpinvoice ON inv.invoice_id = #tmpinvoice.idinvoice
      LEFT JOIN  #tmpbatch ON inv.invoice_id = #tmpbatch.idinvoice
       AND #tmpkeys.idclient_prod_job_num = #tmpbatch.idclient_prod_job_num
	   LEFT JOIN #projnames projnames ON projnames.idclient=cli.Client_Id AND #tmpbatch.aggregate_by=projnames.aggregate_by_value
      GROUP      BY
        cliProd.prod_job_num,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            inv.invoice_num
          WHEN @P_Aggregate_By = 'Job' THEN
		  cliProd.Prod_Job_Num 
            --#tmpbatch.job_number
          ELSE
            ''
        END,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            inv.invoice_num
          ELSE
            ''
        END,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            inv_grp.invoice_group_id
          ELSE
            ''
        END,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            isnull(CONVERT(VARCHAR(200), #tmpbatch.batches), '')
          ELSE
            ''
        END,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            inv_grp.pay_date
          ELSE
            ''
        END,
        CASE
          WHEN(@P_Aggregate_By = 'Invoice'
                OR @P_Aggregate_By = 'Job') THEN
            #tmpbatch.job_number
          ELSE
            ''
        END,
        CASE
          WHEN(@P_Aggregate_By = 'Invoice'
                OR @P_Aggregate_By = 'Job') THEN
            cli.client_name
          ELSE
            ''
        END,
        projnames.Proj_Name ,
        cliProd.description,
        #tmpkeys.ideor_employee,
        #tmpkeys.ssn,
        #tmpkeys.payee,
        loan_out.corp_name,
        loan_out.fed_id
      ORDER      BY
        a_client_name,
        a_project_name,
        order_by_1,
        order_by_2,
        #tmpkeys.ssn;
      --  ------------------
      --  output table
      --  ------------------
      CREATE TABLE #treport
        (
           caggregate     VARCHAR(200) NULL,
           sequence       VARCHAR(1),
           cjobno         VARCHAR(1000) NULL,
           cinvtrans      VARCHAR(200) NULL,
           ccompany       VARCHAR(500) NULL,
           cjobname       VARCHAR(8000) NULL,
           cpono          VARCHAR(20) NULL,
           cinvno         VARCHAR(20) NULL,
		   cidinvoicegroup VARCHAR(20) NULL,
           dinvoice       DATETIME NULL,
           dinvworkstart  DATETIME NULL,
           dinvworkend    DATETIME NULL,
           cempname       VARCHAR(150) NULL,
           cssn           VARCHAR(20) NULL,
           cdescript      VARCHAR(150) NULL,
           cfedid         VARCHAR(20),
           cempyco        VARCHAR(150),
           cunionno       VARCHAR(20),
           ccustprdno     VARCHAR(50),
           cprddesc       VARCHAR(150),
           dworkstart     DATETIME NULL,
           dworkend       DATETIME NULL,
           cp001lab       VARCHAR(20),
           cp005lab       VARCHAR(20),
           cp010lab       VARCHAR(20),
           cf001lab       VARCHAR(20),
           cf005lab       VARCHAR(20),
           cf010lab       VARCHAR(20),
           cf015lab       VARCHAR(20),
           cf020lab       VARCHAR(20),
           cf030lab       VARCHAR(20),
           cf035lab       VARCHAR(20),
           cf045lab       VARCHAR(20),
           cf060lab       VARCHAR(20),
           np001paid      DECIMAL(18, 2),
           np005paid      DECIMAL(18, 2),
           np010paid      DECIMAL(18, 2),
           nf001amt       DECIMAL(18, 2),
           nf005amt       DECIMAL(18, 2),
           nf010amt       DECIMAL(18, 2),
           nf015amt       DECIMAL(18, 2),
           nf020amt       DECIMAL(18, 2),
           nf030amt       DECIMAL(18, 2),
           nf035amt       DECIMAL(18, 2),
           nf035paid      DECIMAL(18, 2),
           nf045amt       DECIMAL(18, 2),
           nf060amt       DECIMAL(18, 2),
           -- additional columns for AM variables
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        );

      INSERT INTO #treport
                  (caggregate,
                   sequence,
                   cjobno,
                   cinvtrans,
                   ccompany,
                   cjobname,
                   cpono,
                   cinvno,
				   cidinvoicegroup,
                   dinvoice,
                   dinvworkstart,
                   dinvworkend,
                   cempname,
                   cssn,
                   cdescript,
                   cfedid,
                   cempyco,
                   cunionno,
                   ccustprdno,
                   cprddesc,
                   dworkstart,
                   dworkend,
                   cp001lab,
                   cp005lab,
                   cp010lab,
                   cf001lab,
                   cf005lab,
                   cf010lab,
                   cf015lab,
                   cf020lab,
                   cf030lab,
                   cf035lab,
                   cf045lab,
                   cf060lab,
                   np001paid,
                   np005paid,
                   np010paid,
                   nf001amt,
                   nf005amt,
                   nf010amt,
                   nf015amt,
                   nf020amt,
                   nf030amt,
                   nf035amt,
                   nf035paid,
                   nf045amt,
                   nf060amt,
                   -- additional columns for AM variables
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT aggregate_by,
             sequence,
             a_job_number AS cjobno,
             a_batches,
             a_client_name,
             a_project_name,
             a_prod_job_num AS cpono,
             a_invoice_num,
			 a_invoice_group,
             a_invoice_date,
             inv_min_work_date,
             inv_max_work_date,
             payee AS employee_name,
             ssn_masked AS cssn,
             '' AS cdescript,
             corp_number,
             corp_name,
             union_id,
             a_prod_job_num AS ccustprdno,
             a_prod_description,
             min_work_date,
             max_work_date,
             'Taxable Wages',
             'Non-Taxable Wages',
             'Corporate Wages',
             'FICA',
             'MED',
             'FUI',
             'SUI',
             'W/C',
             'PH&W',
             'Vac/Hol',
             'Other',
             'Hand Fee',
             taxable_gross,
             nontaxable_gross,
             corp_gross,
             tax_fica,
             tax_medi,
             tax_fui,
             tax_sui,
             fee_wcomp,
             fee_phw,
             --0 AS nF035amt,-- can't find any values in AM for Hol/Vac fees
             fee_vac,
             0,
             fee_other,
             fee_handling,
             @V_User_Name AS AM_cReportUser,
             @V_Eor AS AM_cCompany,
             @V_Report_Title AS AM_cTitle,
             CASE
               WHEN @P_Print_Params = 1 THEN
                 @V_Param_Str
               ELSE
                 ''
             END
      FROM   #frrecap
      ORDER  BY
        ccustprdno;

      --  add batch fees (as dummy emp)
      INSERT INTO #treport
                  (ccompany,
                   cjobname,
                   caggregate,
                   cinvno,
                   ccustprdno,
                   cprddesc,
                   sequence,
                   cempname,
                   cssn,
                   nf060amt,
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT    client_name,
                ISNULL(proj_name,'') AS proj_name,
				        CASE
          WHEN @P_Aggregate_By = 'Job'
                THEN
            0
          ELSE
            aggregate_by
        END,
                a_invoice_num,
                MAX(cliProd.prod_job_num) AS a_prod_job_num,
                MAX(cliProd.description) AS a_prod_description,
                'b' AS sequence,
                fee_description,
                fee_type,
                SUM((isnull(fee_amount, 0))),
                @V_User_Name AS AM_cReportUser,
                @V_Eor AS AM_cCompany,
                @V_Report_Title AS AM_cTitle,
                CASE
                  WHEN @P_Print_Params = 1 THEN
                    @V_Param_Str
                  ELSE
                    ''
                END
      FROM      #tmpbatch
      LEFT JOIN Capspay.Cl_Client_Prod_Job_Num cliProd ON #tmpbatch.idclient_prod_job_num = cliProd.client_prod_job_num_id
                                                          AND cliProd.is_deleted = 0
      GROUP     BY
        client_name,
        proj_name,
        aggregate_by,
        a_invoice_num,
        fee_description,
        fee_type
      HAVING
        SUM((isnull(fee_amount, 0))) > 0
      ORDER     BY
        a_prod_job_num;

      UPDATE #treport
      SET    caggregate = ''
      WHERE  caggregate = 0

      UPDATE #treport
      SET    cinvno = ''
      WHERE  cinvno = 0

	  DECLARE @V_Is_Finalize BIT=0;
		 SELECT
				@V_Is_Finalize=ISNULL(ig.Is_Finalized,0) 
		 FROM CapsPay.Pr_Invoice_Group ig
		 WHERE ig.Invoice_Group_Id=@P_Invoice_Group_From
		 AND @P_Is_Gtn=1
		 AND ig.Is_Deleted=0;

	  IF(@V_Is_Finalize=0 AND @P_Is_Gtn = 1)
	  Begin
	  BEGIN TRY
      BEGIN TRANSACTION IGT_fringe_recap_aeg;
	  INSERT INTO CapsPay.Invoice_Group_Totals
	  (
	      Invoice_Group_Id,
	      Report_Id,
	      SP_Name,
	      Invoice_Total,
	      Is_Deleted,
	      Created_On,
	      Created_By,
		  Sub_Report_Id
	  )
	  SELECT 
	  #treport.cidinvoicegroup AS Invoice_Group_Id,
	  764 AS Report_Id,
	  'CapsPay.rp_fringe_recap_aeg' AS SP_Name,
	  (ISNULL(#treport.np001paid,0)+ISNULL(#treport.np005paid,0)+ISNULL(#treport.np010paid,0)+ISNULL(#treport.nf001amt,0)+ISNULL(#treport.nf005amt,0)+ISNULL(#treport.nf010amt,0)+ISNULL(#treport.nf015amt,0)+ISNULL(#treport.nf020amt,0)+ISNULL(#treport.nf030amt,0)+ISNULL(#treport.nf035amt,0)+ISNULL(#treport.nf045amt,0)+ISNULL(#treport.nf060amt,0)) AS Invoice_Total,
	  0 AS Is_Deleted,
	  GETDATE() AS Created_On,
	  @P_User_Id AS Created_By,
	  NULL AS Sub_Report_Id
	  FROM #treport
	  COMMIT TRANSACTION IGT_fringe_recap_aeg;
         END TRY
         BEGIN CATCH
             ROLLBACK TRANSACTION IGT_fringe_recap_aeg;
             THROW;
         END CATCH;
		 END;

      --  --------------------------
      --  final, sorted resultset
      --  --------------------------
      SELECT *,
             @P_Aggregate_By AS aggregate_by
      FROM   #treport
      ORDER  BY
        ccustprdno,
        cprddesc,
        cjobname,
        caggregate,
        cinvno,
        sequence,
        cempname,
        cssn;
		
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpKeysBatch') IS NOT NULL
        DROP TABLE #tmpkeysbatch;

      IF OBJECT_ID('tempdb..#tmpBilling') IS NOT NULL
        DROP TABLE #tmpbilling;

      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross;

      IF OBJECT_ID('tempdb..#tmpBatch') IS NOT NULL
        DROP TABLE #tmpbatch;

      IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice;

      IF OBJECT_ID('tempdb..#frRecap') IS NOT NULL
        DROP TABLE #frrecap;

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport;
  END; 
GO