SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[rp_fringe_recap]
    @P_Office_Id VARCHAR(50),
    @P_Client_Id VARCHAR(MAX),
    @P_Project_Id VARCHAR(MAX),
    @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
    @P_Invoice_Group_Id_From VARCHAR(50),
    @P_Invoice_Group_Id_To VARCHAR(50),
    @P_Invoice_Num_From VARCHAR(50),
    @P_Invoice_Num_To VARCHAR(50),
    @P_Batch_From VARCHAR(20),
    @P_Batch_To VARCHAR(20),
    @P_Invoice_Date_From VARCHAR(30),
    @P_Invoice_Date_To VARCHAR(30),
    @P_Work_Date_From VARCHAR(30),
    @P_Work_Date_To VARCHAR(30),
    @P_Ssn_From VARCHAR(50),
    @P_Ssn_To VARCHAR(50),
    @P_Work_State VARCHAR(50),
    @P_Res_State VARCHAR(50),
    @P_Aggregate_By VARCHAR(50),
    @P_Eor BIGINT,
    @P_User_Id BIGINT,
    @P_Report_id INT, --1 for Fringe Recap Report (Fringe Totals by Employee)
                      --0 for Fringe Recap Report			
    @P_Is_Gtn BIT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    SET NOCOUNT ON;

    --DECLARE @P_Office_Id VARCHAR(8000) --VARBINARY(8000)
    DECLARE @Username VARCHAR(8000); --VARBINARY(8000)
    DECLARE @Eor VARCHAR(8000); --VARBINARY(8000)
    DECLARE @Logo_Path VARCHAR(8000); --VARBINARY(8000)
    DECLARE @Sql NVARCHAR(MAX);
    DECLARE @V_Param_String VARCHAR(MAX);

    DECLARE @Show_Proj_Name BIT = IIF(
                                      (
                                          @P_Batch_From IS NOT NULL
                                          OR @P_Invoice_Num_From IS NOT NULL
                                          OR @P_Invoice_Group_Id_From IS NOT NULL
                                          OR @P_Project_Id IS NOT NULL
                                      ),
                                      1,
                                      0);

    IF ISNULL(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from dev IDE, not Application
    BEGIN
        SET @P_Office_Id = NULL;
        SET @P_Client_Id = NULL;
        SET @P_Project_Id = NULL;
        SET @P_Client_Prod_Job_Num_Id = NULL;
        SET @P_Invoice_Group_Id_From = NULL;
        SET @P_Invoice_Group_Id_To = NULL;
        SET @P_Invoice_Num_From = NULL;
        SET @P_Invoice_Num_To = NULL;
        SET @P_Batch_From = 80515;
        SET @P_Batch_To = 80515;
        SET @P_Ssn_From = NULL;
        SET @P_Ssn_To = NULL;
        SET @P_Invoice_Date_From = NULL;
        SET @P_Invoice_Date_To = NULL;
        SET @P_Work_Date_From = NULL;
        SET @P_Work_Date_To = NULL;
        SET @P_Aggregate_By = 'Invoice';
        SET @P_Eor = '1';
        SET @P_User_Id = 1799;
    END;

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
    IF @P_Invoice_Group_Id_To IS NULL
        SET @P_Invoice_Group_Id_To = @P_Invoice_Group_Id_From;
    IF @P_Invoice_Num_To IS NULL
        SET @P_Invoice_Num_To = @P_Invoice_Num_From;
    IF @P_Batch_To IS NULL
        SET @P_Batch_To = @P_Batch_From;
    IF @P_Ssn_To IS NULL
        SET @P_Ssn_To = @P_Ssn_From;

    --  ---------------------------
    --  check parameters
    --  ---------------------------
    IF ISNULL((@P_Aggregate_By), '') = ''
        SET @P_Aggregate_By = 'Invoice';

    IF ISNULL((@P_Client_Prod_Job_Num_Id), '') != ''
        SET @P_Aggregate_By = 'CPJN';

    --
    --  Variables 
    ----
    --SET @P_Office_Id =(SELECT office_id
    --                FROM   Capspay.Ax_Office
    --                WHERE  process_center_name = @P_Office_Id
    --                       AND is_deleted = 0)
    SET @Username =
    (
        SELECT CONCAT(ISNULL((usr.First_Name), ''), ' ', ISNULL((usr.Last_Name), ''))
        FROM CapsPay.Sys_Security_User usr
        WHERE usr.Security_User_Id = @P_User_Id
    );
    SET @Eor =
    (
        SELECT Corp_Name
        FROM CapsPay.Aa_Eor
        WHERE Eor_Id = @P_Eor
              AND Is_Deleted = 0
    );

    --  ---------------------------
    --  Temp tables
    --  ---------------------------
    IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

    IF OBJECT_ID('tempdb..#FRAgg') IS NOT NULL
        DROP TABLE #fragg;

    IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice;

    IF OBJECT_ID('tempdb..#tmpBilling') IS NOT NULL
        DROP TABLE #tmpbilling;

    IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross;

    IF OBJECT_ID('tempdb..#tmpBatchFees') IS NOT NULL
        DROP TABLE #tmpbatchfees;

    IF OBJECT_ID('tempdb..#tmpKeysBatch') IS NOT NULL
        DROP TABLE #tmpkeysbatch;

    IF OBJECT_ID('tempdb..#tmpTCDef') IS NOT NULL
        DROP TABLE #tmptcdef;

    IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult;

    IF OBJECT_ID('tempdb..#tmp_Client_Id') IS NOT NULL
        DROP TABLE #tmp_client_id;

    IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL
        DROP TABLE #tmp_project_id;

    IF OBJECT_ID('tempdb..#tmp_Client_Prod_Job_Num_Id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id;

    IF OBJECT_ID('tempdb..#tmp_Work_States') IS NOT NULL
        DROP TABLE #tmp_work_states;

    CREATE TABLE #tmpkeys
    (
        idclient BIGINT,
        idinvoice BIGINT,
        idbatch BIGINT,
        idclient_prod_job_num BIGINT,
        idtimecard_header BIGINT,
        idunionlocal BIGINT,
        --idScheduleOccupation  INT,
        min_work_date DATE,
        max_work_date DATE,
        idproject_employee BIGINT,
        ideor_employee BIGINT,
        ssn VARCHAR(20),
        payee VARCHAR(255),
        ideor_loan_out_corp BIGINT
    );

    CREATE TABLE #tmptcdef
    (
        idtimecard_header BIGINT,
        idclient_prod_job_num BIGINT
    );

    CREATE TABLE #tmpbilling
    (
        idtimecard_header BIGINT,
        idclient_prod_job_num BIGINT,
        idunionlocal BIGINT,
        billing_state VARCHAR(1000),
        tax_fica DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_medi DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_fui DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_sui DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        tax_other DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_wcomp DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_phw DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_vac DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_adv DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_other DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL,
        fee_handling DECIMAL(18, 2)
            DEFAULT '0.00' NOT NULL
    );

    CREATE TABLE #fragg
    (
        idclient BIGINT,
        client_name VARCHAR(100),
        am_customer_num VARCHAR(50),
        client_type VARCHAR(8000),
        aggregate_by VARCHAR(50),
        aggregate_by_value VARCHAR(100),
        min_work_date DATE,
        max_work_date DATE,
        proj_name VARCHAR(8000),
        job_number VARCHAR(8000),
        invoice_numbers VARCHAR(8000),
        batches VARCHAR(8000)
    );

    CREATE TABLE #tmp_client_id
    (
        client_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    CREATE TABLE #tmp_project_id
    (
        project_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_project_id Select ' + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    CREATE TABLE #tmp_client_prod_job_num_id
    (
        client_prod_job_num_id VARCHAR(15)
    );

    SET @Sql
        = N'INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
          + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;


    --  WorkState can be comma-separated list
    --  Convert to temp table
    CREATE TABLE #tmp_work_states
    (
        paramvalue VARCHAR(50)
    );

    IF @P_Work_State IS NOT NULL
    BEGIN
        SET @Sql
            = N'INSERT INTO #tmp_Work_States Select ' + N'''' + REPLACE(@P_Work_State, ',', ''' UNION ALL SELECT ''')
              + N'''';

        EXECUTE (@Sql);
    END;
    IF @P_Office_Id IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(   @V_Param_String,
                                        'Office: ',
                              (
                                  SELECT Process_Center_Name
                                  FROM CapsPay.Ax_Office
                                  WHERE Office_Id = @P_Office_Id
                              ),
                                        ';    '
                                    );
    END;

    IF @P_Client_Id IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(   @V_Param_String,
                                        'Client : ',
                              (
                                  SELECT STUFF(
                                         (
                                             SELECT DISTINCT
                                                    CONCAT(';', icl.Am_Customer_Num)
                                             FROM CapsPay.Cl_Client icl
                                                 JOIN #tmp_client_id
                                                     ON #tmp_client_id.client_id = icl.Client_Id
                                             ORDER BY CONCAT(';', icl.Am_Customer_Num)
                                             FOR XML PATH('')
                                         ),
                                         1,
                                         1,
                                         ''
                                              ) AS Client_name
                              ),
                                        ';    '
                                    );
    END;

    IF @P_Project_Id IS NOT NULL
    BEGIN
        SET @V_Param_String
            = CONCAT(
                        @V_Param_String,
                        'Project : ',
                        REPLACE(
                        (
                            SELECT DISTINCT
                                   STUFF(
                                   (
                                       SELECT DISTINCT
                                              CONCAT(';', icl.Proj_Name)
                                       FROM CapsPay.Cl_Project icl
                                           JOIN #tmp_project_id
                                               ON #tmp_project_id.project_id = icl.Project_Id
                                       ORDER BY CONCAT(';', icl.Proj_Name)
                                       FOR XML PATH('')
                                   ),
                                   1,
                                   1,
                                   ''
                                        ) AS Proj_Name
                        ),
                        '&amp;',
                        '&'
                               ),
                        ';    '
                    );
    END;

    IF @P_Client_Prod_Job_Num_Id IS NOT NULL
    BEGIN
        SET @V_Param_String
            = CONCAT(   @V_Param_String,
                        'Job : ',
              (
                  SELECT DISTINCT
                         STUFF(
                         (
                             SELECT DISTINCT
                                    CONCAT(';', icl.Prod_Job_Num)
                             FROM CapsPay.Cl_Client_Prod_Job_Num icl
                                 JOIN #tmp_client_prod_job_num_id
                                     ON #tmp_client_prod_job_num_id.client_prod_job_num_id = icl.Prod_Job_Num
                             ORDER BY CONCAT(';', icl.Prod_Job_Num)
                             FOR XML PATH('')
                         ),
                         1,
                         1,
                         ''
                              ) AS Prod_Job_Num
              ),
                        ';    '
                    );
    END;

    IF @P_Invoice_Group_Id_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice Group : ', CONVERT(VARCHAR, @P_Invoice_Group_Id_From));

        IF @P_Invoice_Group_Id_To IS NOT NULL
           AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR, @P_Invoice_Group_Id_To));
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Invoice_Num_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice : ', CONVERT(VARCHAR, @P_Invoice_Num_From));

        IF @P_Invoice_Num_To IS NOT NULL
           AND @P_Invoice_Num_To != @P_Invoice_Num_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR, @P_Invoice_Num_To));
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Batch_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'Batch : ', CONVERT(VARCHAR, @P_Batch_From));

        IF @P_Batch_From IS NOT NULL
           AND @P_Batch_From != @P_Batch_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', CONVERT(VARCHAR, @P_Batch_From));
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Ssn_From IS NOT NULL
    BEGIN
        SET @V_Param_String = CONCAT(@V_Param_String, 'SSN : ', @P_Ssn_From);

        IF @P_Ssn_To IS NOT NULL
           AND @P_Ssn_To != @P_Ssn_From
            SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Ssn_To);
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Invoice_Date_From IS NOT NULL
    BEGIN
        SET @V_Param_String
            = CONCAT(@V_Param_String, 'Invoice Date : ', FORMAT(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'));

        IF @P_Invoice_Date_To IS NOT NULL
           AND @P_Invoice_Date_To != @P_Invoice_Date_From
            SET @V_Param_String
                = CONCAT(@V_Param_String, ' to ', FORMAT(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Work_Date_From IS NOT NULL
    BEGIN
        SET @V_Param_String
            = CONCAT(@V_Param_String, 'Work Date : ', FORMAT(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'));

        IF @P_Work_Date_To IS NOT NULL
           AND @P_Work_Date_To != @P_Work_Date_From
            SET @V_Param_String
                = CONCAT(@V_Param_String, ' to ', FORMAT(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @V_Param_String = CONCAT(@V_Param_String, ';    ');
    END;

    IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Aggregate By: ', @P_Aggregate_By, ';    ');

    IF @P_Work_State IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Work State : ', @P_Work_State, ';    ');

    IF @P_Res_State IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Res State : ', @P_Res_State, ';    ');

    --
    -- Keys
    --
    INSERT #tmpkeys
    SELECT idclient,
           idInvoice,
           idbatch,
           idclient_prod_job_num,
           idtimecard_header,
           idunionlocal,
           --idScheduleOccupation,
           MIN(min_work_date) min_work_date,
           MAX(max_work_date) max_work_date,
           idproject_employee,
           ideor_employee,
           SSN,
           payee,
           ideor_loan_out_corp
    FROM
    (
        SELECT cli.Client_Id AS idclient,
               inv.Invoice_Id AS idInvoice,
               batch.Batch_Id AS idbatch,
               ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
               tcHed.Timecard_Header_Id AS idtimecard_header,
               tcHed.Union_Local_Id AS idunionlocal,
               --gross.schedule_occupation_id AS idScheduleOccupation,
               MIN(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, gross.Work_Start_Date)) AS min_work_date,
               MAX(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, gross.Work_End_Date)) AS max_work_date,
               tcHed.Project_Employee_Id AS idproject_employee,
               sheet.Eor_Employee_Id AS ideor_employee,
               sheet.Ssn AS SSN,
               CONCAT(
                         ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                         ISNULL(sheet.First_Name, ''),
                         ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                     ) AS payee,
               sheet.Eor_Loan_Out_Corp_Id AS ideor_loan_out_corp
        FROM CapsPay.Pr_Invoice_Group inv_grp
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch batch
                ON inv.Invoice_Id = batch.Invoice_Id
                   AND batch.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON batch.Project_Id = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cli
                ON proj.Client_Id = cli.Client_Id
            INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                ON batch.Batch_Id = tcHed.Batch_Id
                   AND tcHed.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Gross gross
                ON tcHed.Timecard_Header_Id = gross.Timecard_Header_Id
                   AND gross.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
                ON tcHed.Timecard_Header_Id = tcAdjust.Timecard_Header_Id
                   AND tcAdjust.Is_Deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                   AND sheet.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                ON COALESCE(gross.Client_Prod_Job_Num_Id, batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
            LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp
                ON sheet.Eor_Employee_Address_Res_Id = eor_emp.Eor_Employee_Address_Id
        WHERE (
                  inv_grp.Eor_Id = @P_Eor
                  AND
                  (
                      @P_Invoice_Group_Id_From IS NULL
                      OR
                      (
                          inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                          AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To
                      )
                  )
                  AND
                  (
                      @P_Invoice_Num_From IS NULL
                      OR
                      (
                          inv.Invoice_Num >= @P_Invoice_Num_From
                          AND inv.Invoice_Num <= @P_Invoice_Num_To
                      )
                  )
                  AND
                  (
                      @P_Office_Id IS NULL
                      OR (batch.Office_Id = @P_Office_Id)
                  )
                  AND
                  (
                      @P_Client_Id IS NULL
                      OR (cli.Client_Id IN
                          (
                              SELECT * FROM #tmp_client_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Project_Id IS NULL
                      OR
                      (
                          @P_Project_Id IS NULL
                          OR (proj.Project_Id IN
                              (
                                  SELECT * FROM #tmp_project_id
                              )
                             )
                      )
                  )
                  AND
                  (
                      @P_Client_Prod_Job_Num_Id IS NULL
                      OR (cliProd.Prod_Job_Num IN
                          (
                              SELECT * FROM #tmp_client_prod_job_num_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Batch_From IS NULL
                      OR
                      (
                          batch.Batch_Id >= @P_Batch_From
                          AND batch.Batch_Id <= @P_Batch_To
                      )
                  )
                  AND
                  (
                      @P_Invoice_Date_From IS NULL
                      OR
                      (
                          inv_grp.Pay_Date >= @P_Invoice_Date_From
                          AND inv_grp.Pay_Date <= @P_Invoice_Date_To
                      )
                  )
                  AND
                  (
                      @P_Work_Date_From IS NULL
                      OR
                      (
                          gross.Work_Start_Date >= @P_Work_Date_From
                          AND gross.Work_Start_Date <= @P_Work_Date_To
                      )
                  )
                  AND
                  (
                      @P_Ssn_From IS NULL
                      OR
                      (
                          sheet.Ssn >= @P_Ssn_From
                          AND sheet.Ssn <= @P_Ssn_To
                      )
                  )
                  AND
                  (
                      @P_Work_State IS NULL
                      OR (gross.Work_State IN
                          (
                              SELECT * FROM #tmp_work_states
                          )
                         )
                  )
                  AND
                  (
                      @P_Res_State IS NULL
                      OR (eor_emp.State = @P_Res_State)
                  )
                  AND
                  (
                      inv_grp.Is_Sent_To_Accounting = 1
                      OR
                      (
                          (
                              @P_Invoice_Group_Id_From IS NOT NULL
                              AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To
                          )
                          OR
                          (
                              @P_Invoice_Num_From IS NOT NULL
                              AND @P_Invoice_Num_From = @P_Invoice_Num_To
                          )
                          OR
                          (
                              @P_Batch_From IS NOT NULL
                              AND @P_Batch_From = @P_Batch_To
                          )
                      )
                  )
                  AND inv_grp.Is_Deleted = 0
              )
        GROUP BY cli.Client_Id,
                 inv.Invoice_Id,
                 batch.Batch_Id,
                 ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
                 tcHed.Timecard_Header_Id,
                 tcHed.Union_Local_Id,
                 --gross.schedule_occupation_id,
                 tcHed.Project_Employee_Id,
                 sheet.Eor_Employee_Id,
                 sheet.Ssn,
                 CONCAT(
                           ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                           ISNULL(sheet.First_Name, ''),
                           ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                       ),
                 sheet.Eor_Loan_Out_Corp_Id
        UNION ALL
        --Expenses
        SELECT cli.Client_Id AS idclient,
               inv.Invoice_Id AS idInvoice,
               batch.Batch_Id AS idbatch,
               ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
               tcHed.Timecard_Header_Id AS idtimecard_header,
               tcHed.Union_Local_Id AS idunionlocal,
               --expense.schedule_occupation_id AS idScheduleOccupation,
               MIN(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, expense.Expense_Date)) AS min_work_date,
               MAX(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, expense.Expense_Date)) AS max_work_date,
               tcHed.Project_Employee_Id AS idproject_employee,
               sheet.Eor_Employee_Id AS ideor_employee,
               sheet.Ssn AS SSN,
               CONCAT(
                         ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                         ISNULL(sheet.First_Name, ''),
                         ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                     ) AS payee,
               sheet.Eor_Loan_Out_Corp_Id AS ideor_loan_out_corp
        FROM CapsPay.Pr_Invoice_Group inv_grp
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch batch
                ON inv.Invoice_Id = batch.Invoice_Id
                   AND batch.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON batch.Project_Id = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cli
                ON proj.Client_Id = cli.Client_Id
            INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                ON batch.Batch_Id = tcHed.Batch_Id
                   AND tcHed.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Expense expense
                ON tcHed.Timecard_Header_Id = expense.Timecard_Header_Id
                   AND expense.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
                ON tcHed.Timecard_Header_Id = tcAdjust.Timecard_Header_Id
                   AND tcAdjust.Is_Deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                   AND sheet.Is_Deleted = 0
            LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp
                ON sheet.Eor_Employee_Address_Res_Id = eor_emp.Eor_Employee_Address_Id
            LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                ON COALESCE(
                               expense.Client_Prod_Job_Num_Id,
                               batch.Client_Prod_Job_Num_Id,
                               proj.Client_Prod_Job_Num_Id,
                               0
                           ) = cliProd.Client_Prod_Job_Num_Id
        WHERE (
                  inv_grp.Eor_Id = @P_Eor
                  AND
                  (
                      @P_Invoice_Group_Id_From IS NULL
                      OR
                      (
                          inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                          AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To
                      )
                  )
                  AND
                  (
                      @P_Invoice_Num_From IS NULL
                      OR
                      (
                          inv.Invoice_Num >= @P_Invoice_Num_From
                          AND inv.Invoice_Num <= @P_Invoice_Num_To
                      )
                  )
                  AND
                  (
                      @P_Office_Id IS NULL
                      OR (batch.Office_Id = @P_Office_Id)
                  )
                  AND
                  (
                      @P_Client_Id IS NULL
                      OR (cli.Client_Id IN
                          (
                              SELECT * FROM #tmp_client_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Project_Id IS NULL
                      OR (proj.Project_Id IN
                          (
                              SELECT * FROM #tmp_project_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Client_Prod_Job_Num_Id IS NULL
                      OR (cliProd.Prod_Job_Num IN
                          (
                              SELECT * FROM #tmp_client_prod_job_num_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Batch_From IS NULL
                      OR
                      (
                          batch.Batch_Id >= @P_Batch_From
                          AND batch.Batch_Id <= @P_Batch_To
                      )
                  )
                  AND
                  (
                      @P_Invoice_Date_From IS NULL
                      OR
                      (
                          inv_grp.Pay_Date >= @P_Invoice_Date_From
                          AND inv_grp.Pay_Date <= @P_Invoice_Date_To
                      )
                  )
                  AND
                  (
                      @P_Work_Date_From IS NULL
                      OR
                      (
                          expense.Expense_Date >= @P_Work_Date_From
                          AND expense.Expense_Date <= @P_Work_Date_To
                      )
                  )
                  AND
                  (
                      @P_Ssn_From IS NULL
                      OR
                      (
                          sheet.Ssn >= @P_Ssn_From
                          AND sheet.Ssn <= @P_Ssn_To
                      )
                  )
                  AND
                  (
                      @P_Work_State IS NULL
                      OR (expense.Work_State IN
                          (
                              SELECT * FROM #tmp_work_states
                          )
                         )
                  )
                  AND
                  (
                      @P_Res_State IS NULL
                      OR (eor_emp.State = @P_Res_State)
                  )
                  AND
                  (
                      inv_grp.Is_Sent_To_Accounting = 1
                      OR
                      (
                          (
                              @P_Invoice_Group_Id_From IS NOT NULL
                              AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To
                          )
                          OR
                          (
                              @P_Invoice_Num_From IS NOT NULL
                              AND @P_Invoice_Num_From = @P_Invoice_Num_To
                          )
                          OR
                          (
                              @P_Batch_From IS NOT NULL
                              AND @P_Batch_From = @P_Batch_To
                          )
                      )
                  )
                  AND inv_grp.Is_Deleted = 0
              )
        GROUP BY cli.Client_Id,
                 inv.Invoice_Id,
                 batch.Batch_Id,
                 ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
                 tcHed.Timecard_Header_Id,
                 tcHed.Union_Local_Id,
                 --expense.schedule_occupation_id,
                 tcHed.Project_Employee_Id,
                 sheet.Eor_Employee_Id,
                 sheet.Ssn,
                 CONCAT(
                           ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                           ISNULL(sheet.First_Name, ''),
                           ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                       ),
                 sheet.Eor_Loan_Out_Corp_Id
        UNION ALL
        --Other Pay
        SELECT cli.Client_Id AS idclient,
               inv.Invoice_Id AS idInvoice,
               batch.Batch_Id AS idbatch,
               '' AS idclient_prod_job_num,
               tcHed.Timecard_Header_Id AS idtimecard_header,
               tcHed.Union_Local_Id AS idunionlocal,
               --other.schedule_occupation_id AS idScheduleOccupation,
               MIN(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, other.Other_Pay_Date)) AS min_work_date,
               MAX(IIF(tcAdjust.Is_Negative_Adjustment = 1, NULL, other.Other_Pay_Date)) AS max_work_date,
               tcHed.Project_Employee_Id AS idproject_employee,
               sheet.Eor_Employee_Id AS ideor_employee,
               sheet.Ssn AS SSN,
               CONCAT(
                         ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                         ISNULL(sheet.First_Name, ''),
                         ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                     ) AS payee,
               sheet.Eor_Loan_Out_Corp_Id AS ideor_loan_out_corp
        FROM CapsPay.Pr_Invoice_Group inv_grp
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch batch
                ON inv.Invoice_Id = batch.Invoice_Id
                   AND batch.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON batch.Project_Id = proj.Project_Id
            INNER JOIN CapsPay.Cl_Client cli
                ON proj.Client_Id = cli.Client_Id
            INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                ON batch.Batch_Id = tcHed.Batch_Id
                   AND tcHed.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Other_Pay other
                ON tcHed.Timecard_Header_Id = other.Timecard_Header_Id
                   AND other.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdjust
                ON tcHed.Timecard_Header_Id = tcAdjust.Timecard_Header_Id
                   AND tcAdjust.Is_Deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                   AND sheet.Is_Deleted = 0
            LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp
                ON sheet.Eor_Employee_Address_Res_Id = eor_emp.Eor_Employee_Address_Id
            LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                ON COALESCE(batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
        WHERE (
                  inv_grp.Eor_Id = @P_Eor
                  AND
                  (
                      @P_Invoice_Group_Id_From IS NULL
                      OR
                      (
                          inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                          AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To
                      )
                  )
                  AND
                  (
                      @P_Invoice_Num_From IS NULL
                      OR
                      (
                          inv.Invoice_Num >= @P_Invoice_Num_From
                          AND inv.Invoice_Num <= @P_Invoice_Num_To
                      )
                  )
                  AND
                  (
                      @P_Office_Id IS NULL
                      OR (batch.Office_Id = @P_Office_Id)
                  )
                  AND
                  (
                      @P_Client_Id IS NULL
                      OR (cli.Client_Id IN
                          (
                              SELECT * FROM #tmp_client_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Project_Id IS NULL
                      OR (proj.Project_Id IN
                          (
                              SELECT * FROM #tmp_project_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Client_Prod_Job_Num_Id IS NULL
                      OR (cliProd.Prod_Job_Num >= @P_Client_Prod_Job_Num_Id)
                  )
                  AND
                  (
                      @P_Batch_From IS NULL
                      OR
                      (
                          batch.Batch_Id >= @P_Batch_From
                          AND batch.Batch_Id <= @P_Batch_To
                      )
                  )
                  AND
                  (
                      @P_Invoice_Date_From IS NULL
                      OR
                      (
                          inv_grp.Pay_Date >= @P_Invoice_Date_From
                          AND inv_grp.Pay_Date <= @P_Invoice_Date_To
                      )
                  )
                  AND
                  (
                      @P_Work_Date_From IS NULL
                      OR
                      (
                          other.Other_Pay_Date >= @P_Work_Date_From
                          AND other.Other_Pay_Date <= @P_Work_Date_To
                      )
                  )
                  AND
                  (
                      @P_Ssn_From IS NULL
                      OR
                      (
                          sheet.Ssn >= @P_Ssn_From
                          AND sheet.Ssn <= @P_Ssn_To
                      )
                  )
                  AND
                  (
                      @P_Work_State IS NULL
                      OR (other.Work_State IN
                          (
                              SELECT * FROM #tmp_work_states
                          )
                         )
                  )
                  AND
                  (
                      @P_Res_State IS NULL
                      OR (eor_emp.State = @P_Res_State)
                  )
                  AND
                  (
                      inv_grp.Is_Sent_To_Accounting = 1
                      OR
                      (
                          (
                              @P_Invoice_Group_Id_From IS NOT NULL
                              AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To
                          )
                          OR
                          (
                              @P_Invoice_Num_From IS NOT NULL
                              AND @P_Invoice_Num_From = @P_Invoice_Num_To
                          )
                          OR
                          (
                              @P_Batch_From IS NOT NULL
                              AND @P_Batch_From = @P_Batch_To
                          )
                      )
                  )
                  AND inv_grp.Is_Deleted = 0
              )
        GROUP BY cli.Client_Id,
                 inv.Invoice_Id,
                 batch.Batch_Id,
                 tcHed.Timecard_Header_Id,
                 tcHed.Union_Local_Id,
                 --other.schedule_occupation_id,
                 tcHed.Project_Employee_Id,
                 sheet.Eor_Employee_Id,
                 sheet.Ssn,
                 CONCAT(
                           ISNULL(CONCAT(sheet.Last_Name, ', '), ''),
                           ISNULL(sheet.First_Name, ''),
                           ISNULL(CONCAT(' ', sheet.Middle_Initial), '')
                       ),
                 sheet.Eor_Loan_Out_Corp_Id
    ) zz
    GROUP BY idclient,
             idInvoice,
             idbatch,
             idclient_prod_job_num,
             idtimecard_header,
             idunionlocal,
             --idScheduleOccupation,
             idproject_employee,
             ideor_employee,
             SSN,
             payee,
             ideor_loan_out_corp
    UNION ALL
    --fee only batches
    SELECT clc.Client_Id AS idclient,
           inv.Invoice_Id AS idInvoice,
           batch.Batch_Id AS idbatch,
           ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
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
    FROM CapsPay.Pr_Invoice_Group inv_grp
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch batch
            ON inv.Invoice_Id = batch.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON batch.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Cl_Client clc
            ON proj.Client_Id = clc.Client_Id
        LEFT JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Batch_Id = batch.Batch_Id
               AND tch.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON COALESCE(batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
    WHERE (
              inv_grp.Eor_Id = @P_Eor
              AND
              (
                  @P_Invoice_Group_Id_From IS NULL
                  OR
                  (
                      inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From
                      AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To
                  )
              )
              AND
              (
                  @P_Invoice_Num_From IS NULL
                  OR
                  (
                      inv.Invoice_Num >= @P_Invoice_Num_From
                      AND inv.Invoice_Num <= @P_Invoice_Num_To
                  )
              )
              AND
              (
                  @P_Office_Id IS NULL
                  OR (batch.Office_Id = @P_Office_Id)
              )
              AND
              (
                  @P_Client_Id IS NULL
                  OR (clc.Client_Id IN
                      (
                          SELECT * FROM #tmp_client_id
                      )
                     )
              )
              AND
              (
                  @P_Project_Id IS NULL
                  OR (proj.Project_Id IN
                      (
                          SELECT * FROM #tmp_project_id
                      )
                     )
              )
              AND
              (
                  @P_Client_Prod_Job_Num_Id IS NULL
                  OR (cliProd.Prod_Job_Num IN
                      (
                          SELECT * FROM #tmp_client_prod_job_num_id
                      )
                     )
              )
              AND
              (
                  @P_Batch_From IS NULL
                  OR
                  (
                      batch.Batch_Id >= @P_Batch_From
                      AND batch.Batch_Id <= @P_Batch_To
                  )
              )
              AND
              (
                  @P_Invoice_Date_From IS NULL
                  OR
                  (
                      inv_grp.Pay_Date >= @P_Invoice_Date_From
                      AND inv_grp.Pay_Date <= @P_Invoice_Date_To
                  )
              )
              AND
              (
                  inv_grp.Is_Sent_To_Accounting = 1
                  OR
                  (
                      (
                          @P_Invoice_Group_Id_From IS NOT NULL
                          AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To
                      )
                      OR
                      (
                          @P_Invoice_Num_From IS NOT NULL
                          AND @P_Invoice_Num_From = @P_Invoice_Num_To
                      )
                      OR
                      (
                          @P_Batch_From IS NOT NULL
                          AND @P_Batch_From = @P_Batch_To
                      )
                  )
              )
              AND tch.Timecard_Header_Id IS NULL
              AND
              (
                  @P_Ssn_From IS NULL
                  AND @P_Work_State IS NULL
                  AND @P_Res_State IS NULL
              )
              AND inv_grp.Is_Deleted = 0
          );

    UPDATE tk
    SET tk.payee = CONCAT(tk.payee, '*', '')
    FROM #tmpkeys tk
        JOIN CapsPay.Eo_Eor_Employee emp
            ON tk.ideor_employee = emp.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Payment pay
            ON pay.Eor_Employee_Id = emp.Eor_Employee_Id
               AND pay.Is_Deleted = 0
    WHERE ISNULL(emp.Is_Direct_Deposit, 0) = 1
          AND ISNULL(pay.Is_Paperless_Check_Stub, 0) = 1;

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
           SUM(CONVERT(   DECIMAL(18, 2),
                          CASE
                              WHEN ISNULL(is_corp, 0) = 0
                                   AND ISNULL(Is_Taxable, 1) = 1
                                   AND NOT (
                                               ISNULL(Is_Holiday, 0) = 1
                                               OR ISNULL(Is_Vacation, 0) = 1
                                           ) THEN
                                  ISNULL(pay_amount, 0)
                              ELSE
                                  0
                          END
                      )
              ) AS taxable_gross,
           SUM(CONVERT(   DECIMAL(18, 2),
                          CASE
                              WHEN ISNULL(Is_Taxable, 1) = 0
                                   AND NOT (
                                               ISNULL(Is_Holiday, 0) = 1
                                               OR ISNULL(Is_Vacation, 0) = 1
                                           ) THEN
                                  ISNULL(pay_amount, 0)
                              ELSE
                                  0
                          END
                      )
              ) AS nontaxable_gross,
           SUM(CONVERT(   DECIMAL(18, 2),
                          CASE
                              WHEN ISNULL(is_corp, 0) = 1
                                   AND ISNULL(Is_Taxable, 1) = 1
                                   AND NOT (
                                               ISNULL(Is_Holiday, 0) = 1
                                               OR ISNULL(Is_Vacation, 0) = 1
                                           ) THEN
                                  ISNULL(pay_amount, 0)
                              ELSE
                                  0
                          END
                      )
              ) AS corp_gross,
           SUM(CONVERT(   DECIMAL(18, 2),
                          CASE
                              WHEN ISNULL(Is_Holiday, 0) = 1
                                   OR ISNULL(Is_Vacation, 0) = 1 THEN
                                  ISNULL(pay_amount, 0)
                              ELSE
                                  0
                          END
                      )
              ) AS vac_gross,
           SUM(CONVERT(   DECIMAL(18, 2),
                          CASE
                              WHEN NOT (
                                           ISNULL(Is_Holiday, 0) = 1
                                           OR ISNULL(Is_Vacation, 0) = 1
                                       ) THEN
                                  ISNULL(pay_amount, 0)
                              ELSE
                                  0
                          END
                      )
              ) AS total_gross
    INTO #tmpgross
    FROM
    (
        SELECT #tmpkeys.idinvoice,
               #tmpkeys.idtimecard_header,
               COALESCE(tcgross.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
               #tmpkeys.idunionlocal,
               --tcgross.Schedule_Occupation_Id AS idScheduleOccupation,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               payType.Is_Holiday,
               payType.Is_Vacation,
               payType.Is_Taxable,
               SUM(tcgross.G_Gross) pay_amount
        FROM #tmpkeys
            INNER JOIN CapsPay.Tc_Timecard_Header tched
                ON #tmpkeys.idtimecard_header = tched.Timecard_Header_Id
                   AND tched.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch batch
                ON batch.Batch_Id = tched.Batch_Id
                   AND batch.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = batch.Project_Id
                   AND proj.Is_Deleted = 0
            LEFT JOIN CapsPay.vw_Tc_Timecard_Gross tcgross
                ON #tmpkeys.idtimecard_header = tcgross.Timecard_Header_Id
                   AND tcgross.Is_Deleted = 0
                   AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = COALESCE(
                                                                               tcgross.Client_Prod_Job_Num_Id,
                                                                               batch.Client_Prod_Job_Num_Id,
                                                                               proj.Client_Prod_Job_Num_Id,
                                                                               0
                                                                           )
                   --AND ISNULL(#tmpkeys.idScheduleOccupation,0)=ISNULL(tcgross.Schedule_Occupation_Id,0)
                   AND tcgross.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tched.Eor_Employee_Id = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
            LEFT JOIN CapsPay.Pr_Pay_Type payType
                ON tcgross.Pay_Type_Id = payType.Pay_Type_Id
        WHERE (
                  @P_Work_State IS NULL
                  OR tcgross.Work_State IN
                     (
                         SELECT * FROM #tmp_work_states
                     )
              )
        GROUP BY #tmpkeys.idinvoice,
                 #tmpkeys.idtimecard_header,
                 COALESCE(tcgross.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
                 #tmpkeys.idunionlocal,
                 --tcgross.Schedule_Occupation_Id,
                 #tmpkeys.min_work_date,
                 #tmpkeys.max_work_date,
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 payType.Is_Holiday,
                 payType.Is_Vacation,
                 payType.Is_Taxable
        UNION ALL
        SELECT #tmpkeys.idinvoice,
               #tmpkeys.idtimecard_header,
               ISNULL(#tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
               #tmpkeys.idunionlocal,
               --tce.Schedule_Occupation_Id AS idScheduleOccupation,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               tce.Is_Holiday,
               tce.Is_Vacation,
               tce.Is_Taxable,
               SUM(tce.Expense_Amount) pay_amount
        FROM #tmpkeys
            INNER JOIN CapsPay.Tc_Timecard_Header tched
                ON #tmpkeys.idtimecard_header = tched.Timecard_Header_Id
                   AND tched.Is_Deleted = 0
            LEFT JOIN CapsPay.vw_Tc_Expense tce
                ON #tmpkeys.idtimecard_header = tce.Timecard_Header_Id
                   AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(tce.Client_Prod_Job_Num_Id, 0)
                   --AND ISNULL(#tmpkeys.idScheduleOccupation,0)=ISNULL(tce.Schedule_Occupation_Id,0)
                   AND tce.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tched.Eor_Employee_Id = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
        WHERE (
                  @P_Work_State IS NULL
                  OR tce.Work_State IN
                     (
                         SELECT * FROM #tmp_work_states
                     )
              )
        GROUP BY #tmpkeys.idinvoice,
                 #tmpkeys.idtimecard_header,
                 ISNULL(#tmpkeys.idclient_prod_job_num, 0),
                 #tmpkeys.idunionlocal,
                 --tce.Schedule_Occupation_Id,
                 #tmpkeys.min_work_date,
                 #tmpkeys.max_work_date,
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 tce.Is_Holiday,
                 tce.Is_Vacation,
                 tce.Is_Taxable
        UNION ALL
        SELECT #tmpkeys.idinvoice,
               #tmpkeys.idtimecard_header,
               ISNULL(#tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
               #tmpkeys.idunionlocal,
               --tco.Schedule_Occupation_Id AS idScheduleOccupation,
               #tmpkeys.min_work_date,
               #tmpkeys.max_work_date,
               IIF(eor.Employee_Type_Id = 2, 1, 0) AS is_corp,
               tco.Is_Holiday,
               tco.Is_Vacation,
               tco.Is_Taxable,
               SUM(tco.Other_Pay_Total_Gross) pay_amount
        FROM #tmpkeys
            INNER JOIN CapsPay.Tc_Timecard_Header tched
                ON #tmpkeys.idtimecard_header = tched.Timecard_Header_Id
                   AND tched.Is_Deleted = 0
            LEFT JOIN CapsPay.vw_Tc_Other_Pay tco
                ON #tmpkeys.idtimecard_header = tco.Timecard_Header_Id
                   AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(tched.Client_Prod_Job_Num_Id, 0)
                   --AND ISNULL(#tmpkeys.idScheduleOccupation,0)=ISNULL(tco.Schedule_Occupation_Id,0)
                   AND tco.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee eor
                ON tched.Eor_Employee_Id = eor.Eor_Employee_Id
                   AND eor.Is_Deleted = 0
        WHERE (
                  @P_Work_State IS NULL
                  OR tco.Work_State IN
                     (
                         SELECT * FROM #tmp_work_states
                     )
              )
        GROUP BY #tmpkeys.idinvoice,
                 #tmpkeys.idtimecard_header,
                 ISNULL(#tmpkeys.idclient_prod_job_num, 0),
                 #tmpkeys.idunionlocal,
                 --tco.Schedule_Occupation_Id,
                 #tmpkeys.min_work_date,
                 #tmpkeys.max_work_date,
                 IIF(eor.Employee_Type_Id = 2, 1, 0),
                 tco.Is_Holiday,
                 tco.Is_Vacation,
                 tco.Is_Taxable
    ) tmp
    GROUP BY idinvoice,
             idtimecard_header,
             idclient_prod_job_num,
             idunionlocal,
             --idScheduleOccupation,
             min_work_date,
             max_work_date;

    --
    -- billed taxes
    --
    INSERT #tmpbilling
    (
        idtimecard_header,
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
        fee_handling
    )
    SELECT #tmpkeys.idtimecard_header,
           COALESCE(taxes.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
           #tmpkeys.idunionlocal,
           CASE
               WHEN taxes.Tk_Work_State != '' THEN
                   taxes.Tk_Work_State
               ELSE
           (CASE
                WHEN taxes.Work_State != '' THEN
                    taxes.Work_State
                ELSE
                    taxes.State
            END
           )
           END AS billing_state,
           SUM(   CASE
                      WHEN ISNULL(taxType.Overhead_Type, 'OTHER') = 'FICA' THEN
                          ISNULL(taxes.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_FICA,
           SUM(   CASE
                      WHEN ISNULL(taxType.Overhead_Type, 'OTHER') = 'MED' THEN
                          ISNULL(taxes.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_MED,
           SUM(   CASE
                      WHEN ISNULL(taxType.Overhead_Type, 'OTHER') = 'FUI' THEN
                          ISNULL(taxes.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_FUI,
           SUM(   CASE
                      WHEN ISNULL(taxType.Overhead_Type, 'OTHER') = 'SUI' THEN
                          ISNULL(taxes.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_SUI,
           SUM(   CASE
                      WHEN NOT (ISNULL(taxType.Overhead_Type, 'OTHER') IN ( 'FICA', 'MED', 'FUI', 'SUI' )) THEN
                          ISNULL(taxes.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_OTHER,
           0 AS fee_wcomp,
           0 AS fee_phw,
           0 AS fee_vac,
           0 AS fee_adv,
           0 AS fee_other,
           0 AS fee_handling
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Billing_Tax taxes
            ON #tmpkeys.idtimecard_header = taxes.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = ISNULL(taxes.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
               AND taxes.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Tax_Type taxType
            ON taxes.Tax_Type_Id = taxType.Tax_Type_Id
    WHERE (
              @P_Work_State IS NULL
              OR (CASE
                      WHEN ISNULL(taxes.Tk_Work_State, '') != '' THEN
                          taxes.Tk_Work_State
                      ELSE
              (CASE
                   WHEN ISNULL(taxes.Work_State, '') != '' THEN
                       taxes.Work_State
                   ELSE
                       taxes.State
               END
              )
                  END IN
                  (
                      SELECT * FROM #tmp_work_states
                  )
                 )
          )
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(taxes.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal,
             CASE
                 WHEN taxes.Tk_Work_State != '' THEN
                     taxes.Tk_Work_State
                 ELSE
             (CASE
                  WHEN taxes.Work_State != '' THEN
                      taxes.Work_State
                  ELSE
                      taxes.State
              END
             )
             END;

    --
    -- Workers Comp
    --
    INSERT #tmpbilling
    (
        idtimecard_header,
        idclient_prod_job_num,
        idunionlocal,
        billing_state,
        fee_wcomp
    )
    SELECT #tmpkeys.idtimecard_header,
           COALESCE(wc.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
           #tmpkeys.idunionlocal,
           CASE
               WHEN wc.Tk_Work_State != '' THEN
                   wc.Tk_Work_State
               ELSE
           (CASE
                WHEN wc.Work_State != '' THEN
                    wc.Work_State
                ELSE
                    wc.State
            END
           )
           END AS billing_state,
           SUM(ISNULL(wc.Amount, 0)) AS fee_wcomp
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp wc
            ON #tmpkeys.idtimecard_header = wc.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = ISNULL(wc.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
               AND wc.Is_Deleted = 0
    WHERE (
              @P_Work_State IS NULL
              OR CASE
                     WHEN ISNULL(wc.Tk_Work_State, '') != '' THEN
                         wc.Tk_Work_State
                     ELSE
              (CASE
                   WHEN ISNULL(wc.Work_State, '') != '' THEN
                       wc.Work_State
                   ELSE
                       wc.State
               END
              )
                 END IN
                 (
                     SELECT * FROM #tmp_work_states
                 )
          )
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(wc.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal,
             CASE
                 WHEN wc.Tk_Work_State != '' THEN
                     wc.Tk_Work_State
                 ELSE
             (CASE
                  WHEN wc.Work_State != '' THEN
                      wc.Work_State
                  ELSE
                      wc.State
              END
             )
             END;

    --
    -- Billable Deductions
    --
    INSERT #tmpbilling
    (
        idtimecard_header,
        idclient_prod_job_num,
        idunionlocal,
        billing_state,
        fee_adv
    )
    SELECT #tmpkeys.idtimecard_header,
           COALESCE(ded.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
           #tmpkeys.idunionlocal AS idUnionLocal,
           CASE
               WHEN ded.Tk_Work_State != '' THEN
                   ded.Tk_Work_State
               ELSE
           (CASE
                WHEN ded.Work_State != '' THEN
                    ded.Work_State
                ELSE
                    ded.State
            END
           )
           END AS billing_state,
           SUM(ISNULL(ded.Amount, 0)) AS fee_adv
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction ded
            ON #tmpkeys.idtimecard_header = ded.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = ISNULL(ded.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
               AND ded.Is_Deleted = 0
    WHERE (
              @P_Work_State IS NULL
              OR CASE
                     WHEN ISNULL(ded.Tk_Work_State, '') != '' THEN
                         ded.Tk_Work_State
                     ELSE
              (CASE
                   WHEN ISNULL(ded.Work_State, '') != '' THEN
                       ded.Work_State
                   ELSE
                       ded.State
               END
              )
                 END IN
                 (
                     SELECT * FROM #tmp_work_states
                 )
          )
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(ded.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal,
             CASE
                 WHEN ded.Tk_Work_State != '' THEN
                     ded.Tk_Work_State
                 ELSE
             (CASE
                  WHEN ded.Work_State != '' THEN
                      ded.Work_State
                  ELSE
                      ded.State
              END
             )
             END;

    --
    -- FEES
    --
    INSERT #tmpbilling
    (
        idtimecard_header,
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
        fee_handling
    )
    SELECT #tmpkeys.idtimecard_header,
           COALESCE(fee.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
           #tmpkeys.idunionlocal,
           CASE
               WHEN fee.Tk_Work_State != '' THEN
                   fee.Tk_Work_State
               ELSE
           (CASE
                WHEN fee.Work_State != '' THEN
                    fee.Work_State
                ELSE
                    fee.State
            END
           )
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
           SUM(   CASE
                      WHEN NOT (ISNULL(OHType.Overhead_Type, 'OTHER') IN ( 'FICA', 'MED', 'FUI', 'SUI', 'WC', 'PW',
                                                                           'VAC', 'HAND'
                                                                         )
                               ) THEN
                          ISNULL(fee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_other,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'HAND' THEN
                          ISNULL(fee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_handling
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Billing_Fee fee
            ON #tmpkeys.idtimecard_header = fee.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = COALESCE(fee.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num)
               AND fee.Is_Deleted = 0
        INNER JOIN CapsPay.Cf_Fee_Type feeType
            ON fee.Fee_Type_Id = feeType.Fee_Type_Id
        INNER JOIN CapsPay.Cc_Overhead_Type OHType
            ON feeType.Overhead_Type_Id = OHType.Overhead_Type_Id
    WHERE (
              @P_Work_State IS NULL
              OR CASE
                     WHEN ISNULL(fee.Tk_Work_State, '') != '' THEN
                         fee.Tk_Work_State
                     ELSE
              (CASE
                   WHEN ISNULL(fee.Work_State, '') != '' THEN
                       fee.Work_State
                   ELSE
                       fee.State
               END
              )
                 END IN
                 (
                     SELECT * FROM #tmp_work_states
                 )
          )
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(fee.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal,
             CASE
                 WHEN fee.Tk_Work_State != '' THEN
                     fee.Tk_Work_State
                 ELSE
             (CASE
                  WHEN fee.Work_State != '' THEN
                      fee.Work_State
                  ELSE
                      fee.State
              END
             )
             END;

    --
    -- UNION FRINGES
    --
    INSERT #tmpbilling
    (
        idtimecard_header,
        idclient_prod_job_num,
        idunionlocal,
        billing_state,
        fee_phw,
        fee_vac
    )
    SELECT #tmpkeys.idtimecard_header,
           COALESCE(fringe.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0) AS idclient_prod_job_num,
           #tmpkeys.idunionlocal,
           loc.Loc_State,
           SUM(   CASE
                      WHEN
                      (
                          frType.Is_Vacation = 0
                          AND frType.Is_Holiday = 0
                      ) THEN
                          ISNULL(fringe.Fringe_Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_phw,
           0 AS fee_vac
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Day tcDay
            ON #tmpkeys.idtimecard_header = tcDay.Timecard_Header_Id
        INNER JOIN CapsPay.Tc_Fringe fringe
            ON tcDay.Timecard_Header_Id = fringe.Timecard_Header_Id
               AND #tmpkeys.idclient_prod_job_num = COALESCE(
                                                                fringe.Client_Prod_Job_Num_Id,
                                                                #tmpkeys.idclient_prod_job_num
                                                            )
               AND fringe.Timecard_Day_Id = tcDay.Timecard_Day_Id
               AND fringe.Is_Deleted = 0
        INNER JOIN CapsPay.Fr_Fringe_Line frLine
            ON fringe.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
               AND frLine.Is_Bill_To_Client = 1
        INNER JOIN CapsPay.Fr_Fringe_Type frType
            ON frLine.Fr_Fringe_Type_Id = frType.Fr_Fringe_Type_Id
        INNER JOIN CapsPay.Tc_Timecard_Header tcHed
            ON #tmpkeys.idtimecard_header = tcHed.Timecard_Header_Id
               AND tcHed.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON ISNULL(tcDay.Location_Id, tcHed.Location_Id) = loc.Location_Id
               AND loc.Is_Deleted = 0
    WHERE (
              @P_Work_State IS NULL
              OR (loc.Loc_State IN
                  (
                      SELECT * FROM #tmp_work_states
                  )
                 )
          )
    GROUP BY #tmpkeys.idtimecard_header,
             COALESCE(fringe.Client_Prod_Job_Num_Id, #tmpkeys.idclient_prod_job_num, 0),
             #tmpkeys.idunionlocal,
             loc.Loc_State;

    --
    --Batch Fees
    --
    SELECT DISTINCT
           idbatch
    --idclient_prod_job_num
    INTO #tmpkeysbatch
    FROM #tmpkeys;

    SELECT proj.Client_Id AS idclient,
           batch.Invoice_Id AS idinvoice,
           @P_Aggregate_By AS aggregate_by,
           CASE
               WHEN @P_Aggregate_By = 'Invoice' THEN
                   CONVERT(VARCHAR, inv.Invoice_Num)
               WHEN @P_Aggregate_By = 'CPJN' THEN
                   ISNULL(CONVERT(VARCHAR, cliProd.Prod_Job_Num + ' : ' + cliProd.Description), '')
               WHEN @P_Aggregate_By = 'Project' THEN
                   proj.Proj_Name
               ELSE
                   CONVERT(VARCHAR, inv.Invoice_Num)
           END AS aggregate_by_value,
           ISNULL(cliProd.Client_Prod_Job_Num_Id, 0) AS idclient_prod_job_num,
           feeType.Fee_Type AS fee_type,
           feeType.Description AS fee_description,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'FICA' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_FICA,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'MED' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_MEDI,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'FUI' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_FUI,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'SUI' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS tax_SUI,
           0 AS tax_other,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'WC' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_wcomp,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'PW' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_phw,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'VAC' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_vac,
           0 AS fee_adv,
           SUM(   CASE
                      WHEN NOT (ISNULL(OHType.Overhead_Type, 'OTHER') IN ( 'FICA', 'MED', 'FUI', 'SUI', 'WC', 'PW',
                                                                           'VAC', 'HAND'
                                                                         )
                               ) THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_other,
           SUM(   CASE
                      WHEN ISNULL(OHType.Overhead_Type, 'OTHER') = 'HAND' THEN
                          ISNULL(batchfee.Amount, 0)
                      ELSE
                          0
                  END
              ) AS fee_handling
    INTO #tmpbatchfees
    FROM #tmpkeysbatch
        INNER JOIN CapsPay.Pa_Batch batch
            ON #tmpkeysbatch.idbatch = batch.Batch_Id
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
            ON COALESCE(batch.Client_Prod_Job_Num_Id, proj.Client_Prod_Job_Num_Id, 0) = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    WHERE @P_Aggregate_By != 'Employee'
    GROUP BY proj.Client_Id,
             batch.Invoice_Id,
             CASE
                 WHEN @P_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, inv.Invoice_Num)
                 WHEN @P_Aggregate_By = 'CPJN' THEN
                     ISNULL(CONVERT(VARCHAR, cliProd.Prod_Job_Num + ' : ' + cliProd.Description), '')
                 WHEN @P_Aggregate_By = 'Project' THEN
                     proj.Proj_Name
                 ELSE
                     CONVERT(VARCHAR, inv.Invoice_Num)
             END,
             ISNULL(cliProd.Client_Prod_Job_Num_Id, 0),
             feeType.Fee_Type,
             feeType.Description;

    --
    -- Invoice Work Dates
    --
    SELECT idinvoice,
           MIN(min_work_date) AS inv_min_work_date,
           MAX(max_work_date) AS inv_max_work_date
    INTO #tmpinvoice
    FROM #tmpgross
    GROUP BY idinvoice;
    DECLARE @projects_count INT;
    SELECT @projects_count = COUNT(DISTINCT batch.Project_Id)
    FROM #tmpkeys
        INNER JOIN CapsPay.Pa_Batch batch
            ON #tmpkeys.idbatch = batch.Batch_Id
               AND batch.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON batch.Project_Id = proj.Project_Id
    WHERE @Show_Proj_Name = 0;

    DROP TABLE IF EXISTS #projnames;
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
            ON i.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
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
    SELECT cli.Client_Id,
           CASE
               WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                   clAddr.Production_Company
               ELSE
                   cli.Client_Name
           END AS Client_Name,
           ISNULL(cli.Am_Customer_Num, '') AS am_customer_num,
           STUFF(
           (
               SELECT DISTINCT
                      ',' + hType.Contract_Type
               FROM CapsPay.Cl_Project proj2
                   INNER JOIN CapsPay.Hg_Contract_Type hType
                       ON proj2.Contract_Type_Id = hType.Contract_Type_Id
               WHERE MAX(batch.Project_Id) = proj2.Project_Id
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS client_type,
           @P_Aggregate_By AS aggregate_by,
           CASE
               WHEN @P_Aggregate_By = 'Invoice' THEN
                   CAST(inv.Invoice_Num AS VARCHAR(20))
               WHEN @P_Aggregate_By = 'CPJN' THEN
                   ISNULL(CONVERT(VARCHAR, cliProd.Prod_Job_Num + ' : ' + cliProd.Description), '')
               WHEN @P_Aggregate_By = 'Project' THEN
                   proj.Proj_Name
               WHEN @P_Aggregate_By = 'Employee' THEN
                   #tmpkeys.ssn
               ELSE
                   CAST(inv.Invoice_Num AS VARCHAR(20))
           END AS aggregate_by_value,
           MIN(#tmpkeys.min_work_date) AS min_work_date,
           MAX(#tmpkeys.max_work_date) AS max_work_date,
           '' AS Proj_Name,
           CASE
               WHEN @P_Aggregate_By = 'Project'
                    OR @P_Aggregate_By = 'Invoice' THEN
                   STUFF(
                   (
                       SELECT DISTINCT
                              ',' + Job_Number
                       FROM CapsPay.Cl_Project proj2
                       WHERE MAX(batch.Project_Id) = proj2.Project_Id
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        )
               ELSE
                   ''
           END AS job_number,
           CASE
               WHEN @P_Aggregate_By = 'Invoice' THEN
                   CapsPay.fn_group_concat_invoices(MAX(inv_grp.Invoice_Group_Id))
               ELSE
                   ''
           END AS invoice_numbers,
           CASE
               WHEN @P_Aggregate_By = 'Invoice' THEN
                   CapsPay.fn_group_concat_batches(MAX(inv_grp.Invoice_Group_Id))
               ELSE
                   ''
           END AS batches
    FROM #tmpkeys
        INNER JOIN CapsPay.Pa_Batch batch
            ON #tmpkeys.idbatch = batch.Batch_Id
               AND batch.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Invoice inv
            ON batch.Invoice_Id = inv.Invoice_Id
               AND inv.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Invoice_Group inv_grp
            ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
               AND inv_grp.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON batch.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Cl_Client cli
            ON proj.Client_Id = cli.Client_Id
        LEFT JOIN CapsPay.Cl_Client_Billing_Contact clAddr
            ON cli.Client_Id = clAddr.Client_Id
               AND clAddr.Addr_Type = 'P'
               AND clAddr.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON #tmpkeys.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
    GROUP BY cli.Client_Id,
             CASE
                 WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                     clAddr.Production_Company
                 ELSE
                     cli.Client_Name
             END,
             ISNULL(cli.Am_Customer_Num, ''),
             CASE
                 WHEN @P_Aggregate_By = 'Invoice' THEN
                     CAST(inv.Invoice_Num AS VARCHAR(20))
                 WHEN @P_Aggregate_By = 'CPJN' THEN
                     ISNULL(CONVERT(VARCHAR, cliProd.Prod_Job_Num + ' : ' + cliProd.Description), '')
                 WHEN @P_Aggregate_By = 'Project' THEN
                     proj.Proj_Name
                 WHEN @P_Aggregate_By = 'Employee' THEN
                     #tmpkeys.ssn
                 ELSE
                     CAST(inv.Invoice_Num AS VARCHAR(20))
             END
    ORDER BY aggregate_by_value;

    --  ------------------
    --  output table
    --  ------------------
    CREATE TABLE #tresult
    (
        aggregate_by VARCHAR(50),
        aggregate_by_value VARCHAR(100),
        process_center_name VARCHAR(50),
        addr_line_1 VARCHAR(50),
        addr_line_2 VARCHAR(50),
        addr_city VARCHAR(50),
        addr_state VARCHAR(50),
        addr_zip VARCHAR(50),
        addr_country VARCHAR(50),
        phone VARCHAR(50),
        idclient BIGINT,
        am_customer_num VARCHAR(50),
        client_name VARCHAR(100),
        client_type VARCHAR(3000),
        proj_name VARCHAR(3000),
        job_number VARCHAR(3000),
        inv_min_work_date DATE,
        inv_max_work_date DATE,
        ideor_employee BIGINT,
        ssn VARCHAR(20),
        ssn_masked VARCHAR(20),
        payee VARCHAR(150),
        corp_name VARCHAR(150),
        corp_number VARCHAR(20),
        batches VARCHAR(3000),
        idinvoice_group BIGINT,
        pay_date DATE,
        invoice_numbers VARCHAR(3000),
        union_id VARCHAR(3000),
        prod_job_num VARCHAR(50),
        prod_job_desc VARCHAR(50),
        min_work_date DATE,
        max_work_date DATE,
        taxable_gross DECIMAL(18, 2),
        nontaxable_gross DECIMAL(18, 2),
        corp_gross DECIMAL(18, 2),
        total_gross DECIMAL(18, 2),
        tax_fica DECIMAL(18, 2),
        tax_medi DECIMAL(18, 2),
        tax_fui DECIMAL(18, 2),
        tax_sui DECIMAL(18, 2),
        fee_wcomp DECIMAL(18, 2),
        fee_phw DECIMAL(18, 2),
        fee_vac DECIMAL(18, 2),
        fee_adv DECIMAL(18, 2),
        fee_other DECIMAL(18, 2),
        fee_handling DECIMAL(18, 2),
        username VARCHAR(150),
        order_by_1 VARCHAR(150),
        order_by_2 VARCHAR(150),
        eor_name VARCHAR(150),
        logo_path VARCHAR(8000)
    );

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
    INTO #temp_1
    FROM #tmpbilling billing
    GROUP BY billing.idtimecard_header,
             billing.idclient_prod_job_num,
             billing.idunionlocal;
    -----------------------------------------------------------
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
    INTO #temp_2
    FROM #tmpgross pcGross
    GROUP BY pcGross.idtimecard_header,
             pcGross.idclient_prod_job_num,
             pcGross.idunionlocal;
    --pcGross.idScheduleOccupation
    ----------------------------------------------------------
    SELECT billing.idinvoice,
           billing.idclient_prod_job_num,
           billing.aggregate_by,
           billing.aggregate_by_value,
           billing.fee_description,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FICA, 0))) AS tax_FICA,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_MEDI, 0))) AS tax_MEDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FUI, 0))) AS tax_FUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_SUI, 0))) AS tax_SUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS fee_vac,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS fee_adv,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0)))
           + SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_other, 0))) AS fee_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS fee_handling
    INTO #temp_3
    FROM #tmpbatchfees billing
    GROUP BY billing.idinvoice,
             billing.idclient_prod_job_num,
             billing.fee_description,
             billing.aggregate_by,
             billing.aggregate_by_value;
    -------------------------------------------------------------------
    INSERT #tresult
    SELECT @P_Aggregate_By AS aggregate_by,
           #fragg.aggregate_by_value,
           MAX(office.Process_Center_Name) AS process_center_name,
           MAX(ISNULL(CONVERT(VARCHAR, office.Addr_Line_1), '')) AS Addr_Line_1,
           MAX(ISNULL(CONVERT(VARCHAR, office.Addr_Line_2), '')) AS Addr_Line_2,
           MAX(ISNULL((office.Addr_City), '')) AS Addr_City,
           MAX(ISNULL(office.Addr_State, '')) AS Addr_State,
           MAX(ISNULL(office.Addr_Zip, '')) AS Addr_Zip,
           MAX(ISNULL(office.Addr_Country, '')) AS Addr_Country,
           MAX(ISNULL(CONVERT(VARCHAR, office.Phone), '')) AS phone,
           #fragg.idclient,
           #fragg.am_customer_num,
           #fragg.client_name,
           #fragg.client_type,
           ISNULL(projnames.Proj_Name, '') AS proj_name,
           #fragg.job_number,
           MIN(#fragg.min_work_date) AS inv_min_work_date,
           MAX(#fragg.max_work_date) AS inv_max_work_date,
           #tmpkeys.ideor_employee,
           #tmpkeys.ssn,
           CONCAT('x-', SUBSTRING(#tmpkeys.ssn, 6, 4)) AS SSN_masked,
           #tmpkeys.payee,
           loan_out.Corp_Name,
           loan_out.Fed_Id AS corp_number,
           #fragg.batches,
           CASE
               WHEN @P_Aggregate_By = 'Invoice'
                    OR @P_Aggregate_By = 'CPJN' THEN
                   MIN(inv_grp.Invoice_Group_Id)
               ELSE
                   NULL
           END AS idInvoice_group,
           CASE
               WHEN @P_Aggregate_By = 'Invoice'
                    OR @P_Aggregate_By = 'CPJN' THEN
                   MIN(inv_grp.Pay_Date)
               ELSE
                   NULL
           END AS pay_date,
           MAX(#fragg.invoice_numbers) AS invoice_numbers,
           CASE
               WHEN @P_Aggregate_By = 'Invoice' THEN
                   MAX(unionlocal.Union_Id)
               WHEN @P_Aggregate_By = 'CPJN' THEN
                   STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', au.Union_Id)
                       FROM CapsPay.Ax_Union_Local au
                           INNER JOIN #tmpkeys tk
                               ON tk.idunionlocal = au.Union_Local_Id
                                  AND au.Is_Deleted = 0
                           INNER JOIN CapsPay.Cl_Client client
                               ON client.Client_Id = tk.idclient
                           INNER JOIN #tmpinvoice tInv
                               ON tk.idinvoice = tInv.idinvoice
                           LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                               ON cliProd.Client_Prod_Job_Num_Id = tk.idclient_prod_job_num
                                  AND cliProd.Is_Deleted = 0
                           LEFT JOIN #fragg fragg
                               ON fragg.idclient = client.Client_Id
                                  AND fragg.aggregate_by_value = ISNULL(
                                                                           CONVERT(
                                                                                      VARCHAR,
                                                                                      cliProd.Prod_Job_Num + ' : '
                                                                                      + cliProd.Description
                                                                                  ),
                                                                           ''
                                                                       )
                           LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out_corp
                               ON tk.ideor_loan_out_corp = loan_out_corp.Eor_Loan_Out_Corp_Id
                       WHERE tk.ssn = #tmpkeys.ssn
                             AND client.Client_Id = cli.Client_Id
                             AND
                             (
                                 #fragg.aggregate_by_value IS NULL
                                 OR fragg.aggregate_by_value = #fragg.aggregate_by_value
                             )
                             AND
                             (
                                 loan_out.Fed_Id IS NULL
                                 OR loan_out_corp.Fed_Id = loan_out.Fed_Id
                             )
                       ORDER BY CONCAT(',', au.Union_Id)
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        )
               WHEN @P_Aggregate_By = 'Project' THEN
                   STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', au.Union_Id)
                       FROM CapsPay.Ax_Union_Local au
                           INNER JOIN #tmpkeys tk
                               ON tk.idunionlocal = au.Union_Local_Id
                                  AND au.Is_Deleted = 0
                           INNER JOIN CapsPay.Pa_Batch batch1
                               ON tk.idbatch = batch1.Batch_Id
                                  AND batch1.Is_Deleted = 0
                           INNER JOIN CapsPay.Cl_Project project
                               ON batch1.Project_Id = project.Project_Id
                           INNER JOIN CapsPay.Cl_Client client
                               ON tk.idclient = client.Client_Id
                           INNER JOIN #tmpinvoice tInv
                               ON tk.idinvoice = tInv.idinvoice
                           LEFT JOIN #fragg fragg
                               ON fragg.idclient = client.Client_Id
                                  AND fragg.aggregate_by_value = project.Proj_Name
                           LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out_corp
                               ON tk.ideor_loan_out_corp = loan_out_corp.Eor_Loan_Out_Corp_Id
                       WHERE tk.ssn = #tmpkeys.ssn
                             AND client.Client_Id = cli.Client_Id
                             AND
                             (
                                 #fragg.aggregate_by_value IS NULL
                                 OR fragg.aggregate_by_value = #fragg.aggregate_by_value
                             )
                             AND
                             (
                                 loan_out.Fed_Id IS NULL
                                 OR loan_out_corp.Fed_Id = loan_out.Fed_Id
                             )
                       ORDER BY CONCAT(',', au.Union_Id)
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        )
               WHEN @P_Aggregate_By = 'Employee' THEN
                   STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', au.Union_Id)
                       FROM CapsPay.Ax_Union_Local au
                           INNER JOIN #tmpkeys tk
                               ON tk.idunionlocal = au.Union_Local_Id
                                  AND au.Is_Deleted = 0
                           INNER JOIN CapsPay.Cl_Client client
                               ON tk.idclient = client.Client_Id
                           LEFT JOIN #fragg fragg
                               ON fragg.idclient = client.Client_Id
                                  AND fragg.aggregate_by_value = tk.ssn
                           LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out_corp
                               ON tk.ideor_loan_out_corp = loan_out_corp.Eor_Loan_Out_Corp_Id
                       WHERE tk.ssn = #tmpkeys.ssn
                             AND client.Client_Id = cli.Client_Id
                             AND
                             (
                                 #fragg.aggregate_by_value IS NULL
                                 OR fragg.aggregate_by_value = #fragg.aggregate_by_value
                             )
                             AND
                             (
                                 loan_out.Fed_Id IS NULL
                                 OR loan_out_corp.Fed_Id = loan_out.Fed_Id
                             )
                       ORDER BY CONCAT(',', au.Union_Id)
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        )
           END AS union_id,
           IIF(@P_Aggregate_By = 'CPJN', ISNULL(cliProd.Prod_Job_Num, ''), '') AS prod_job_num,
           IIF(@P_Aggregate_By = 'CPJN', ISNULL(cliProd.Description, ''), '') AS prod_job_desc,
           MIN(pcGross.min_work_date) AS min_work_date,
           MAX(pcGross.max_work_date) AS max_work_date,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.taxable_gross, 0))) AS taxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.nontaxable_gross, 0))) AS nontaxable_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.corp_gross, 0))) AS corp_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(pcGross.total_gross, 0))) AS total_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FICA, 0))) AS tax_FICA,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_MEDI, 0))) AS tax_MEDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FUI, 0))) AS tax_FUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_SUI, 0))) AS tax_SUI,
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
           MAX(eor.Corp_Name) AS eor_name,
           CASE
               WHEN MAX(eor.Logo_Path) IS NULL
                    OR MAX(eor.Logo_Path) = '' THEN
                   ''
               ELSE
                   MAX(eor.Logo_Path)
           END AS logo_path
    FROM #tmpkeys
        INNER JOIN CapsPay.Tc_Timecard_Header tcHed
            ON #tmpkeys.idtimecard_header = tcHed.Timecard_Header_Id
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
            ON proj.Client_Id = cli.Client_Id
        INNER JOIN CapsPay.Ax_Office office
            ON ISNULL(inv_grp.Invoice_Office_Id, batch.Invoice_Office_Id) = office.Office_Id
        INNER JOIN CapsPay.Aa_Eor eor
            ON inv_grp.Eor_Id = eor.Eor_Id
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON #tmpkeys.idclient_prod_job_num = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
        LEFT JOIN CapsPay.Ax_Union_Local unionlocal
            ON #tmpkeys.idunionlocal = unionlocal.Union_Local_Id
               AND unionlocal.Is_Deleted = 0
        LEFT JOIN #temp_1 billing
            ON #tmpkeys.idtimecard_header = billing.idtimecard_header
               AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(billing.idclient_prod_job_num, 0)
               AND ISNULL(#tmpkeys.idunionlocal, 0) = ISNULL(billing.idunionlocal, 0)
        LEFT JOIN #temp_2 pcGross
            ON #tmpkeys.idtimecard_header = pcGross.idtimecard_header
               AND ISNULL(#tmpkeys.idclient_prod_job_num, 0) = ISNULL(pcGross.idclient_prod_job_num, 0)
               AND ISNULL(#tmpkeys.idunionlocal, 0) = ISNULL(pcGross.idunionlocal, 0)
        --AND ISNULL(#tmpkeys.idScheduleOccupation,0) = ISNULL(pcGross.idScheduleOccupation,0)
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out
            ON #tmpkeys.ideor_loan_out_corp = loan_out.Eor_Loan_Out_Corp_Id
        INNER JOIN #tmpinvoice
            ON inv.Invoice_Id = #tmpinvoice.idinvoice
        LEFT JOIN #fragg
            ON proj.Client_Id = #fragg.idclient
               AND ((CASE
                         WHEN @P_Aggregate_By = 'Invoice' THEN
                             CAST(inv.Invoice_Num AS VARCHAR(20))
                         WHEN @P_Aggregate_By = 'CPJN' THEN
                             ISNULL(CONVERT(VARCHAR, cliProd.Prod_Job_Num + ' : ' + cliProd.Description), '')
                         WHEN @P_Aggregate_By = 'Project' THEN
                             proj.Proj_Name
                         WHEN @P_Aggregate_By = 'Employee' THEN
                             #tmpkeys.ssn
                         ELSE
                             CAST(inv.Invoice_Num AS VARCHAR(20))
                     END
                    ) = #fragg.aggregate_by_value
                   )
        LEFT JOIN #projnames projnames
            ON projnames.aggregate_by_value = #fragg.aggregate_by_value
               AND projnames.idclient = #fragg.idclient
    GROUP BY #fragg.aggregate_by_value,
             #fragg.idclient,
             #fragg.am_customer_num,
             #fragg.client_name,
             #fragg.client_type,
             ISNULL(projnames.Proj_Name, ''),
             #fragg.job_number,
             #tmpkeys.ideor_employee,
             #tmpkeys.ssn,
             CONCAT('x-', SUBSTRING(#tmpkeys.ssn, 6, 4)),
             #tmpkeys.payee,
             loan_out.Corp_Name,
             loan_out.Fed_Id,
             #fragg.batches,
             IIF(@P_Aggregate_By = 'CPJN', ISNULL(cliProd.Prod_Job_Num, ''), ''),
             IIF(@P_Aggregate_By = 'CPJN', ISNULL(cliProd.Description, ''), ''),
             cli.Client_Id;

    INSERT #tresult
    SELECT billing.aggregate_by AS aggregate_by,
           billing.aggregate_by_value,
           MAX(office.Process_Center_Name) AS process_center_name,
           MAX(ISNULL(office.Addr_Line_1, '')) AS Addr_Line_1,
           MAX(ISNULL(office.Addr_Line_2, '')) AS Addr_Line_2,
           MAX(ISNULL(office.Addr_City, '')) AS Addr_City,
           MAX(ISNULL(office.Addr_State, '')) AS Addr_State,
           MAX(ISNULL(office.Addr_Zip, '')) AS Addr_Zip,
           MAX(ISNULL(office.Addr_Country, '')) AS Addr_Country,
           MAX(ISNULL(office.Phone, '')) AS phone,
           #fragg.idclient,
           #fragg.am_customer_num,
           #fragg.client_name,
           #fragg.client_type,
           ISNULL(projnames.Proj_Name, '') AS proj_name,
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
                   inv_grp.Invoice_Group_Id
               ELSE
                   NULL
           END AS idInvoice_group,
           CASE
               WHEN @P_Aggregate_By = 'Invoice'
                    OR @P_Aggregate_By = 'CPJN' THEN
                   inv_grp.Pay_Date
               ELSE
                   NULL
           END AS pay_date,
           #fragg.invoice_numbers,
           NULL AS union_id,
           CASE
               WHEN @P_Aggregate_By = 'CPJN' THEN
                   ISNULL(CONVERT(VARCHAR, cliProd.Prod_Job_Num), '')
               ELSE
                   ''
           END AS prod_job_num,
           CASE
               WHEN @P_Aggregate_By = 'CPJN' THEN
                   ISNULL(CONVERT(VARCHAR, cliProd.Description), '')
               ELSE
                   ''
           END AS prod_job_desc,
           MIN(#fragg.min_work_date) AS min_work_date,
           MAX(#fragg.max_work_date) AS max_work_date,
           0 AS taxable_gross,
           0 AS nontaxable_gross,
           0 AS corp_gross,
           0 AS total_gross,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FICA, 0))) AS tax_FICA,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_MEDI, 0))) AS tax_MEDI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_FUI, 0))) AS tax_FUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.tax_SUI, 0))) AS tax_SUI,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_wcomp, 0))) AS fee_wcomp,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_phw, 0))) AS fee_phw,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_vac, 0))) AS fee_vac,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_adv, 0))) AS fee_adv,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_other, 0))) AS fee_other,
           SUM(CONVERT(DECIMAL(18, 2), ISNULL(billing.fee_handling, 0))) AS fee_handling,
           @Username AS UserName,
           billing.aggregate_by_value AS order_by_1,
           'ZZZZ' AS order_by_2,
           eor.Corp_Name AS eor_name,
           CASE
               WHEN eor.Logo_Path IS NULL
                    OR eor.Logo_Path = '' THEN
                   ''
               ELSE
                   eor.Logo_Path
           END AS logo_path
    FROM #temp_3 billing
        INNER JOIN CapsPay.Pr_Invoice inv
            ON billing.idinvoice = inv.Invoice_Id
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
        INNER JOIN #fragg
            ON inv_grp.Client_Id = #fragg.idclient
               AND billing.aggregate_by_value = #fragg.aggregate_by_value
        LEFT JOIN #projnames projnames
            ON projnames.aggregate_by_value = #fragg.aggregate_by_value
               AND projnames.idclient = #fragg.idclient
    GROUP BY billing.aggregate_by,
             billing.aggregate_by_value,
             office.Process_Center_Name,
             ISNULL(office.Addr_Line_1, ''),
             ISNULL(office.Addr_Line_2, ''),
             ISNULL(office.Addr_City, ''),
             ISNULL(office.Addr_State, ''),
             ISNULL(office.Addr_Zip, ''),
             ISNULL(office.Addr_Country, ''),
             ISNULL(office.Phone, ''),
             #fragg.idclient,
             #fragg.am_customer_num,
             #fragg.client_name,
             #fragg.client_type,
             ISNULL(projnames.Proj_Name, ''),
             #fragg.job_number,
             billing.fee_description,
             #fragg.batches,
             CASE
                 WHEN @P_Aggregate_By = 'Invoice'
                      OR @P_Aggregate_By = 'CPJN' THEN
                     inv_grp.Invoice_Group_Id
                 ELSE
                     NULL
             END,
             CASE
                 WHEN @P_Aggregate_By = 'Invoice'
                      OR @P_Aggregate_By = 'CPJN' THEN
                     inv_grp.Pay_Date
                 ELSE
                     NULL
             END,
             #fragg.invoice_numbers,
             CASE
                 WHEN @P_Aggregate_By = 'CPJN' THEN
                     ISNULL(CONVERT(VARCHAR, cliProd.Prod_Job_Num), '')
                 ELSE
                     ''
             END,
             CASE
                 WHEN @P_Aggregate_By = 'CPJN' THEN
                     ISNULL(CONVERT(VARCHAR, cliProd.Description), '')
                 ELSE
                     ''
             END,
             eor.Corp_Name,
             CASE
                 WHEN eor.Logo_Path IS NULL
                      OR eor.Logo_Path = '' THEN
                     ''
                 ELSE
                     eor.Logo_Path
             END;

    DECLARE @ig_totals_sp_call BIT = 0;
    IF OBJECT_ID('tempdb..#getInvoiceGroupTotalsByReport') IS NOT NULL
    BEGIN

        SELECT @ig_totals_sp_call = 1
        WHERE EXISTS
        (
            SELECT 1 FROM #getInvoiceGroupTotalsByReport WHERE gatherTotals = 1
        );

    END;

    IF (@ig_totals_sp_call = 1 AND @P_Is_Gtn = 1)
    BEGIN
        SELECT #tresult.idinvoice_group AS Invoice_Group_Id,
               IIF(@P_Report_id = 1, 974, 763) AS Report_Id,
               'CapsPay.rp_fringe_recap' AS SP_Name,
               SUM(total_gross + tax_fica + tax_medi + tax_fui + tax_sui + fee_wcomp + fee_phw + fee_vac + fee_adv
                   + fee_other + fee_handling
                  ) AS Invoice_Total,
               NULL AS Sub_Report_Id
        FROM #tresult
        GROUP BY #tresult.idinvoice_group;
    END;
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
               CASE
                   WHEN corp_number IS NULL THEN
                       ''
                   ELSE
                       CONCAT('xxxxx', SUBSTRING(corp_number, 6, 4))
               END corp_number,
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
        FROM #tresult
        ORDER BY client_name,
                 CASE
                     WHEN @P_Aggregate_By = 'Employee' THEN
                         payee
                     ELSE
                         order_by_1
                 END,
                 order_by_1,
                 order_by_2;
    END;

    IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

    IF OBJECT_ID('tempdb..#FRAgg') IS NOT NULL
        DROP TABLE #fragg;

    IF OBJECT_ID('tempdb..#tmpInvoice') IS NOT NULL
        DROP TABLE #tmpinvoice;

    IF OBJECT_ID('tempdb..#tmpBilling') IS NOT NULL
        DROP TABLE #tmpbilling;

    IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpgross;

    IF OBJECT_ID('tempdb..#tmpBatchFees') IS NOT NULL
        DROP TABLE #tmpbatchfees;

    IF OBJECT_ID('tempdb..#tmpKeysBatch') IS NOT NULL
        DROP TABLE #tmpkeysbatch;

    IF OBJECT_ID('tempdb..#tmpTCDef') IS NOT NULL
        DROP TABLE #tmptcdef;

    IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult;

    IF OBJECT_ID('tempdb..#tmp_Client_Id') IS NOT NULL
        DROP TABLE #tmp_client_id;

    IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL
        DROP TABLE #tmp_project_id;

    IF OBJECT_ID('tempdb..#tmp_Client_Prod_Job_Num_Id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id;
END;
