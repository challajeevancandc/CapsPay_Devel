SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[rp_payroll_register_YTD]
    @P_Office TINYINT,
    @P_Client_Id VARCHAR(MAX),
    @P_Project_Id VARCHAR(MAX),
    @P_Invoice_Group_Id_From BIGINT,
    @P_Invoice_Group_Id_To BIGINT,
    @P_Invoice_Num_From BIGINT,
    @P_Invoice_Num_To BIGINT,
    @P_Batch_From BIGINT,
    @P_Batch_To BIGINT,
    @P_Ssn_From VARCHAR(10),
    @P_Ssn_To VARCHAR(10),
    @P_Invoice_Date_From DATE,
    @P_Invoice_Date_To DATE,
    @P_Work_Date_From DATE,
    @P_Work_Date_To DATE,
    @P_Check_Date_From DATE,
    @P_Check_Date_To DATE,
    @P_Aggregate_By VARCHAR(50),
    @P_Order_By VARCHAR(50),
    @P_Eor_Id TINYINT,
    @P_User_Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    --  temp tables and variables
    -- Development
    DECLARE @V_User_Name VARCHAR(100);
    DECLARE @V_Eor_Name VARCHAR(45);
    DECLARE @V_Logo_Path VARCHAR(200);
    DECLARE @Sql NVARCHAR(MAX);
    DECLARE @V_Print_Params VARCHAR(MAX);
    DECLARE @V_Pay_Sheets INT;
    DECLARE @V_Min_Work_Date DATE;
    DECLARE @V_Max_Work_Date DATE;
    DECLARE @V_Date_Diff INT;
    DECLARE @I INT = 0;
    DECLARE @J INT = 0;
    DECLARE @curyear INT;
    DECLARE @paydate DATETIME;
    DECLARE @clientid INT;

    IF ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from dev IDE, not Application
    BEGIN
        SET @P_Office = NULL;
        SET @P_Client_Id = NULL;
        SET @P_Project_Id = NULL;
        SET @P_Invoice_Group_Id_From = NULL;
        SET @P_Invoice_Group_Id_To = NULL;
        SET @P_Invoice_Num_From = NULL;
        SET @P_Invoice_Num_To = NULL;
        SET @P_Batch_From = 58808;
        SET @P_Batch_To = 58808;
        SET @P_Ssn_From = NULL;
        SET @P_Ssn_To = NULL;
        SET @P_Invoice_Date_From = NULL;
        SET @P_Invoice_Date_To = NULL;
        SET @P_Work_Date_From = NULL;
        SET @P_Work_Date_To = NULL;
        SET @P_Check_Date_From = NULL;
        SET @P_Check_Date_To = NULL;
        SET @P_Aggregate_By = 'Invoice';
        SET @P_Order_By = 'Check';
        SET @P_Eor_Id = '1';
        SET @P_User_Id = 1799;
    END;

    IF ISNULL(@P_Aggregate_By, '') = ''
        SET @P_Aggregate_By = 'Invoice';

    SET @V_User_Name =
    (
        SELECT CONCAT(ISNULL(usr.First_Name, ''), ' ', ISNULL(usr.Last_Name, ''))
        FROM CapsPay.Sys_Security_User usr
        WHERE usr.Security_User_Id = @P_User_Id
    );
    SET @V_Eor_Name =
    (
        SELECT Corp_Name
        FROM CapsPay.Aa_Eor
        WHERE Eor_Id = @P_Eor_Id
              AND Is_Deleted = 0
    );
    SET @V_Logo_Path =
    (
        SELECT ISNULL(Logo_Path, 'CAPSUniversalLogo.jpg')
        FROM CapsPay.Aa_Eor
        WHERE Eor_Id = @P_Eor_Id
              AND Is_Deleted = 0
    );

    --  cleanup

    DROP TABLE IF EXISTS #tmpcrkeys;
    DROP TABLE IF EXISTS #tmpcrtx;
    DROP TABLE IF EXISTS #tmpcrtx2;
    DROP TABLE IF EXISTS #tmpcrctab;
    DROP TABLE IF EXISTS #tmpcrregister;
    DROP TABLE IF EXISTS #tmpcrpayments;
    DROP TABLE IF EXISTS #tmp_ig_employee_state_w4;
    DROP TABLE IF EXISTS #tmp_client_id;
    DROP TABLE IF EXISTS #tmp_project_id;
    DROP TABLE IF EXISTS #tmp_gross_lines;
    DROP TABLE IF EXISTS #tmp_concated_fields;
    DROP TABLE IF EXISTS #tmp_pay_sheet_emp_work_dates;
    DROP TABLE IF EXISTS #generic_dates_stuff;
    DROP TABLE IF EXISTS #generic_dates_stuff2;
    DROP TABLE IF EXISTS #generic_dates_stuff3;
    DROP TABLE IF EXISTS #generic_dates_stuff4;
    DROP TABLE IF EXISTS #tmp_check_dd_amount;
    DROP TABLE IF EXISTS #tmp_ps_work_dates;
    DROP TABLE IF EXISTS #tmpcrytdtx;


    CREATE TABLE #tmpcrctab
    (
        table_id BIGINT IDENTITY,
        pay_sheet_id BIGINT NOT NULL,
        rownum BIGINT,
        pay_type_code VARCHAR(50),
        pay_sort_order VARCHAR(10),
        --pay_cost_code VARCHAR(100),
        pay_work_state VARCHAR(20),
        pay_units DECIMAL(18, 4),
        hour_units DECIMAL(18, 4),
        pay_rate DECIMAL(18, 4),
        pay_amount DECIMAL(18, 2),
        pay_taxable_gross DECIMAL(18, 2),
        pay_nontaxable_gross DECIMAL(18, 2),
        pay_taxable_units DECIMAL(18, 2),
        pay_nontaxable_units DECIMAL(18, 2),
        hour_taxable_units DECIMAL(18, 2),
        hour_nontaxable_units DECIMAL(18, 2),
        ded_type_code VARCHAR(255),
        --ded_cost_code VARCHAR(100),
        ded_curr_amount DECIMAL(18, 2),
        ded_Ytd_amount DECIMAL(18, 2),
        fr_type_code VARCHAR(255),
        --fr_cost_code VARCHAR(100),
        fr_amount DECIMAL(18, 2),
        is_negative BIT NOT NULL
            DEFAULT ((0)),
        PRIMARY KEY (table_id)
    );

    CREATE TABLE #tmpcrregister
    (
        [table_id] INT,
        [Pay_Sheet_Id] BIGINT,
        [is_feature] SMALLINT,
        [Process_Center_Name] VARCHAR(45),
        [Addr_Line_1] VARCHAR(45),
        [Addr_Line_2] VARCHAR(45),
        [Addr_City] VARCHAR(45),
        [Addr_State] VARCHAR(15),
        [Addr_Zip] VARCHAR(10),
        [Addr_Country] VARCHAR(25),
        [phone] VARCHAR(20),
        [am_customer_num] VARCHAR(15),
        [client_id] INT,
        [Client_Name] VARCHAR(100),
        [client_type] VARCHAR(30),
        [Proj_Name] NVARCHAR(MAX),
        [job_number] NVARCHAR(MAX),
        [project_id] INT,
        [project_employee_id] INT,
        [eor_employee_id] INT,
        [SSN] VARCHAR(10),
        [SSN_masked] VARCHAR(11),
        [payee] VARCHAR(105),
        [emp_address] VARCHAR(171),
        [agent_name] VARCHAR(40),
        [agent_address] VARCHAR(167),
        [corp_name] VARCHAR(45),
        [fed_id] VARCHAR(11),
        [corp_address] VARCHAR(207),
        [is_corp] INT,
        [res_state] VARCHAR(2),
        [filing_status] VARCHAR(255),
        [num_allowances] SMALLINT,
        [res_stateTaxFiling] VARCHAR(MAX),
        [other_stateTaxFiling] NVARCHAR(MAX),
        [check_date] DATE,
        [pay_date] DATE,
        [invoice_group_id] BIGINT,
        [invoices] NVARCHAR(MAX),
        [batches] NVARCHAR(MAX),
        [occ_description] NVARCHAR(MAX),
        [pay_frequency] VARCHAR(2),
        [unionLocal] NVARCHAR(MAX),
        [work_states] NVARCHAR(MAX),
        [min_work_date] DATE,
        [max_work_date] DATE,
       -- [Work_days] NVARCHAR(MAX),
        [payment_number] BIGINT,
        [payment_type] CHAR(1),
        [check_number] CHAR(40),
        [check_status] CHAR(1),
        [check_amount] DECIMAL(38, 2),
        [dd_amount] DECIMAL(38, 2),
        [aggregate_by] BIGINT,
        [order_by_1] VARCHAR(105),
        [order_by_2] VARCHAR(105),
        [eor_name] VARCHAR(45),
        [logo_path] VARCHAR(200),
        [UserName] VARCHAR(100)
    );

    CREATE INDEX Ix_tmpcrctab_pay_sheet_id ON #tmpcrctab (pay_sheet_id);

    CREATE TABLE #tmp_ig_employee_state_w4
    (
        eor_employee_id BIGINT,
        state VARCHAR(5),
        info_date DATETIME,
        w4source VARCHAR(15),
        w4_parms VARCHAR(MAX)
    );

    CREATE TABLE #tmpcrtx
    (
        table_id BIGINT IDENTITY,
        pay_sheet_id BIGINT,
        pay_sheet_id_dummy BIGINT,
        tx_type VARCHAR(10),
        tx_order BIGINT,
        rownum BIGINT NULL,
        tx_item VARCHAR(255),
        work_state VARCHAR(20),
        pay_units DECIMAL(18, 4),
        hour_units DECIMAL(18, 4),
        tx_rate DECIMAL(18, 4),
        sort_order VARCHAR(20),
        --cost_code VARCHAR(100),
        curr_ded_amt DECIMAL(18, 2),
        Ytd_ded_amt DECIMAL(18, 2),
        pay_taxable_gross DECIMAL(18, 2),
        pay_nontaxable_gross DECIMAL(18, 2),
        pay_taxable_units DECIMAL(18, 2),
        pay_nontaxable_units DECIMAL(18, 2),
        hour_taxable_units DECIMAL(18, 2),
        hour_nontaxable_units DECIMAL(18, 2),
        client_id BIGINT,
        fringe_type VARCHAR(5),
        overhead_type VARCHAR(10),
        overhead_type_id BIGINT,
        fringe_line_updated TINYINT
            DEFAULT 0,
        is_negative BIT NOT NULL
            DEFAULT ((0)),
        is_ytd BIT NOT NULL
            DEFAULT ((0))
            PRIMARY KEY (table_id)
    );

    DROP TABLE IF EXISTS #tmpytdtx;
    CREATE TABLE #tmpytdtx
    (
        table_id BIGINT IDENTITY,
        pay_sheet_id BIGINT,
        pay_sheet_id_dummy BIGINT,
        tx_type VARCHAR(10),
        tx_order BIGINT,
        rownum BIGINT NULL,
        tx_item VARCHAR(255),
        work_state VARCHAR(20),
        pay_units DECIMAL(18, 4),
        hour_units DECIMAL(18, 4),
        tx_rate DECIMAL(18, 4),
        sort_order VARCHAR(20),
        --cost_code VARCHAR(100),
        curr_ded_amt DECIMAL(18, 2),
        Ytd_ded_amt DECIMAL(18, 2),
        pay_taxable_gross DECIMAL(18, 2),
        pay_nontaxable_gross DECIMAL(18, 2),
        pay_taxable_units DECIMAL(18, 2),
        pay_nontaxable_units DECIMAL(18, 2),
        hour_taxable_units DECIMAL(18, 2),
        hour_nontaxable_units DECIMAL(18, 2),
        client_id BIGINT,
        fringe_type VARCHAR(5),
        overhead_type VARCHAR(10),
        overhead_type_id BIGINT,
        fringe_line_updated TINYINT
            DEFAULT 0,
        is_negative BIT NOT NULL
            DEFAULT ((0)),
        is_ytd BIT NOT NULL
            DEFAULT ((0))
            PRIMARY KEY (table_id)
    );

    CREATE INDEX Ix_tmpcrtx_pay_sheet_id ON #tmpcrtx (pay_sheet_id);


    CREATE TABLE #tmpcrytdtx
    (
        id BIGINT IDENTITY,
        pay_sheet_id BIGINT,
        pay_sheet_id_dummy BIGINT,
        tx_type VARCHAR(10),
        tx_order BIGINT,
        rownum BIGINT NULL,
        tx_item VARCHAR(255),
        work_state VARCHAR(20),
        pay_units DECIMAL(18, 4),
        hour_units DECIMAL(18, 4),
        tx_rate DECIMAL(18, 4),
        sort_order VARCHAR(20),
        --cost_code VARCHAR(100),
        curr_ded_amt DECIMAL(18, 2),
        Ytd_ded_amt DECIMAL(18, 2),
        pay_taxable_gross DECIMAL(18, 2),
        pay_nontaxable_gross DECIMAL(18, 2),
        pay_taxable_units DECIMAL(18, 2),
        pay_nontaxable_units DECIMAL(18, 2),
        hour_taxable_units DECIMAL(18, 2),
        hour_nontaxable_units DECIMAL(18, 2),
        client_id BIGINT,
        fringe_type VARCHAR(5),
        overhead_type VARCHAR(10),
        overhead_type_id BIGINT,
        fringe_line_updated TINYINT
            DEFAULT 0,
        is_negative BIT NOT NULL
            DEFAULT ((0)),
        PRIMARY KEY (id)
    );
    CREATE TABLE #tmpcrkeys
    (
        table_id BIGINT IDENTITY,
        pay_sheet_id BIGINT,
        eor_employee_id BIGINT,
        client_id BIGINT,
        as_of_date DATETIME,
        is_corp SMALLINT,
        is_feature SMALLINT,
        pay_sheet_id_payment BIGINT,
        sheet_check_number BIGINT,
        PRIMARY KEY (table_id)
    );

    CREATE INDEX Ix_tmpcrkeys_pay_sheet_id ON #tmpcrkeys (pay_sheet_id);

    CREATE INDEX Ix_tmpcrkeys_pay_sheet_id_payment
    ON #tmpcrkeys (pay_sheet_id_payment);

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

    IF @P_Office IS NOT NULL
        SET @V_Print_Params = CONCAT(   @V_Print_Params,
                                        'Office : ',
                              (
                                  SELECT Process_Center_Name
                                  FROM CapsPay.Ax_Office
                                  WHERE Office_Id = @P_Office
                              ),
                                        ';    '
                                    );

    IF @P_Client_Id IS NOT NULL
    BEGIN
        SET @V_Print_Params = CONCAT(   @V_Print_Params,
                                        'Client : ',
                              (
                                  SELECT STUFF(
                                         (
                                             SELECT DISTINCT
                                                    CONCAT(';', Client_Name)
                                             FROM CapsPay.Cl_Client icl
                                                 JOIN #tmp_client_id
                                                     ON #tmp_client_id.client_id = icl.Client_Id
                                             ORDER BY CONCAT(';', Client_Name)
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
        SET @V_Print_Params = CONCAT(   @V_Print_Params,
                                        'Project : ',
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
                                        ';    '
                                    );
    END;

    IF @P_Invoice_Group_Id_From IS NOT NULL
    BEGIN
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Invoice Group: ', CONVERT(VARCHAR, @P_Invoice_Group_Id_From));

        IF @P_Invoice_Group_Id_To IS NOT NULL
           AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'to : ', CONVERT(VARCHAR, @P_Invoice_Group_Id_To));
        ELSE
            SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
    END;

    IF @P_Invoice_Num_From IS NOT NULL
    BEGIN
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Invoice : ', CONVERT(VARCHAR, @P_Invoice_Num_From));

        IF @P_Invoice_Num_To IS NOT NULL
           AND @P_Invoice_Num_To != @P_Invoice_Num_From
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'to : ', CONVERT(VARCHAR, @P_Invoice_Num_To));
        ELSE
            SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
    END;
    IF @P_Batch_From IS NOT NULL
    BEGIN
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Batch : ', @P_Batch_From);

        IF @P_Batch_To IS NOT NULL
           AND @P_Batch_To != @P_Batch_From
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'to : ', @P_Batch_To);
        ELSE
            SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
    END;

    IF @P_Ssn_From IS NOT NULL
    BEGIN
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'SSN From : ', @P_Ssn_From);

        IF @P_Ssn_To IS NOT NULL
           AND @P_Ssn_To != @P_Ssn_From
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'SSN To : ', @P_Ssn_To);
        ELSE
            SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
    END;

    IF @P_Invoice_Date_From IS NOT NULL
    BEGIN
        SET @V_Print_Params
            = CONCAT(@V_Print_Params, 'Invoice Date : ', FORMAT(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'));

        IF @P_Invoice_Date_To IS NOT NULL
           AND @P_Invoice_Date_To != @P_Invoice_Date_From
            SET @V_Print_Params
                = CONCAT(@V_Print_Params, ' to ', FORMAT(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
    END;
    IF @P_Work_Date_From IS NOT NULL
    BEGIN
        SET @V_Print_Params
            = CONCAT(@V_Print_Params, 'Work Date : ', FORMAT(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'));

        IF @P_Work_Date_To IS NOT NULL
           AND @P_Work_Date_To != @P_Work_Date_From
            SET @V_Print_Params
                = CONCAT(@V_Print_Params, ' to ', FORMAT(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
    END;
    IF @P_Check_Date_From IS NOT NULL
    BEGIN
        SET @V_Print_Params
            = CONCAT(@V_Print_Params, 'Check Date : ', FORMAT(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'));

        IF @P_Check_Date_To IS NOT NULL
           AND @P_Check_Date_To != @P_Check_Date_From
            SET @V_Print_Params
                = CONCAT(@V_Print_Params, ' to ', FORMAT(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ');
        ELSE
            SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ');
    END;

    IF @P_Aggregate_By IS NOT NULL
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Aggregate By: ', @P_Aggregate_By, ';    ');

    IF @P_Eor_Id IS NOT NULL
        SET @V_Print_Params = CONCAT(   @V_Print_Params,
                                        'Corp : ',
                              (
                                  SELECT Corp_Name FROM CapsPay.Aa_Eor WHERE Eor_Id = @P_Eor_Id
                              ),
                                        ';    '
                                    );

    --  Grab the keys
    INSERT #tmpcrkeys
    (
        pay_sheet_id,
        eor_employee_id,
        client_id,
        as_of_date,
        is_corp,
        is_feature,
        pay_sheet_id_payment,
        sheet_check_number
    )
    SELECT DISTINCT
           ps.Pay_Sheet_Id,
           ps.Eor_Employee_Id,
           cl.Client_Id AS client_id,
           COALESCE(ig.Finalized_Date, CONCAT(FORMAT(ig.Pay_Date, 'yyyy-MM-dd'), ' 23:59:59')) AS as_of_date,
           CASE
               WHEN ps.Eor_Loan_Out_Corp_Id IS NULL THEN
                   0
               ELSE
                   1
           END AS is_corp,
           CASE
               WHEN cl_type.Client_Type = 'FEATURE' THEN
                   1
               ELSE
                   0
           END AS is_feature,
           COALESCE(psReissue.Pay_Sheet_Id, ps.Pay_Sheet_Id) AS pay_sheet_id_payment,
           ISNULL(COALESCE(psReissue.Check_Number, ps.Check_Number), '0') AS sheet_check_number
    FROM CapsPay.Pr_Invoice_Group ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON ig.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Office office
            ON pb.Office_Id = office.Office_Id
               AND office.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee emp
            ON ps.Eor_Employee_Id = emp.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        LEFT JOIN CapsPay.Ps_Pay_Sheet psReissue
            ON psReissue.Pay_Sheet_Reprint_Id = ps.Pay_Sheet_Id
               AND psReissue.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Type cl_type
            ON cl_type.Client_Type_Id = cl.Client_Type_Id
               AND cl_type.Is_Deleted = 0
    WHERE ig.Eor_Id = @P_Eor_Id
          AND
          (
              @P_Invoice_Group_Id_From IS NULL
              OR (ig.Invoice_Group_Id
          BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To
                 )
          )
          AND
          (
              @P_Invoice_Num_From IS NULL
              OR (inv.Invoice_Num
          BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To
                 )
          )
          AND
          (
              @P_Batch_From IS NULL
              OR (pb.Batch_Id
          BETWEEN @P_Batch_From AND @P_Batch_To
                 )
          )
          AND
          (
              @P_Ssn_From IS NULL
              OR (ps.Ssn
          BETWEEN @P_Ssn_From AND @P_Ssn_To
                 )
          )
          AND
          (
              @P_Office IS NULL
              OR (office.Office_Id = @P_Office)
          )
          AND
          (
              @P_Client_Id IS NULL
              OR (cl.Client_Id IN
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
              @P_Invoice_Date_From IS NULL
              OR
              (
                  ig.Pay_Date >= @P_Invoice_Date_From
                  AND ig.Pay_Date <= @P_Invoice_Date_To
              )
          )
          AND
          (
              @P_Work_Date_From IS NULL
              OR (tch.Start_Of_Week
          BETWEEN @P_Work_Date_From AND @P_Work_Date_To
                 )
          )
          AND
          (
              @P_Check_Date_From IS NULL
              OR (ig.Pay_Date
          BETWEEN @P_Check_Date_From AND @P_Check_Date_To
                 )
          )
          AND
          (
              ig.Is_Sent_To_Accounting = 1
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
          AND ig.Is_Deleted = 0;

    SELECT *
    INTO #tmp_gross_lines
    FROM
    (
        --Gross
        SELECT tcg.Work_State,
               tch.Pay_Sheet_Id,
               tcg.Work_Start_Date,
               tcg.Work_End_Date,
               tch.Timecard_Header_Id,
               tcg.Timecard_Gross_Id,
               NULL AS Timecard_Expense_Id,
               NULL AS Timecard_Other_Pay_Id,
               tcg.Pay_Type_Id,
               --COALESCE(tcg.Tk1_Val, tcd.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val,
               --COALESCE(tcg.Tk2_Val, tcd.Tk2_Val, tch_tk.Tk2_Val) AS tk2_val,
               --COALESCE(tcg.Tk3_Val, tcd.Tk3_Val, tch_tk.Tk3_Val) AS tk3_val,
               --COALESCE(tcg.Tk4_Val, tcd.Tk4_Val, tch_tk.Tk4_Val) AS tk4_val,
               --COALESCE(tcg.Tk5_Val, tcd.Tk5_Val, tch_tk.Tk5_Val) AS tk5_val,
               tcg.G_Calc_Pay_Rate AS calc_rate,
               tcg.G_Hours AS pay_units,
               tcg.G_Gross AS pay_amount,
               tcg.Is_Taxable,
               CONCAT(sched_occ.Occ_Code, ' ', sched_occ.Description) AS occ_description,
               un.Union_Local_Id,
               un.Description union_description,
               loc.Loc_Code,
               proj.Proj_Name,
               proj.Job_Number,
               ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                   AND tcg.Is_Deleted = 0
            LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tch_tk.Is_Deleted = 0
            INNER JOIN #tmpcrkeys
                ON #tmpcrkeys.pay_sheet_id = tch.Pay_Sheet_Id
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule sched
                ON sched.Schedule_Id = sched_occ.Schedule_Id
                   AND sched.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = proj_loc.Location_Id
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Contract cont
                ON cont.Contract_Id = ISNULL(tcg.Contract_Id, tch.Contract_Id)
                   AND cont.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un
                ON un.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                   AND un.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
        UNION ALL
        --Hour card expenses with no timecard day
        SELECT tcg.Work_State,
               tch.Pay_Sheet_Id,
               tcg.Work_Start_Date,
               tcg.Work_End_Date,
               tch.Timecard_Header_Id,
               tcg.Timecard_Gross_Id,
               NULL AS Timecard_Expense_Id,
               NULL AS Timecard_Other_Pay_Id,
               tcg.Pay_Type_Id,
               --COALESCE(tcg.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val,
               --COALESCE(tcg.Tk2_Val, tch_tk.Tk2_Val) AS tk2_val,
               --COALESCE(tcg.Tk3_Val, tch_tk.Tk3_Val) AS tk3_val,
               --COALESCE(tcg.Tk4_Val, tch_tk.Tk4_Val) AS tk4_val,
               --COALESCE(tcg.Tk5_Val, tch_tk.Tk5_Val) AS tk5_val,
               tcg.G_Calc_Pay_Rate AS calc_rate,
               tcg.G_Hours AS pay_units,
               tcg.G_Gross AS pay_amount,
               tcg.Is_Taxable,
               CONCAT(sched_occ.Occ_Code, ' ', sched_occ.Description) AS occ_description,
               un.Union_Local_Id,
               un.Description union_description,
               loc.Loc_Code,
               proj.Proj_Name,
               proj.Job_Number,
               ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tch_tk.Is_Deleted = 0
            INNER JOIN #tmpcrkeys
                ON #tmpcrkeys.pay_sheet_id = tch.Pay_Sheet_Id
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule sched
                ON sched.Schedule_Id = sched_occ.Schedule_Id
                   AND sched.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tch.Project_Location_Id)
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = proj_loc.Location_Id
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Contract cont
                ON cont.Contract_Id = ISNULL(tcg.Contract_Id, tch.Contract_Id)
                   AND cont.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un
                ON un.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                   AND un.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND tcg.Timecard_Day_Id IS NULL
        --Expenses
        UNION ALL
        SELECT loc.Loc_State AS work_state,
               tch.Pay_Sheet_Id,
               tce.Expense_Date AS work_start_date,
               tce.Expense_Date AS work_end_date,
               tch.Timecard_Header_Id,
               NULL AS timecard_gross_id,
               tce.Timecard_Expense_Id,
               NULL AS timecard_other_pay_id,
               tce.Pay_Type_Id,
               --COALESCE(tce.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val,
               --COALESCE(tce.Tk2_Val, tch_tk.Tk2_Val) AS tk2_val,
               --COALESCE(tce.Tk3_Val, tch_tk.Tk3_Val) AS tk3_val,
               --COALESCE(tce.Tk4_Val, tch_tk.Tk4_Val) AS tk4_val,
               --COALESCE(tce.Tk5_Val, tch_tk.Tk5_Val) AS tk5_val,
               tce.Expense_Rate AS calc_rate,
               tce.Expense_Quantity AS pay_units,
               tce.Expense_Amount AS pay_amount,
               tce.Is_Taxable,
               CONCAT(sched_occ.Occ_Code, ' ', sched_occ.Description) AS occ_description,
               un.Union_Local_Id,
               un.Description union_description,
               loc.Loc_Code,
               proj.Proj_Name,
               proj.Job_Number,
               ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.vw_Tc_Expense tce
                ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tce.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = ISNULL(tce.Project_Location_Id, tch.Project_Location_Id)
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                   AND loc.Is_Deleted = 0
            LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tch_tk.Is_Deleted = 0
            INNER JOIN #tmpcrkeys
                ON #tmpcrkeys.pay_sheet_id = tch.Pay_Sheet_Id
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = tch.Occupation_Id
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule sched
                ON sched.Schedule_Id = sched_occ.Schedule_Id
                   AND sched.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Contract cont
                ON cont.Contract_Id = tch.Contract_Id
                   AND cont.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un
                ON un.Union_Local_Id = tch.Union_Local_Id
                   AND un.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5
        --Other Pay
        UNION ALL
        SELECT loc.Loc_State AS work_state,
               tch.Pay_Sheet_Id,
               tco.Other_Pay_Date AS work_start_date,
               tco.Other_Pay_Date AS work_end_date,
               tch.Timecard_Header_Id,
               NULL AS timecard_gross_id,
               NULL AS Timecard_Expense_Id,
               tco.Timecard_Other_Pay_Id AS timecard_other_pay_id,
               tco.Pay_Type_Id,
               --COALESCE(tco.Tk1_Val, tch_tk.Tk1_Val) AS tk1_val,
               --COALESCE(tco.Tk2_Val, tch_tk.Tk2_Val) AS tk2_val,
               --COALESCE(tco.Tk3_Val, tch_tk.Tk3_Val) AS tk3_val,
               --COALESCE(tco.Tk4_Val, tch_tk.Tk4_Val) AS tk4_val,
               --COALESCE(tco.Tk5_Val, tch_tk.Tk5_Val) AS tk5_val,
               tco.Other_Pay_Rate AS calc_rate,
               tco.Other_Pay_Quantity AS pay_units,
               tco.Other_Pay_Total_Gross AS pay_amount,
               Is_Taxable AS is_taxable,
               CONCAT(sched_occ.Occ_Code, ' ', sched_occ.Description) AS occ_description,
               un.Union_Local_Id,
               un.Description union_description,
               loc.Loc_Code,
               proj.Proj_Name,
               proj.Job_Number,
               ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.vw_Tc_Other_Pay tco
                ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tco.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = proj_loc.Location_Id
                   AND loc.Is_Deleted = 0
            LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tch_tk.Is_Deleted = 0
            INNER JOIN #tmpcrkeys
                ON #tmpcrkeys.pay_sheet_id = tch.Pay_Sheet_Id
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = tch.Occupation_Id
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule sched
                ON sched.Schedule_Id = sched_occ.Schedule_Id
                   AND sched.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Contract cont
                ON cont.Contract_Id = tch.Contract_Id
                   AND cont.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un
                ON un.Union_Local_Id = tch.Union_Local_Id
                   AND un.Is_Deleted = 0
            INNER JOIN CapsPay.As_Other_Pay_Definition other_pay_def
                ON other_pay_def.Other_Pay_Definition_Id = tco.Other_Pay_Definition_Id
                   AND other_pay_def.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5
    ) AS a;

    --Transactions
    --Earnings - gross pay
    INSERT INTO #tmpcrtx
    (
        pay_sheet_id,
        tx_type,
        tx_item,
        work_state,
        pay_units,
        hour_units,
        tx_rate,
        sort_order,
        --cost_code,
        curr_ded_amt,
        Ytd_ded_amt,
        pay_taxable_gross,
        pay_nontaxable_gross,
        pay_taxable_units,
        pay_nontaxable_units,
        hour_taxable_units,
        hour_nontaxable_units,
        is_negative,
        is_ytd
    )
    SELECT #tmpcrkeys.pay_sheet_id,
           'PAY' AS tx_type,
           pt.Description AS tx_item,
           tcg.Work_State,
           SUM(IIF(pt.Is_Show_Hours = 0, ISNULL(COALESCE(tcga.Split_Hours, tcg.pay_units), 0), 0)) AS pay_units,
           SUM(IIF(pt.Is_Show_Hours = 1, ISNULL(COALESCE(tcga.Split_Hours, tcg.pay_units), 0), 0)) AS hour_units,
           tcg.calc_rate AS tx_rate,
           pt.Sort_Order AS sort_order,
           /*CONCAT(
                     COALESCE(tcga.Tk3_Val, tcg.tk3_val, ''),
                     CASE
                         WHEN COALESCE(tcga.Tk2_Val, tcg.tk2_val, '') > '' THEN
                             CONCAT('.', COALESCE(tcga.Tk2_Val, tcg.tk2_val))
                         ELSE
                             ''
                     END,
                     CASE
                         WHEN COALESCE(tcga.Tk1_Val, tcg.tk1_val, '') > '' THEN
                             CONCAT('.', COALESCE(tcga.Tk1_Val, tcg.tk1_val))
                         ELSE
                             ''
                     END,
                     CASE
                         WHEN COALESCE(tcga.Tk4_Val, tcg.tk4_val, '') > '' THEN
                             CONCAT('.', COALESCE(tcga.Tk4_Val, tcg.tk4_val))
                         ELSE
                             ''
                     END,
                     CASE
                         WHEN COALESCE(tcga.Tk5_Val, tcg.tk5_val, '') > '' THEN
                             CONCAT('.', COALESCE(tcga.Tk5_Val, tcg.tk5_val))
                         ELSE
                             ''
                     END
                 ) AS cost_code,*/
           SUM(COALESCE(tcga.Split_Gross, tcg.pay_amount)) AS curr_ded_amt,
           0 AS Ytd_ded_amt,
           SUM(   CASE
                      WHEN ISNULL(tcg.Is_Taxable, 1) = 1 THEN
                          COALESCE(tcga.Split_Gross, tcg.pay_amount)
                      ELSE
                          0
                  END
              ) AS pay_taxable_gross,
           SUM(   CASE
                      WHEN ISNULL(tcg.Is_Taxable, 1) = 0 THEN
                          COALESCE(tcga.Split_Gross, tcg.pay_amount)
                      ELSE
                          0
                  END
              ) AS pay_nontaxable_gross,
           SUM(   IIF(pt.Is_Show_Hours = 0,
                      CASE
                          WHEN ISNULL(tcg.Is_Taxable, 1) = 1 THEN
                              COALESCE(tcga.Split_Hours, tcg.pay_units)
                          ELSE
                              0
                      END,
                      0)
              ) AS pay_taxable_units,
           SUM(   IIF(pt.Is_Show_Hours = 0,
                      CASE
                          WHEN ISNULL(tcg.Is_Taxable, 1) = 0 THEN
                              COALESCE(tcga.Split_Hours, tcg.pay_units)
                          ELSE
                              0
                      END,
                      0)
              ) AS pay_nontaxable_units,
           SUM(   IIF(pt.Is_Show_Hours = 1,
                      CASE
                          WHEN ISNULL(tcg.Is_Taxable, 1) = 1 THEN
                              COALESCE(tcga.Split_Hours, tcg.pay_units)
                          ELSE
                              0
                      END,
                      0)
              ) AS hour_taxable_units,
           SUM(   IIF(pt.Is_Show_Hours = 1,
                      CASE
                          WHEN ISNULL(tcg.Is_Taxable, 1) = 0 THEN
                              COALESCE(tcga.Split_Hours, tcg.pay_units)
                          ELSE
                              0
                      END,
                      0)
              ) AS hour_nontaxable_units,
           ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative,
           0
    FROM #tmpcrkeys
        INNER JOIN #tmp_gross_lines tcg
            ON #tmpcrkeys.pay_sheet_id = tcg.Pay_Sheet_Id
        LEFT JOIN CapsPay.Tc_Timecard_Gross_Alloc tcga
            ON tcga.Timecard_Gross_Id = tcg.Timecard_Gross_Id
               AND tcga.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Pay_Type pt
            ON tcg.Pay_Type_Id = pt.Pay_Type_Id
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tcg.Timecard_Header_Id
    GROUP BY #tmpcrkeys.pay_sheet_id,
             pt.Description,
             tcg.Work_State,
             tcg.calc_rate,
             pt.Sort_Order, /*
             CONCAT(
                       COALESCE(tcga.Tk3_Val, tcg.tk3_val, ''),
                       CASE
                           WHEN COALESCE(tcga.Tk2_Val, tcg.tk2_val, '') > '' THEN
                               CONCAT('.', COALESCE(tcga.Tk2_Val, tcg.tk2_val))
                           ELSE
                               ''
                       END,
                       CASE
                           WHEN COALESCE(tcga.Tk1_Val, tcg.tk1_val, '') > '' THEN
                               CONCAT('.', COALESCE(tcga.Tk1_Val, tcg.tk1_val))
                           ELSE
                               ''
                       END,
                       CASE
                           WHEN COALESCE(tcga.Tk4_Val, tcg.tk4_val, '') > '' THEN
                               CONCAT('.', COALESCE(tcga.Tk4_Val, tcg.tk4_val))
                           ELSE
                               ''
                       END,
                       CASE
                           WHEN COALESCE(tcga.Tk5_Val, tcg.tk5_val, '') > '' THEN
                               CONCAT('.', COALESCE(tcga.Tk5_Val, tcg.tk5_val))
                           ELSE
                               ''
                       END
                   ),*/
             tcha.Is_Negative_Adjustment
    ORDER BY #tmpcrkeys.pay_sheet_id,
             pt.Sort_Order,
             pt.Description,
             tcg.Work_State,
             tcg.calc_rate,
             ISNULL(tcha.Is_Negative_Adjustment, 0);

    --    --  Employee Deductions
    --    --  Deductions - employee tax
    INSERT INTO #tmpcrtx
    (
        pay_sheet_id,
        tx_type,
        tx_item,
        sort_order,
        curr_ded_amt,
        is_negative
    )
    SELECT #tmpcrkeys.pay_sheet_id,
           'DED',
           CASE
               WHEN COALESCE(emp_tax.State, '') != '' THEN
                   CONCAT(taxType.Description, ' - ', emp_tax.State)
               ELSE
                   taxType.Description
           END AS tx_item,
           NULL AS sort_order,
           SUM(ISNULL(emp_tax.Amount, 0)) AS curr_ded_amt,
           ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative
    FROM #tmpcrkeys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmpcrkeys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Eor_Tax emp_tax
            ON tch.Timecard_Header_Id = emp_tax.Timecard_Header_Id
               AND emp_tax.Is_Employee_Tax = 1
               AND emp_tax.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tch.Timecard_Header_Id = tcha.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Tax_Type taxType
            ON emp_tax.Tax_Type_Id = taxType.Tax_Type_Id
        LEFT JOIN CapsPay.Eo_Eor_Employee_Address empAddr
            ON ps.Eor_Employee_Address_Res_Id = empAddr.Eor_Employee_Address_Id
    GROUP BY #tmpcrkeys.pay_sheet_id,
             CASE
                 WHEN COALESCE(emp_tax.State, '') != '' THEN
                     CONCAT(taxType.Description, ' - ', emp_tax.State)
                 ELSE
                     taxType.Description
             END,
             tcha.Is_Negative_Adjustment,
             taxType.Sort_Order
    ORDER BY #tmpcrkeys.pay_sheet_id,
             taxType.Sort_Order,
             tx_item,
             ISNULL(tcha.Is_Negative_Adjustment, 0);


    INSERT INTO #tmpytdtx
    (
        pay_sheet_id,
        tx_type,
        tx_item,
        sort_order,
        Ytd_ded_amt,
        is_negative,
        is_ytd
    )
    SELECT keys.pay_sheet_id,
           'DED',
           CASE
               WHEN COALESCE(tax.State, '') != '' THEN
                   CONCAT(taxType.Description, ' - ', tax.State)
               ELSE
                   taxType.Description
           END AS tx_item,
           NULL AS sort_order,
           SUM(ISNULL(tax.Amount, 0)) AS ytd_ded_amt,
           ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative,
           CASE
               WHEN ISNULL(tax.Amount, 0) != 0 THEN
                   1
               ELSE
                   0
           END AS Is_ytd
    FROM #tmpcrkeys keys
        JOIN CapsPay.Ps_Pay_Sheet sheet
            ON sheet.Eor_Employee_Id = keys.eor_employee_id
               AND sheet.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group sheet_ig
            ON sheet_ig.Invoice_Group_Id = sheet.Invoice_Group_Id
               AND sheet_ig.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Ps_Eor_Tax tax
            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tax.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON keys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Tax_Type taxType
            ON tax.Tax_Type_Id = taxType.Tax_Type_Id
               AND taxType.Is_Deleted = 0
        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
    WHERE tax.Is_Deleted = 0
          AND tax.Is_Employee_Tax = 1
          AND
          (
              (
                  ps.Pay_Sheet_Id <> sheet.Pay_Sheet_Id
                  AND sheet_ig.Is_Finalized = 1
                  AND ig.Finalized_Date >= sheet_ig.Finalized_Date
                  AND YEAR(sheet_ig.Finalized_Date) = YEAR(ig.Finalized_Date)
                  AND ps.Pay_Date >= sheet.Pay_Date
              )
              OR (ps.Pay_Sheet_Id = sheet.Pay_Sheet_Id)
          --  AND ISNULL(ps.Pay_Sheet_Reprint_Id, 0) <> ISNULL(sheet.Pay_Sheet_Id, 0)
          )
          AND
          (
              @P_Client_Id IS NULL
              OR (cl.Client_Id IN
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
    GROUP BY keys.pay_sheet_id,
             CASE
                 WHEN COALESCE(tax.State, '') != '' THEN
                     CONCAT(taxType.Description, ' - ', tax.State)
                 ELSE
                     taxType.Description
             END,
             taxType.Sort_Order,
             ISNULL(tcha.Is_Negative_Adjustment, 0),
             CASE
                 WHEN ISNULL(tax.Amount, 0) != 0 THEN
                     1
                 ELSE
                     0
             END
    ORDER BY keys.pay_sheet_id,
             taxType.Sort_Order,
             tx_item,
             ISNULL(tcha.Is_Negative_Adjustment, 0);


    --  Deductions - regular
    INSERT INTO #tmpcrtx
    (
        pay_sheet_id,
        tx_type,
        tx_item,
        sort_order,
        curr_ded_amt,
        is_negative
    )
    SELECT #tmpcrkeys.pay_sheet_id,
           'DED',
           ded_type.Description,
           200000,
           SUM(ISNULL(ded.Amount, 0)) AS curr_ded_amt,
           ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative
    FROM #tmpcrkeys
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON #tmpcrkeys.pay_sheet_id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Deduction ded
            ON tch.Timecard_Header_Id = ded.Timecard_Header_Id
               AND ded.Is_Not_Taken = 0
               AND ded.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Deduction_Type ded_type
            ON ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
    GROUP BY #tmpcrkeys.pay_sheet_id,
             ded_type.Description,
             ISNULL(tcha.Is_Negative_Adjustment, 0)
    ORDER BY #tmpcrkeys.pay_sheet_id,
             ded_type.Description,
             ISNULL(tcha.Is_Negative_Adjustment, 0);

    INSERT INTO #tmpytdtx
    (
        pay_sheet_id,
        tx_type,
        tx_item,
        sort_order,
        Ytd_ded_amt,
        is_negative,
        is_ytd
    )
    SELECT keys.pay_sheet_id,
           'DED',
           dedType.Description,
           200000,
           SUM(ISNULL(ded.Amount, 0)) AS Ytd_ded_amt,
           ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative,
           CASE
               WHEN ISNULL(ded.Amount, 0) != 0 THEN
                   1
               ELSE
                   0
           END AS Is_ytd
    FROM #tmpcrkeys keys
        JOIN CapsPay.Ps_Pay_Sheet sheet
            ON sheet.Eor_Employee_Id = keys.eor_employee_id
               AND sheet.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Deduction ded
            ON ded.Timecard_Header_Id = tch.Timecard_Header_Id
               AND ded.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON keys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group sheet_ig
            ON sheet_ig.Invoice_Group_Id = sheet.Invoice_Group_Id
               AND sheet_ig.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Deduction_Type dedType
            ON dedType.Deduction_Type_Id = ded.Deduction_Type_Id
               AND dedType.Is_Deleted = 0
        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
    WHERE ded.Is_Deleted = 0
          AND
          (
              (
                  ps.Pay_Sheet_Id <> sheet.Pay_Sheet_Id
                  AND sheet_ig.Is_Finalized = 1
                  AND ig.Finalized_Date >= sheet_ig.Finalized_Date
                  AND YEAR(ig.Finalized_Date) = YEAR(sheet_ig.Finalized_Date)
                  AND ps.Pay_Date >= sheet.Pay_Date
              )
              OR (ps.Pay_Sheet_Id = sheet.Pay_Sheet_Id)
          )
          AND
          (
              @P_Client_Id IS NULL
              OR (cl.Client_Id IN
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
    GROUP BY keys.pay_sheet_id,
             dedType.Description,
             ISNULL(tcha.Is_Negative_Adjustment, 0),
             CASE
                 WHEN ISNULL(ded.Amount, 0) != 0 THEN
                     1
                 ELSE
                     0
             END
    ORDER BY keys.pay_sheet_id,
             dedType.Description,
             ISNULL(tcha.Is_Negative_Adjustment, 0);

    --  Deductions - garnishments
    INSERT INTO #tmpcrtx
    (
        pay_sheet_id,
        tx_type,
        tx_item,
        sort_order,
        curr_ded_amt,
        is_negative
    )
    SELECT #tmpcrkeys.pay_sheet_id,
           'DED' AS tx_type,
           CONCAT(
                     MAX(garn_type.Garnishment_Type),
                     ISNULL(CONCAT(' - ',
                                   COALESCE(   CASE
                                                   WHEN eo_garn.Case_Identifier = '' THEN
                                                       NULL
                                                   ELSE
                                                       eo_garn.Case_Identifier
                                               END,
                                               CASE
                                                   WHEN eo_garn.Order_Identifier = '' THEN
                                                       NULL
                                                   ELSE
                                                       eo_garn.Order_Identifier
                                               END,
                                               CASE
                                                   WHEN eo_garn.Identifier = '' THEN
                                                       NULL
                                                   ELSE
                                                       eo_garn.Identifier
                                               END
                                           )
                                  ),
                            ''
                           )
                 ) AS pay_type_code,
           300000 AS sort_order,
           SUM(ISNULL(garn.Amount, 0)) AS curr_ded_amt,
           0 AS is_negative
    FROM #tmpcrkeys
        INNER JOIN CapsPay.Ps_Deduction garn
            ON #tmpcrkeys.pay_sheet_id = garn.Pay_Sheet_Id
               AND garn.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee_Garnishment eo_garn
            ON garn.Eor_Employee_Garnishment_Id = eo_garn.Eor_Employee_Garnishment_Id
        LEFT JOIN CapsPay.Pr_Garnishment_Type garn_type
            ON garn_type.Garnishment_Type_Id = eo_garn.Garnishment_Type_Id
               AND garn_type.Is_Deleted = 0
    GROUP BY #tmpcrkeys.pay_sheet_id,
             ISNULL(CONCAT(' - ',
                           COALESCE(   CASE
                                           WHEN eo_garn.Case_Identifier = '' THEN
                                               NULL
                                           ELSE
                                               eo_garn.Case_Identifier
                                       END,
                                       CASE
                                           WHEN eo_garn.Order_Identifier = '' THEN
                                               NULL
                                           ELSE
                                               eo_garn.Order_Identifier
                                       END,
                                       CASE
                                           WHEN eo_garn.Identifier = '' THEN
                                               NULL
                                           ELSE
                                               eo_garn.Identifier
                                       END
                                   )
                          ),
                    ''
                   )
    ORDER BY #tmpcrkeys.pay_sheet_id,
             pay_type_code;

    INSERT INTO #tmpytdtx
    (
        pay_sheet_id,
        tx_type,
        tx_item,
        sort_order,
        Ytd_ded_amt,
        is_ytd
    )
    SELECT keys.pay_sheet_id,
           'DED' AS tx_type,
           CONCAT(
                     MAX(garn_type.Garnishment_Type),
                     ISNULL(CONCAT(' - ',
                                   COALESCE(   CASE
                                                   WHEN eor_garn.Case_Identifier = '' THEN
                                                       NULL
                                                   ELSE
                                                       eor_garn.Case_Identifier
                                               END,
                                               CASE
                                                   WHEN eor_garn.Order_Identifier = '' THEN
                                                       NULL
                                                   ELSE
                                                       eor_garn.Order_Identifier
                                               END,
                                               CASE
                                                   WHEN eor_garn.Identifier = '' THEN
                                                       NULL
                                                   ELSE
                                                       eor_garn.Identifier
                                               END
                                           )
                                  ),
                            ''
                           )
                 ) AS pay_type_code,
           300000 AS sort_order,
           SUM(ISNULL(ded.Amount, 0)) AS Ytd_ded_amt,
           CASE
               WHEN ISNULL(ded.Amount, 0) != 0 THEN
                   1
               ELSE
                   0
           END AS Is_ytd
    FROM CapsPay.Ps_Deduction ded
        INNER JOIN #tmpcrkeys keys
            ON ded.Pay_Sheet_Id = keys.pay_sheet_id
        INNER JOIN CapsPay.Ps_Pay_Sheet ded_ps
            ON ded_ps.Pay_Sheet_Id = ded.Pay_Sheet_Id
               AND ded_ps.Is_Deleted = 0
               AND ded.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ded_ig
            ON ded_ig.Invoice_Group_Id = ded_ps.Invoice_Group_Id
               AND ded_ig.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Eor_Employee_Id = ded_ps.Eor_Employee_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ded_ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee_Garnishment eor_garn
            ON eor_garn.Eor_Employee_Garnishment_Id = ded.Eor_Employee_Garnishment_Id
        LEFT OUTER JOIN CapsPay.Pr_Garnishment_Type garn_type
            ON garn_type.Garnishment_Type_Id = eor_garn.Garnishment_Type_Id
               AND garn_type.Is_Deleted = 0
    WHERE ded.Eor_Employee_Garnishment_Id IS NOT NULL
          AND
          (
              (
                  ps.Pay_Sheet_Id <> ded_ps.Pay_Sheet_Id
                  AND ded_ig.Is_Finalized = 1
                  AND ded_ig.Is_Checks_Printed = 1
                  AND ig.Finalized_Date >= ded_ig.Finalized_Date
                  AND YEAR(ig.Finalized_Date) = YEAR(ded_ig.Finalized_Date)
                  AND ps.Pay_Date >= ded_ps.Pay_Date -- Need to deal with the year end checks that are cut at year end for the following calender year					)					
              )
              OR (ps.Pay_Sheet_Id = ded_ps.Pay_Sheet_Id)
          )
          AND
          (
              @P_Client_Id IS NULL
              OR (cl.Client_Id IN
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
    GROUP BY keys.pay_sheet_id,
             eor_garn.Case_Identifier,
             eor_garn.Identifier,
             eor_garn.Order_Identifier,
             garn_type.Garnishment_Type,
             CASE
                 WHEN ISNULL(ded.Amount, 0) != 0 THEN
                     1
                 ELSE
                     0
             END
    ORDER BY keys.pay_sheet_id,
             pay_type_code;



    --  Deductions - trusts
    INSERT INTO #tmpcrtx
    (
        pay_sheet_id,
        tx_type,
        tx_item,
        sort_order,
        curr_ded_amt,
        is_negative
    )
    SELECT #tmpcrkeys.pay_sheet_id,
           'DED' AS tx_type,
           CONCAT(
                     'Trust Fund',
                     ISNULL(CONCAT(   ' - ',
                                      CASE
                                          WHEN COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name) = '' THEN
                                              NULL
                                          ELSE
                                              COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name)
                                      END
                                  ),
                            ''
                           )
                 ) AS pay_type_code,
           400000 AS sort_order,
           SUM(ISNULL(trust.Amount, 0)) AS curr_ded_amt,
           0
    FROM #tmpcrkeys
        INNER JOIN CapsPay.Ps_Deduction trust
            ON #tmpcrkeys.pay_sheet_id = trust.Pay_Sheet_Id
               AND trust.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust
            ON trust.Eor_Employee_Minor_Trust_Fund_Id = eo_trust.Eor_Employee_Minor_Trust_Fund_Id
        LEFT JOIN CapsPay.Pr_Vendor vendor
            ON eo_trust.Pr_Vendor_Id = vendor.Pr_Vendor_Id
        LEFT JOIN CapsPay.Pr_Vendor vendor2
            ON eo_trust.Pr_Vendor2_Id = vendor2.Pr_Vendor_Id
    GROUP BY #tmpcrkeys.pay_sheet_id,
             CONCAT(
                       'Trust Fund',
                       ISNULL(CONCAT(   ' - ',
                                        CASE
                                            WHEN COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name) = '' THEN
                                                NULL
                                            ELSE
                                                COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name)
                                        END
                                    ),
                              ''
                             )
                   )
    ORDER BY #tmpcrkeys.pay_sheet_id,
             pay_type_code;

    INSERT INTO #tmpytdtx
    (
        pay_sheet_id,
        tx_type,
        tx_item,
        sort_order,
        Ytd_ded_amt,
        is_negative,
        is_ytd
    )
    SELECT keys.pay_sheet_id,
           'DED' AS tx_type,
           CONCAT(
                     'Trust Fund',
                     ISNULL(CONCAT(   ' - ',
                                      CASE
                                          WHEN COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name) = '' THEN
                                              NULL
                                          ELSE
                                              COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name)
                                      END
                                  ),
                            ''
                           )
                 ) AS pay_type_code,
           400000 AS sort_order,
           SUM(ISNULL(trust.Amount, 0)) AS Ytd_ded_amt,
           ISNULL(tcha.Is_Negative_Adjustment, 0) AS is_negative,
           CASE
               WHEN ISNULL(trust.Amount, 0) != 0 THEN
                   1
               ELSE
                   0
           END AS Is_ytd
    FROM #tmpcrkeys keys
        JOIN CapsPay.Ps_Pay_Sheet sheet
            ON sheet.Eor_Employee_Id = keys.eor_employee_id
               AND sheet.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Deduction trust
            ON trust.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND trust.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON keys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group sheet_ig
            ON sheet_ig.Invoice_Group_Id = sheet.Invoice_Group_Id
               AND sheet_ig.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund eor_mtf
            ON eor_mtf.Eor_Employee_Minor_Trust_Fund_Id = trust.Eor_Employee_Minor_Trust_Fund_Id
        LEFT JOIN CapsPay.Pr_Vendor vendor
            ON eor_mtf.Pr_Vendor_Id = vendor.Pr_Vendor_Id
        LEFT JOIN CapsPay.Pr_Vendor vendor2
            ON eor_mtf.Pr_Vendor2_Id = vendor2.Pr_Vendor_Id
        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
    WHERE trust.Eor_Employee_Minor_Trust_Fund_Id IS NOT NULL
          AND trust.Is_Deleted = 0
          AND
          (
              (
                  ps.Pay_Sheet_Id <> sheet.Pay_Sheet_Id
                  AND sheet_ig.Is_Finalized = 1
                  AND ig.Finalized_Date >= sheet_ig.Finalized_Date
                  AND YEAR(ig.Finalized_Date) = YEAR(sheet_ig.Finalized_Date)
                  AND ps.Pay_Date >= sheet.Pay_Date
              )
              OR (ps.Pay_Sheet_Id = sheet.Pay_Sheet_Id)
          )
          AND
          (
              @P_Client_Id IS NULL
              OR (cl.Client_Id IN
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
    GROUP BY keys.pay_sheet_id,
             CONCAT(
                       'Trust Fund',
                       ISNULL(CONCAT(   ' - ',
                                        CASE
                                            WHEN COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name) = '' THEN
                                                NULL
                                            ELSE
                                                COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name)
                                        END
                                    ),
                              ''
                             )
                   ),
             vendor.Vendor_Name,
             ISNULL(tcha.Is_Negative_Adjustment, 0),
             CASE
                 WHEN ISNULL(trust.Amount, 0) != 0 THEN
                     1
                 ELSE
                     0
             END
    ORDER BY keys.pay_sheet_id,
             pay_type_code;


    --  cross-tab
    DELETE FROM #tmpcrtx
    WHERE curr_ded_amt = 0;

    DELETE FROM #tmpytdtx
    WHERE Ytd_ded_amt = 0
          AND is_ytd = 0;

    UPDATE crtx
    SET crtx.Ytd_ded_amt = ytd.Ytd_ded_amt
    FROM #tmpcrtx crtx
        JOIN #tmpytdtx ytd
            ON ytd.pay_sheet_id = crtx.pay_sheet_id
               AND ytd.tx_item = crtx.tx_item
               AND ytd.tx_type = crtx.tx_type;




    UPDATE #tmpcrtx
    SET rownum = t2.rowNumber
    FROM #tmpcrtx t1
        INNER JOIN
        (
            SELECT ROW_NUMBER() OVER (PARTITION BY pay_sheet_id, tx_type ORDER BY table_id) rowNumber,
                   pay_sheet_id,
                   tx_type,
                   table_id
            FROM #tmpcrtx
        ) t2
            ON t1.pay_sheet_id = t2.pay_sheet_id
               AND t1.tx_type = t2.tx_type
               AND t1.table_id = t2.table_id;


    SELECT *
    INTO #tmpcrtx2
    FROM #tmpcrtx;




    --  create cross-tab result set (Pay, Ded and Billing items side-by-side)
    INSERT #tmpcrctab
    (
        pay_sheet_id,
        rownum
    )
    SELECT t1.pay_sheet_id,
           COALESCE(t1.rownum, t2.rownum) AS sequence
    FROM #tmpcrtx t1
        LEFT JOIN #tmpcrtx2 t2
            ON t1.pay_sheet_id = t2.pay_sheet_id
               AND t1.rownum = t2.rownum
    GROUP BY t1.pay_sheet_id,
             COALESCE(t1.rownum, t2.rownum);



    UPDATE tr
    SET pay_type_code = t1.tx_item,
        pay_work_state = t1.work_state,
        --pay_cost_code = t1.cost_code,
        pay_units = t1.pay_units,
        hour_units = t1.hour_units,
        pay_rate = t1.tx_rate,
        pay_amount = t1.curr_ded_amt,
        pay_taxable_gross = t1.pay_taxable_gross,
        pay_nontaxable_gross = t1.pay_nontaxable_gross,
        pay_taxable_units = t1.pay_taxable_units,
        pay_nontaxable_units = t1.pay_nontaxable_units,
        hour_taxable_units = t1.hour_taxable_units,
        hour_nontaxable_units = t1.hour_nontaxable_units
    FROM #tmpcrctab tr
        INNER JOIN #tmpcrtx t1
            ON tr.pay_sheet_id = t1.pay_sheet_id
               AND tr.rownum = t1.rownum
    WHERE t1.tx_type = 'PAY';



    UPDATE tr
    SET ded_type_code = t1.tx_item,
        --ded_cost_code = t1.cost_code,
        ded_curr_amount = t1.curr_ded_amt,
        tr.ded_Ytd_amount = t1.Ytd_ded_amt
    FROM #tmpcrctab tr
        INNER JOIN #tmpcrtx t1
            ON tr.pay_sheet_id = t1.pay_sheet_id
               AND tr.rownum = t1.rownum
    WHERE t1.tx_type = 'DED';


    --	allowances for res state, work states
    IF OBJECT_ID('tempdb..#tmp_ig_employee_states') IS NOT NULL
        DROP TABLE #tmp_ig_employee_states;

    CREATE TABLE #tmp_ig_employee_states
    (
        eor_employee_id BIGINT,
        state VARCHAR(15),
        pay_sheet_id BIGINT,
        info_date DATETIME
    );

    INSERT INTO #tmp_ig_employee_states
    (
        eor_employee_id,
        state,
        pay_sheet_id,
        info_date
    )
    --	res state
    SELECT DISTINCT
           #tmpcrkeys.eor_employee_id,
           eor_emp_addr.State,
           #tmpcrkeys.pay_sheet_id,
           #tmpcrkeys.as_of_date
    FROM #tmpcrkeys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmpcrkeys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr
            ON ps.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
    WHERE #tmpcrkeys.is_corp = 0
    UNION -- work states
    SELECT DISTINCT
           #tmpcrkeys.eor_employee_id,
           tcg.Work_State,
           #tmpcrkeys.pay_sheet_id,
           MAX(#tmpcrkeys.as_of_date) AS as_of_date
    FROM #tmpcrkeys
        INNER JOIN #tmp_gross_lines tcg
            ON #tmpcrkeys.pay_sheet_id = tcg.Pay_Sheet_Id
    WHERE #tmpcrkeys.is_corp = 0
    GROUP BY #tmpcrkeys.eor_employee_id,
             tcg.Work_State,
             #tmpcrkeys.pay_sheet_id;

    CREATE INDEX Ix_zz_ig_employee_states_eor_employee_id_state
    ON #tmp_ig_employee_states (
                                   eor_employee_id ASC,
                                   state
                               );

    EXECUTE CapsPay.rp_get_allowances_for_states;

    IF OBJECT_ID('tempdb..#tmp_ig_employee_state_w42') IS NOT NULL
        DROP TABLE #tmp_ig_employee_state_w42;

    SELECT *
    INTO #tmp_ig_employee_state_w42
    FROM #tmp_ig_employee_state_w4;

    SELECT DISTINCT
           O_icr_keys.pay_sheet_id,
           REPLACE(STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', tcg.occ_description)
                       FROM #tmp_gross_lines tcg
                       WHERE tcg.Pay_Sheet_Id = O_icr_keys.pay_sheet_id
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        ),
                   '&amp;',
                   '&'
                  ) AS Occ_description,
           REPLACE(STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', tcg.union_description)
                       FROM #tmp_gross_lines tcg
                       WHERE tcg.Pay_Sheet_Id = O_icr_keys.pay_sheet_id
                       ORDER BY CONCAT(',', tcg.union_description)
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        ),
                   '&amp;',
                   '&'
                  ) AS Unionlocal,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', tcg.Work_State)
               FROM #tmp_gross_lines tcg
               WHERE tcg.Pay_Sheet_Id = O_icr_keys.pay_sheet_id
               ORDER BY CONCAT(',', tcg.Work_State)
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS Work_states,
           STUFF(
                    (
                        SELECT DISTINCT
                               CONCAT(',', tcg.Proj_Name)
                        FROM #tmp_gross_lines tcg
                        WHERE tcg.Pay_Sheet_Id = O_icr_keys.pay_sheet_id
                        ORDER BY CONCAT(',', tcg.Proj_Name)
                        FOR XML PATH(''), TYPE
                    ).value('.', 'NVARCHAR(MAX)'),
                    1,
                    1,
                    ''
                ) AS proj_name,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', tcg.Job_Number)
               FROM #tmp_gross_lines tcg
               WHERE tcg.Pay_Sheet_Id = O_icr_keys.pay_sheet_id
               ORDER BY CONCAT(',', tcg.Job_Number)
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS Job_number,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', inv.Invoice_Num)
               FROM #tmpcrkeys i_iwr_keys
                   INNER JOIN CapsPay.Ps_Pay_Sheet ps
                       ON ps.Pay_Sheet_Id = i_iwr_keys.pay_sheet_id
                          AND ps.Is_Deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice inv
                       ON inv.Invoice_Group_Id = ps.Invoice_Group_Id
                          AND inv.Is_Deleted = 0
               WHERE i_iwr_keys.pay_sheet_id = O_icr_keys.pay_sheet_id
               ORDER BY CONCAT(',', inv.Invoice_Num)
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS Invoices,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', pb.Batch_Id)
               FROM #tmpcrkeys i_iwr_keys
                   INNER JOIN CapsPay.Ps_Pay_Sheet ps
                       ON ps.Pay_Sheet_Id = i_iwr_keys.pay_sheet_id
                          AND ps.Is_Deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice inv
                       ON inv.Invoice_Group_Id = ps.Invoice_Group_Id
                          AND inv.Is_Deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb
                       ON pb.Invoice_Id = inv.Invoice_Id
                          AND pb.Is_Deleted = 0
               WHERE i_iwr_keys.pay_sheet_id = O_icr_keys.pay_sheet_id
               ORDER BY CONCAT(',', pb.Batch_Id)
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS [Batches]
    INTO #tmp_concated_fields
    FROM #tmpcrkeys O_icr_keys;

    /*
    SELECT Pay_Sheet_Id,
           Work_Start_Date AS min_work_date,
           Work_End_Date AS max_work_date,
           ROW_NUMBER() OVER (ORDER BY Pay_Sheet_Id) AS rownum
    INTO #tmp_pay_sheet_emp_work_dates
    FROM #tmp_gross_lines;

    CREATE TABLE #generic_dates_stuff
    (
        pay_sheet_id BIGINT,
        work_start_date DATE,
        dt INT,
        dm INT,
        dy INT
    );

    SET @V_Pay_Sheets =
    (
        SELECT COUNT(*)FROM #tmp_pay_sheet_emp_work_dates
    );

    WHILE @J <= @V_Pay_Sheets
    BEGIN
        SELECT @V_Min_Work_Date = min_work_date,
               @V_Max_Work_Date = max_work_date
        FROM #tmp_pay_sheet_emp_work_dates
        WHERE rownum = @J;

        SET @V_Date_Diff = DATEDIFF(DAY, @V_Min_Work_Date, @V_Max_Work_Date);

        WHILE @I <= @V_Date_Diff
        BEGIN
            INSERT INTO #generic_dates_stuff
            SELECT DISTINCT
                   Pay_Sheet_Id,
                   DATEADD(DAY, @I, @V_Min_Work_Date),
                   DATENAME(DAY, DATEADD(DAY, @I, @V_Min_Work_Date)) AS dt,
                   MONTH(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dm,
                   YEAR(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dy
            FROM #tmp_pay_sheet_emp_work_dates
            WHERE rownum = @J;

            SET @I = @I + 1;
        END;

        SET @I = 0;
        SET @J = @J + 1;
    END;

    SELECT DISTINCT
           t2.pay_sheet_id,
           DENSE_RANK() OVER (ORDER BY dy, dm) AS rk,
           dy,
           CONCAT(' ',
                  dm,
                  '/',
                  STUFF(
                  (
                      SELECT CONCAT(', ', dt)
                      FROM #generic_dates_stuff AS t1
                      WHERE t1.pay_sheet_id = t2.pay_sheet_id
                            AND t1.dm = t2.dm
                            AND t1.dy = t2.dy
                      GROUP BY dt
                      ORDER BY CONVERT(INT, dt)
                      FOR XML PATH('')
                  ),
                  1,
                  1,
                  ''
                       )
                 ) AS returnval
    INTO #generic_dates_stuff2
    FROM #generic_dates_stuff AS t2;

    SELECT DISTINCT
           pay_sheet_id,
           DENSE_RANK() OVER (ORDER BY dy) AS rk,
           CONCAT(STUFF(
                  (
                      SELECT CONCAT(',', t1.returnval)
                      FROM #generic_dates_stuff2 t1
                      WHERE t1.pay_sheet_id = t2.pay_sheet_id
                            AND t1.dy = t2.dy
                      ORDER BY rk
                      FOR XML PATH('')
                  ),
                  1,
                  1,
                  ''
                       ),
                  '/',
                  dy
                 ) AS returnval
    INTO #generic_dates_stuff3
    FROM #generic_dates_stuff2 t2;

    SELECT DISTINCT
           t2.pay_sheet_id,
           STUFF(
           (
               SELECT CONCAT(',', t1.returnval)
               FROM #generic_dates_stuff3 t1
               WHERE t1.pay_sheet_id = t2.pay_sheet_id
               ORDER BY rk
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS returnval
    INTO #generic_dates_stuff4
    FROM #generic_dates_stuff3 t2;
	*/

    --check and dd amount
    SELECT payment.Pay_Sheet_Id,
           SUM(ISNULL(IIF(payment.Payment_Type = 'C', payment.Amount, 0), 0)) AS check_amount,
           SUM(ISNULL(IIF(payment.Payment_Type = 'D', payment.Amount, 0), 0)) AS dd_amount
    INTO #tmp_check_dd_amount
    FROM CapsPay.Ps_Payment payment
        INNER JOIN #tmpcrkeys
            ON payment.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id_payment
               AND ISNULL(#tmpcrkeys.sheet_check_number, 0) = ISNULL(payment.Check_Number, 0)
               AND payment.Is_Deleted = 0
               AND payment.Ps_Payment_Void_From_Id IS NULL
    GROUP BY payment.Pay_Sheet_Id;

    --min and max work_dates
    SELECT #tmpcrkeys.pay_sheet_id,
           MIN(tcg.Work_Start_Date) AS Min_work_date,
           MAX(tcg.Work_End_Date) AS Max_work_date
    INTO #tmp_ps_work_dates
    FROM #tmpcrkeys
        INNER JOIN #tmp_gross_lines tcg
            ON tcg.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id
    GROUP BY #tmpcrkeys.pay_sheet_id;

    INSERT INTO #tmpcrregister
    (
        [table_id],
        [Pay_Sheet_Id],
        [is_feature],
        [Process_Center_Name],
        [Addr_Line_1],
        [Addr_Line_2],
        [Addr_City],
        [Addr_State],
        [Addr_Zip],
        [Addr_Country],
        [phone],
        [am_customer_num],
        [client_id],
        [Client_Name],
        [client_type],
        [Proj_Name],
        [job_number],
        [project_id],
        [project_employee_id],
        [eor_employee_id],
        [SSN],
        [SSN_masked],
        [payee],
        [emp_address],
        [agent_name],
        [agent_address],
        [corp_name],
        [fed_id],
        [corp_address],
        [is_corp],
        [res_state],
        [filing_status],
        [num_allowances],
        [res_stateTaxFiling],
        [other_stateTaxFiling],
        [check_date],
        [pay_date],
        [invoice_group_id],
        [invoices],
        [batches],
        [occ_description],
        [pay_frequency],
        [unionLocal],
        [work_states],
        [min_work_date],
        [max_work_date],
        --[Work_days],
        [payment_number],
        [payment_type],
        [check_number],
        [check_status],
        [check_amount],
        [dd_amount],
        [aggregate_by],
        [order_by_1],
        [order_by_2],
        [eor_name],
        [logo_path],
        [UserName]
    )

    --  pay sheet header data
    SELECT DISTINCT
           NULL AS table_id,
           ps.Pay_Sheet_Id,
           #tmpcrkeys.is_feature AS is_feature,
           office.Process_Center_Name AS Process_Center_Name,
           ISNULL(office.Addr_Line_1, '') AS Addr_Line_1,
           ISNULL(office.Addr_Line_2, '') AS Addr_Line_2,
           ISNULL(office.Addr_City, '') AS Addr_City,
           ISNULL(office.Addr_State, '') AS Addr_State,
           ISNULL(office.Addr_Zip, '') AS Addr_Zip,
           ISNULL(office.Addr_Country, '') AS Addr_Country,
           ISNULL(office.Phone, '') AS phone,
           cl.Am_Customer_Num AS am_customer_num,
           cl.Client_Id AS client_id,
           CASE
               WHEN ISNULL(clAddr.Production_Company, '') != '' THEN
                   clAddr.Production_Company
               ELSE
                   cl.Client_Name
           END AS Client_Name,
           cont_type.Contract_Type AS client_type,
           REPLACE(#tmp_concated_fields.proj_name, '&amp;', '&') AS Proj_Name,
           #tmp_concated_fields.Job_number AS job_number,
           ig.Project_Id AS project_id,
           ps.Project_Employee_Id AS project_employee_id,
           ps.Eor_Employee_Id AS eor_employee_id,
           ps.Ssn AS SSN,
           CONCAT('xxx-xx-', SUBSTRING(ps.Ssn, 6, 4)) AS SSN_masked,
           CONCAT(
                     ISNULL(CONCAT(ps.Last_Name, ', '), ''),
                     ISNULL(ps.First_Name, ''),
                     (ISNULL(CONCAT(' ', ps.Middle_Initial), ''))
                 ) AS payee,
           CASE
               WHEN eor_emp_addr_mail.Addr_Line_1 IS NOT NULL THEN
                   CONCAT(
                             eor_emp_addr_mail.Addr_Line_1,
                             (CASE
                                  WHEN (ISNULL(LTRIM(eor_emp_addr_mail.Addr_Line_2), '') = '') THEN
                                      ', '
                                  ELSE
                                      CONCAT(' ', eor_emp_addr_mail.Addr_Line_2, ', ')
                              END
                             ),
                             ISNULL(eor_emp_addr_mail.City, ''),
                             ', ',
                             ISNULL(eor_emp_addr_mail.State, ''),
                             ' ',
                             ISNULL(eor_emp_addr_mail.Zip, ''),
                             ' ',
                             ISNULL(eor_emp_addr_mail.Country, '')
                         )
               ELSE
           (CASE
                WHEN eor_emp_addr.Addr_Line_1 IS NOT NULL THEN
                    CONCAT(
                              eor_emp_addr.Addr_Line_1,
                              (CASE
                                   WHEN (ISNULL(LTRIM(eor_emp_addr.Addr_Line_2), '') = '') THEN
                                       ', '
                                   ELSE
                                       CONCAT(' ', eor_emp_addr.Addr_Line_2, ', ')
                               END
                              ),
                              ISNULL(eor_emp_addr.City, ''),
                              ', ',
                              ISNULL(eor_emp_addr.State, ''),
                              ' ',
                              ISNULL(eor_emp_addr.Zip, ''),
                              ' ',
                              ISNULL(eor_emp_addr.Country, '')
                          )
                ELSE
                    NULL
            END
           )
           END AS emp_address,
           agent.Agent_Name AS agent_name,
           CASE
               WHEN agent.Addr_Line_1 IS NOT NULL THEN
                   CONCAT(
                             RTRIM(LTRIM(agent.Addr_Line_1)),
                             (CASE
                                  WHEN RTRIM(LTRIM(ISNULL(agent.Addr_Line_2, ''))) = '' THEN
                                      ', '
                                  ELSE
                                      CONCAT(' ', agent.Addr_Line_2, ', ')
                              END
                             ),
                             ISNULL(agent.City, ''),
                             ', ',
                             ISNULL(agent.State, ''),
                             ' ',
                             ISNULL(agent.Zip, ''),
                             ' ',
                             (CASE
                                  WHEN (ISNULL(agent.Country, 'US') = 'US') THEN
                                      ''
                                  ELSE
                                      agent.Country
                              END
                             )
                         )
               ELSE
                   NULL
           END AS agent_address,
           loan_out.Corp_Name AS corp_name,
           loan_out.Fed_Id AS fed_id,
           CASE
               WHEN loan_out.Addr_Line_1 IS NOT NULL THEN
                   CONCAT(
                             loan_out.Addr_Line_1,
                             (CASE
                                  WHEN (ISNULL(loan_out.Addr_Line_2, '') = '') THEN
                                      ', '
                                  ELSE
                                      CONCAT(' ', loan_out.Addr_Line_2, ', ')
                              END
                             ),
                             ISNULL(loan_out.City, ''),
                             ', ',
                             ISNULL(loan_out.State, ''),
                             ' ',
                             ISNULL(loan_out.Zip, ''),
                             ' ',
                             (CASE
                                  WHEN (ISNULL(loan_out.Country, 'US') = 'US') THEN
                                      ''
                                  ELSE
                                      loan_out.Country
                              END
                             )
                         )
               ELSE
                   NULL
           END AS corp_address,
           CASE
               WHEN ps.Eor_Loan_Out_Corp_Id IS NULL THEN
                   0
               ELSE
                   1
           END AS is_corp,
           eor_emp_addr.State AS res_state,
           --w4lu.description AS filing_status,
           CASE
               WHEN w4_fed.Is_Fwt_Exempt = 1
                    AND w4_fed.Exempt_Expiry >= ps.Pay_Date THEN
                   'Exempt'
               ELSE
                   w4lu.Description
           END AS filing_status,
           w4_fed.Num_Allowances AS num_allowances,
           CONCAT(
                     '<SPAN STYLE="white-space: pre">',
                     REPLACE(CapsPay.rpad('Res State:', 15, '^'), '^', '&nbsp;'),
                     '<b>',
                     REPLACE(CapsPay.rpad(eor_emp_addr.State, 20, '^'), '^', '&nbsp;'),
                     '</b>',
                     w4_res.w4_parms,
                     '</SPAN>'
                 ) AS res_stateTaxFiling,
           CASE
               WHEN w4_non_res.state IS NULL THEN
                   NULL
               ELSE
                   '<SPAN STYLE="white-space: pre">'
                   + STUFF(
                              (
                                  SELECT DISTINCT
                                         CONCAT(
                                                   'Oth State:',
                                                   REPLICATE('&nbsp;', 5),
                                                   '<b>',
                                                   ISNULL(w4_non_res1.state, ''),
                                                   REPLICATE('&nbsp;', 18),
                                                   '</b>',
                                                   ISNULL(w4_non_res1.w4_parms, ''),
                                                   '<br>'
                                               )
                                  FROM #tmp_ig_employee_state_w42 w4_non_res1
                                  WHERE eor_emp_addr.Eor_Employee_Id = w4_non_res1.eor_employee_id
                                        AND eor_emp_addr.State != w4_non_res1.state
                                  FOR XML PATH(''), TYPE
                              ).value('.', 'NVARCHAR(MAX)'),
                              1,
                              0,
                              ''
                          ) + '</SPAN>'
           END AS other_stateTaxFiling,
           ps.Pay_Date AS check_date,
           ig.Pay_Date AS pay_date,
           ig.Invoice_Group_Id AS invoice_group_id,
           #tmp_concated_fields.Invoices AS invoices,
           #tmp_concated_fields.Batches AS batches,
           #tmp_concated_fields.Occ_description AS occ_description,
           ps.Pay_Frequency AS pay_frequency,
           #tmp_concated_fields.Unionlocal AS unionLocal,
           #tmp_concated_fields.Work_states AS work_states,
           #tmp_ps_work_dates.Min_work_date AS min_work_date,
           #tmp_ps_work_dates.Max_work_date AS max_work_date,
           --  work_days.returnval AS Work_days,
           CAST(NULL AS BIGINT) AS payment_number,
           CAST(NULL AS CHAR(1)) AS payment_type,
           CAST(NULL AS CHAR(40)) AS check_number,
           CAST(NULL AS CHAR(1)) AS check_status,
           #tmp_check_dd_amount.check_amount,
           #tmp_check_dd_amount.dd_amount,
           CASE
               WHEN ISNULL(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                   CAST(ig.Invoice_Group_Id AS CHAR)
               WHEN @P_Aggregate_By = 'Project' THEN
                   proj.Job_Number
               WHEN @P_Aggregate_By = 'Employee' THEN
                   ps.Ssn
               ELSE
                   inv.Invoice_Num
           END AS aggregate_by,
           CASE
               WHEN ISNULL(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                   CAST(ig.Invoice_Group_Id AS CHAR)
               WHEN @P_Aggregate_By = 'Project' THEN
                   proj.Job_Number
               WHEN @P_Aggregate_By = 'Employee' THEN
                   CONCAT(
                             (ISNULL(CONCAT(ps.Last_Name, ', '), '')),
                             ISNULL(ps.First_Name, ''),
                             (ISNULL(CONCAT(' ', ps.Middle_Initial), ''))
                         )
               ELSE
                   'a1'
           END AS order_by_1,
           CASE
               WHEN ISNULL(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                   CONCAT(
                             (ISNULL(CONCAT(ps.Last_Name, ', '), '')),
                             ISNULL(ps.First_Name, ''),
                             (ISNULL(CONCAT(' ', ps.Middle_Initial), ''))
                         )
               WHEN @P_Aggregate_By = 'Project' THEN
                   CAST(ig.Invoice_Group_Id AS CHAR)
               WHEN @P_Aggregate_By = 'Employee' THEN
                   CAST(ps.Pay_Sheet_Id AS CHAR)
               ELSE
                   'a1'
           END AS order_by_2,
           @V_Eor_Name AS eor_name,
           @V_Logo_Path AS logo_path,
           @V_User_Name AS UserName
    FROM #tmpcrkeys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmpcrkeys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON pb.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Cl_Client cl
            ON ig.Client_Id = cl.Client_Id
        LEFT JOIN CapsPay.Cl_Client_Billing_Contact clAddr
            ON cl.Client_Id = clAddr.Client_Id
               AND clAddr.Addr_Type = 'P'
               AND clAddr.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Office office
            ON COALESCE(ig.Invoice_Office_Id, pb.Invoice_Office_Id) = office.Office_Id
               AND office.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
        INNER JOIN #tmp_gross_lines tcg
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out
            ON ps.Eor_Loan_Out_Corp_Id = loan_out.Eor_Loan_Out_Corp_Id
        LEFT JOIN CapsPay.Eo_Eor_Employee_W4_Fed w4_fed
            ON ps.Eor_Employee_W4_Fed_Id = w4_fed.Eor_Employee_W4_Fed_Id
        LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr
            ON ps.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
        LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr_mail
            ON ps.Eor_Employee_Address_Mail_Id = eor_emp_addr_mail.Eor_Employee_Address_Id
               AND eor_emp_addr_mail.Is_Mailing_Active = 1
        LEFT JOIN CapsPay.Su_Lookup w4lu
            ON w4lu.Lookup_Name = 'FED_FILING_STATUS'
               AND w4lu.Value = w4_fed.Filing_Status
        LEFT JOIN CapsPay.Ax_Union_Local unionLocal
            ON tcg.Union_Local_Id = unionLocal.Union_Local_Id
               AND unionLocal.Is_Deleted = 0
        LEFT JOIN
        (
            SELECT eor_employee_id,
                   state,
                   MAX(w4_parms) AS w4_parms
            FROM #tmp_ig_employee_state_w4
            GROUP BY eor_employee_id,
                     state
        ) w4_res
            ON eor_emp_addr.Eor_Employee_Id = w4_res.eor_employee_id
               AND eor_emp_addr.State = w4_res.state
        LEFT JOIN #tmp_ig_employee_state_w42 w4_non_res
            ON eor_emp_addr.Eor_Employee_Id = w4_non_res.eor_employee_id
               AND eor_emp_addr.State != w4_non_res.state
        LEFT JOIN CapsPay.Ax_Agent agent
            ON ps.Agent_Id = agent.Agent_Id
               AND ps.Is_Pay_To_Agent = 1
               AND agent.Is_Deleted = 0
        --LEFT JOIN #generic_dates_stuff4 work_days
        --    ON work_days.pay_sheet_id = #tmpcrkeys.pay_sheet_id
        LEFT JOIN #tmp_check_dd_amount
            ON #tmp_check_dd_amount.Pay_Sheet_Id = #tmpcrkeys.pay_sheet_id
        LEFT JOIN #tmp_ps_work_dates
            ON #tmp_ps_work_dates.pay_sheet_id = ps.Pay_Sheet_Id
        LEFT JOIN #tmp_concated_fields
            ON #tmp_concated_fields.pay_sheet_id = #tmpcrkeys.pay_sheet_id
        LEFT JOIN CapsPay.Hg_Contract_Type cont_type
            ON cont_type.Contract_Type_Id = proj.Contract_Type_Id
               AND cont_type.Is_Deleted = 0;

    --  payments (much better perf. as a separate update)
    --	primary payment for each pay_sheet
    UPDATE #tmpcrregister
    SET payment_number = ISNULL(payment.Payment_Number, 1),
        payment_type = payment.Payment_Type,
        check_number = payment.Check_Number,
        check_status = payment.Payment_Status
    FROM #tmpcrregister reg
        INNER JOIN #tmpcrkeys tmpKeys
            ON reg.Pay_Sheet_Id = tmpKeys.pay_sheet_id
        INNER JOIN CapsPay.Ps_Payment payment
            ON tmpKeys.pay_sheet_id_payment = payment.Pay_Sheet_Id
               AND tmpKeys.sheet_check_number = payment.Check_Number
               AND payment.Is_Deleted = 0
               AND
               (
                   payment.Ps_Payment_Void_From_Id IS NULL
                   OR payment.Payment_Status = 'V'
               );

    --  additional payments
    SELECT #tmpcrregister.Pay_Sheet_Id,
           aggregate_by,
           order_by_1,
           order_by_2,
           SSN,
           payee,
           pay_date,
           payment.Payment_Number,
           payment.Payment_Type,
           payment.Check_Number,
           payment.Payment_Status AS check_status,
           payment.Amount AS check_amount,
           check_date
    INTO #tmpcrpayments
    FROM #tmpcrregister
        INNER JOIN #tmpcrkeys tmpKeys
            ON #tmpcrregister.Pay_Sheet_Id = tmpKeys.pay_sheet_id
        INNER JOIN CapsPay.Ps_Payment payment
            ON tmpKeys.pay_sheet_id_payment = payment.Pay_Sheet_Id
               AND payment.Is_Deleted = 0
    WHERE payment.Check_Number != #tmpcrregister.check_number
          AND payment.Ps_Payment_Void_From_Id IS NULL
          AND payment.Payment_Type = 'C';

    INSERT #tmpcrregister
    (
        Pay_Sheet_Id,
        aggregate_by,
        order_by_1,
        order_by_2,
        SSN,
        payee,
        pay_date,
        check_date,
        payment_number,
        payment_type,
        check_number,
        check_status,
        check_amount
    )
    SELECT Pay_Sheet_Id,
           aggregate_by,
           order_by_1,
           order_by_2,
           SSN,
           payee,
           pay_date,
           check_date,
           Payment_Number,
           Payment_Type,
           Check_Number,
           check_status,
           check_amount
    FROM #tmpcrpayments;

/*

    DROP TABLE IF EXISTS #generic_dates_stuff_11;
    SELECT DISTINCT
           Pay_Sheet_Id,
           Work_Start_Date,
           DAY(Work_Start_Date) AS dt,
           MONTH(Work_Start_Date) AS dm,
           YEAR(Work_Start_Date) AS dy
    INTO #generic_dates_stuff_11
    FROM #tmp_gross_lines
    WHERE Work_Start_Date = Work_End_Date
    ORDER BY Work_Start_Date;



    SELECT Pay_Sheet_Id,
           Work_Start_Date AS min_work_date,
           Work_End_Date AS max_work_date,
           ROW_NUMBER() OVER (ORDER BY Pay_Sheet_Id) AS rownum
    INTO #tmp_pay_sheet_emp_work_dates
    FROM #tmp_gross_lines
    WHERE Work_Start_Date <> Work_End_Date;

    DROP TABLE IF EXISTS #generic_dates_stuff_22;
    CREATE TABLE #generic_dates_stuff_22
    (
        pay_sheet_id BIGINT,
        work_start_date DATE,
        dt INT,
        dm INT,
        dy INT
    );

    SET @V_Pay_Sheets =
    (
        SELECT COUNT(*)FROM #tmp_pay_sheet_emp_work_dates
    );

    WHILE @J <= @V_Pay_Sheets
    BEGIN
        SELECT @V_Min_Work_Date = min_work_date,
               @V_Max_Work_Date = max_work_date
        FROM #tmp_pay_sheet_emp_work_dates
        WHERE rownum = @J;

        SET @V_Date_Diff = DATEDIFF(DAY, @V_Min_Work_Date, @V_Max_Work_Date);

        WHILE @I <= @V_Date_Diff
        BEGIN
            INSERT INTO #generic_dates_stuff_22
            SELECT DISTINCT
                   Pay_Sheet_Id,
                   DATEADD(DAY, @I, @V_Min_Work_Date) AS Work_Start_Date,
                   DATENAME(DAY, DATEADD(DAY, @I, @V_Min_Work_Date)) AS dt,
                   MONTH(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dm,
                   YEAR(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dy
            FROM #tmp_pay_sheet_emp_work_dates
            WHERE rownum = @J;

            SET @I = @I + 1;
        END;

        SET @I = 0;
        SET @J = @J + 1;
    END;
    WITH cte
    AS (SELECT *
        FROM #generic_dates_stuff_11
        UNION
        SELECT *
        FROM #generic_dates_stuff_22)
    SELECT *
    INTO #generic_dates_stuff
    FROM cte;

    SELECT DISTINCT
           t2.Pay_Sheet_Id,
           DENSE_RANK() OVER (ORDER BY dy, dm) AS rk,
           dy,
           CONCAT(' ',
                  dm,
                  '/',
                  STUFF(
                  (
                      SELECT CONCAT(', ', dt)
                      FROM #generic_dates_stuff AS t1
                      WHERE t1.Pay_Sheet_Id = t2.Pay_Sheet_Id
                            AND t1.dm = t2.dm
                            AND t1.dy = t2.dy
                      GROUP BY dt
                      ORDER BY CONVERT(INT, dt)
                      FOR XML PATH('')
                  ),
                  1,
                  1,
                  ''
                       )
                 ) AS returnval
    INTO #generic_dates_stuff2
    FROM #generic_dates_stuff AS t2;

    SELECT DISTINCT
           Pay_Sheet_Id,
           DENSE_RANK() OVER (ORDER BY dy) AS rk,
           CONCAT(STUFF(
                  (
                      SELECT CONCAT(',', t1.returnval)
                      FROM #generic_dates_stuff2 t1
                      WHERE t1.Pay_Sheet_Id = t2.Pay_Sheet_Id
                            AND t1.dy = t2.dy
                      ORDER BY rk
                      FOR XML PATH('')
                  ),
                  1,
                  1,
                  ''
                       ),
                  '/',
                  dy
                 ) AS returnval
    INTO #generic_dates_stuff3
    FROM #generic_dates_stuff2 t2;

    DROP TABLE IF EXISTS #tmp_WorkDays;
    SELECT DISTINCT
           t2.Pay_Sheet_Id,
           STUFF(
           (
               SELECT CONCAT(',', t1.returnval)
               FROM #generic_dates_stuff3 t1
               WHERE t1.Pay_Sheet_Id = t2.Pay_Sheet_Id
               ORDER BY rk
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS work_days
    INTO #tmp_WorkDays
    FROM #generic_dates_stuff3 t2;
    */

    --  final resultset
    SELECT #tmpcrregister.table_id AS idTable,
           #tmpcrregister.Pay_Sheet_Id AS idpay_sheet,
           #tmpcrregister.is_feature AS is_feature,
           #tmpcrregister.Process_Center_Name AS Process_Center_Name,
           #tmpcrregister.Addr_Line_1 AS Addr_Line_1,
           #tmpcrregister.Addr_Line_2 AS Addr_Line_2,
           #tmpcrregister.Addr_City AS Addr_City,
           #tmpcrregister.Addr_State AS Addr_State,
           #tmpcrregister.Addr_Zip AS Addr_Zip,
           #tmpcrregister.Addr_Country AS Addr_Country,
           #tmpcrregister.phone AS phone,
           #tmpcrregister.am_customer_num AS am_customer_num,
           #tmpcrregister.client_id AS idClient,
           #tmpcrregister.Client_Name AS Client_Name,
           #tmpcrregister.client_type AS client_type,
           #tmpcrregister.Proj_Name AS Proj_Name,
           #tmpcrregister.job_number AS job_number,
           #tmpcrregister.project_id AS idProject,
           #tmpcrregister.project_employee_id AS idproject_employee,
           #tmpcrregister.eor_employee_id AS ideor_employee,
           #tmpcrregister.SSN AS SSN,
           #tmpcrregister.SSN_masked AS SSN_masked,
           #tmpcrregister.payee AS payee,
           #tmpcrregister.emp_address AS emp_address,
           #tmpcrregister.agent_name AS agent_name,
           #tmpcrregister.agent_address AS agent_address,
           #tmpcrregister.corp_name AS corp_name,
           #tmpcrregister.fed_id AS fed_id,
           #tmpcrregister.corp_address AS corp_address,
           #tmpcrregister.is_corp AS is_corp,
           #tmpcrregister.res_state AS res_state,
           #tmpcrregister.filing_status AS filing_status,
           #tmpcrregister.num_allowances AS num_allowances,
           #tmpcrregister.res_stateTaxFiling AS res_stateTaxFiling,
           #tmpcrregister.other_stateTaxFiling AS other_stateTaxFiling,
           #tmpcrregister.pay_date AS pay_date,
           #tmpcrregister.check_date AS check_date,
           #tmpcrregister.invoice_group_id AS idInvoice_group,
           #tmpcrregister.invoices AS invoices,
           #tmpcrregister.batches AS batches,
           #tmpcrregister.occ_description AS occ_description,
           #tmpcrregister.pay_frequency AS pay_frequency,
           #tmpcrregister.unionLocal AS unionLocal,
           #tmpcrregister.work_states AS work_states,
           CAST(ISNULL(#tmpcrregister.min_work_date,'') AS DATE) AS min_work_date,  
           CAST(ISNULL(#tmpcrregister.max_work_date,'') AS DATE) AS max_work_date,  
          --- t.Work_days AS work_days,
           #tmpcrregister.payment_number AS payment_number,
           #tmpcrregister.payment_type AS payment_type,
           #tmpcrregister.check_number AS check_number,
           #tmpcrregister.check_status AS check_status,
           #tmpcrregister.check_amount AS check_amount,
           #tmpcrregister.dd_amount AS dd_amount,
           #tmpcrregister.aggregate_by AS aggregate_by,
           #tmpcrregister.order_by_1 AS order_by_1,
           #tmpcrregister.order_by_2 AS order_by_2,
           #tmpcrregister.eor_name AS eor_name,
           #tmpcrregister.logo_path AS logo_path,
           #tmpcrregister.UserName AS UserName,
           #tmpcrctab.pay_type_code,
           #tmpcrctab.pay_work_state,
           '' AS pay_cost_code,
           #tmpcrctab.pay_units,
           #tmpcrctab.hour_units,
           #tmpcrctab.pay_rate,
           #tmpcrctab.pay_amount,
           #tmpcrctab.pay_taxable_gross,
           #tmpcrctab.pay_nontaxable_gross,
           #tmpcrctab.pay_taxable_units,
           #tmpcrctab.pay_nontaxable_units,
           #tmpcrctab.hour_taxable_units,
           #tmpcrctab.hour_nontaxable_units,
           #tmpcrctab.ded_type_code,
           '' AS ded_cost_code,
           #tmpcrctab.ded_curr_amount,
           #tmpcrctab.ded_Ytd_amount,
           @V_Print_Params AS Params
    FROM #tmpcrregister
	---	JOIN #tmp_WorkDays t ON t.Pay_Sheet_Id=#tmpcrregister.pay_sheet_id
        LEFT JOIN #tmpcrctab
            ON #tmpcrregister.Pay_Sheet_Id = #tmpcrctab.pay_sheet_id
               AND #tmpcrregister.eor_employee_id != 0
    ORDER BY #tmpcrregister.order_by_1,
             #tmpcrregister.order_by_2,
             CASE
                 WHEN ISNULL(@P_Order_By, 'Check') = 'Check' THEN
                     #tmpcrregister.check_number
                 WHEN @P_Order_By = 'Employee Number' THEN
                     #tmpcrregister.SSN
                 ELSE
                     #tmpcrregister.payee
             END,
             #tmpcrregister.pay_date,
             #tmpcrregister.Pay_Sheet_Id,
             #tmpcrregister.payment_number,
             #tmpcrctab.rownum;
    ---cleanup
    DROP TABLE IF EXISTS #tmpcrkeys;
    DROP TABLE IF EXISTS #tmpcrtx;
    DROP TABLE IF EXISTS #tmpcrtx2;
    DROP TABLE IF EXISTS #tmpcrctab;
    DROP TABLE IF EXISTS #tmpcrregister;
    DROP TABLE IF EXISTS #tmpcrpayments;
    DROP TABLE IF EXISTS #tmp_ig_employee_state_w4;
    DROP TABLE IF EXISTS #tmp_client_id;
    DROP TABLE IF EXISTS #tmp_project_id;
    DROP TABLE IF EXISTS #tmp_gross_lines;
    DROP TABLE IF EXISTS #tmp_concated_fields;
    DROP TABLE IF EXISTS #tmp_pay_sheet_emp_work_dates;
    DROP TABLE IF EXISTS #generic_dates_stuff;
    DROP TABLE IF EXISTS #generic_dates_stuff2;
    DROP TABLE IF EXISTS #generic_dates_stuff3;
    DROP TABLE IF EXISTS #generic_dates_stuff4;
    DROP TABLE IF EXISTS #tmp_check_dd_amount;
    DROP TABLE IF EXISTS #tmp_ps_work_dates;
    DROP TABLE IF EXISTS #tmpcrytdtx;

END;
