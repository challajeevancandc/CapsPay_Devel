SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_fringe_recap]  @P_Office_Id             VARCHAR(50),
                                            @P_Client_Id              VARCHAR(MAX),
                                            @P_Project_Id             VARCHAR(MAX),
                                            @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
                                            @P_Invoice_Group_Id_From  VARCHAR(50),
                                            @P_Invoice_Group_Id_To    VARCHAR(50),
                                            @P_Invoice_Num_From       VARCHAR(50),
                                            @P_Invoice_Num_To         VARCHAR(50),
                                            @P_Batch_From             VARCHAR(20),
                                            @P_Batch_To               VARCHAR(20),
                                            @P_Invoice_Date_From      VARCHAR(30),
                                            @P_Invoice_Date_To        VARCHAR(30),
                                            @P_Work_Date_From         VARCHAR(30),
                                            @P_Work_Date_To           VARCHAR(30),
                                            @P_Ssn_From               VARCHAR(50),
                                            @P_Ssn_To                 VARCHAR(50),
                                            @P_Work_State             VARCHAR(50),
                                            @P_Res_State              VARCHAR(50),
                                            @P_Aggregate_By           VARCHAR(50),
                                            @P_Eor                    BIGINT,
                                            @P_User_Id                BIGINT,
											@P_Report_id              INT ,--1 for Fringe Recap Report (Fringe Totals by Employee)
																		  --0 for Fringe Recap Report			
											@P_Is_Gtn				BIT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      SET NOCOUNT ON;

      --DECLARE @P_Office_Id VARCHAR(8000) --VARBINARY(8000)
      DECLARE @Username VARCHAR(8000) --VARBINARY(8000)
      DECLARE @Eor VARCHAR(8000) --VARBINARY(8000)
      DECLARE @Logo_Path VARCHAR(8000) --VARBINARY(8000)
      DECLARE @Sql NVARCHAR(MAX);
      DECLARE @V_Param_String VARCHAR(MAX);

	  DECLARE @Show_Proj_Name BIT = IIF((@P_Batch_From IS NOT NULL 
									  OR @P_Invoice_Num_From IS NOT NULL 
									  OR @P_Invoice_Group_Id_From IS NOT NULL
									  OR @P_Project_Id IS NOT NULL), 1,0)

      IF ISNULL(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from dev IDE, not Application
        BEGIN
            SET @P_Office_Id = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Client_Prod_Job_Num_Id = NULL
            SET @P_Invoice_Group_Id_From = NULL
            SET @P_Invoice_Group_Id_To = NULL
            SET @P_Invoice_Num_From = NULL
            SET @P_Invoice_Num_To = NULL
            SET @P_Batch_From = 80515
            SET @P_Batch_To = 80515
            SET @P_Ssn_From = NULL
            SET @P_Ssn_To = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Aggregate_By= 'Invoice'
            SET @P_Eor = '1'
            SET @P_User_Id = 1799
        END


	   --Handling empty string and zeoroes
        IF @P_Office_Id = ''
            SET @P_Office_Id = NULL;
        IF @P_Client_Id = ''
            SET @P_Client_Id = NULL;
        IF @P_Project_Id = ''
            SET @P_Project_Id = NULL;
        IF @P_Client_Prod_Job_Num_Id = ''
            SET @P_Client_Prod_Job_Num_Id = NULL;
        IF @P_Invoice_Group_Id_From = ''
            SET @P_Invoice_Group_Id_From = NULL;
        IF @P_Invoice_Group_Id_To = ''
            SET @P_Invoice_Group_Id_To = NULL;
        IF @P_Invoice_Num_From = ''
            SET @P_Invoice_Num_From = NULL;
        IF @P_Invoice_Num_To = ''
            SET @P_Invoice_Num_To = NULL;
        IF @P_Batch_From = ''
            SET @P_Batch_From = NULL;
        IF @P_Batch_To = ''
            SET @P_Batch_To = NULL;
        IF @P_Invoice_Date_From = ''
            SET @P_Invoice_Date_From = NULL;
        IF @P_Invoice_Date_To = ''
            SET @P_Invoice_Date_To = NULL;
        IF @P_Work_Date_From = ''
            SET @P_Work_Date_From = NULL;
        IF @P_Work_Date_To = ''
            SET @P_Work_Date_To = NULL;
        IF @P_Ssn_From = ''
            SET @P_Ssn_From = NULL;
        IF @P_Ssn_To = ''
            SET @P_Ssn_To = NULL;
        IF @P_Work_State = ''
            SET @P_Work_State = NULL;
        IF @P_Res_State = ''
            SET @P_Res_State = NULL;
        IF @P_Aggregate_By = ''
            SET @P_Aggregate_By = NULL;
        IF @P_Eor = ''
            SET @P_Eor = NULL;
        IF @P_User_Id = ''
            SET @P_User_Id = NULL;

	   --Handling empty to parameter
	   IF @P_Invoice_Group_Id_To IS NULL SET @P_Invoice_Group_Id_To=@P_Invoice_Group_Id_From
	   IF @P_Invoice_Num_To IS NULL SET @P_Invoice_Num_To=@P_Invoice_Num_From
	   IF @P_Batch_To IS NULL SET @P_Batch_To=@P_Batch_From
	   IF @P_Ssn_To IS NULL SET @P_Ssn_To=@P_Ssn_From

      --  ---------------------------
      --  check parameters
      --  ---------------------------
      IF ISNULL((@P_Aggregate_By), '') = ''
        SET @P_Aggregate_By= 'Invoice'

      IF ISNULL((@P_Client_Prod_Job_Num_Id), '') != ''
        SET @P_Aggregate_By= 'CPJN'

      --
      --  Variables 
      ----
      --SET @P_Office_Id =(SELECT office_id
      --                FROM   Capspay.Ax_Office
      --                WHERE  process_center_name = @P_Office_Id
      --                       AND is_deleted = 0)
      SET @Username =(SELECT CONCAT(ISNULL((usr.first_name), ''), ' ', ISNULL((usr.last_name), ''))
                      FROM   Capspay.Sys_Security_User usr
                      WHERE  usr.security_user_id = @P_User_Id)
      SET @Eor =(SELECT corp_name
                 FROM   Capspay.Aa_Eor
                 WHERE  eor_id = @P_Eor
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

	  IF OBJECT_ID('tempdb..#tmp_Work_States') IS NOT NULL
        DROP TABLE #tmp_work_states
	
	  DROP TABLE IF EXISTS #tmpkeys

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

		DROP TABLE IF EXISTS #tmpkeys_detail

	    CREATE TABLE #tmpkeys_detail
        (
           idclient              BIGINT,
           idinvoice             BIGINT,
           idbatch               BIGINT,
           idclient_prod_job_num BIGINT,
           idtimecard_header     BIGINT,
           idunionlocal          BIGINT,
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
           client_prod_job_num_id VARCHAR(15)
        )

      SET @Sql='INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
               + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql


	  --  WorkState can be comma-separated list
      --  Convert to temp table
      CREATE TABLE #tmp_work_states
        (
           paramvalue VARCHAR(50)
        )

      IF @P_Work_State IS NOT NULL
        BEGIN
            SET @Sql = 'INSERT INTO #tmp_Work_States Select '
                         + ''''
                         + REPLACE(@P_Work_State, ',', ''' UNION ALL SELECT ''')
                         + ''''

            EXECUTE (@Sql)
        END
      IF @P_Office_Id IS NOT NULL
	  BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String,  'Office: ',
                               (SELECT process_center_name
                                 FROM   Capspay.Ax_Office
                                 WHERE  office_id = @P_Office_Id),';    ')
								 END

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Client : ', (SELECT STUFF((SELECT DISTINCT
                                                                                             CONCAT(';', icl.am_customer_num)
                                                                                      FROM   Capspay.Cl_Client icl
                                                                                      JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                                      ORDER  BY
                                                                                       CONCAT(';', icl.am_customer_num)
                                                                                      FOR XML PATH ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Project : ',  REPLACE((SELECT DISTINCT
                                                                                STUFF((SELECT DISTINCT
                                                                                              CONCAT(';', icl.proj_name)
                                                                                       FROM   Capspay.Cl_Project icl
                                                                                       JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                                       ORDER  BY
                                                                                        CONCAT(';', icl.proj_name)
                                                                                       FOR XML PATH ('')), 1, 1, '') AS Proj_Name),'&amp;','&'), ';    ')
        END

      IF @P_Client_Prod_Job_Num_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Job : ', (SELECT DISTINCT
                                                                            STUFF((SELECT DISTINCT
                                                                                          CONCAT(';', icl.prod_job_num)
                                                                                   FROM   Capspay.Cl_Client_Prod_Job_Num icl
                                                                                   JOIN   #tmp_client_prod_job_num_id ON #tmp_Client_Prod_Job_Num_Id.client_prod_job_num_id = icl.prod_job_num
                                                                                   ORDER  BY
                                                                                    CONCAT(';', icl.prod_job_num)
                                                                                   FOR XML PATH ('')), 1, 1, '') AS Prod_Job_Num), ';    ')
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice Group : ', CONVERT(VARCHAR, @P_Invoice_Group_Id_From))

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR, @P_Invoice_Group_Id_To))
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice : ', CONVERT(VARCHAR, @P_Invoice_Num_From))

            IF @P_Invoice_Num_To IS NOT NULL
               AND @P_Invoice_Num_To != @P_Invoice_Num_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR, @P_Invoice_Num_To))
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Batch : ', CONVERT(VARCHAR, @P_Batch_From))

            IF @P_Batch_From IS NOT NULL
               AND @P_Batch_From != @P_Batch_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR, @P_Batch_From))
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'SSN : ', @P_Ssn_From)

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Ssn_To)
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice Date : ', FORMAT(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', FORMAT(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Work Date : ', FORMAT(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', FORMAT(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Aggregate By: ', @P_Aggregate_By, ';    ')
	 
	  IF @P_Work_State IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Work State : ', @P_Work_State, ';    ')

	   IF @P_Res_State IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Res State : ', @P_Res_State, ';    ')

      --
      -- Keys
      --
      INSERT #tmpkeys_detail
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
                         CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE ISNULL(cliProd.client_prod_job_num_id, 0)END  AS idclient_prod_job_num,
                         tcHed.timecard_header_id AS idtimecard_header,
                         tcHed.union_local_id AS idunionlocal,
                         --gross.schedule_occupation_id AS idScheduleOccupation,
                         MIN(IIF(tcAdjust.is_negative_adjustment = 1, NULL, gross.work_start_date)) AS min_work_date,
                         MAX(IIF(tcAdjust.is_negative_adjustment = 1, NULL, gross.work_end_date)) AS max_work_date,
                         tcHed.project_employee_id AS idproject_employee,
                         sheet.eor_employee_id AS ideor_employee,
                         sheet.ssn AS SSN,
                         CONCAT(ISNULL(CONCAT(sheet.last_name, ', '), ''), ISNULL(sheet.first_name, ''), ISNULL(CONCAT(' ', sheet.middle_initial), '')) AS payee,
                         sheet.eor_loan_out_corp_id AS ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.tc_timecard_gross gross ON tcHed.timecard_header_id = gross.timecard_header_id
                                                            AND gross.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcAdjust ON tcHed.timecard_header_id = tcAdjust.timecard_header_id
                                                                           AND tcAdjust.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON 
			  CASE WHEN @P_Aggregate_By!='CPJN' THEN  1 ELSE
			  
			  COALESCE(gross.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0)end =  CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE cliProd.client_prod_job_num_id END 
              LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp ON sheet.eor_employee_address_res_id = eor_emp.eor_employee_address_id
              WHERE      (inv_grp.eor_id = @P_Eor
                          AND (@P_Invoice_Group_Id_From IS NULL
                                OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                    AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                          AND (@P_Invoice_Num_From IS NULL
                                OR (inv.invoice_num >= @P_Invoice_Num_From
                                    AND inv.invoice_num <= @P_Invoice_Num_To))
                          AND (@P_Office_Id IS NULL
                                OR (batch.office_id = @P_Office_Id))
                          AND (@P_Client_Id IS NULL
                                OR (cli.client_id IN (SELECT *
                                                      FROM   #tmp_client_id)))
                          AND (@P_Project_Id IS NULL
                                OR (@P_Project_Id IS NULL
                                     OR (Proj.project_id IN (SELECT *
                                                             FROM   #tmp_project_id))))
                          AND (@P_Client_Prod_Job_Num_Id IS NULL
                                OR (cliProd.prod_job_num IN (SELECT *
                                                             FROM   #tmp_client_prod_job_num_id)))
                          AND (@P_Batch_From IS NULL
                                OR (batch.batch_id >= @P_Batch_From
                                    AND batch.batch_id <= @P_Batch_To))
                          AND (@P_Invoice_Date_From IS NULL
                                OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                    AND inv_grp.pay_date <= @P_Invoice_Date_To))
                          AND (@P_Work_Date_From IS NULL
                                OR (gross.work_start_date >= @P_Work_Date_From
                                    AND gross.work_start_date <= @P_Work_Date_To))
                          AND (@P_Ssn_From IS NULL
                                OR (sheet.ssn >= @P_Ssn_From
                                    AND sheet.ssn <= @P_Ssn_To))
                          AND (@P_Work_State IS NULL
                                OR (gross.work_state IN (SELECT * FROM #tmp_work_states)))
                          AND (@P_Res_State IS NULL
                                OR (eor_emp.state = @P_Res_State))
                          AND (inv_grp.is_sent_to_accounting = 1
                                OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                     AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                     OR (@P_Invoice_Num_From IS NOT NULL
                                         AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                                     OR (@P_Batch_From IS NOT NULL
                                         AND @P_Batch_From = @P_Batch_To)))
                          AND inv_grp.is_deleted = 0)
              GROUP      BY
                cli.client_id,
                inv.invoice_id,
                batch.batch_id,
                CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE ISNULL(cliProd.client_prod_job_num_id, 0)END ,
                tcHed.timecard_header_id,
                tcHed.union_local_id,
                --gross.schedule_occupation_id,
                tcHed.project_employee_id,
                sheet.eor_employee_id,
                sheet.ssn,
                CONCAT(ISNULL(CONCAT(sheet.last_name, ', '), ''), ISNULL(sheet.first_name, ''), ISNULL(CONCAT(' ', sheet.middle_initial), '')),
                sheet.eor_loan_out_corp_id
              UNION ALL
              --Expenses
              SELECT     cli.client_id AS idclient,
                         inv.invoice_id AS idInvoice,
                         batch.batch_id AS idbatch,
                         CASE WHEN @P_Aggregate_By!='CPJN' THEN  NULL ELSE ISNULL(cliProd.client_prod_job_num_id, 0) end AS idclient_prod_job_num  ,
                         tcHed.timecard_header_id AS idtimecard_header,
                         tcHed.union_local_id AS idunionlocal,
                         MIN(IIF(tcAdjust.is_negative_adjustment = 1, NULL, expense.expense_date)) AS min_work_date,
                         MAX(IIF(tcAdjust.is_negative_adjustment = 1, NULL, expense.expense_date)) AS max_work_date,
                         tcHed.project_employee_id AS idproject_employee,
                         sheet.eor_employee_id AS ideor_employee,
                         sheet.ssn AS SSN,
                         CONCAT(ISNULL(CONCAT(sheet.last_name, ', '), ''), ISNULL(sheet.first_name, ''), ISNULL(CONCAT(' ', sheet.middle_initial), '')) AS payee,
                         sheet.eor_loan_out_corp_id AS ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.tc_expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                       AND expense.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcAdjust ON tcHed.timecard_header_id = tcAdjust.timecard_header_id
                                                                           AND tcAdjust.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
		    LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp ON sheet.eor_employee_address_res_id = eor_emp.eor_employee_address_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE 
			COALESCE(expense.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) END =CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE 
                                                                   cliProd.client_prod_job_num_id end
              WHERE      (inv_grp.eor_id = @P_Eor
                          AND (@P_Invoice_Group_Id_From IS NULL
                                OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                    AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                          AND (@P_Invoice_Num_From IS NULL
                                OR (inv.invoice_num >= @P_Invoice_Num_From
                                    AND inv.invoice_num <= @P_Invoice_Num_To))
                          AND (@P_Office_Id IS NULL
                                OR (batch.office_id = @P_Office_Id))
                          AND (@P_Client_Id IS NULL
                                OR (Cli.client_id IN (SELECT *
                                                      FROM   #tmp_client_id)))
                          AND (@P_Project_Id IS NULL
                                OR (Proj.project_id IN (SELECT *
                                                        FROM   #tmp_project_id)))
                          AND (@P_Client_Prod_Job_Num_Id IS NULL
                                OR (cliProd.prod_job_num IN (SELECT *
                                                             FROM   #tmp_client_prod_job_num_id)))
                          AND (@P_Batch_From IS NULL
                                OR (batch.batch_id >= @P_Batch_From
                                    AND batch.batch_id <= @P_Batch_To))
                          AND (@P_Invoice_Date_From IS NULL
                                OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                    AND inv_grp.pay_date <= @P_Invoice_Date_To))
                          AND (@P_Work_Date_From IS NULL
                                OR (expense.expense_date >= @P_Work_Date_From
                                    AND expense.expense_date <= @P_Work_Date_To))
                          AND (@P_Ssn_From IS NULL
                                OR (sheet.ssn >= @P_Ssn_From
                                    AND sheet.ssn <= @P_Ssn_To))
                          AND (@P_Work_State IS NULL
                                OR (expense.work_state IN (SELECT * FROM #tmp_work_states)))
                          AND (@P_Res_State IS NULL
                                OR (eor_emp.state = @P_Res_State))
                          AND (inv_grp.is_sent_to_accounting = 1
                                OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                     AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                     OR (@P_Invoice_Num_From IS NOT NULL
                                         AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                                     OR (@P_Batch_From IS NOT NULL
                                         AND @P_Batch_From = @P_Batch_To)))
                          AND inv_grp.is_deleted = 0)
              GROUP      BY
                cli.client_id,
                inv.invoice_id,
                batch.batch_id,
                CASE WHEN @P_Aggregate_By!='CPJN' THEN  NULL ELSE ISNULL(cliProd.client_prod_job_num_id, 0) end ,
                tcHed.timecard_header_id,
                tcHed.union_local_id,
                --expense.schedule_occupation_id,
                tcHed.project_employee_id,
                sheet.eor_employee_id,
                sheet.ssn,
                CONCAT(ISNULL(CONCAT(sheet.last_name, ', '), ''), ISNULL(sheet.first_name, ''), ISNULL(CONCAT(' ', sheet.middle_initial), '')),
                sheet.eor_loan_out_corp_id
              UNION ALL
              --Other Pay
              SELECT     cli.client_id AS idclient,
                         inv.invoice_id AS idInvoice,
                         batch.batch_id AS idbatch,
                         CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE ISNULL(cliProd.client_prod_job_num_id, 0)END  AS idclient_prod_job_num,
                         tcHed.timecard_header_id AS idtimecard_header,
                         tcHed.union_local_id AS idunionlocal,
                         MIN(IIF(tcAdjust.is_negative_adjustment = 1, NULL, other.other_pay_date)) AS min_work_date,
                         MAX(IIF(tcAdjust.is_negative_adjustment = 1, NULL, other.other_pay_date)) AS max_work_date,
                         tcHed.project_employee_id AS idproject_employee,
                         sheet.eor_employee_id AS ideor_employee,
                         sheet.ssn AS SSN,
                         CONCAT(ISNULL(CONCAT(sheet.last_name, ', '), ''), ISNULL(sheet.first_name, ''), ISNULL(CONCAT(' ', sheet.middle_initial), '')) AS payee,
                         sheet.eor_loan_out_corp_id AS ideor_loan_out_corp
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                       AND other.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcAdjust ON tcHed.timecard_header_id = tcAdjust.timecard_header_id
                                                                           AND tcAdjust.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp ON sheet.eor_employee_address_res_id = eor_emp.eor_employee_address_id
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON 
			  CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  COALESCE(batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) END = CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE cliProd.client_prod_job_num_id end
              WHERE      (inv_grp.eor_id = @P_Eor
                          AND (@P_Invoice_Group_Id_From IS NULL
                                OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                    AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                          AND (@P_Invoice_Num_From IS NULL
                                OR (inv.invoice_num >= @P_Invoice_Num_From
                                    AND inv.invoice_num <= @P_Invoice_Num_To))
                          AND (@P_Office_Id IS NULL
                                OR (batch.office_id = @P_Office_Id))
                          AND (@P_Client_Id IS NULL
                                OR (Cli.client_id IN (SELECT *
                                                      FROM   #tmp_client_id)))
                          AND (@P_Project_Id IS NULL
                                OR (Proj.project_id IN (SELECT *
                                                        FROM   #tmp_project_id)))
                          AND (@P_Client_Prod_Job_Num_Id IS NULL
                                OR (cliProd.prod_job_num >= @P_Client_Prod_Job_Num_Id))
                          AND (@P_Batch_From IS NULL
                                OR (batch.batch_id >= @P_Batch_From
                                    AND batch.batch_id <= @P_Batch_To))
                          AND (@P_Invoice_Date_From IS NULL
                                OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                    AND inv_grp.pay_date <= @P_Invoice_Date_To))
                          AND (@P_Work_Date_From IS NULL
                                OR (other.other_pay_date >= @P_Work_Date_From
                                    AND other.other_pay_date <= @P_Work_Date_To))
                          AND (@P_Ssn_From IS NULL
                                OR (sheet.ssn >= @P_Ssn_From
                                    AND sheet.ssn <= @P_Ssn_To))
                          AND (@P_Work_State IS NULL
                                OR (other.work_state IN (SELECT * FROM #tmp_work_states)))
                          AND (@P_Res_State IS NULL
                                OR (eor_emp.state = @P_Res_State))
                          AND (inv_grp.is_sent_to_accounting = 1
                                OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                     AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                     OR (@P_Invoice_Num_From IS NOT NULL
                                         AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                                     OR (@P_Batch_From IS NOT NULL
                                         AND @P_Batch_From = @P_Batch_To)))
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
                CONCAT(ISNULL(CONCAT(sheet.last_name, ', '), ''), ISNULL(sheet.first_name, ''), ISNULL(CONCAT(' ', sheet.middle_initial), '')),
                sheet.eor_loan_out_corp_id,
				CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE ISNULL(cliProd.client_prod_job_num_id, 0)END
				)zz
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
      SELECT     DISTINCT clc.client_id AS idclient,
                 inv.invoice_id AS idInvoice,
                 batch.batch_id AS idbatch,
                 CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE ISNULL(cliProd.client_prod_job_num_id, 0) END  AS idclient_prod_job_num,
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
      INNER JOIN Capspay.Cl_Client clc ON proj.client_id = clc.client_id
	  LEFT JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = batch.Batch_Id AND tch.Is_Deleted=0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON 
	  CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE COALESCE(batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0)end =
	  CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  cliProd.client_prod_job_num_id end
      WHERE      (inv_grp.eor_id = @P_Eor
                  AND (@P_Invoice_Group_Id_From IS NULL
                        OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                            AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                  AND (@P_Invoice_Num_From IS NULL
                        OR (inv.invoice_num >= @P_Invoice_Num_From
                            AND inv.invoice_num <= @P_Invoice_Num_To))
                  AND (@P_Office_Id IS NULL
                        OR (batch.office_id = @P_Office_Id))
                  AND (@P_Client_Id IS NULL
                        OR (clc.client_id IN (SELECT *
                                              FROM   #tmp_client_id)))
                  AND (@P_Project_Id IS NULL
                        OR (Proj.project_id IN (SELECT *
                                                FROM   #tmp_project_id)))
                  AND (@P_Client_Prod_Job_Num_Id IS NULL
                        OR (cliProd.prod_job_num IN (SELECT *
                                                     FROM   #tmp_client_prod_job_num_id)))
                  AND (@P_Batch_From IS NULL
                        OR (batch.batch_id >= @P_Batch_From
                            AND batch.batch_id <= @P_Batch_To))
                  AND (@P_Invoice_Date_From IS NULL
                        OR (inv_grp.pay_date >= @P_Invoice_Date_From
                            AND inv_grp.pay_date <= @P_Invoice_Date_To))
                  AND (inv_grp.is_sent_to_accounting = 1
                        OR ((@P_Invoice_Group_Id_From IS NOT NULL
                             AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                             OR (@P_Invoice_Num_From IS NOT NULL
                                 AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                             OR (@P_Batch_From IS NOT NULL
                                 AND @P_Batch_From = @P_Batch_To)))
				  AND tch.Timecard_Header_Id IS NULL
                  AND (@P_Ssn_From IS NULL
                       AND @P_Work_State IS NULL
                       AND @P_Res_State IS NULL)
                  AND inv_grp.is_deleted = 0);

				UPDATE tk
				SET    tk.payee = Concat(tk.payee, '*', '')
				FROM   #tmpkeys tk
					   JOIN CapsPay.Eo_Eor_Employee emp
						 ON tk.ideor_employee = emp.Eor_Employee_Id
							AND emp.Is_Deleted = 0
					   JOIN CapsPay.Eo_Eor_Employee_Payment pay
						 ON pay.Eor_Employee_Id = emp.Eor_Employee_Id
							AND pay.Is_Deleted = 0
				WHERE  Isnull(emp.Is_Direct_Deposit, 0) = 1
					   AND Isnull(pay.Is_Paperless_Check_Stub, 0) = 1 
	
	INSERT INTO #tmpkeys
			(
			idclient              ,
			idinvoice             ,
			idbatch               ,
			idclient_prod_job_num ,
			idtimecard_header     ,
			idunionlocal          ,
			min_work_date         ,
			max_work_date         ,
			idproject_employee    ,
			ideor_employee        ,
			ssn                   ,
			payee                 ,
			ideor_loan_out_corp   

			)
	  SELECT DISTINCT 
			 idclient              ,
			 idinvoice             ,
			 idbatch               ,
			 idclient_prod_job_num ,
			 idtimecard_header     ,
			 idunionlocal          ,
			 min_work_date         ,
			 max_work_date         ,
			 idproject_employee    ,
			 ideor_employee        ,
			 ssn                   ,
			 payee                 ,
			 ideor_loan_out_corp   
	  FROM #tmpkeys_detail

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
                                           WHEN ISNULL(is_corp, 0) = 0
                                                AND ISNULL(is_taxable, 1) = 1
                                                AND NOT(ISNULL(is_holiday, 0) = 1
                                                         OR ISNULL(is_vacation, 0) = 1) THEN
                                             ISNULL(pay_amount, 0)
                                           ELSE
                                             0
                                         END)) AS taxable_gross,
             SUM(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN ISNULL(is_taxable, 1) = 0
                                                AND NOT(ISNULL(is_holiday, 0) = 1
                                                         OR ISNULL(is_vacation, 0) = 1) THEN
                                             ISNULL(pay_amount, 0)
                                           ELSE
                                             0
                                         END)) AS nontaxable_gross,
             SUM(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN ISNULL(is_corp, 0) = 1
                                                AND ISNULL(is_taxable, 1) = 1
                                                AND NOT(ISNULL(is_holiday, 0) = 1
                                                         OR ISNULL(is_vacation, 0) = 1) THEN
                                             ISNULL(pay_amount, 0)
                                           ELSE
                                             0
                                         END)) AS corp_gross,
             SUM(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN ISNULL(is_holiday, 0) = 1
                                                 OR ISNULL(is_vacation, 0) = 1 THEN
                                             ISNULL(pay_amount, 0)
                                           ELSE
                                             0
                                         END)) AS vac_gross,
             SUM(CONVERT(DECIMAL(18, 2), CASE
                                           WHEN NOT(ISNULL(is_holiday, 0) = 1
                                                     OR ISNULL(is_vacation, 0) = 1) THEN
                                             ISNULL(pay_amount, 0)
                                           ELSE
                                             0
                                         END)) AS total_gross
      INTO   #tmpgross
      FROM   (SELECT     #tmpkeys.idinvoice,
                         #tmpkeys.idtimecard_header,
                         CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  COALESCE(tcgross.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) END  AS idclient_prod_job_num ,
                         #tmpkeys.idunionlocal,
                         --tcgross.Schedule_Occupation_Id AS idScheduleOccupation,
                         #tmpkeys.min_work_date,
                         #tmpkeys.max_work_date,
                         IIF(eor.employee_type_id = 2, 1, 0) AS is_corp,
                         payType.is_holiday,
                         payType.is_vacation,
                         payType.is_taxable,
                         SUM(tcgross.g_gross) pay_amount
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tched ON #tmpkeys.idtimecard_header = tched.timecard_header_id
                                                             AND tched.is_deleted = 0
			  INNER JOIN CapsPay.Pa_Batch batch ON batch.Batch_Id = tched.Batch_Id AND batch.Is_Deleted = 0
			  INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = batch.Project_Id AND proj.Is_Deleted = 0
              LEFT JOIN  CapsPay.vw_tc_timecard_gross tcgross ON #tmpkeys.idtimecard_header = tcgross.timecard_header_id
                                                              AND tcgross.is_deleted = 0



                                                              AND CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE 
															  
															  ISNULL(#tmpkeys.idclient_prod_job_num, 0)  end = CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE 
															  COALESCE(tcgross.Client_Prod_Job_Num_Id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) END 
                                                              AND tcgross.is_deleted = 0

              INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                        AND eor.is_deleted = 0
              LEFT JOIN  Capspay.Pr_Pay_Type payType ON tcgross.pay_type_id = payType.pay_type_id
              WHERE      (@P_Work_State IS NULL
                           OR tcgross.work_state IN (SELECT * FROM #tmp_work_states))
              GROUP      BY
                #tmpkeys.idinvoice,
                #tmpkeys.idtimecard_header,
                CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  COALESCE(tcgross.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) END,
                #tmpkeys.idunionlocal,
                --tcgross.Schedule_Occupation_Id,
                #tmpkeys.min_work_date,
                #tmpkeys.max_work_date,
                IIF(eor.employee_type_id = 2, 1, 0),
                payType.is_holiday,
                payType.is_vacation,
                payType.is_taxable
              UNION ALL
              SELECT     #tmpkeys.idinvoice,
                         #tmpkeys.idtimecard_header,
                         CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE ISNULL(#tmpkeys.idclient_prod_job_num, 0)end AS idclient_prod_job_num,
                         #tmpkeys.idunionlocal,
                         #tmpkeys.min_work_date,
                         #tmpkeys.max_work_date,
                         IIF(eor.employee_type_id = 2, 1, 0) AS is_corp,
                         tce.is_holiday,
                         tce.is_vacation,
                         tce.is_taxable,
                         SUM(tce.expense_amount) pay_amount
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tched ON #tmpkeys.idtimecard_header = tched.timecard_header_id
                                                             AND tched.is_deleted = 0
              left JOIN CapsPay.vw_tc_expense tce ON #tmpkeys.idtimecard_header = tce.timecard_header_id
                                                   AND CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  ISNULL(#tmpkeys.idclient_prod_job_num, 0)end =
												   CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  ISNULL(tce.client_prod_job_num_id, 0) END 
                                                   AND tce.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                        AND eor.is_deleted = 0

              WHERE      (@P_Work_State IS NULL
                           OR tce.work_state IN (SELECT * FROM #tmp_work_states))

              GROUP      BY
                #tmpkeys.idinvoice,
                #tmpkeys.idtimecard_header,
                 CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE ISNULL(#tmpkeys.idclient_prod_job_num, 0)end,
                #tmpkeys.idunionlocal,
                --tce.Schedule_Occupation_Id,
                #tmpkeys.min_work_date,
                #tmpkeys.max_work_date,
                IIF(eor.employee_type_id = 2, 1, 0),
                tce.is_holiday,
                tce.is_vacation,
                tce.is_taxable
              UNION ALL
              SELECT     #tmpkeys.idinvoice,
                         #tmpkeys.idtimecard_header,
                         CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  ISNULL(#tmpkeys.idclient_prod_job_num, 0)END  AS idclient_prod_job_num,
                         #tmpkeys.idunionlocal,
                         #tmpkeys.min_work_date,
                         #tmpkeys.max_work_date,
                         IIF(eor.employee_type_id = 2, 1, 0) AS is_corp,
                         tco.is_holiday,
                         tco.is_vacation,
                         tco.is_taxable,
                         SUM(tco.other_pay_total_gross) pay_amount
              FROM       #tmpkeys
              INNER JOIN Capspay.Tc_Timecard_Header tched ON #tmpkeys.idtimecard_header = tched.timecard_header_id
                                                             AND tched.is_deleted = 0
              left JOIN CapsPay.vw_Tc_Other_Pay tco ON #tmpkeys.idtimecard_header = tco.timecard_header_id
                                                     AND CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  ISNULL(#tmpkeys.idclient_prod_job_num, 0) END =
													 CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE ISNULL(tched.client_prod_job_num_id, 0) END 
                                                     AND tco.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                        AND eor.is_deleted = 0
		    WHERE      (@P_Work_State IS NULL
                           OR tco.work_state IN (SELECT * FROM #tmp_work_states))
              GROUP      BY
                #tmpkeys.idinvoice,
                #tmpkeys.idtimecard_header,
                CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  ISNULL(#tmpkeys.idclient_prod_job_num, 0)END,
                #tmpkeys.idunionlocal,
                --tco.Schedule_Occupation_Id,
                #tmpkeys.min_work_date,
                #tmpkeys.max_work_date,
                IIF(eor.employee_type_id = 2, 1, 0),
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
                 CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  COALESCE(taxes.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) END AS idclient_prod_job_num,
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
                       WHEN ISNULL(taxType.overhead_type, 'OTHER') = 'FICA' THEN
                         ISNULL(taxes.amount, 0)
                       ELSE
                         0
                     END) AS tax_FICA,
                 SUM(CASE
                       WHEN ISNULL(taxType.overhead_type, 'OTHER') = 'MED' THEN
                         ISNULL(taxes.amount, 0)
                       ELSE
                         0
                     END) AS tax_MED,
                 SUM(CASE
                       WHEN ISNULL(taxType.overhead_type, 'OTHER') = 'FUI' THEN
                         ISNULL(taxes.amount, 0)
                       ELSE
                         0
                     END) AS tax_FUI,
                 SUM(CASE
                       WHEN ISNULL(taxType.overhead_type, 'OTHER') = 'SUI' THEN
                         ISNULL(taxes.amount, 0)
                       ELSE
                         0
                     END) AS tax_SUI,
                 SUM(CASE
                       WHEN NOT (ISNULL(taxType.overhead_type, 'OTHER') IN ('FICA', 'MED', 'FUI', 'SUI')) THEN
                         ISNULL(taxes.amount, 0)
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
                                                          AND CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  #tmpkeys.idclient_prod_job_num END 
														  = CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE ISNULL(taxes.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)END 
                                                          AND taxes.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON taxes.tax_type_id = taxType.tax_type_id
      WHERE      (@P_Work_State IS NULL
                   OR (CASE
                         WHEN ISNULL(taxes.tk_work_state, '') != '' THEN
                           taxes.tk_work_state
                         ELSE
                           (CASE
                              WHEN ISNULL(taxes.work_state, '') != '' THEN
                                taxes.work_state
                              ELSE
                                taxes.state
                            END)
                       END IN (SELECT * FROM #tmp_work_states)))
      GROUP      BY
        #tmpkeys.idtimecard_header,
        CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  COALESCE(taxes.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) END,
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
                 CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  COALESCE(wc.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) END AS idclient_prod_job_num,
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
                 SUM(ISNULL(wc.amount, 0)) AS fee_wcomp
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp wc ON #tmpkeys.idtimecard_header = wc.timecard_header_id
                                                                AND CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  #tmpkeys.idclient_prod_job_num END  =
																CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  ISNULL(wc.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)END 
                                                                AND wc.is_deleted = 0
      WHERE      (@P_Work_State IS NULL
                   OR CASE
                        WHEN ISNULL(wc.tk_work_state, '') != '' THEN
                          wc.tk_work_state
                        ELSE
                          (CASE
                             WHEN ISNULL(wc.work_state, '') != '' THEN
                               wc.work_state
                             ELSE
                               wc.state
                           END)
                      END IN (SELECT * FROM #tmp_work_states))
      GROUP      BY
        #tmpkeys.idtimecard_header,
        CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE COALESCE(wc.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0) END,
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
                 CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE COALESCE(ded.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0)END  AS idclient_prod_job_num,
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
                 SUM(ISNULL(ded.amount, 0)) AS fee_adv
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction ded ON #tmpkeys.idtimecard_header = ded.timecard_header_id
                                                              AND CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  #tmpkeys.idclient_prod_job_num END = 
															  CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE ISNULL(ded.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)END 
                                                              AND ded.is_deleted = 0
      WHERE      (@P_Work_State IS NULL
                   OR CASE
                        WHEN ISNULL(ded.tk_work_state, '') != '' THEN
                          ded.tk_work_state
                        ELSE
                          (CASE
                             WHEN ISNULL(ded.work_state, '') != '' THEN
                               ded.work_state
                             ELSE
                               ded.state
                           END)
                      END IN (SELECT * FROM #tmp_work_states))
      GROUP      BY
        #tmpkeys.idtimecard_header,
       CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE COALESCE(ded.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0)END,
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
                CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE COALESCE(fee.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0)end AS idclient_prod_job_num,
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
                       WHEN NOT(ISNULL(OHType.overhead_type, 'OTHER') IN ('FICA', 'MED', 'FUI', 'SUI',
                                                                          'WC', 'PW', 'VAC', 'HAND')) THEN
                         ISNULL(fee.amount, 0)
                       ELSE
                         0
                     END) AS fee_other,
                 SUM(CASE
                       WHEN ISNULL(OHType.overhead_type, 'OTHER') = 'HAND' THEN
                         ISNULL(fee.amount, 0)
                       ELSE
                         0
                     END) AS fee_handling
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Billing_Fee fee ON #tmpkeys.idtimecard_header = fee.timecard_header_id
                                                        AND CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE #tmpkeys.idclient_prod_job_num end = 
														CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE COALESCE(fee.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)end
                                                        AND fee.is_deleted = 0
      INNER JOIN Capspay.Cf_Fee_Type feeType ON fee.fee_type_id = feeType.fee_type_id
      INNER JOIN Capspay.Cc_Overhead_Type OHType ON feeType.overhead_type_id = OHType.overhead_type_id
      WHERE      (@P_Work_State IS NULL
                   OR CASE
                        WHEN ISNULL(fee.tk_work_state, '') != '' THEN
                          fee.tk_work_state
                        ELSE
                          (CASE
                             WHEN ISNULL(fee.work_state, '') != '' THEN
                               fee.work_state
                             ELSE
                               fee.state
                           END)
                      END IN (SELECT * FROM #tmp_work_states))
      GROUP      BY
        #tmpkeys.idtimecard_header,
        CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE COALESCE(fee.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0)end,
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
                 CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  COALESCE(fringe.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0)END  AS idclient_prod_job_num,
                 #tmpkeys.idunionlocal,
                 loc.loc_state,
                 SUM(CASE
                       WHEN (frType.is_vacation = 0
                             AND frType.is_holiday = 0) THEN
                         ISNULL(fringe.fringe_amount, 0)
                       ELSE
                         0
                     END) AS fee_phw,
                 0 AS fee_vac
      FROM       #tmpkeys
      INNER JOIN Capspay.Tc_Timecard_Day tcDay ON #tmpkeys.idtimecard_header = tcDay.timecard_header_id
      INNER JOIN Capspay.Tc_Fringe fringe ON tcDay.timecard_header_id = fringe.timecard_header_id
                                             AND CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  #tmpkeys.idclient_prod_job_num END  =
											 CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE COALESCE(fringe.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num)END 
                                             AND fringe.timecard_day_id = tcDay.timecard_day_id
                                             AND fringe.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON fringe.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.Is_Bill_To_Client = 1 AND frLine.Is_Info_Only=0
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frline.fr_fringe_type_id = frType.fr_fringe_type_id
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON #tmpkeys.idtimecard_header = tcHed.timecard_header_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Su_Location loc ON ISNULL(tcDay.location_id, tcHed.location_id) = loc.location_id
                                            AND loc.is_deleted = 0
      WHERE      (@P_Work_State IS NULL
                   OR (loc.loc_state IN (SELECT * FROM #tmp_work_states)))
      GROUP      BY
        #tmpkeys.idtimecard_header,
         CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  COALESCE(fringe.client_prod_job_num_id, #tmpkeys.idclient_prod_job_num, 0)END,
        #tmpkeys.idunionlocal,
        loc.loc_state

      --
      --Batch Fees
      --
	  DROP TABLE IF EXISTS #tmpkeysbatch
      SELECT DISTINCT
             idbatch,idclient
      INTO   #tmpkeysbatch
      FROM   #tmpkeys;

	  DROP TABLE IF EXISTS #batchfee;

	  SELECT pb.Batch_Id,CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  COALESCE(pb.client_prod_job_num_id, proj.client_prod_job_num_id, 0)END  AS idclient_prod_job_num,
	  ISNULL(pbbilling.Amount,0) AS billing_amount,pb.Invoice_Id,pbbilling.Fee_Type_Id,t.idclient,proj.Proj_Name
	  INTO #batchfee
	  FROM #tmpkeysbatch t
	  JOIN CapsPay.Pa_Batch pb ON t.idbatch=pb.Batch_Id AND pb.Is_Deleted=0
	  JOIN CapsPay.Pa_Batch_Billing pbbilling ON pbbilling.Batch_Id = pb.Batch_Id AND pbbilling.Is_Deleted=0
	  JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0

	  DROP TABLE IF EXISTS #tmpbatchfees;

      SELECT     batchfee.idclient AS idclient,
                 batchfee.invoice_id AS idinvoice,
                 @P_Aggregate_By AS aggregate_by,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, inv.invoice_num)
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                     ISNULL(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                             + cliProd.description), '')
                   WHEN @P_Aggregate_By = 'Project' THEN
                     batchfee.Proj_Name
                   ELSE
                     CONVERT(VARCHAR, inv.invoice_num)
                 END AS aggregate_by_value,
				 CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  cliProd.Description END  AS clientprodjobnumdesc,
                 CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  COALESCE(batchfee.idclient_prod_job_num, 0)END  AS idclient_prod_job_num,
                 feeType.fee_type AS fee_type,
                 feeType.description AS fee_description,
                 SUM(CASE
                       WHEN ISNULL(OHType.overhead_type, 'OTHER') = 'FICA' THEN
                         ISNULL(batchfee.billing_amount, 0)
                       ELSE
                         0
                     END) AS tax_FICA,
                 SUM(CASE
                       WHEN ISNULL(OHType.overhead_type, 'OTHER') = 'MED' THEN
                         ISNULL(batchfee.billing_amount, 0)
                       ELSE
                         0
                     END) AS tax_MEDI,
                 SUM(CASE
                       WHEN ISNULL(OHType.overhead_type, 'OTHER') = 'FUI' THEN
                         ISNULL(batchfee.billing_amount, 0)
                       ELSE
                         0
                     END) AS tax_FUI,
                 SUM(CASE
                       WHEN ISNULL(OHType.overhead_type, 'OTHER') = 'SUI' THEN
                         ISNULL(batchfee.billing_amount, 0)
                       ELSE
                         0
                     END) AS tax_SUI,
                 0 AS tax_other,
                 SUM(CASE
                       WHEN ISNULL(OHType.overhead_type, 'OTHER') = 'WC' THEN
                         ISNULL(batchfee.billing_amount, 0)
                       ELSE
                         0
                     END) AS fee_wcomp,
                 SUM(CASE
                       WHEN ISNULL(OHType.overhead_type, 'OTHER') = 'PW' THEN
                         ISNULL(batchfee.billing_amount, 0)
                       ELSE
                         0
                     END) AS fee_phw,
                 SUM(CASE
                       WHEN ISNULL(OHType.overhead_type, 'OTHER') = 'VAC' THEN
                         ISNULL(batchfee.billing_amount, 0)
                       ELSE
                         0
                     END) AS fee_vac,
                 0 AS fee_adv,
                 SUM(CASE
                       WHEN NOT(ISNULL(OHType.overhead_type, 'OTHER') IN('FICA', 'MED', 'FUI', 'SUI',
                                                                         'WC', 'PW', 'VAC', 'HAND')) THEN
                         ISNULL(batchfee.billing_amount, 0)
                       ELSE
                         0
                     END) AS fee_other,
                 SUM(CASE
                       WHEN ISNULL(OHType.overhead_type, 'OTHER') = 'HAND' THEN
                         ISNULL(batchfee.billing_amount, 0)
                       ELSE
                         0
                     END) AS fee_handling
      INTO       #tmpbatchfees
      FROM       #batchfee batchfee
      INNER JOIN Capspay.Pr_Invoice inv ON batchfee.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cf_Fee_Type feeType ON batchfee.fee_type_id = feeType.fee_type_id
      INNER JOIN Capspay.Cc_Overhead_Type OHType ON feeType.overhead_type_id = OHType.overhead_type_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON cliProd.Client_Prod_Job_Num_Id = batchfee.idclient_prod_job_num
                                                           AND cliProd.is_deleted = 0
      WHERE      @P_Aggregate_By != 'Employee'
      GROUP      BY
        batchfee.idclient,
        batchfee.Invoice_Id,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            CONVERT(VARCHAR, inv.invoice_num)
          WHEN @P_Aggregate_By = 'CPJN' THEN
            ISNULL(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                    + cliProd.description), '')
          WHEN @P_Aggregate_By = 'Project' THEN
            batchfee.Proj_Name
          ELSE
            CONVERT(VARCHAR, inv.invoice_num)
        END,
        CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  COALESCE(batchfee.idclient_prod_job_num, 0)END,
        feeType.fee_type,
        feeType.description,
		CASE WHEN @P_Aggregate_By!='CPJN' THEN NULL ELSE  cliProd.Description END
		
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
					   CAST(inv.Invoice_Num AS VARCHAR(20))
				   WHEN @P_Aggregate_By = 'CPJN' THEN
					   ISNULL(CONVERT(VARCHAR, cliProd.Prod_Job_Num + ' : ' + cliProd.Description), '')
				   WHEN @P_Aggregate_By = 'Project' THEN
					   p.Proj_Name
				   WHEN @P_Aggregate_By = 'Employee' THEN
					   i.ssn
				   ELSE
					   CAST(inv.Invoice_Num AS VARCHAR(20))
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
				ON CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  i.idclient_prod_job_num END  =CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE    cliProd.Client_Prod_Job_Num_Id END
			JOIN CapsPay.Pa_Batch b
				ON i.idbatch = b.Batch_Id
			JOIN CapsPay.Cl_Project p
				ON p.Project_Id = b.Project_Id
		WHERE (
				  @projects_count = 1
				  OR @Show_Proj_Name = 1
			  );
      --
      --Final Result
      --
      -- Aggregates
      --
      INSERT #fragg
      SELECT     cli.client_id,
                 CASE
                   WHEN ISNULL(clAddr.production_company, '') != '' THEN
                     clAddr.production_company
                   ELSE
                     cli.client_name
                 END AS Client_Name,
                 ISNULL(cli.am_customer_num, '') AS am_customer_num,
                 STUFF((SELECT     DISTINCT
                                   ',' + hType.contract_type
                        FROM       Capspay.Cl_Project proj2
                        INNER JOIN Capspay.Hg_Contract_Type hType ON proj2.contract_type_id = hType.contract_type_id
                        WHERE      MAX(batch.project_id) = proj2.project_id
                        FOR XML PATH ('')), 1, 1, '') AS client_type,
                 @P_Aggregate_By AS aggregate_by,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     CAST(inv.invoice_num AS VARCHAR(20))
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                     ISNULL(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                             + cliProd.description), '')
                   WHEN @P_Aggregate_By = 'Project' THEN
                     proj.proj_name
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     #tmpkeys.ssn
                   ELSE
                     CAST(inv.invoice_num AS VARCHAR(20))
                 END AS aggregate_by_value,
                 MIN(#tmpkeys.min_work_date) AS min_work_date,
                 MAX(#tmpkeys.max_work_date) AS max_work_date,
                 '' AS Proj_Name,
                 CASE
                   WHEN @P_Aggregate_By = 'Project'
                         OR @P_Aggregate_By = 'Invoice' THEN
                     STUFF((SELECT DISTINCT
                                   ',' + job_number
                            FROM   Capspay.Cl_Project proj2
                            WHERE  MAX(batch.project_id) = proj2.project_id
                            FOR XML PATH ('')), 1, 1, '')
                   ELSE
                     ''
                 END AS job_number,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     Capspay.fn_group_concat_invoices(MAX(inv_grp.invoice_group_id))
                   ELSE
                     ''
                 END AS invoice_numbers,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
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
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cli.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  #tmpkeys.idclient_prod_job_num END  = 
	  CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE cliProd.client_prod_job_num_id END 
                                                           AND cliProd.is_deleted = 0
      GROUP      BY
        cli.client_id,
        CASE
          WHEN ISNULL(clAddr.production_company, '') != '' THEN
            clAddr.production_company
          ELSE
            cli.client_name
        END,
        ISNULL(cli.am_customer_num, ''),
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            CAST(inv.invoice_num AS VARCHAR(20))
          WHEN @P_Aggregate_By = 'CPJN' THEN
            ISNULL(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                    + cliProd.description), '')
          WHEN @P_Aggregate_By = 'Project' THEN
            proj.proj_name
          WHEN @P_Aggregate_By = 'Employee' THEN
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

		DROP TABLE IF EXISTS #temp_1
		-----------------------------------------------------------
			  SELECT billing.idtimecard_header,
                         billing.idclient_prod_job_num,
                         billing.idunionlocal,
                         NULL AS billing_states,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fica, 0))) AS tax_FICA,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_medi, 0))) AS tax_MEDI,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fui, 0))) AS tax_FUI,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_sui, 0))) AS tax_SUI,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS fee_vac,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS fee_adv,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0)))
                         + SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_other, 0))) AS fee_other,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS fee_handling
                 INTO #temp_1  FROM   #tmpbilling billing
                  GROUP  BY
                   billing.idtimecard_header,
                   billing.idclient_prod_job_num,
                   billing.idunionlocal
		-----------------------------------------------------------
		DROP TABLE IF EXISTS #temp_2
		SELECT pcGross.idtimecard_header,
                         pcGross.idclient_prod_job_num,
                         pcGross.idunionlocal,
                         --pcGross.idScheduleOccupation,
                         MIN(pcGross.min_work_date) AS min_work_date,
                         MAX(pcGross.max_work_date) AS max_work_date,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.taxable_gross, 0))) AS taxable_gross,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.corp_gross, 0))) AS corp_gross,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.vac_gross, 0))) AS vac_gross,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.total_gross, 0))) AS total_gross
                  INTO #temp_2 FROM   #tmpgross pcGross
                  GROUP  BY
                   pcGross.idtimecard_header,
                   pcGross.idclient_prod_job_num,
                   pcGross.idunionlocal
                 --pcGross.idScheduleOccupation
         ----------------------------------------------------------
		 DROP TABLE IF EXISTS #temp_3
		  SELECT billing.idinvoice,
                         billing.idclient_prod_job_num,
                         billing.aggregate_by,
                         billing.aggregate_by_value,
						             billing.clientprodjobnumdesc,
                         billing.fee_description,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fica, 0))) AS tax_FICA,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_medi, 0))) AS tax_MEDI,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fui, 0))) AS tax_FUI,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_sui, 0))) AS tax_SUI,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS fee_vac,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS fee_adv,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0)))
                         + SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_other, 0))) AS fee_other,
                         SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS fee_handling
                  INTO #temp_3 FROM   #tmpbatchfees billing
                  GROUP  BY
                   billing.idinvoice,
                   billing.idclient_prod_job_num,
                   billing.fee_description,
                   billing.aggregate_by,
                   billing.aggregate_by_value,
				   billing.clientprodjobnumdesc
				   
	-------------------------------------------------------------------
      INSERT #tresult
      SELECT     @P_Aggregate_By AS aggregate_by,
                 #fragg.aggregate_by_value,
                 MAX(office.process_center_name) AS process_center_name,
                 MAX(ISNULL(CONVERT(VARCHAR, office.addr_line_1), '')) AS Addr_Line_1,
                 MAX(ISNULL(CONVERT(VARCHAR, office.addr_line_2), '')) AS Addr_Line_2,
                 MAX(ISNULL((office.addr_city), '')) AS Addr_City,
                 MAX(ISNULL(office.addr_state, '')) AS Addr_State,
                 MAX(ISNULL(office.addr_zip, '')) AS Addr_Zip,
                 MAX(ISNULL(office.addr_country, '')) AS Addr_Country,
                 MAX(ISNULL(CONVERT(VARCHAR, office.phone), '')) AS phone,
                 #fragg.idclient,
                 #fragg.am_customer_num,
                 #fragg.client_name,
                 #fragg.client_type,
                 ISNULL(projnames.proj_name,'') AS proj_name,
                 #fragg.job_number,
                 MIN(#fragg.min_work_date) AS inv_min_work_date,
                 MAX(#fragg.max_work_date) AS inv_max_work_date,
                 #tmpkeys.ideor_employee,
                 #tmpkeys.ssn,
                 CONCAT('x-', SUBSTRING(#tmpkeys.ssn, 6, 4)) AS SSN_masked,
                 #tmpkeys.payee,
                 loan_out.corp_name,
                 loan_out.fed_id AS corp_number,
                 #fragg.batches,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice'
                         OR @P_Aggregate_By = 'CPJN' THEN
                     MIN(inv_grp.invoice_group_id)
                   ELSE
                     NULL
                 END AS idInvoice_group,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice'
                         OR @P_Aggregate_By = 'CPJN' THEN
                     MIN(inv_grp.pay_date)
                   ELSE
                     NULL
                 END AS pay_date,
                 MAX(#fragg.invoice_numbers) AS invoice_numbers,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     MAX(unionLocal.union_id)
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                     STUFF((SELECT     DISTINCT
                                       CONCAT(',', au.union_id)
                            FROM       Capspay.Ax_Union_Local au
                            INNER JOIN #tmpkeys tk ON tk.idunionlocal = au.union_local_id
                                                      AND au.is_deleted = 0
                            INNER JOIN Capspay.Cl_Client client ON client.client_id = tk.idclient
                            INNER JOIN #tmpinvoice tInv ON tk.idinvoice = tInv.idinvoice
                            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  cliProd.client_prod_job_num_id END =
							CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE tk.idclient_prod_job_num END 
                                                                                 AND cliProd.is_deleted = 0
                            LEFT JOIN  #fragg fragg ON fragg.idclient = client.client_id
                                                       AND fragg.aggregate_by_value = ISNULL(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                                                                                              + cliProd.description), '')
                            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out_corp ON tk.ideor_loan_out_corp = loan_out_corp.eor_loan_out_corp_id
                            WHERE      tk.ssn = #tmpkeys.ssn
                                       AND client.client_id = cli.client_id
                                       AND (#fragg.aggregate_by_value IS NULL
                                             OR fragg.aggregate_by_value = #fragg.aggregate_by_value)
                                       AND (loan_out.fed_id IS NULL
                                             OR loan_out_corp.fed_id = loan_out.fed_id)
                            ORDER      BY
                             CONCAT(',', au.union_id)
                            FOR XML PATH ('')), 1, 1, '')
                   WHEN @P_Aggregate_By = 'Project' THEN
                     STUFF((SELECT     DISTINCT
                                       CONCAT(',', au.union_id)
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
                             CONCAT(',', au.union_id)
                            FOR XML PATH ('')), 1, 1, '')
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     STUFF((SELECT     DISTINCT
                                       CONCAT(',', au.union_id)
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
                             CONCAT(',', au.union_id)
                            FOR XML PATH ('')), 1, 1, '')
                 END AS union_id,
                 IIF(@P_Aggregate_By = 'CPJN', ISNULL(cliProd.prod_job_num, ''), '') AS prod_job_num,
                 IIF(@P_Aggregate_By = 'CPJN', ISNULL(cliProd.description, ''), '') AS prod_job_desc,
                 MIN(pcGross.min_work_date) AS min_work_date,
                 MAX(pcGross.max_work_date) AS max_work_date,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.taxable_gross, 0))) AS taxable_gross,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.corp_gross, 0))) AS corp_gross,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.total_gross, 0))) AS total_gross,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fica, 0))) AS tax_FICA,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_medi, 0))) AS tax_MEDI,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fui, 0))) AS tax_FUI,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_sui, 0))) AS tax_SUI,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.vac_gross, 0)))
                 + SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS fee_vac,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS fee_adv,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0))) AS fee_other,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS fee_handling,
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
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Ax_Office office ON ISNULL(inv_grp.invoice_office_id, batch.invoice_office_id) = office.office_id
      INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON #tmpkeys.idclient_prod_job_num = cliProd.client_prod_job_num_id
                                                           AND cliProd.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Union_Local unionlocal ON #tmpkeys.idunionlocal = unionlocal.union_local_id
                                                      AND unionlocal.is_deleted = 0
      LEFT JOIN #temp_1 billing ON #tmpkeys.idtimecard_header = billing.idtimecard_header
                                                    AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(billing.idclient_prod_job_num, 0)
                                                    AND ISNULL(#tmpkeys.idunionlocal, 0) = ISNULL(billing.idunionlocal, 0)
      LEFT JOIN #temp_2 pcGross ON #tmpkeys.idtimecard_header = pcGross.idtimecard_header
                              AND CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE  ISNULL(#tmpkeys.idclient_prod_job_num, 0)END  = 
							  CASE WHEN @P_Aggregate_By!='CPJN' THEN 1 ELSE ISNULL(pcGross.idclient_prod_job_num, 0)END 
                              AND ISNULL(#tmpkeys.idunionlocal, 0) = ISNULL(pcGross.idunionlocal, 0)
      --AND ISNULL(#tmpkeys.idScheduleOccupation,0) = ISNULL(pcGross.idScheduleOccupation,0)
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON #tmpkeys.ideor_loan_out_corp = loan_out.eor_loan_out_corp_id
      INNER JOIN #tmpinvoice ON inv.invoice_id = #tmpinvoice.idinvoice
      LEFT JOIN  #fragg ON proj.client_id = #fragg.idclient
                           AND ((CASE
                                   WHEN @P_Aggregate_By = 'Invoice' THEN
                                     CAST(inv.invoice_num AS VARCHAR(20))
                                   WHEN @P_Aggregate_By = 'CPJN' THEN
                                     ISNULL(CONVERT(VARCHAR, cliProd.prod_job_num + ' : '
                                                             + cliProd.description), '')
                                   WHEN @P_Aggregate_By = 'Project' THEN
                                     proj.proj_name
                                   WHEN @P_Aggregate_By = 'Employee' THEN
                                     #tmpkeys.ssn
                                   ELSE
                                     CAST(inv.invoice_num AS VARCHAR(20))
                                 END) = #fragg.aggregate_by_value)
	  LEFT JOIN #projnames projnames ON projnames.aggregate_by_value = #fragg.aggregate_by_value
	  AND projnames.idclient = #fragg.idclient
      GROUP      BY
        #fragg.aggregate_by_value,
        #fragg.idclient,
        #fragg.am_customer_num,
        #fragg.client_name,
        #fragg.client_type,
        ISNULL(projnames.proj_name,''),
        #fragg.job_number,
        #tmpkeys.ideor_employee,
        #tmpkeys.ssn,
        CONCAT('x-', SUBSTRING(#tmpkeys.ssn, 6, 4)),
        #tmpkeys.payee,
        loan_out.corp_name,
        loan_out.fed_id,
        #fragg.batches,
        IIF(@P_Aggregate_By = 'CPJN', ISNULL(cliProd.prod_job_num, ''), ''),
        IIF(@P_Aggregate_By = 'CPJN', ISNULL(cliProd.description, ''), ''),
        cli.client_id
		
      INSERT #tresult
      SELECT     billing.aggregate_by AS aggregate_by,
                 billing.aggregate_by_value,
                 MAX(office.process_center_name) AS process_center_name,
                 MAX(ISNULL(office.addr_line_1, '')) AS Addr_Line_1,
                 MAX(ISNULL(office.addr_line_2, '')) AS Addr_Line_2,
                 MAX(ISNULL(office.addr_city, '')) AS Addr_City,
                 MAX(ISNULL(office.addr_state, '')) AS Addr_State,
                 MAX(ISNULL(office.addr_zip, '')) AS Addr_Zip,
                 MAX(ISNULL(office.addr_country, '')) AS Addr_Country,
                 MAX(ISNULL(office.phone, '')) AS phone,
                 #fragg.idclient,
                 #fragg.am_customer_num,
                 #fragg.client_name,
                 #fragg.client_type,
                 ISNULL(projnames.proj_name,'') AS proj_name,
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
                   WHEN @P_Aggregate_By = 'Invoice'
                         OR @P_Aggregate_By = 'CPJN' THEN
                     inv_grp.invoice_group_id
                   ELSE
                     NULL
                 END AS idInvoice_group,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice'
                         OR @P_Aggregate_By = 'CPJN' THEN
                     inv_grp.pay_date
                   ELSE
                     NULL
                 END AS pay_date,
                 #fragg.invoice_numbers,
                 NULL AS union_id,
                 CASE
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                     ISNULL(CONVERT(VARCHAR, billing.aggregate_by_value), '')
                   ELSE
                     ''
                 END AS prod_job_num,
                 CASE
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                     ISNULL(CONVERT(VARCHAR, billing.clientprodjobnumdesc), '')
                   ELSE
                     ''
                 END AS prod_job_desc,
                 MIN(#fragg.min_work_date) AS min_work_date,
                 MAX(#fragg.max_work_date) AS max_work_date,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS corp_gross,
                 0 AS total_gross,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fica, 0))) AS tax_FICA,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_medi, 0))) AS tax_MEDI,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_fui, 0))) AS tax_FUI,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_sui, 0))) AS tax_SUI,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS fee_vac,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS fee_adv,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0))) AS fee_other,
                 SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS fee_handling,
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
      FROM #temp_3 billing
      INNER JOIN Capspay.Pr_Invoice inv ON billing.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON inv_grp.invoice_office_id = office.office_id
      INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
      INNER JOIN #fragg ON inv_grp.client_id = #fragg.idclient
                           AND billing.aggregate_by_value = #fragg.aggregate_by_value
	  LEFT JOIN #projnames projnames ON projnames.aggregate_by_value = #fragg.aggregate_by_value
	  AND projnames.idclient = #fragg.idclient
      GROUP      BY
        billing.aggregate_by,
        billing.aggregate_by_value,
        office.process_center_name,
        ISNULL(office.addr_line_1, ''),
        ISNULL(office.addr_line_2, ''),
        ISNULL(office.addr_city, ''),
        ISNULL(office.addr_state, ''),
        ISNULL(office.addr_zip, ''),
        ISNULL(office.addr_country, ''),
        ISNULL(office.phone, ''),
        #fragg.idclient,
        #fragg.am_customer_num,
        #fragg.client_name,
        #fragg.client_type,
        ISNULL(projnames.proj_name,''),
        #fragg.job_number,
        billing.fee_description,
        #fragg.batches,
        CASE
          WHEN @P_Aggregate_By = 'Invoice'
                OR @P_Aggregate_By = 'CPJN' THEN
            inv_grp.invoice_group_id
          ELSE
            NULL
        END,
        CASE
          WHEN @P_Aggregate_By = 'Invoice'
                OR @P_Aggregate_By = 'CPJN' THEN
            inv_grp.pay_date
          ELSE
            NULL
        END,
        #fragg.invoice_numbers,
        CASE
          WHEN @P_Aggregate_By = 'CPJN' THEN
            ISNULL(CONVERT(VARCHAR, billing.aggregate_by_value), '')
          ELSE
            ''
        END,
        CASE
          WHEN @P_Aggregate_By = 'CPJN' THEN
            ISNULL(CONVERT(VARCHAR, billing.clientprodjobnumdesc), '')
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

DECLARE @ig_totals_sp_call BIT=0;
	   IF OBJECT_ID('tempdb..#getInvoiceGroupTotalsByReport') IS NOT NULL
	  BEGIN

	  SELECT @ig_totals_sp_call=1
	  WHERE EXISTS(SELECT 1 FROM #getInvoiceGroupTotalsByReport WHERE gatherTotals=1);

	  END;

		IF(@ig_totals_sp_call=1 AND @P_Is_Gtn = 1)
		Begin
	  SELECT 
	  #tresult.idinvoice_group AS Invoice_Group_Id,
	  IIF(@P_Report_id=1,974,763) AS  Report_Id,
	  'CapsPay.rp_fringe_recap' AS SP_Name,
	  sum(total_gross+tax_fica+tax_medi+tax_fui+tax_sui+fee_wcomp+fee_phw+fee_vac+fee_adv+fee_other+fee_handling)AS Invoice_Total,
	  NULL AS Sub_Report_Id
	  FROM #tresult
	  GROUP BY #tresult.idinvoice_group;
	END ;
	ELSE
    BEGIN
    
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
             CASE WHEN corp_number IS NULL
				THEN ''
				ELSE
				CONCAT('xxxxx', SUBSTRING(corp_number, 6, 4)) END corp_number,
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
             logo_path,
             @V_Param_String AS params
      FROM   #tresult
      ORDER  BY
        client_name,
        CASE
          WHEN @P_Aggregate_By = 'Employee' THEN
            payee
          ELSE
            order_by_1
        END,
        order_by_1,
        order_by_2
		END;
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