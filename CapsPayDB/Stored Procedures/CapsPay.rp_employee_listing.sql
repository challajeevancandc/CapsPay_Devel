CREATE PROCEDURE [CapsPay].[rp_employee_listing]@P_Work_State             VARCHAR(Max),
                                                @P_Res_State              VARCHAR(5),
                                                @P_Office_Id              TINYINT,
                                                @P_Client_Id              VARCHAR(Max),
                                                @P_Project_Id             VARCHAR(Max),
                                                @P_Client_Prod_Job_Num_Id VARCHAR(Max),
                                                @P_Invoice_Date_From      DATE,
                                                @P_Invoice_Date_To        DATE,
                                                @P_Check_Date_From        DATE,
                                                @P_Check_Date_To          DATE,
                                                @P_Work_Date_From         DATE,
                                                @P_Work_Date_To           DATE,
                                                @P_Print_Days             SMALLINT,
                                                @P_Print_Hours            SMALLINT,
                                                @P_Print_Ytd              SMALLINT,
                                                @P_Aggregate_By           VARCHAR(50),
                                                @P_Order_By               VARCHAR(50),
                                                @P_Printparams            SMALLINT,
                                                @P_Eor_Id                 TINYINT,
                                                @P_User_Id                BIGINT,
												@P_pShowPII BIT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      IF isnull(@P_Eor_Id, '57') = '57' -- running from CR, not Application
        BEGIN
            SET @P_Work_State = NULL
            SET @P_Res_State = NULL
            SET @P_Office_Id = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Client_Prod_Job_Num_Id = '1'
            SET @P_Invoice_Date_From = '2014-02-02'
            SET @P_Invoice_Date_To = '2014-02-08'
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Print_Days = NULL
            SET @P_Print_Hours = NULL
            SET @P_Print_Ytd = NULL
            SET @P_Aggregate_By = 'Project'
            SET @P_Order_By = 'SSN'
            SET @P_Printparams = 1
            SET @P_Eor_Id = 1
            SET @P_User_Id = 1779
        END

      -- Development
      DECLARE @Paramstr VARCHAR(8000);
      DECLARE @Username VARCHAR(200);
      DECLARE @Eor VARCHAR(8000);
      DECLARE @Reporttitle VARCHAR(8000);
      DECLARE @Sql NVARCHAR(Max);

      --  -----------------------------------
      --  Parameter Temp tables
      --  -----------------------------------
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_state_code') IS NOT NULL
        DROP TABLE #tmp_state_code

      IF OBJECT_ID('tempdb..#tmp_res_code') IS NOT NULL
        DROP TABLE #tmp_res_code

      CREATE TABLE #tmp_state_code
        (
           state_code VARCHAR(2)
        )

      IF @P_Work_State IS NOT NULL
        BEGIN
            INSERT INTO #tmp_state_code
            SELECT      LTRIM(RTRIM(M.N.value('.[1]', 'varchar(8000)'))) AS state_code
            FROM        (SELECT CAST('<XMLRoot><RowData>'
                                     + REPLACE(@P_Work_State, ',', '</RowData><RowData>')
                                     + '</RowData></XMLRoot>' AS XML) AS x)t
            CROSS Apply X.nodes('/XMLRoot/RowData')m(N)
        END

      CREATE TABLE #tmp_res_code
        (
           res_code VARCHAR(2)
        )

      IF @P_Res_State IS NOT NULL
        BEGIN
            INSERT INTO #tmp_res_code
            SELECT      LTRIM(RTRIM(M.N.value('.[1]', 'varchar(8000)'))) AS state_code
            FROM        (SELECT CAST('<XMLRoot><RowData>'
                                     + REPLACE(@P_Res_State, ',', '</RowData><RowData>')
                                     + '</RowData></XMLRoot>' AS XML) AS x)t
            CROSS Apply X.nodes('/XMLRoot/RowData')m(N)
        END

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_client_Id Select '
                     + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      --CREATE TABLE #tmp_office_id
      --  (
      --     office_id INT
      --  )
      --IF @P_Office_Id IS NOT NULL
      --  BEGIN
      --      SET @Sql='INSERT INTO #tmp_office_id Select '
      --               + REPLACE(@P_Office_Id, ',', ' UNION ALL Select ')
      --      EXEC sp_executesql
      --        @Sql
      --  END
	  DROP TABLE IF EXISTS #tmp_client_prod_job_num_id
      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(15)
        )

      SET @Sql='INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
               + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_project_id Select '
                     + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @Paramstr = ''

      IF @P_Work_State IS NOT NULL
        BEGIN
            SET @Paramstr = @Paramstr + 'Work State: ' + @P_Work_State
        END

      IF @P_Res_State IS NOT NULL
        BEGIN
            SET @Paramstr = @Paramstr + 'Residence State: ' + @P_Res_State
        END

      IF @P_Office_Id IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Office: ', (SELECT process_center_name
                                                       FROM   Capspay.Ax_Office
                                                       WHERE  office_id = @P_Office_Id), ';  ')
      ELSE
        SET @Paramstr = @Paramstr + ';    '

      IF @P_Client_Id IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Client #: ', (SELECT     CONVERT(VARCHAR(Max), clc.am_customer_num)
                                                                    + ', '
                                                         FROM       Capspay.Cl_Client clc
                                                         INNER JOIN #tmp_client_id ON clc.client_id = #tmp_Client_Id.client_id
                                                         FOR Xml Path('')))

      IF @P_Project_Id IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Project: ', (SELECT     CONVERT(VARCHAR(Max), proj.proj_name) + ', '
                                                        FROM       Capspay.Cl_Project proj
                                                        INNER JOIN #tmp_project_id ON proj.project_id = #tmp_Project_Id.project_id
                                                        FOR Xml Path('')))

      IF @P_Client_Prod_Job_Num_Id IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Job : ', (SELECT DISTINCT
                                                                STUFF((SELECT DISTINCT
                                                                              concat(';', icl.prod_job_num)
                                                                       FROM   Capspay.Cl_Client_Prod_Job_Num icl
                                                                       JOIN   #tmp_client_prod_job_num_id ON #tmp_Client_Prod_Job_Num_Id.client_prod_job_num_id = icl.prod_job_num
                                                                       ORDER  BY
                                                                        concat(';', icl.prod_job_num)
                                                                       FOR Xml Path ('')), 1, 1, '') AS Prod_Job_Num), ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice Date: ', format(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @Paramstr = concat(@Paramstr, ' to ', format(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Check Date: ', format(CAST(@P_Check_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @Paramstr = concat(@Paramstr, ' to ', format(CAST(@P_Check_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Work Date: ', format(CAST(@P_Work_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @Paramstr = concat(@Paramstr, ' to ', format(CAST(@P_Work_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr =concat(@Paramstr, ';    ')
        END

      IF @P_Print_Days IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Include Days: ', (CASE @P_Print_Days
                                                               WHEN 1 THEN
                                                                 'Yes'
                                                               ELSE
                                                                 'No'
                                                             END), ';    ')

      IF @P_Print_Hours IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Include Hours: ', (CASE @P_Print_Hours
                                                                WHEN 1 THEN
                                                                  'Yes'
                                                                ELSE
                                                                  'No'
                                                              END), ';    ')

      IF @P_Print_Ytd IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Include YTD Amount: ', (CASE @P_Print_Ytd
                                                                     WHEN 1 THEN
                                                                       'Yes'
                                                                     ELSE
                                                                       'No'
                                                                   END), ';    ')

      IF @P_Aggregate_By IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF @P_Order_By IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Order By: ', @P_Order_By, ';    ')

      --  -----------------------------------
      --  Variables/Temp tables 
      --  -----------------------------------
      --
      --  variables 
      --
      IF(isnull((@P_Aggregate_By), '') = '')
        SET @P_Aggregate_By = 'Project'

      IF(isnull((@P_Aggregate_By), '') = '')
        SET @P_Aggregate_By = 'SSN'

      SET @Username = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                       FROM   Capspay.Sys_Security_User usr
                       WHERE  usr.security_user_id = @P_User_Id)
      SET @Eor = (SELECT corp_name
                  FROM   Capspay.Aa_Eor
                  WHERE  eor_id = @P_Eor_Id
                         AND is_deleted = 0)
      SET @Reporttitle = 'Customer Employee Listing'

      --
      IF OBJECT_ID('tempdb..#tmpKeysTC') IS NOT NULL
        DROP TABLE #tmpkeystc

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      --
      CREATE TABLE #tmpkeystc
        (
           idpay_sheet           BIGINT,
           idtimecard_header     BIGINT,
           idclient_prod_job_num BIGINT,
           work_days             DECIMAL(18, 0),
           actual_work_hours     DECIMAL(18, 2),
           pay_units             DECIMAL(18, 2),
           gross                 DECIMAL(18, 2)
        )

      CREATE TABLE #tmpkeys
        (
           am_customer_num       VARCHAR(50),
           client_name           VARCHAR(100),
           proj_name             VARCHAR(100),
           idclient_prod_job_num BIGINT,
           ideor_employee        BIGINT,
           ideor_loan_out_corp   BIGINT,
           idpay_sheet_max       BIGINT,
           pay_date_max          DATE,
           work_days             DECIMAL(18, 0),
           actual_work_hours     DECIMAL(18, 2),
           pay_units             DECIMAL(18, 2),
           gross                 DECIMAL(18, 2)
        )

      CREATE TABLE #tresult
        (
           ideor_employee BIGINT,
           ccustno        VARCHAR(50),
           ccustprdno     VARCHAR(50),
           cprddesc       VARCHAR(150),
           cssn           VARCHAR(15),
           cempname       VARCHAR(150),
           cgender        VARCHAR(1),
           cemail         VARCHAR(150),
           cphoneno       VARCHAR(20),  --#17045: match phone number field to table
           caddr1         VARCHAR(150),
           caddr2         VARCHAR(150),
           ccity          VARCHAR(150),
           cstate         VARCHAR(150),
           czip           VARCHAR(150),
           cfedid         VARCHAR(50),
           cempyco        VARCHAR(100),
           ccompany       VARCHAR(150),
           cjobname       VARCHAR(150),
           nytdamt        DECIMAL(16, 2),
           ndays          DECIMAL(10, 0),
           np001units     DECIMAL(16, 2),
           -- additional columns for AM variables
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      IF @P_Eor_Id IS NULL -- Crystal Verify
        BEGIN
            SELECT *
            FROM   #tresult

            RETURN
        END

      INSERT #tmpkeystc
      SELECT MAX(pay_sheet_id) AS idPay_sheet,
             timecard_header_id AS idTimecard_header,
             isnull(MAX(client_prod_job_num_id), 0) AS idclient_prod_job_num,
             CASE
               WHEN MAX(timecard_type) = 'HRC'
                    AND MAX(work_end_date) != MAX(work_start_date) THEN
                 DATEDIFF(Day, MAX(work_start_date), MAX(work_end_date))
                 + 1
               ELSE
                 COUNT(DISTINCT CASE
                                  WHEN isnull(is_actual_work, 0) != 0
                                        OR (rate_units = 'H'
                                            AND isnull(pay_units, 0) != 0) THEN
                                    work_start_date
                                  ELSE
                                    NULL
                                END)
             END AS work_days,
             SUM(CASE
                   WHEN isnull(is_actual_work, 0) != 0 THEN
                     actual_work_hours
                   ELSE
                     CASE
                       WHEN rate_units = 'H' THEN
                         isnull(pay_units, 0)
                       ELSE
                         0
                     END
                 END) AS actual_work_hours,
             SUM(CASE
                   WHEN rate_units = 'H' THEN
                     isnull(pay_units, 0)
                   ELSE
                     0
                 END) AS pay_units,
             SUM(isnull(pay_amount, 0)) AS gross
      FROM   (SELECT     tcHed.pay_sheet_id,
                         tcHed.timecard_header_id,
                         cliProd.client_prod_job_num_id,
                         tType.timecard_type,
                         tcHed.rate_units,
                         tcGross.work_start_date,
                         tcGross.work_end_date,
                         tcGross.is_actual_work,
                         tcGross.g_hours AS pay_units,
                         tcGross.actual_work_hours AS Actual_Work_Hours,
                         tcGross.g_gross AS pay_amount
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
                                                   AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client clc ON proj.client_id = clc.client_id
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_timecard_gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                              AND tcGross.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Type tType ON tcHed.timecard_type_id = tType.timecard_type_id
              LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(tcGross.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) =
                                                                   cliProd.client_prod_job_num_id
              LEFT JOIN CapsPay.Su_Location loc ON loc.Location_Id = tcGross.Location_Id AND loc.Is_Deleted=0
		    WHERE      inv_grp.eor_id = @P_Eor_Id
                         AND (@P_Client_Id IS NULL
                               OR (clc.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Check_Date_From IS NULL
                               OR (sheet.pay_date >= @P_Check_Date_From
                                   AND sheet.pay_date <= @P_Check_Date_To))
                         AND (@P_Project_Id IS NULL
                               OR (proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@P_Work_Date_From IS NULL
                               OR (tcGross.work_start_date >= @P_Work_Date_From
                                   AND tcGross.work_end_date <= @P_Work_Date_To))
                         AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR (cliProd.prod_job_num IN (SELECT *
                                                            FROM   #tmp_client_prod_job_num_id)))
                         AND (@P_Work_State IS NULL
                               OR (ISNULL(tcGross.work_state,loc.Loc_State) IN (SELECT *
                                                          FROM   #tmp_state_code)))
                         AND (@P_Res_State IS NULL
                               OR (eor_emp_addr.state IN (SELECT *
                                                          FROM   #tmp_res_code)))
                         AND inv_grp.is_sent_to_accounting = 1
                         AND inv_grp.is_deleted = 0
              UNION ALL
              SELECT     tcHed.pay_sheet_id,
                         tcHed.timecard_header_id,
                         cliProd.client_prod_job_num_id,
                         tType.timecard_type,
                         tcHed.rate_units,
                         expense.expense_date AS work_start_date,
                         expense.expense_date AS work_end_date,
                         0 AS Is_Actual_Work,
                         expense.expense_quantity AS pay_units,
                         0 AS Actual_Work_Hours,
                         expense.expense_amount AS pay_amount
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
                                                   AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client clc ON proj.client_id = clc.client_id
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                       AND expense.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Type tType ON tcHed.timecard_type_id = tType.timecard_type_id
              LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(expense.client_prod_job_num_id, batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) =
                                                                   cliProd.client_prod_job_num_id
              LEFT JOIN CapsPay.Su_Location loc ON loc.Location_Id = expense.Location_Id AND loc.Is_Deleted=0
		    WHERE      inv_grp.eor_id = @P_Eor_Id
                         AND (@P_Client_Id IS NULL
                               OR (clc.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Check_Date_From IS NULL
                               OR (sheet.pay_date >= @P_Check_Date_From
                                   AND sheet.pay_date <= @P_Check_Date_To))
                         AND (@P_Project_Id IS NULL
                               OR (proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@P_Work_Date_From IS NULL
                               OR (expense.expense_date >= @P_Work_Date_From
                                   AND expense.expense_date <= @P_Work_Date_To))
                         AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR (cliProd.prod_job_num IN (SELECT *
                                                            FROM   #tmp_client_prod_job_num_id)))
                         AND (@P_Work_State IS NULL
                               OR (ISNULL(loc.Loc_State,expense.work_state) IN (SELECT *
                                                          FROM   #tmp_state_code)))
                         AND (@P_Res_State IS NULL
                               OR (eor_emp_addr.state IN (SELECT *
                                                          FROM   #tmp_res_code)))
                         AND inv_grp.is_sent_to_accounting = 1
                         AND inv_grp.is_deleted = 0
              UNION ALL
              SELECT     tcHed.pay_sheet_id,
                         tcHed.timecard_header_id,
                         cliProd.client_prod_job_num_id,
                         tType.timecard_type,
                         tcHed.rate_units,
                         other.other_pay_date AS work_start_date,
                         other.other_pay_date AS work_end_date,
                         0 AS Is_Actual_Work,
                         other.other_pay_quantity AS pay_units,
                         0 AS Actual_Work_Hours,
                         other.other_pay_total_gross AS pay_amount
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
                                                   AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
              INNER JOIN Capspay.Cl_Client clc ON proj.client_id = clc.client_id
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.vw_Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                       AND other.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Type tType ON tcHed.timecard_type_id = tType.timecard_type_id
              LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
              LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON COALESCE(batch.client_prod_job_num_id, proj.client_prod_job_num_id, 0) = cliProd.client_prod_job_num_id
              LEFT JOIN CapsPay.Su_Location loc ON loc.Location_Id = tcHed.Location_Id AND loc.Is_Deleted=0
		    WHERE      inv_grp.eor_id = @P_Eor_Id
                         AND (@P_Client_Id IS NULL
                               OR (clc.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Check_Date_From IS NULL
                               OR (sheet.pay_date >= @P_Check_Date_From
                                   AND sheet.pay_date <= @P_Check_Date_To))
                         AND (@P_Project_Id IS NULL
                               OR (proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@P_Work_Date_From IS NULL
                               OR (other.other_pay_date >= @P_Work_Date_From
                                   AND other.other_pay_date <= @P_Work_Date_To))
                         AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR (cliProd.prod_job_num IN (SELECT *
                                                            FROM   #tmp_client_prod_job_num_id)))
                         AND (@P_Work_State IS NULL
                               OR (ISNULL(other.work_state,loc.Loc_State) IN (SELECT *
                                                        FROM   #tmp_state_code)))
                         AND (@P_Res_State IS NULL
                               OR (eor_emp_addr.state IN (SELECT *
                                                          FROM   #tmp_res_code)))
                         AND inv_grp.is_sent_to_accounting = 1
                         AND inv_grp.is_deleted = 0)zz
      GROUP  BY
        timecard_header_id

      --
      INSERT #tmpkeys
      SELECT     CASE
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     ''
                   ELSE
                     cli.am_customer_num
                 END AS am_customer_num,
                 CASE
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     ''
                   ELSE
                     cli.client_name
                 END AS Client_Name,
                 CASE
                   WHEN @P_Aggregate_By = 'Employee'
                         OR @P_Aggregate_By = 'Client' THEN
                     ''
                   ELSE
                     proj.proj_name
                 END AS Proj_Name,
                 isnull(cliProd.client_prod_job_num_id, 0) AS idclient_prod_job_num,
                 sheet.eor_employee_id AS ideor_employee,
                 sheet.eor_loan_out_corp_id AS ideor_loan_out_corp,
                 MAX(sheet.pay_sheet_id) AS idPay_sheet_max,-- most recent pay_sheet
                 MAX(inv_grp.pay_date) AS pay_date_max,-- last pay date
                 SUM(#tmpkeystc.work_days) AS work_days,
                 SUM(#tmpkeystc.actual_work_hours) AS actual_work_hours,
                 SUM(#tmpkeystc.pay_units) AS pay_units,
                 SUM(#tmpkeystc.gross) AS gross
      FROM       #tmpkeystc
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmpkeystc.idtimecard_header = tcHeader.timecard_header_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON tcHeader.batch_id = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON #tmpkeystc.idclient_prod_job_num = cliProd.client_prod_job_num_id
      GROUP      BY
        CASE
          WHEN @P_Aggregate_By = 'Employee' THEN
            ''
          ELSE
            cli.am_customer_num
        END,
        CASE
          WHEN @P_Aggregate_By = 'Employee' THEN
            ''
          ELSE
            cli.client_name
        END,
        CASE
          WHEN @P_Aggregate_By = 'Employee'
                OR @P_Aggregate_By = 'Client' THEN
            ''
          ELSE
            proj.proj_name
        END,
        isnull(cliProd.client_prod_job_num_id, 0),
        sheet.eor_employee_id,
        sheet.eor_loan_out_corp_id

      --  -----------------------------------
      --  output table 
      --  -----------------------------------
      INSERT #tresult
             (ideor_employee,
              ccustno,
              ccustprdno,
              cprddesc,
              cssn,
              cempname,
              cgender,
              cemail,
              cphoneno,
              caddr1,
              caddr2,
              ccity,
              cstate,
              czip,
              cfedid,
              cempyco,
              ccompany,
              cjobname,
              nytdamt,
              ndays,
              np001units,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     MAX(#tmpkeys.ideor_employee) AS ideor_employee,
                 MAX(#tmpkeys.am_customer_num) AS am_customer_num,
                 CASE
                   WHEN @P_Aggregate_By = 'CPJN'
                         OR @P_Client_Prod_Job_Num_Id IS NOT NULL THEN
                     MAX(cliProd.prod_job_num)
                   ELSE
                     ''
                 END AS prod_job_num,
                 CASE
                   WHEN @P_Aggregate_By = 'CPJN'
                         OR @P_Client_Prod_Job_Num_Id IS NOT NULL THEN
                     MAX(cliProd.description)
                   ELSE
                     ''
                 END AS description,
                 CASE WHEN ISNULL(@P_pShowPII, 0) = 0
                             THEN 'xxx-xx-'
                                  + CONVERT(VARCHAR(4), RIGHT(sheet.SSN,
                                                              4))
                             ELSE sheet.SSN
                        END AS cssn, 
				-- concat('xxx-xx-',RIGHT(sheet.ssn,4)),
                 concat((isnull(concat(MAX(sheet.last_name), ', '), '')), isnull(MAX(sheet.first_name), ''), (isnull(concat(' ', MAX(sheet.middle_initial)), ''))) AS employee_name,
                 MAX(mast.gender),
                 MAX(mast.email),
                 MAX(mast.phone1),
                 isnull(MAX(eor_emp_addr.addr_line_1), NULL),
                 isnull(CONVERT(VARCHAR, MAX(eor_emp_addr.addr_line_2)), ''),
                 isnull((MAX(eor_emp_addr.city)), ''),
                 isnull((MAX(eor_emp_addr.state)), ''),
                 isnull(CONVERT(VARCHAR, MAX(eor_emp_addr.zip)), ''),
                 loan_out.fed_id,
                 MAX(loan_out.corp_name) AS corp_name,
                 #tmpkeys.client_name,
                 CASE
                   WHEN @P_Aggregate_By = 'CPJN' THEN
                     ''
                   ELSE
                     #tmpkeys.proj_name
                 END AS Proj_Name,
                 SUM(#tmpkeys.gross) AS gross,
                 SUM(#tmpkeys.work_days) AS work_days,
                 SUM(CASE
                       WHEN #tmpkeys.actual_work_hours = 0 THEN
                         pay_units
                       ELSE
                         actual_work_hours
                     END) AS work_hours,
                 @Username AS AM_cReportUser,
                 @Eor AS AM_cCompany,
                 @Reporttitle AS AM_cTitle,
                 CASE
                   WHEN @P_Printparams = 1 THEN
                     @Paramstr
                   ELSE
                     ''
                 END
      FROM       #tmpkeys
      LEFT JOIN  Capspay.Ps_Pay_Sheet sheet ON #tmpkeys.idpay_sheet_max = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON #tmpkeys.ideor_employee = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON #tmpkeys.ideor_loan_out_corp = loan_out.eor_loan_out_corp_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON #tmpkeys.idclient_prod_job_num = cliProd.client_prod_job_num_id
      GROUP      BY
        #tmpkeys.client_name,
        CASE
          WHEN @P_Aggregate_By = 'CPJN' THEN
            ''
          ELSE
            #tmpkeys.proj_name
        END,
        --concat('xxx-xx-',RIGHT(sheet.ssn,4)),
		CASE WHEN ISNULL(@P_pShowPII, 0) = 0
                             THEN 'xxx-xx-'
                                  + CONVERT(VARCHAR(4), RIGHT(sheet.SSN,
                                                              4))
                             ELSE sheet.SSN
                        END ,
        loan_out.fed_id

      --  -----------------------------------
      --  final sorted resultset
      --  -----------------------------------
      SELECT *
      FROM   #tresult
      ORDER  BY
        ccompany,
        cjobname,
        ccustprdno,
        cprddesc,
        CASE
          WHEN @P_Order_By = 'SSN' THEN
            cssn
          ELSE
            cempname
        END,
        cempname,
        cfedid

      IF OBJECT_ID('tempdb..#tmpKeysTC') IS NOT NULL
      DROP TABLE #tmpkeystc

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
      DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
      DROP TABLE #tmp_office_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
      DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_state_code') IS NOT NULL
      DROP TABLE #tmp_state_code

      IF OBJECT_ID('tempdb..#tmp_res_code') IS NOT NULL
      DROP TABLE #tmp_res_code
  END 
