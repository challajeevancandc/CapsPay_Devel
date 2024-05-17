SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO


CREATE PROCEDURE [CapsPay].[rp_register]
    @P_Office VARCHAR(45),
    @P_Client_Id VARCHAR(MAX),
    @P_Project_Id VARCHAR(MAX),
    @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
    @P_Invoice_Group_From BIGINT,
    @P_Invoice_Group_To BIGINT,
    @P_Invoice_From BIGINT,
    @P_Invoice_To BIGINT,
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
    @P_Eor TINYINT,
    @P_User_Id INT,
    @P_Is_Gtn_Process BIT,
    @P_Union_Local_Id VARCHAR(MAX),
    @P_Contract_Id VARCHAR(MAX)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
    DECLARE @V_User_Name VARCHAR(250);
    DECLARE @V_Eor VARCHAR(45);
    DECLARE @V_Pay_Sheets INT;
    DECLARE @V_Min_Work_Date DATE;
    DECLARE @V_Max_Work_Date DATE;
    DECLARE @V_Date_Diff INT;
    DECLARE @I INT = 0;
    DECLARE @J INT = 0;
    DECLARE @Sql NVARCHAR(MAX);

    IF @P_Client_Prod_Job_Num_Id = ''
        SET @P_Client_Prod_Job_Num_Id = NULL;

    IF ISNULL(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from dev IDE, not Application
    BEGIN
        SET @P_Office = NULL;
        SET @P_Client_Id = NULL;
        SET @P_Project_Id = NULL;
        SET @P_Client_Prod_Job_Num_Id = NULL;
        SET @P_Invoice_Group_From = NULL;
        SET @P_Invoice_Group_To = NULL;
        SET @P_Invoice_From = NULL;
        SET @P_Invoice_To = NULL;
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
        SET @P_Eor = '1';
        SET @P_User_Id = 1799;
    END;

    --  temp tables and variables
    IF ISNULL(@P_Client_Prod_Job_Num_Id, '') != ''
        SET @P_Aggregate_By = 'CPJN';

    IF ISNULL(@P_Aggregate_By, '') = ''
        SET @P_Aggregate_By = 'Invoice';

    SET @V_User_Name =
    (
        SELECT CONCAT(ISNULL(usr.First_Name, ''), ' ', ISNULL(usr.Last_Name, ''))
        FROM CapsPay.Sys_Security_User usr
        WHERE usr.Security_User_Id = @P_User_Id
    );
    SET @V_Eor =
    (
        SELECT Corp_Name
        FROM CapsPay.Aa_Eor
        WHERE Eor_Id = @P_Eor
              AND Is_Deleted = 0
    );

    -- Temp tables
    IF OBJECT_ID('tempdb..#tmp_IWR_Keys') IS NOT NULL
        DROP TABLE #tmp_iwr_keys;

    IF OBJECT_ID('tempdb..#tmp_IWR_Tx') IS NOT NULL
        DROP TABLE #tmp_iwr_tx;

    IF OBJECT_ID('tempdb..#tmp_IWRC_Tab') IS NOT NULL
        DROP TABLE #tmp_iwrc_tab;

    IF OBJECT_ID('tempdb..#tmp_IWR_Register') IS NOT NULL
        DROP TABLE #tmp_iwr_register;

    IF OBJECT_ID('tempdb..#tmp_IWR_Payments') IS NOT NULL
        DROP TABLE #tmp_iwr_payments;

    IF OBJECT_ID('tempdb..#tmp_Chk_Seq') IS NOT NULL
        DROP TABLE #tmp_chk_seq;

    IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines;

    IF OBJECT_ID('tempdb..#tmp_check_dd_amount') IS NOT NULL
        DROP TABLE #tmp_check_dd_amount;

    IF OBJECT_ID('tempdb..#tmp_concated_fields') IS NOT NULL
        DROP TABLE #tmp_concated_fields;

    IF OBJECT_ID('tempdb..#tmp_ps_work_dates') IS NOT NULL
        DROP TABLE #tmp_ps_work_dates;

    IF OBJECT_ID('tempdb..#tmp_tcg_work_date_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_tcg_work_date_pay_sheets;

    IF OBJECT_ID('tempdb..#tmp_tcg_cpjn_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_tcg_cpjn_pay_sheets;

    IF OBJECT_ID('tempdb..#tmp_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_pay_sheets;

    IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff;

    IF OBJECT_ID('tempdb..#tmp_pay_sheet_emp_work_dates') IS NOT NULL
        DROP TABLE #tmp_pay_sheet_emp_work_dates;

    IF OBJECT_ID('tempdb..#generic_dates_stuff1') IS NOT NULL
        DROP TABLE #generic_dates_stuff1;

    IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2;

    IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3;

    IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4;

    IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

    IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

    IF OBJECT_ID('tempdb..#tmp_client_prod_job_num_id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id;

    IF OBJECT_ID('tempdb..#generic_gross_dates_stuff') IS NOT NULL
        DROP TABLE #generic_gross_dates_stuff;

    IF OBJECT_ID('tempdb..#generic_dates_stuff_11') IS NOT NULL
        DROP TABLE #generic_dates_stuff_11;

    IF OBJECT_ID('tempdb..#generic_dates_stuff_22') IS NOT NULL
        DROP TABLE #generic_dates_stuff_22;

    CREATE TABLE #tmp_iwrc_tab
    (
        table_id BIGINT IDENTITY,
        pay_sheet_id BIGINT NOT NULL,
        is_negative SMALLINT,
        client_prod_job_num_id BIGINT,
        rownum BIGINT,
        pay_type_order VARCHAR(10),
        pay_type_code VARCHAR(150),
        work_state VARCHAR(20),
        pay_units DECIMAL(18, 4),
        pay_rate DECIMAL(18, 4),
        pay_gross DECIMAL(18, 2),
        pay_taxable_gross DECIMAL(18, 2),
        pay_nontaxable_gross DECIMAL(18, 2),
        pay_taxable_units DECIMAL(18, 2),
        pay_nontaxable_units DECIMAL(18, 2),
        ded_type_code VARCHAR(150),
        ded_units DECIMAL(18, 4),
        ded_rate DECIMAL(18, 4),
        ded_gross DECIMAL(18, 2),
        PRIMARY KEY (table_id)
    );

    --CREATE INDEX Ix_tmp_iwrc_tab_pay_sheet_id
    --  ON #tmp_iwrc_tab(pay_sheet_id)

    --CREATE INDEX Ix_tmp_iwrc_tab_pay_sheet_id_rownum
    --  ON #tmp_iwrc_tab(pay_sheet_id, rownum)

    CREATE TABLE #tmp_iwr_tx
    (
        table_id BIGINT IDENTITY,
        pay_sheet_id BIGINT,
        is_negative SMALLINT,
        zero_net SMALLINT,
        client_prod_job_num_id BIGINT,
        tx_type VARCHAR(10),
        rownum BIGINT NULL,
        pay_type_code VARCHAR(150),
        work_state VARCHAR(20),
        pay_units DECIMAL(18, 4),
        pay_rate DECIMAL(18, 4),
        sort_order VARCHAR(20), --BIGINT,
        pay_gross DECIMAL(18, 2),
        pay_taxable_gross DECIMAL(18, 2),
        pay_nontaxable_gross DECIMAL(18, 2),
        pay_taxable_units DECIMAL(18, 2),
        pay_nontaxable_units DECIMAL(18, 2),
        PRIMARY KEY (table_id)
    );

    --CREATE INDEX Ix_tmp_iwr_tx_pay_sheet_id
    --  ON #tmp_iwr_tx(pay_sheet_id)

    --CREATE INDEX Ix_tmp_iwr_tx_pay_sheet_id_rownum_tx_type
    --  ON #tmp_iwr_tx(pay_sheet_id, rownum, tx_type)

    CREATE TABLE #tmp_iwr_keys
    (
        table_id BIGINT IDENTITY,
        pay_sheet_id BIGINT,
        client_prod_job_num_id BIGINT,
        eor_employee_id BIGINT,
        as_of_date DATETIME,
        is_corp SMALLINT,
        PRIMARY KEY (table_id)
    );

    --CREATE INDEX Ix_tmp_iwr_keys_pay_sheet_id
    --  ON #tmp_iwr_keys(pay_sheet_id)
    --  INCLUDE (Is_corp, Eor_employee_id, Client_prod_job_num_id)

    CREATE TABLE #tmp_chk_seq
    (
        pay_sheet_id BIGINT,
        ps_payment_id BIGINT,
        PRIMARY KEY (pay_sheet_id)
    );

    --CREATE INDEX Ix_tmp_chk_seq_pay_sheet_id_payment
    --  ON #tmp_chk_seq(pay_sheet_id, ps_payment_id)

    CREATE TABLE #tmp_iwr_register
    (
        pay_sheet_id BIGINT
            DEFAULT '0' NOT NULL,
        process_center_name VARCHAR(45) NOT NULL,
        addr_line_1 VARCHAR(45)
            DEFAULT '' NOT NULL,
        addr_line_2 VARCHAR(45)
            DEFAULT '' NOT NULL,
        addr_city VARCHAR(45)
            DEFAULT '' NOT NULL,
        addr_state VARCHAR(15)
            DEFAULT '' NOT NULL,
        addr_zip VARCHAR(10)
            DEFAULT '' NOT NULL,
        addr_country VARCHAR(25)
            DEFAULT '' NOT NULL,
        phone VARCHAR(20)
            DEFAULT '' NOT NULL,
        am_customer_num VARCHAR(15)
            DEFAULT NULL,
        client_id BIGINT
            DEFAULT '0' NOT NULL,
        client_name VARCHAR(4000),
        client_type VARCHAR(4000),
        proj_name VARCHAR(4000),
        job_number VARCHAR(4000),
        project_id BIGINT
            DEFAULT NULL,
        project_employee_id BIGINT
            DEFAULT NULL,
        eor_employee_id BIGINT NOT NULL,
        ssn VARCHAR(10)
            DEFAULT NULL,
        ssn_masked VARCHAR(11)
            DEFAULT NULL,
        payee VARCHAR(95)
            DEFAULT '' NOT NULL,
        emp_address VARCHAR(171)
            DEFAULT NULL,
        agent_name VARCHAR(40),
        agent_address VARCHAR(157)
            DEFAULT NULL,
        corp_name VARCHAR(45)
            DEFAULT NULL,
        fed_id VARCHAR(11)
            DEFAULT NULL,
        corp_address VARCHAR(192)
            DEFAULT NULL,
        is_corp INT
            DEFAULT NULL,
        employee_type VARCHAR(200),
        res_state VARCHAR(2)
            DEFAULT NULL,
        filing_status VARCHAR(255),
        num_allowances SMALLINT
            DEFAULT '0',
        res_statetaxfiling VARCHAR(MAX),
        other_statetaxfiling VARCHAR(MAX),
        pay_date DATE
            DEFAULT NULL,
        check_date DATE
            DEFAULT NULL,
        invoice_group_id BIGINT
            DEFAULT '0' NOT NULL,
        client_prod_job_num_id INT NULL,
        prod_job_num VARCHAR(15)
            DEFAULT '' NOT NULL,
        prod_job_desc VARCHAR(60)
            DEFAULT '' NOT NULL,
        invoices VARCHAR(2000),
        batches VARCHAR(2000),
        occ_description VARCHAR(2000),
        pay_frequency VARCHAR(2)
            DEFAULT NULL,
        unionlocal VARCHAR(2000),
        work_states VARCHAR(2000),
        min_work_date DATE,
        max_work_date DATE,
        --work_days              VARCHAR(2000),
        ps_payment_id BIGINT
            DEFAULT NULL,
        payment_type VARCHAR(1)
            DEFAULT NULL,
        check_number VARCHAR(40)
            DEFAULT NULL,
        check_status VARCHAR(1)
            DEFAULT NULL,
        check_amount DECIMAL(38, 2)
            DEFAULT NULL,
        dd_amount DECIMAL(38, 2)
            DEFAULT NULL,
        aggregate_by VARCHAR(75)
            DEFAULT NULL,
        aggregate_by_header VARCHAR(75)
            DEFAULT NULL,
        order_by_1 VARCHAR(115)
            DEFAULT NULL,
        order_by_2 VARCHAR(115)
            DEFAULT NULL,
        eor_name VARCHAR(45)
            DEFAULT NULL,
        logo_path VARCHAR(8000)
            DEFAULT '' NOT NULL,
        username VARCHAR(250)
    --    PRIMARY KEY (pay_sheet_id),
    );

    --CREATE INDEX Ix_tmp_iwr_register_pay_sheet_id
    --  ON #tmp_iwr_register(pay_sheet_id)
    --  INCLUDE (Ps_payment_id, Check_number)

    CREATE TABLE #tmp_gross_lines
    (
        table_id INT IDENTITY PRIMARY KEY,
        timecard_header_id BIGINT,
        eor_employee_id INT,
        client_prod_job_num_id INT,
        work_start_date DATE,
        work_state VARCHAR(20),
        pay_units DECIMAL(9, 2),
        pay_amount DECIMAL(20, 6),
        pay_type_id INT,
        is_taxable BIT,
        pay_sheet_id INT,
        location_id INT,
        occ_description VARCHAR(255),
        calc_rate DECIMAL(16, 6),
        work_end_date DATE,
        union_local_id INT,
        union_description VARCHAR(255),
        loc_code VARCHAR(15),
        client_name VARCHAR(100),
        proj_name VARCHAR(45),
        job_number VARCHAR(20),
        contract_type VARCHAR(30),
        invoice_num BIGINT,
        batch_id BIGINT,
        client_id BIGINT
    );

    --CREATE INDEX Ix_#tmp_gross_lines_pay_sheet_id
    --  ON #tmp_gross_lines(pay_sheet_id)

    CREATE TABLE #tmp_tcg_work_date_pay_sheets
    (
        pay_sheet_id INT
    );

    --CREATE INDEX Ix_#tmp_tcg_work_date_pay_sheets_pay_sheet_id
    --  ON #tmp_tcg_work_date_pay_sheets(pay_sheet_id)

    CREATE TABLE #tmp_tcg_cpjn_pay_sheets
    (
        pay_sheet_id INT
    );

    --CREATE INDEX Ix_#tmp_tcg_cpjn_pay_sheets_pay_sheet_id
    --  ON #tmp_tcg_cpjn_pay_sheets(pay_sheet_id)

    CREATE TABLE #tmp_pay_sheets
    (
        pay_sheet_id INT
    );

    --CREATE INDEX Ix_#tmp_pay_sheets_pay_sheet_id
    --  ON #tmp_pay_sheets(pay_sheet_id)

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

    CREATE TABLE #tmp_union_local_id
    (
        union_local_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_union_local_id Select ' + REPLACE(@P_Union_Local_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    CREATE TABLE #tmp_contract_id
    (
        contract_id INT
    );

    SET @Sql = N'INSERT INTO #tmp_contract_id Select ' + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    IF (@P_Is_Gtn_Process = 1)
    BEGIN
        --Gross
        INSERT INTO #tmp_gross_lines
        --SELECT *
        --FROM   (
        SELECT tcg.Timecard_Header_Id,
               ps.Eor_Employee_Id,
               COALESCE(tcg.Client_Prod_Job_Num_Id, tcd.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_Prod_Job_Num_Id,
               tcg.Work_Start_Date,
               tcg.Work_State,
               tcg.G_Hours AS pay_units,
               tcg.G_Gross AS pay_amount,
               tcg.Pay_Type_Id,
               tcg.Is_Taxable,
               ps.Pay_Sheet_Id,
               loc.Location_Id,
               sched_occ.Description AS occ_desc,
               tcg.G_Calc_Pay_Rate AS calc_rate,
               tcg.Work_End_Date,
               tcg.Union_Local_Id,
               un_local.[Description] AS union_description,
               loc.Loc_Code,
               cl.Client_Name,
               cp.Proj_Name,
               cp.Job_Number,
               cont_type.Contract_Type,
               inv.Invoice_Num,
               tch.Batch_Id,
               cl.Client_Id
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK)
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                   AND tcd.Is_Deleted = 0
            JOIN CapsPay.Ps_Pay_Sheet ps (NOLOCK)
                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                   AND ps.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb (NOLOCK)
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv (NOLOCK)
                ON inv.Invoice_Id = pb.Invoice_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ (NOLOCK)
                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ (NOLOCK)
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Project_Location proj_loc (NOLOCK)
                ON proj_loc.Project_Location_Id = COALESCE(
                                                              tcg.Project_Location_Id,
                                                              tcd.Project_Location_Id,
                                                              tch.Project_Location_Id
                                                          )
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc (NOLOCK)
                ON loc.Location_Id = COALESCE(proj_loc.Location_Id, tcd.Location_Id)
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un_local
                ON un_local.Union_Local_Id = tcg.Union_Local_Id
                   AND un_local.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project cp
                ON cp.Project_Id = pb.Project_Id
                   AND cp.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = cp.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT JOIN CapsPay.Hg_Contract_Type cont_type
                ON cont_type.Contract_Type_Id = cp.Contract_Type_Id
                   AND cont_type.Is_Deleted = 0
        WHERE ps.Invoice_Group_Id = @P_Invoice_Group_From
              AND tcg.Is_Deleted = 0;
        -- UNION ALL
        INSERT INTO #tmp_gross_lines
        SELECT tce.Timecard_Header_Id,
               ps.Eor_Employee_Id,
               COALESCE(tce.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_Prod_Job_Num_Id,
               tce.Expense_Date,
               tce.Work_State,
               tce.Expense_Quantity AS pay_units,
               tce.Expense_Amount AS pay_amount,
               tce.Pay_Type_Id,
               tce.Is_Taxable,
               ps.Pay_Sheet_Id,
               loc.Location_Id,
               sched_occ.Description AS occ_desc,
               tce.Expense_Rate AS calc_rate,
               tce.Expense_Date,
               tch.Union_Local_Id,
               un_local.[Description] AS union_description,
               loc.Loc_Code,
               cl.Client_Name,
               cp.Proj_Name,
               cp.Job_Number,
               cont_type.Contract_Type,
               inv.Invoice_Num,
               tch.Batch_Id,
               cl.Client_Id
        FROM CapsPay.vw_Tc_Expense tce
            JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK)
                ON tch.Timecard_Header_Id = tce.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Ps_Pay_Sheet ps (NOLOCK)
                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                   AND ps.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb (NOLOCK)
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv (NOLOCK)
                ON inv.Invoice_Id = pb.Invoice_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ (NOLOCK)
                ON occ.Occupation_Id = tch.Occupation_Id
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ (NOLOCK)
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
            LEFT JOIN CapsPay.Cl_Project_Location proj_loc (NOLOCK)
                ON proj_loc.Project_Location_Id = ISNULL(tce.Project_Location_Id, tch.Project_Location_Id)
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc (NOLOCK)
                ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un_local
                ON un_local.Union_Local_Id = tch.Union_Local_Id
                   AND un_local.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project cp
                ON cp.Project_Id = pb.Project_Id
                   AND cp.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = cp.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT JOIN CapsPay.Hg_Contract_Type cont_type
                ON cont_type.Contract_Type_Id = cp.Contract_Type_Id
                   AND cont_type.Is_Deleted = 0
        WHERE ps.Invoice_Group_Id = @P_Invoice_Group_From
              AND tce.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5;
        -- UNION ALL
        INSERT INTO #tmp_gross_lines
        SELECT tco.Timecard_Header_Id,
               ps.Eor_Employee_Id,
               tch.Client_Prod_Job_Num_Id,
               tco.Other_Pay_Date,
               tco.Work_State,
               tco.Other_Pay_Quantity AS pay_units,
               tco.Other_Pay_Total_Gross AS pay_amount,
               tco.Pay_Type_Id,
               tco.Is_Taxable,
               ps.Pay_Sheet_Id,
               loc.Location_Id,
               sched_occ.Description AS occ_desc,
               tco.Other_Pay_Rate AS calc_rate,
               tco.Other_Pay_Date,
               tch.Union_Local_Id,
               un_local.[Description] AS union_description,
               loc.Loc_Code,
               cl.Client_Name,
               cp.Proj_Name,
               cp.Job_Number,
               cont_type.Contract_Type,
               inv.Invoice_Num,
               tch.Batch_Id,
               cl.Client_Id
        FROM CapsPay.vw_Tc_Other_Pay tco
            JOIN CapsPay.Tc_Timecard_Header tch (NOLOCK)
                ON tch.Timecard_Header_Id = tco.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            JOIN CapsPay.Ps_Pay_Sheet ps (NOLOCK)
                ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                   AND ps.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb (NOLOCK)
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv (NOLOCK)
                ON inv.Invoice_Id = pb.Invoice_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ (NOLOCK)
                ON occ.Occupation_Id = tch.Occupation_Id
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ (NOLOCK)
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
            LEFT JOIN CapsPay.Cl_Project_Location proj_loc (NOLOCK)
                ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc (NOLOCK)
                ON loc.Location_Id = proj_loc.Location_Id
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un_local
                ON un_local.Union_Local_Id = tch.Union_Local_Id
                   AND un_local.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project cp
                ON cp.Project_Id = pb.Project_Id
                   AND cp.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = cp.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT JOIN CapsPay.Hg_Contract_Type cont_type
                ON cont_type.Contract_Type_Id = cp.Contract_Type_Id
                   AND cont_type.Is_Deleted = 0
        WHERE ps.Invoice_Group_Id = @P_Invoice_Group_From
              AND tco.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5;
    --) AS tmp_tcg
    END;
    ELSE IF (@P_Is_Gtn_Process = 0)
    BEGIN
        --pay sheets for given parameters
        INSERT INTO #tmp_pay_sheets
        SELECT DISTINCT
               Pay_Sheet_Id
        FROM
        (
            SELECT ps.Pay_Sheet_Id
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Office ofc
                    ON pb.Office_Id = ofc.Office_Id
                       AND ofc.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Gross tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cpjn
                    ON cpjn.Client_Prod_Job_Num_Id = COALESCE(
                                                                 tcg.Client_Prod_Job_Num_Id,
                                                                 pb.Client_Prod_Job_Num_Id,
                                                                 proj.Client_Prod_Job_Num_Id,
                                                                 0
                                                             )
                       AND cpjn.Is_Deleted = 0
            WHERE ig.Eor_Id = @P_Eor
                  AND
                  (
                      @P_Invoice_Group_From IS NULL
                      OR
                      (
                          ig.Invoice_Group_Id >= @P_Invoice_Group_From
                          AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
                      )
                  )
                  AND
                  (
                      @P_Invoice_From IS NULL
                      OR
                      (
                          inv.Invoice_Num >= @P_Invoice_From
                          AND inv.Invoice_Num <= @P_Invoice_To
                      )
                  )
                  AND
                  (
                      @P_Batch_From IS NULL
                      OR
                      (
                          pb.Batch_Id >= @P_Batch_From
                          AND pb.Batch_Id <= @P_Batch_To
                      )
                  )
                  AND
                  (
                      @P_Ssn_From IS NULL
                      OR
                      (
                          ps.Ssn >= @P_Ssn_From
                          AND ps.Ssn <= @P_Ssn_To
                      )
                  )
                  AND
                  (
                      @P_Office IS NULL
                      OR (ofc.Office_Id = @P_Office)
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
                      OR
                      (
                          tcg.Work_Start_Date >= @P_Work_Date_From
                          AND tcg.Work_Start_Date <= @P_Work_Date_To
                      )
                  )
                  AND
                  (
                      @P_Client_Prod_Job_Num_Id IS NULL
                      OR cpjn.Prod_Job_Num IN
                         (
                             SELECT * FROM #tmp_client_prod_job_num_id
                         )
                  )
                  AND
                  (
                      @P_Check_Date_From IS NULL
                      OR
                      (
                          ps.Pay_Date >= @P_Check_Date_From
                          AND ps.Pay_Date <= @P_Check_Date_To
                      )
                  )
                  AND
                  (
                      ig.Is_Sent_To_Accounting = 1
                      OR
                      (
                          (
                              @P_Invoice_Group_From IS NOT NULL
                              AND @P_Invoice_Group_From = @P_Invoice_Group_To
                          )
                          OR
                          (
                              @P_Invoice_From IS NOT NULL
                              AND @P_Invoice_From = @P_Invoice_To
                          )
                          OR
                          (
                              @P_Batch_From IS NOT NULL
                              AND @P_Batch_From = @P_Batch_To
                          )
                      )
                  )
                  AND ig.Is_Deleted = 0
                  AND
                  (
                      @P_Union_Local_Id IS NULL
                      OR (tcg.Union_Local_Id IN
                          (
                              SELECT union_local_id FROM #tmp_union_local_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Contract_Id IS NULL
                      OR (tcg.Contract_Id IN
                          (
                              SELECT contract_id FROM #tmp_contract_id
                          )
                         )
                  )
            UNION ALL
            SELECT ps.Pay_Sheet_Id
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Office ofc
                    ON pb.Office_Id = ofc.Office_Id
                       AND ofc.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Expense tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cpjn
                    ON cpjn.Client_Prod_Job_Num_Id = COALESCE(
                                                                 tcg.Client_Prod_Job_Num_Id,
                                                                 pb.Client_Prod_Job_Num_Id,
                                                                 proj.Client_Prod_Job_Num_Id,
                                                                 0
                                                             )
                       AND cpjn.Is_Deleted = 0
            WHERE ig.Eor_Id = @P_Eor
                  AND
                  (
                      @P_Invoice_Group_From IS NULL
                      OR
                      (
                          ig.Invoice_Group_Id >= @P_Invoice_Group_From
                          AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
                      )
                  )
                  AND
                  (
                      @P_Invoice_From IS NULL
                      OR
                      (
                          inv.Invoice_Num >= @P_Invoice_From
                          AND inv.Invoice_Num <= @P_Invoice_To
                      )
                  )
                  AND
                  (
                      @P_Batch_From IS NULL
                      OR
                      (
                          pb.Batch_Id >= @P_Batch_From
                          AND pb.Batch_Id <= @P_Batch_To
                      )
                  )
                  AND
                  (
                      @P_Ssn_From IS NULL
                      OR
                      (
                          ps.Ssn >= @P_Ssn_From
                          AND ps.Ssn <= @P_Ssn_To
                      )
                  )
                  AND
                  (
                      @P_Office IS NULL
                      OR (ofc.Office_Id = @P_Office)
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
                      OR
                      (
                          tcg.Expense_Date >= @P_Work_Date_From
                          AND tcg.Expense_Date <= @P_Work_Date_To
                      )
                  )
                  AND
                  (
                      @P_Client_Prod_Job_Num_Id IS NULL
                      OR cpjn.Prod_Job_Num IN
                         (
                             SELECT * FROM #tmp_client_prod_job_num_id
                         )
                  )
                  AND
                  (
                      @P_Check_Date_From IS NULL
                      OR
                      (
                          ps.Pay_Date >= @P_Check_Date_From
                          AND ps.Pay_Date <= @P_Check_Date_To
                      )
                  )
                  AND
                  (
                      ig.Is_Sent_To_Accounting = 1
                      OR
                      (
                          (
                              @P_Invoice_Group_From IS NOT NULL
                              AND @P_Invoice_Group_From = @P_Invoice_Group_To
                          )
                          OR
                          (
                              @P_Invoice_From IS NOT NULL
                              AND @P_Invoice_From = @P_Invoice_To
                          )
                          OR
                          (
                              @P_Batch_From IS NOT NULL
                              AND @P_Batch_From = @P_Batch_To
                          )
                      )
                  )
                  AND ig.Is_Deleted = 0
                  AND
                  (
                      @P_Union_Local_Id IS NULL
                      OR (tch.Union_Local_Id IN
                          (
                              SELECT union_local_id FROM #tmp_union_local_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Contract_Id IS NULL
                      OR (tch.Contract_Id IN
                          (
                              SELECT contract_id FROM #tmp_contract_id
                          )
                         )
                  )
            UNION ALL
            SELECT ps.Pay_Sheet_Id
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN CapsPay.Pr_Invoice inv
                    ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                       AND inv.Is_Deleted = 0
                INNER JOIN CapsPay.Pa_Batch pb
                    ON inv.Invoice_Id = pb.Invoice_Id
                       AND pb.Is_Deleted = 0
                INNER JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Project proj
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
                INNER JOIN CapsPay.Ax_Office ofc
                    ON pb.Office_Id = ofc.Office_Id
                       AND ofc.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch
                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Other_Pay tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
                LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cpjn
                    ON cpjn.Client_Prod_Job_Num_Id = COALESCE(
                                                                 tch.Client_Prod_Job_Num_Id,
                                                                 pb.Client_Prod_Job_Num_Id,
                                                                 proj.Client_Prod_Job_Num_Id,
                                                                 0
                                                             )
                       AND cpjn.Is_Deleted = 0
            WHERE ig.Eor_Id = @P_Eor
                  AND
                  (
                      @P_Invoice_Group_From IS NULL
                      OR
                      (
                          ig.Invoice_Group_Id >= @P_Invoice_Group_From
                          AND ig.Invoice_Group_Id <= @P_Invoice_Group_To
                      )
                  )
                  AND
                  (
                      @P_Invoice_From IS NULL
                      OR
                      (
                          inv.Invoice_Num >= @P_Invoice_From
                          AND inv.Invoice_Num <= @P_Invoice_To
                      )
                  )
                  AND
                  (
                      @P_Batch_From IS NULL
                      OR
                      (
                          pb.Batch_Id >= @P_Batch_From
                          AND pb.Batch_Id <= @P_Batch_To
                      )
                  )
                  AND
                  (
                      @P_Ssn_From IS NULL
                      OR
                      (
                          ps.Ssn >= @P_Ssn_From
                          AND ps.Ssn <= @P_Ssn_To
                      )
                  )
                  AND
                  (
                      @P_Office IS NULL
                      OR (ofc.Office_Id = @P_Office)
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
                      OR
                      (
                          tcg.Other_Pay_Date >= @P_Work_Date_From
                          AND tcg.Other_Pay_Date <= @P_Work_Date_To
                      )
                  )
                  AND
                  (
                      @P_Client_Prod_Job_Num_Id IS NULL
                      OR cpjn.Prod_Job_Num IN
                         (
                             SELECT * FROM #tmp_client_prod_job_num_id
                         )
                  )
                  AND
                  (
                      @P_Check_Date_From IS NULL
                      OR
                      (
                          ps.Pay_Date >= @P_Check_Date_From
                          AND ps.Pay_Date <= @P_Check_Date_To
                      )
                  )
                  AND
                  (
                      ig.Is_Sent_To_Accounting = 1
                      OR
                      (
                          (
                              @P_Invoice_Group_From IS NOT NULL
                              AND @P_Invoice_Group_From = @P_Invoice_Group_To
                          )
                          OR
                          (
                              @P_Invoice_From IS NOT NULL
                              AND @P_Invoice_From = @P_Invoice_To
                          )
                          OR
                          (
                              @P_Batch_From IS NOT NULL
                              AND @P_Batch_From = @P_Batch_To
                          )
                      )
                  )
                  AND ig.Is_Deleted = 0
                  AND
                  (
                      @P_Union_Local_Id IS NULL
                      OR (tch.Union_Local_Id IN
                          (
                              SELECT union_local_id FROM #tmp_union_local_id
                          )
                         )
                  )
                  AND
                  (
                      @P_Contract_Id IS NULL
                      OR (tch.Contract_Id IN
                          (
                              SELECT contract_id FROM #tmp_contract_id
                          )
                         )
                  )
        ) AS a;

        --Gross
        INSERT INTO #tmp_gross_lines
        --SELECT *
        --FROM   (
        SELECT tch.Timecard_Header_Id,
               tch.Eor_Employee_Id,
               COALESCE(tcg.Client_Prod_Job_Num_Id, tcd.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_prod_job_num_id,
               ISNULL(tcg.Work_Start_Date, tcd.G_Date) AS Work_start_date,
               tcg.Work_State,
               tcg.G_Hours AS Pay_units,
               tcg.G_Gross AS Pay_amount,
               tcg.Pay_Type_Id,
               tcg.Is_Taxable,
               tch.Pay_Sheet_Id,
               loc.Location_Id,
               sched_occ.[Description] AS Occ_desc,
               tcg.G_Calc_Pay_Rate AS Calc_rate,
               ISNULL(tcg.Work_End_Date, tcd.G_Date) AS Work_end_date,
               un_local.Union_Local_Id,
               un_local.[Description] AS Union_description,
               loc.Loc_Code,
               cl.Client_Name,
               proj.Proj_Name,
               proj.Job_Number,
               cont_type.Contract_Type,
               inv.Invoice_Num,
               pb.Batch_Id,
               cl.Client_Id
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN #tmp_pay_sheets
                ON #tmp_pay_sheets.pay_sheet_id = tch.Pay_Sheet_Id
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                   AND tcg.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tcd.Occupation_Id, tch.Occupation_Id)
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule sched
                ON sched.Schedule_Id = sched_occ.Schedule_Id
                   AND sched.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = COALESCE(
                                                              tcg.Project_Location_Id,
                                                              tcd.Project_Location_Id,
                                                              tch.Project_Location_Id
                                                          )
                   AND proj_loc.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = COALESCE(proj_loc.Location_Id, tcg.Location_Id, tcd.Location_Id)
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un_local
                ON un_local.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                   AND un_local.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Id = pb.Invoice_Id
            INNER JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = proj.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT OUTER JOIN CapsPay.Hg_Contract_Type cont_type
                ON cont_type.Contract_Type_Id = proj.Contract_Type_Id
                   AND cont_type.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0;
        -- UNION ALL
        --Hour card expenses with no timecard day
        INSERT INTO #tmp_gross_lines
        SELECT tch.Timecard_Header_Id,
               tch.Eor_Employee_Id,
               COALESCE(tcg.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_prod_job_num_id,
               tcg.Work_Start_Date AS Work_start_date,
               tcg.Work_State,
               tcg.G_Hours AS Pay_units,
               tcg.G_Gross AS Pay_amount,
               tcg.Pay_Type_Id,
               tcg.Is_Taxable,
               tch.Pay_Sheet_Id,
               loc.Location_Id,
               sched_occ.[Description] AS Occ_desc,
               tcg.G_Calc_Pay_Rate AS Calc_rate,
               tcg.Work_End_Date AS Work_end_date,
               un_local.Union_Local_Id,
               un_local.[Description] AS Union_description,
               loc.Loc_Code,
               cl.Client_Name,
               proj.Proj_Name,
               proj.Job_Number,
               cont_type.Contract_Type,
               inv.Invoice_Num,
               pb.Batch_Id,
               cl.Client_Id
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN #tmp_pay_sheets
                ON #tmp_pay_sheets.pay_sheet_id = tch.Pay_Sheet_Id
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = COALESCE(tcg.Occupation_Id, tch.Occupation_Id)
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule sched
                ON sched.Schedule_Id = sched_occ.Schedule_Id
                   AND sched.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = ISNULL(tcg.Project_Location_Id, tch.Project_Location_Id)
                   AND proj_loc.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = ISNULL(proj_loc.Location_Id, tcg.Location_Id)
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un_local
                ON un_local.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                   AND un_local.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Id = pb.Invoice_Id
            INNER JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = proj.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT OUTER JOIN CapsPay.Hg_Contract_Type cont_type
                ON cont_type.Contract_Type_Id = proj.Contract_Type_Id
                   AND cont_type.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND tcg.Timecard_Day_Id IS NULL;
        --Expenses
        --UNION ALL
        INSERT INTO #tmp_gross_lines
        SELECT tch.Timecard_Header_Id,
               tch.Eor_Employee_Id,
               COALESCE(tce.Client_Prod_Job_Num_Id, tch.Client_Prod_Job_Num_Id) AS Client_prod_job_num_id,
               tce.Expense_Date AS Work_start_date,
               loc.Loc_State AS Work_state,
               tce.Expense_Quantity AS Pay_units,
               tce.Expense_Amount AS Pay_amount,
               tce.Pay_Type_Id,
               tce.Is_Taxable,
               tch.Pay_Sheet_Id,
               loc.Location_Id,
               sched_occ.[Description] AS Occ_desc,
               tce.Expense_Rate AS Pay_rate,
               tce.Expense_Date AS Work_end_date,
               un_local.Union_Local_Id,
               un_local.[Description] AS Union_description,
               loc.Loc_Code,
               cl.Client_Name,
               proj.Proj_Name,
               proj.Job_Number,
               cont_type.Contract_Type,
               inv.Invoice_Num,
               pb.Batch_Id,
               cl.Client_Id
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN #tmp_pay_sheets
                ON #tmp_pay_sheets.pay_sheet_id = tch.Pay_Sheet_Id
            INNER JOIN CapsPay.vw_Tc_Expense tce
                ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tce.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = tch.Occupation_Id
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule sched
                ON sched.Schedule_Id = sched_occ.Schedule_Id
                   AND sched.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = ISNULL(tce.Project_Location_Id, tch.Project_Location_Id)
                   AND proj_loc.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un_local
                ON un_local.Union_Local_Id = tch.Union_Local_Id
                   AND un_local.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Id = pb.Invoice_Id
            INNER JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = proj.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT OUTER JOIN CapsPay.Hg_Contract_Type cont_type
                ON cont_type.Contract_Type_Id = proj.Contract_Type_Id
                   AND cont_type.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5;
        --Other Pay
        --UNION ALL
        INSERT INTO #tmp_gross_lines
        SELECT tch.Timecard_Header_Id,
               tch.Eor_Employee_Id,
               tch.Client_Prod_Job_Num_Id AS Client_prod_job_num_id,
               tco.Other_Pay_Date AS Work_start_date,
               loc.Loc_State AS Work_state,
               tco.Other_Pay_Quantity AS Pay_units,
               tco.Other_Pay_Total_Gross AS Pay_amount,
               tco.Pay_Type_Id,
               Is_Taxable AS Is_taxable,
               tch.Pay_Sheet_Id,
               loc.Location_Id,
               sched_occ.[Description] AS Occ_desc,
               tco.Other_Pay_Rate AS Pay_rate,
               tco.Other_Pay_Date AS Work_end_date,
               un_local.Union_Local_Id,
               un_local.[Description] AS Union_description,
               loc.Loc_Code,
               cl.Client_Name,
               proj.Proj_Name,
               proj.Job_Number,
               cont_type.Contract_Type,
               inv.Invoice_Num,
               pb.Batch_Id,
               cl.Client_Id
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN #tmp_pay_sheets
                ON #tmp_pay_sheets.pay_sheet_id = tch.Pay_Sheet_Id
            INNER JOIN CapsPay.vw_Tc_Other_Pay tco
                ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tco.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ
                ON occ.Occupation_Id = tch.Occupation_Id
                   AND occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule sched
                ON sched.Schedule_Id = sched_occ.Schedule_Id
                   AND sched.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                   AND proj_loc.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = ISNULL(proj_loc.Location_Id, tch.Location_Id)
                   AND loc.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un_local
                ON un_local.Union_Local_Id = tch.Union_Local_Id
                   AND un_local.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Id = pb.Invoice_Id
            INNER JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = proj.Client_Id
                   AND cl.Is_Deleted = 0
            LEFT OUTER JOIN CapsPay.Hg_Contract_Type cont_type
                ON cont_type.Contract_Type_Id = proj.Contract_Type_Id
                   AND cont_type.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND ISNULL(tch.Timecard_Type_Id, 0) != 5;
    --) AS A
    END;

    --  Grab the keys
    INSERT #tmp_iwr_keys
    (
        pay_sheet_id,
        client_prod_job_num_id,
        eor_employee_id,
        as_of_date,
        is_corp
    )
    SELECT DISTINCT
           ps.Pay_Sheet_Id,
           ISNULL(gl.client_prod_job_num_id, 0) AS Client_prod_job_num_id,
           ps.Eor_Employee_Id AS Eor_employee_id,
           COALESCE(ig.Finalized_Date, CONCAT(ig.Pay_Date, ' 23:59:59')) AS As_of_date,
           CASE
               WHEN ps.Eor_Loan_Out_Corp_Id IS NULL THEN
                   0
               ELSE
                   1
           END AS Is_corp
    FROM
    (
        SELECT DISTINCT
               pay_sheet_id,
               client_prod_job_num_id
        FROM #tmp_gross_lines
    ) gl
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON gl.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0;

    --  Transactions
    --  Earnings - gross pay
    INSERT INTO #tmp_iwr_tx
    (
        pay_sheet_id,
        is_negative,
        tx_type,
        pay_type_code,
        work_state,
        pay_units,
        pay_rate,
        sort_order,
        pay_gross,
        pay_taxable_gross,
        pay_nontaxable_gross,
        pay_taxable_units,
        pay_nontaxable_units
    )
    SELECT #tmp_iwr_keys.pay_sheet_id,
           IIF(tcha.Is_Void_Check > tcha.Is_Negative_Adjustment, tcha.Is_Void_Check, tcha.Is_Negative_Adjustment) AS Is_negative,
           'PAY' AS Tx_type,
           pt.Description AS Pay_type_code,
           loc.Loc_Code AS Work_state,
           SUM(tcg.pay_units) AS Pay_units,
           tcg.calc_rate AS Tx_rate,
           MAX(pt.Sort_Order) AS Sort_order,
           SUM(tcg.pay_amount) AS Pay_gross,
           SUM(   CASE
                      WHEN ISNULL(tcg.is_taxable, 1) = 1 THEN
                          tcg.pay_amount
                      ELSE
                          0
                  END
              ) AS Pay_taxable_gross,
           SUM(   CASE
                      WHEN ISNULL(tcg.is_taxable, 1) = 0 THEN
                          tcg.pay_amount
                      ELSE
                          0
                  END
              ) AS Pay_nontaxable_gross,
           SUM(   CASE
                      WHEN ISNULL(tcg.is_taxable, 1) = 1 THEN
                          tcg.pay_units
                      ELSE
                          0
                  END
              ) AS Pay_taxable_units,
           SUM(   CASE
                      WHEN ISNULL(tcg.is_taxable, 1) = 0 THEN
                          tcg.pay_units
                      ELSE
                          0
                  END
              ) AS Pay_nontaxable_units
    FROM #tmp_iwr_keys
        INNER JOIN #tmp_gross_lines tcg
            ON #tmp_iwr_keys.pay_sheet_id = tcg.pay_sheet_id
               AND ISNULL(#tmp_iwr_keys.client_prod_job_num_id, 0) = ISNULL(tcg.client_prod_job_num_id, 0)
               AND ISNULL(#tmp_iwr_keys.eor_employee_id, 0) = ISNULL(tcg.eor_employee_id, 0)
        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tcg.timecard_header_id
               AND tcha.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Pay_Type pt
            ON tcg.pay_type_id = pt.Pay_Type_Id
        LEFT JOIN CapsPay.Su_Location loc
            ON tcg.location_id = loc.Location_Id
    GROUP BY #tmp_iwr_keys.pay_sheet_id,
             IIF(tcha.Is_Void_Check > tcha.Is_Negative_Adjustment, tcha.Is_Void_Check, tcha.Is_Negative_Adjustment),
             pt.Description,
             tcg.work_state,
             loc.Loc_Code,
             tcg.calc_rate
    ORDER BY #tmp_iwr_keys.pay_sheet_id,
             Sort_order,
             pt.Description,
             tcg.work_state,
             Is_negative DESC,
             Tx_rate;

    --  Deductions - employee tax
    INSERT INTO #tmp_iwr_tx
    (
        pay_sheet_id,
        is_negative,
        tx_type,
        pay_type_code,
        pay_units,
        pay_rate,
        sort_order,
        pay_gross,
        pay_taxable_gross,
        pay_nontaxable_gross,
        pay_taxable_units,
        pay_nontaxable_units
    )
    SELECT #tmp_iwr_keys.pay_sheet_id,
           ISNULL(
                     IIF(tcha_void.Is_Void_Check > tcha_void.Is_Negative_Adjustment,
                         tcha_void.Is_Void_Check,
                         tcha_void.Is_Negative_Adjustment),
                     0
                 ) AS Is_negative,
           'DED' AS Tx_type,
           CONCAT(   tax_type.Description,
                     CASE
                         WHEN Is_Supplemental_Pay = 1 THEN
                             ' (Sup)'
                         ELSE
                             ''
                     END
                 ) AS Pay_type_code,
           0 AS Pay_units,
           0 AS Pay_rate,
           CONCAT(   CASE
                         WHEN tax_type.Is_Fed = 1 THEN
                             'a'
                         WHEN emp_tax.State = empAddr.State THEN
                             'b'
                         ELSE
                             'c'
                     END,
                     ISNULL(tax_type.Sort_Order, '1')
                 ) AS Sort_order,
           SUM(ISNULL(emp_tax.Amount, 0)) AS Pay_gross,
           0 AS Taxable_gross,
           0 AS Nontaxable_gross,
           0 AS Taxable_units,
           0 AS Nontaxable_units
    FROM
    (SELECT DISTINCT pay_sheet_id FROM #tmp_iwr_keys) AS #tmp_iwr_keys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmp_iwr_keys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Eor_Tax emp_tax
            ON tch.Timecard_Header_Id = emp_tax.Timecard_Header_Id
               AND emp_tax.Is_Employee_Tax = 1
               AND emp_tax.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Tax_Type tax_type
            ON emp_tax.Tax_Type_Id = tax_type.Tax_Type_Id
        LEFT JOIN CapsPay.Tc_Timecard_Header tch_void
            ON emp_tax.Timecard_Header_Void_Id = tch_void.Timecard_Header_Id
               AND tch_void.Is_Deleted = 0
        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha_void
            ON tcha_void.Timecard_Header_Id = tch_void.Timecard_Header_Id
               AND tcha_void.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Employee_Address empAddr
            ON ps.Eor_Employee_Address_Res_Id = empAddr.Eor_Employee_Address_Id
    GROUP BY #tmp_iwr_keys.pay_sheet_id,
             ISNULL(
                       IIF(tcha_void.Is_Void_Check > tcha_void.Is_Negative_Adjustment,
                           tcha_void.Is_Void_Check,
                           tcha_void.Is_Negative_Adjustment),
                       0
                   ),
             CONCAT(   CASE
                           WHEN tax_type.Is_Fed = 1 THEN
                               'a'
                           WHEN emp_tax.State = empAddr.State THEN
                               'b'
                           ELSE
                               'c'
                       END,
                       ISNULL(tax_type.Sort_Order, '1')
                   ),
             CONCAT(   tax_type.Description,
                       CASE
                           WHEN Is_Supplemental_Pay = 1 THEN
                               ' (Sup)'
                           ELSE
                               ''
                       END
                   )
    ORDER BY #tmp_iwr_keys.pay_sheet_id,
             Sort_order,
             Is_negative DESC;

    --  Deductions - regular
    INSERT INTO #tmp_iwr_tx
    (
        pay_sheet_id,
        is_negative,
        tx_type,
        zero_net,
        pay_type_code,
        pay_units,
        pay_rate,
        sort_order,
        pay_gross,
        pay_taxable_gross,
        pay_nontaxable_gross,
        pay_taxable_units,
        pay_nontaxable_units
    )
    SELECT #tmp_iwr_keys.pay_sheet_id,
           ISNULL(
                     IIF(tcha.Is_Void_Check > tcha.Is_Negative_Adjustment,
                         tcha.Is_Void_Check,
                         tcha.Is_Negative_Adjustment),
                     0
                 ) AS Is_negative,
           'DED' AS Tx_type,
           ded.Is_Zero_Net AS Zero_net,
           ded_type.Description AS Payment_type,
           0 AS Pay_units,
           0 AS Pay_rate,
           ded.Deduction_Type_Id AS Sort_order,
           SUM(ISNULL(ded.Amount, 0)) AS Pay_gross,
           0 AS Taxable_gross,
           0 AS Nontaxable_gross,
           0 AS Taxable_units,
           0 AS Nontaxable_units
    FROM
    (SELECT DISTINCT pay_sheet_id FROM #tmp_iwr_keys) AS #tmp_iwr_keys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmp_iwr_keys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Deduction ded
            ON tch.Timecard_Header_Id = ded.Timecard_Header_Id
               AND ded.Is_Not_Taken = 0
               AND ded.Is_Deleted = 0
               AND ded.Is_Not_Taken = 0
        INNER JOIN CapsPay.Pr_Deduction_Type ded_type
            ON ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
    GROUP BY #tmp_iwr_keys.pay_sheet_id,
             ISNULL(
                       IIF(tcha.Is_Void_Check > tcha.Is_Negative_Adjustment,
                           tcha.Is_Void_Check,
                           tcha.Is_Negative_Adjustment),
                       0
                   ),
             ded.Is_Zero_Net,
             ded.Deduction_Type_Id,
             ded_type.Description
    ORDER BY #tmp_iwr_keys.pay_sheet_id,
             Tx_type,
             Sort_order,
             ded_type.Description,
             Is_negative;

    --  Deductions - garnishments
    INSERT INTO #tmp_iwr_tx
    (
        pay_sheet_id,
        is_negative,
        tx_type,
        pay_type_code,
        pay_units,
        pay_rate,
        sort_order,
        pay_gross,
        pay_taxable_gross,
        pay_nontaxable_gross,
        pay_taxable_units,
        pay_nontaxable_units
    )
    SELECT #tmp_iwr_keys.pay_sheet_id,
           IIF(garn.Ps_Deduction_Adjustment_From_Id IS NOT NULL, 1, 0) AS Is_negative,
           'DED' AS Tx_type,
           CONCAT(
                     eo_garn.Employee_Ganishment_Description,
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
                 ) AS Pay_type_code,
           0 AS Pay_units,
           0 AS Pay_rate,
           100000 AS Sort_order,
           SUM(ISNULL(garn.Amount, 0)) AS Pay_gross,
           0 AS Taxable_gross,
           0 AS Nontaxable_gross,
           0 AS Taxable_units,
           0 AS Nontaxable_units
    FROM
    (SELECT DISTINCT pay_sheet_id FROM #tmp_iwr_keys) AS #tmp_iwr_keys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmp_iwr_keys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Deduction garn
            ON ps.Pay_Sheet_Id = garn.Pay_Sheet_Id
               AND garn.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee_Garnishment eo_garn
            ON garn.Eor_Employee_Garnishment_Id = eo_garn.Eor_Employee_Garnishment_Id
               AND eo_garn.Is_Deleted = 0
        LEFT JOIN CapsPay.Pr_Garnishment_Type garn_type
            ON garn_type.Garnishment_Type_Id = eo_garn.Garnishment_Type_Id
               AND garn_type.Is_Deleted = 0
    GROUP BY #tmp_iwr_keys.pay_sheet_id,
             IIF(garn.Ps_Deduction_Adjustment_From_Id IS NOT NULL, 1, 0),
             CONCAT(
                       eo_garn.Employee_Ganishment_Description,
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
                   )
    ORDER BY #tmp_iwr_keys.pay_sheet_id,
             Tx_type,
             Sort_order,
             Pay_type_code,
             Is_negative;

    -- Garnishment Credit
    INSERT INTO #tmp_iwr_tx
    (
        pay_sheet_id,
        is_negative,
        tx_type,
        pay_type_code,
        pay_units,
        pay_rate,
        sort_order,
        pay_gross,
        pay_taxable_gross,
        pay_nontaxable_gross,
        pay_taxable_units,
        pay_nontaxable_units
    )
    SELECT #tmp_iwr_keys.pay_sheet_id,
           0 AS Is_negative,
           'DED' AS Tx_type,
           'Garnishment Credit' AS Pay_type_code,
           0 AS Pay_units,
           0 AS Pay_rate,
           100000 AS Sort_order,
           SUM(ISNULL(-garn_credit.Amount, 0)) AS Pay_gross,
           0 AS Taxable_gross,
           0 AS Nontaxable_gross,
           0 AS Taxable_units,
           0 AS Nontaxable_units
    FROM
    (SELECT DISTINCT pay_sheet_id FROM #tmp_iwr_keys) AS #tmp_iwr_keys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmp_iwr_keys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee_Garnishment_Credit garn_credit
            ON garn_credit.Invoice_Group_Id = ps.Invoice_Group_Id
               AND garn_credit.Eor_Employee_Id = ps.Eor_Employee_Id --garn_credit.pay_sheet_id = ps.pay_sheet_id
               AND garn_credit.Is_Deleted = 0
    GROUP BY #tmp_iwr_keys.pay_sheet_id
    ORDER BY #tmp_iwr_keys.pay_sheet_id,
             Tx_type,
             Sort_order,
             Pay_type_code,
             Is_negative;

    --  Deductions - minor trust
    INSERT INTO #tmp_iwr_tx
    (
        pay_sheet_id,
        is_negative,
        tx_type,
        pay_type_code,
        pay_units,
        pay_rate,
        sort_order,
        pay_gross,
        pay_taxable_gross,
        pay_nontaxable_gross,
        pay_taxable_units,
        pay_nontaxable_units
    )
    SELECT #tmp_iwr_keys.pay_sheet_id,
           IIF(trust.Ps_Deduction_Adjustment_From_Id IS NOT NULL, 1, 0) AS Is_negative,
           'DED' AS Tx_type,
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
                 ) AS Pay_type_code,
           0 AS Pay_units,
           0 AS Pay_rate,
           1000000 AS Sort_order,
           SUM(ISNULL(trust.Amount, 0)) AS Pay_gross,
           0 AS Taxable_gross,
           0 AS Nontaxable_gross,
           0 AS Taxable_units,
           0 AS Nontaxable_units
    FROM
    (SELECT DISTINCT pay_sheet_id FROM #tmp_iwr_keys) AS #tmp_iwr_keys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmp_iwr_keys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Deduction trust
            ON ps.Pay_Sheet_Id = trust.Pay_Sheet_Id
               AND trust.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust
            ON trust.Eor_Employee_Minor_Trust_Fund_Id = eo_trust.Eor_Employee_Minor_Trust_Fund_Id
        LEFT JOIN CapsPay.Pr_Vendor vendor
            ON eo_trust.Pr_Vendor_Id = vendor.Pr_Vendor_Id
        LEFT JOIN CapsPay.Pr_Vendor vendor2
            ON eo_trust.Pr_Vendor2_Id = vendor2.Pr_Vendor_Id
    GROUP BY #tmp_iwr_keys.pay_sheet_id,
             IIF(trust.Ps_Deduction_Adjustment_From_Id IS NOT NULL, 1, 0),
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
    ORDER BY #tmp_iwr_keys.pay_sheet_id,
             Tx_type,
             Sort_order,
             Pay_type_code,
             Is_negative;

    --  cross-tab transactions
    --  remove rows with 0 amount
    DELETE FROM #tmp_iwr_tx
    WHERE pay_gross = 0

    --  sequence number within the pay sheet
    --UPDATE #tmp_iwr_tx
    --SET    rownum = T2.rownumber
    --FROM   #tmp_iwr_tx t1
    --       INNER JOIN (SELECT ROW_NUMBER()
    --                            OVER(
    --                              PARTITION BY pay_sheet_id, tx_type
    --                              ORDER BY table_id) Rownumber,
    --                          pay_sheet_id,
    --                          tx_type,
    --                          table_id
    --                   FROM   #tmp_iwr_tx) t2 ON T1.pay_sheet_id = T2.pay_sheet_id
    --                                             AND T1.tx_type = T2.tx_type
    --                                             AND T1.table_id = T2.table_id
    ;
    WITH cte
    AS (SELECT t1.rownum AS rownum,
               t2.Rownumber AS rownumber
        FROM #tmp_iwr_tx t1
            INNER JOIN
            (
                SELECT ROW_NUMBER() OVER (PARTITION BY pay_sheet_id, tx_type ORDER BY table_id) Rownumber,
                       pay_sheet_id,
                       tx_type,
                       table_id
                FROM #tmp_iwr_tx
            ) t2
                ON t1.pay_sheet_id = t2.pay_sheet_id
                   AND t1.tx_type = t2.tx_type
                   AND t1.table_id = t2.table_id)
    UPDATE cte
    SET rownum = rownumber;


    --  create cross-tab result set (Pay and Ded items side-by-side)
    INSERT #tmp_iwrc_tab
    (
        pay_sheet_id,
        rownum,
        is_negative,
        pay_type_code,
        work_state,
        pay_units,
        pay_rate,
        pay_gross,
        pay_taxable_gross,
        pay_nontaxable_gross,
        pay_taxable_units,
        pay_nontaxable_units,
        ded_type_code,
        ded_units,
        ded_rate,
        ded_gross
    )
    SELECT t1.pay_sheet_id,
           COALESCE(t1.rownum, t2.rownum) AS Sequence,
           NULL AS Is_negative,
           NULL AS Pay_type_code,
           NULL AS Work_state,
           NULL AS Pay_units,
           NULL AS Pay_rate,
           NULL AS Pay_gross,
           NULL AS Pay_taxable_gross,
           NULL AS Pay_nontaxable_gross,
           NULL AS Pay_taxable_units,
           NULL AS Pay_nontaxable_units,
           NULL AS Ded_type_code,
           NULL AS Ded_units,
           NULL AS Ded_rate,
           NULL AS Ded_gross
    FROM #tmp_iwr_tx t1
        LEFT JOIN #tmp_iwr_tx t2
            ON t1.pay_sheet_id = t2.pay_sheet_id
               AND t1.rownum = t2.rownum
    GROUP BY t1.pay_sheet_id,
             COALESCE(t1.rownum, t2.rownum)

    --UPDATE #tmp_iwrc_tab
    --SET    pay_type_code = T1.pay_type_code,
    --       is_negative = T1.is_negative,
    --       work_state = T1.work_state,
    --       pay_units = T1.pay_units,
    --       pay_rate = T1.pay_rate,
    --       pay_gross = T1.pay_gross,
    --       pay_taxable_gross = T1.pay_taxable_gross,
    --       pay_nontaxable_gross = T1.pay_nontaxable_gross,
    --       pay_taxable_units = T1.pay_taxable_units,
    --       pay_nontaxable_units = T1.pay_nontaxable_units
    --FROM   #tmp_iwrc_tab tr,
    --       #tmp_iwr_tx t1
    --WHERE  Tr.pay_sheet_id = T1.pay_sheet_id
    --       AND Tr.rownum = T1.rownum
    --       AND T1.tx_type = 'PAY'
    /* OLD CODE
	;with cte1 as(
	select tr.pay_type_code as a, T1.pay_type_code,
             tr.is_negative as b, T1.is_negative,
             tr.work_state as c, T1.work_state,
             tr.pay_units as d, T1.pay_units,
             tr.pay_rate as e, T1.pay_rate,
             tr.pay_gross as f, T1.pay_gross,
             tr.pay_taxable_gross as g, T1.pay_taxable_gross,
             tr.pay_nontaxable_gross as h, T1.pay_nontaxable_gross,
             tr.pay_taxable_units as i, T1.pay_taxable_units,
             tr.pay_nontaxable_units as j, T1.pay_nontaxable_units
			  FROM   #tmp_iwrc_tab tr,
             #tmp_iwr_tx t1
      WHERE  Tr.pay_sheet_id = T1.pay_sheet_id
             AND Tr.rownum = T1.rownum
             AND T1.tx_type = 'PAY')
			 update cte1 set 
			 a= pay_type_code,
             b=is_negative,
             c= work_state,
             d= pay_units,
             e= pay_rate,
             f= pay_gross,
             g= pay_taxable_gross,
             h= pay_nontaxable_gross,
             i= pay_taxable_units,
             j= pay_nontaxable_units
*/
    --UPDATE #tmp_iwrc_tab
    --SET    ded_type_code = T1.pay_type_code,
    --       ded_units = T1.pay_units,
    --       ded_rate = T1.pay_rate,
    --       ded_gross = T1.pay_gross
    --FROM   #tmp_iwrc_tab tr,
    --       #tmp_iwr_tx t1
    --WHERE  Tr.pay_sheet_id = T1.pay_sheet_id
    --       AND Tr.rownum = T1.rownum
    --       AND T1.tx_type = 'DED'
    /* OLD CODE
		;with cte2 as (
		select tr.ded_type_code as a, T1.pay_type_code,
             tr.ded_units as b, T1.pay_units,
             tr.ded_rate as c, T1.pay_rate,
             tr.ded_gross as d, T1.pay_gross
      FROM   #tmp_iwrc_tab tr,
             #tmp_iwr_tx t1
      WHERE  Tr.pay_sheet_id = T1.pay_sheet_id
             AND Tr.rownum = T1.rownum
             AND T1.tx_type = 'DED')
			 update cte2 set  a= pay_type_code,
							 b= pay_units,
							c= pay_rate,
							 d=pay_gross

*/

    ;
    WITH cte1
    AS (SELECT tr.pay_type_code AS a,
               t1.pay_type_code,
               tr.is_negative AS b,
               t1.is_negative,
               tr.work_state AS c,
               t1.work_state,
               tr.pay_units AS d,
               t1.pay_units,
               tr.pay_rate AS e,
               t1.pay_rate,
               tr.pay_gross AS f,
               t1.pay_gross,
               tr.pay_taxable_gross AS g,
               t1.pay_taxable_gross,
               tr.pay_nontaxable_gross AS h,
               t1.pay_nontaxable_gross,
               tr.pay_taxable_units AS i,
               t1.pay_taxable_units,
               tr.pay_nontaxable_units AS j,
               t1.pay_nontaxable_units
        FROM #tmp_iwrc_tab tr
            INNER JOIN #tmp_iwr_tx t1
                ON tr.pay_sheet_id = t1.pay_sheet_id
                   AND tr.rownum = t1.rownum
        WHERE t1.tx_type = 'PAY')
    UPDATE cte1
    SET a = pay_type_code,
        b = is_negative,
        c = work_state,
        d = pay_units,
        e = pay_rate,
        f = pay_gross,
        g = pay_taxable_gross,
        h = pay_nontaxable_gross,
        i = pay_taxable_units,
        j = pay_nontaxable_units;
    WITH cte2
    AS (SELECT tr.ded_type_code AS a,
               t1.pay_type_code,
               tr.ded_units AS b,
               t1.pay_units,
               tr.ded_rate AS c,
               t1.pay_rate,
               tr.ded_gross AS d,
               t1.pay_gross
        FROM #tmp_iwrc_tab tr
            INNER JOIN #tmp_iwr_tx t1
                ON tr.pay_sheet_id = t1.pay_sheet_id
                   AND tr.rownum = t1.rownum
        WHERE t1.tx_type = 'DED')
    UPDATE cte2
    SET a = pay_type_code,
        b = pay_units,
        c = pay_rate,
        d = pay_gross;


    --	-------------------------------------
    --	allowances for res state, work states
    --	-------------------------------------
    IF OBJECT_ID('tempdb..#tmp_ig_employee_states') IS NOT NULL
        DROP TABLE #tmp_ig_employee_states;

    CREATE TABLE #tmp_ig_employee_states
    (
        eor_employee_id BIGINT,
        state VARCHAR(15),
        pay_sheet_id BIGINT,
        info_date DATETIME
    );

    --CREATE INDEX Ix_zz_ig_employee_states_eor_employee_id
    --  ON #tmp_ig_employee_states(eor_employee_id ASC, state)

    INSERT INTO #tmp_ig_employee_states
    (
        eor_employee_id,
        state,
        pay_sheet_id,
        info_date
    )
    --	res state
    SELECT DISTINCT
           #tmp_iwr_keys.eor_employee_id,
           eor_emp_addr.State,
           #tmp_iwr_keys.pay_sheet_id,
           #tmp_iwr_keys.as_of_date
    FROM #tmp_iwr_keys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmp_iwr_keys.pay_sheet_id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr
            ON ps.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
    WHERE #tmp_iwr_keys.is_corp = 0
    -- work states
    UNION
    SELECT DISTINCT
           #tmp_iwr_keys.eor_employee_id,
           loc.Loc_Code AS Work_state,
           #tmp_iwr_keys.pay_sheet_id,
           MAX(#tmp_iwr_keys.as_of_date) AS As_of_date
    FROM #tmp_iwr_keys
        INNER JOIN #tmp_gross_lines tcg
            ON #tmp_iwr_keys.pay_sheet_id = tcg.pay_sheet_id
        LEFT JOIN CapsPay.Su_Location loc
            ON tcg.location_id = loc.Location_Id
    WHERE #tmp_iwr_keys.is_corp = 0
    GROUP BY #tmp_iwr_keys.eor_employee_id,
             tcg.work_state,
             loc.Loc_Code,
             #tmp_iwr_keys.pay_sheet_id;

    IF OBJECT_ID('tempdb..#tmp_ig_employee_state_w4') IS NOT NULL
        DROP TABLE #tmp_ig_employee_state_w4;

    CREATE TABLE #tmp_ig_employee_state_w4
    (
        eor_employee_id BIGINT,
        state VARCHAR(5),
        info_date DATETIME,
        w4source VARCHAR(15),
        w4_parms VARCHAR(MAX)
    );

    EXECUTE CapsPay.rp_get_allowances_for_states;

    --	duplicate for non-res
    IF OBJECT_ID('tempdb..#tmp_ig_employee_state_w42') IS NOT NULL
        DROP TABLE #tmp_ig_employee_state_w42;

    SELECT *
    INTO #tmp_ig_employee_state_w42
    FROM #tmp_ig_employee_state_w4;

    SELECT DISTINCT
           O_iwr_keys.pay_sheet_id,
           REPLACE(STUFF(
                   (
                       SELECT DISTINCT
                              CONCAT(',', tcg.occ_description)
                       FROM #tmp_gross_lines tcg
                       WHERE tcg.pay_sheet_id = O_iwr_keys.pay_sheet_id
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
                       WHERE tcg.pay_sheet_id = O_iwr_keys.pay_sheet_id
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
                      CONCAT(',', tcg.loc_code)
               FROM #tmp_gross_lines tcg
               WHERE tcg.pay_sheet_id = O_iwr_keys.pay_sheet_id
               ORDER BY CONCAT(',', tcg.loc_code)
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS Work_states,
           STUFF(
                    (
                        SELECT DISTINCT
                               CONCAT(   ',',
                                         CASE
                                             WHEN ISNULL(cl_billing_addr.Production_Company, '') != '' THEN
                                                 cl_billing_addr.Production_Company
                                             ELSE
                                                 tcg.client_name
                                         END
                                     )
                        FROM #tmp_gross_lines tcg
                            LEFT JOIN CapsPay.Cl_Client_Billing_Contact cl_billing_addr
                                ON tcg.client_id = cl_billing_addr.Client_Id
                                   AND cl_billing_addr.Addr_Type = 'P'
                                   AND cl_billing_addr.Is_Deleted = 0
                        WHERE tcg.pay_sheet_id = O_iwr_keys.pay_sheet_id
                        ORDER BY CONCAT(   ',',
                                           CASE
                                               WHEN ISNULL(cl_billing_addr.Production_Company, '') != '' THEN
                                                   cl_billing_addr.Production_Company
                                               ELSE
                                                   tcg.client_name
                                           END
                                       )
                        FOR XML PATH(''), TYPE
                    ).value('.', 'NVARCHAR(MAX)'),
                    1,
                    1,
                    ''
                ) AS Client_name,
           STUFF(
                    (
                        SELECT DISTINCT
                               CONCAT(',', iproj.Proj_Name)
                        FROM #tmp_iwr_keys ikeys
                            INNER JOIN CapsPay.Ps_Pay_Sheet ips
                                ON ips.Pay_Sheet_Id = ikeys.pay_sheet_id
                                   AND ips.Is_Deleted = 0
                            INNER JOIN CapsPay.Pr_Invoice_Group iig
                                ON iig.Invoice_Group_Id = ips.Invoice_Group_Id
                                   AND iig.Is_Deleted = 0
                            INNER JOIN CapsPay.Pr_Invoice iinv
                                ON iinv.Invoice_Group_Id = iig.Invoice_Group_Id
                                   AND iinv.Is_Deleted = 0
                            INNER JOIN CapsPay.Pa_Batch ipb
                                ON ipb.Invoice_Id = iinv.Invoice_Id
                                   AND ipb.Is_Deleted = 0
                            INNER JOIN CapsPay.Cl_Project iproj
                                ON iproj.Project_Id = ipb.Project_Id
                                   AND iproj.Is_Deleted = 0
                        WHERE ikeys.pay_sheet_id = O_iwr_keys.pay_sheet_id
                        ORDER BY CONCAT(',', iproj.Proj_Name)
                        FOR XML PATH(''), TYPE
                    ).value('.', 'NVARCHAR(MAX)'),
                    1,
                    1,
                    ''
                ) AS proj_name,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', tcg.contract_type)
               FROM #tmp_gross_lines tcg
               WHERE tcg.pay_sheet_id = O_iwr_keys.pay_sheet_id
               ORDER BY CONCAT(',', tcg.contract_type)
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS Client_type,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', tcg.job_number)
               FROM #tmp_gross_lines tcg
               WHERE tcg.pay_sheet_id = O_iwr_keys.pay_sheet_id
               ORDER BY CONCAT(',', tcg.job_number)
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS Job_number,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', emp_addr.[State])
               FROM #tmp_iwr_keys i_iwr_keys
                   INNER JOIN CapsPay.Ps_Pay_Sheet ps
                       ON ps.Pay_Sheet_Id = i_iwr_keys.pay_sheet_id
                          AND ps.Is_Deleted = 0
                   INNER JOIN CapsPay.Eo_Eor_Employee_Address emp_addr
                       ON emp_addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
               WHERE i_iwr_keys.pay_sheet_id = O_iwr_keys.pay_sheet_id
               ORDER BY CONCAT(',', emp_addr.[State])
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS emp_addr_state,
           STUFF(
                    (
                        SELECT DISTINCT
                               ISNULL(w4_res.w4_parms, '')
                        FROM #tmp_iwr_keys i_iwr_keys
                            INNER JOIN CapsPay.Eo_Eor_Employee_Address emp_addr
                                ON emp_addr.Eor_Employee_Id = i_iwr_keys.eor_employee_id
                                   AND emp_addr.Is_Deleted = 0
                            INNER JOIN #tmp_ig_employee_state_w4 w4_res
                                ON emp_addr.Eor_Employee_Id = w4_res.eor_employee_id
                                   AND emp_addr.[State] = w4_res.[state]
                        WHERE i_iwr_keys.pay_sheet_id = O_iwr_keys.pay_sheet_id
                        ORDER BY ISNULL(w4_res.w4_parms, '')
                        FOR XML PATH(''), TYPE
                    ).value('.', 'NVARCHAR(MAX)'),
                    1,
                    0,
                    ''
                ) AS W4_parms,
           STUFF(
                    (
                        SELECT DISTINCT
                               'Oth State:' + REPLICATE('&nbsp;', 5) + '<b>' + ISNULL(w4_non_res2.state, '') + '</b>'
                               + REPLICATE('&nbsp;', 18) + ISNULL(w4_non_res2.w4_parms, '') + '<br>'
                        FROM #tmp_iwr_keys i_iwr_keys
                            INNER JOIN CapsPay.Ps_Pay_Sheet ips
                                ON ips.Pay_Sheet_Id = i_iwr_keys.pay_sheet_id
                                   AND ips.Is_Deleted = 0
                            INNER JOIN CapsPay.Eo_Eor_Employee_Address emp_addr
                                ON emp_addr.Eor_Employee_Address_Id = ips.Eor_Employee_Address_Res_Id
                            LEFT JOIN #tmp_ig_employee_state_w42 w4_non_res2
                                ON emp_addr.Eor_Employee_Id = w4_non_res2.eor_employee_id
                                   AND emp_addr.State != w4_non_res2.state
                        WHERE i_iwr_keys.pay_sheet_id = O_iwr_keys.pay_sheet_id
                        ORDER BY 'Oth State:' + REPLICATE('&nbsp;', 5) + '<b>' + ISNULL(w4_non_res2.state, '') + '</b>'
                                 + REPLICATE('&nbsp;', 18) + ISNULL(w4_non_res2.w4_parms, '') + '<br>'
                        FOR XML PATH(''), TYPE
                    ).value('.', 'NVARCHAR(MAX)'),
                    1,
                    0,
                    ''
                ) AS res_state_W4_parms,
           STUFF(
           (
               SELECT DISTINCT
                      CONCAT(',', inv.Invoice_Num)
               FROM #tmp_iwr_keys i_iwr_keys
                   INNER JOIN CapsPay.Ps_Pay_Sheet ps
                       ON ps.Pay_Sheet_Id = i_iwr_keys.pay_sheet_id
                          AND ps.Is_Deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice inv
                       ON inv.Invoice_Group_Id = ps.Invoice_Group_Id
                          AND inv.Is_Deleted = 0
               WHERE i_iwr_keys.pay_sheet_id = O_iwr_keys.pay_sheet_id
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
               FROM #tmp_iwr_keys i_iwr_keys
                   INNER JOIN CapsPay.Ps_Pay_Sheet ps
                       ON ps.Pay_Sheet_Id = i_iwr_keys.pay_sheet_id
                          AND ps.Is_Deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice inv
                       ON inv.Invoice_Group_Id = ps.Invoice_Group_Id
                          AND inv.Is_Deleted = 0
                   INNER JOIN CapsPay.Pa_Batch pb
                       ON pb.Invoice_Id = inv.Invoice_Id
                          AND pb.Is_Deleted = 0
               WHERE i_iwr_keys.pay_sheet_id = O_iwr_keys.pay_sheet_id
               ORDER BY CONCAT(',', pb.Batch_Id)
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS [Batches]
    INTO #tmp_concated_fields
    FROM #tmp_iwr_keys O_iwr_keys;

    --CREATE INDEX Ix_#tmp_concated_fields_pay_sheet_id
    --  ON #tmp_concated_fields(pay_sheet_id)
    --  INCLUDE(Occ_description, Unionlocal, Work_states, Client_name, Proj_name, Client_type, Job_number, Emp_addr_state, W4_parms, Res_state_w4_parms, Invoices, Batches)


    CREATE TABLE #generic_gross_dates_stuff
    (
        pay_sheet_id BIGINT,
        work_start_date DATE,
        dt INT,
        dm INT,
        dy INT
    );

    -- SET @V_Pay_Sheets=(SELECT COUNT(*)
    --                    FROM   #tmp_pay_sheet_emp_work_dates)

    ---- WHILE @J <= @V_Pay_Sheets
    --   BEGIN
    --       SELECT @V_Min_Work_Date = min_work_date,
    --              @V_Max_Work_Date = max_work_date
    --       FROM   #tmp_pay_sheet_emp_work_dates
    --       WHERE  rownum = @J

    --       SET @V_Date_Diff= DATEDIFF(DAY, @V_Min_Work_Date, @V_Max_Work_Date)

    --      -- WHILE @I <= @V_Date_Diff
    --         BEGIN
    --             INSERT INTO #generic_gross_dates_stuff
    --             SELECT DISTINCT
    --                    pay_sheet_id,
    --                    DATEADD(DAY, @I, @V_Min_Work_Date),
    --                    DATENAME(DAY, DATEADD(DAY, @I, @V_Min_Work_Date)) AS dt,
    --                    MONTH(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dm,
    --                    YEAR(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dy
    --             FROM   #tmp_pay_sheet_emp_work_dates
    --            -- WHERE  rownum = @J

    --            -- SET @I=@I + 1
    --         END

    --       --SET @I=0
    --       --SET @J=@J + 1
    --   END

    --SELECT DISTINCT
    --       *
    --INTO   #generic_dates_stuff
    --FROM   #generic_gross_dates_stuff

    --SELECT DISTINCT
    --       t2.pay_sheet_id,
    --       DENSE_RANK()
    --         OVER(
    --           ORDER BY dy, dm) AS rk,
    --       dy,
    --       CONCAT(' ', dm, '/', STUFF((SELECT CONCAT(', ', dt)
    --                                   FROM   #generic_dates_stuff AS t1
    --                                   WHERE  t1.pay_sheet_id = t2.pay_sheet_id
    --                                          AND t1.dm = t2.dm
    --                                          AND t1.dy = t2.dy
    --                                   GROUP  BY
    --                                    dt
    --                                   ORDER  BY
    --                                    CONVERT(INT, dt)
    --                                   FOR XML PATH('')), 1, 1, '')) AS returnval
    --INTO   #generic_dates_stuff2
    --FROM   #generic_dates_stuff AS t2

    --SELECT DISTINCT
    --       pay_sheet_id,
    --       DENSE_RANK()
    --         OVER(
    --           ORDER BY dy) AS rk,
    --       CONCAT(STUFF((SELECT CONCAT(',', t1.returnval)
    --                     FROM   #generic_dates_stuff2 t1
    --                     WHERE  t1.pay_sheet_id = t2.pay_sheet_id
    --                            AND t1.dy = t2.dy
    --                     ORDER  BY
    --                      rk
    --                     FOR XML PATH('')), 1, 1, ''), '/', dy) AS returnval
    --INTO   #generic_dates_stuff3
    --FROM   #generic_dates_stuff2 t2

    --SELECT DISTINCT
    --       t2.pay_sheet_id,
    --       STUFF((SELECT CONCAT(',', t1.returnval)
    --              FROM   #generic_dates_stuff3 t1
    --              WHERE  t1.pay_sheet_id = t2.pay_sheet_id
    --              ORDER  BY
    --               rk
    --              FOR XML PATH('')), 1, 1, '') AS returnval
    --INTO   #generic_dates_stuff4
    --FROM   #generic_dates_stuff3 t2

    SELECT iwr_keys.pay_sheet_id,
           SUM(IIF(pp.Payment_Type = 'C' AND pp.Check_Number IS NOT NULL, ISNULL(pp.Amount, 0), 0)) AS Check_amount,
           SUM(IIF(pp.Payment_Type = 'D', ISNULL(pp.Amount, 0), 0)) AS Dd_amount
    INTO #tmp_check_dd_amount
    FROM
    (SELECT DISTINCT pay_sheet_id FROM #tmp_iwr_keys) AS iwr_keys
        INNER JOIN CapsPay.Ps_Payment pp
            ON pp.Pay_Sheet_Id = iwr_keys.pay_sheet_id
               AND pp.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON pp.Timecard_Header_Void_Id = tcha.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
    WHERE (
              pp.Ps_Payment_Void_From_Id IS NULL
              OR
              (
                  pp.Payment_Status = 'V'
                  AND ISNULL(tcha.Adjustment_Type, '') != 'CREDIT_DEBIT'
              )
          )
    GROUP BY iwr_keys.pay_sheet_id;

    SELECT iwr_keys.pay_sheet_id,
           MIN(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tcg.work_start_date)) AS Min_work_date,
           MAX(IIF(tcha.Is_Negative_Adjustment = 1, NULL, tcg.work_end_date)) AS Max_work_date
    INTO #tmp_ps_work_dates
    FROM #tmp_iwr_keys iwr_keys
        INNER JOIN #tmp_gross_lines tcg
            ON tcg.pay_sheet_id = iwr_keys.pay_sheet_id
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tcg.timecard_header_id
               AND tcha.Is_Deleted = 0
    GROUP BY iwr_keys.pay_sheet_id;

    --  ---------------------------------
    --  pay sheet header data
    --  ---------------------------------
    INSERT #tmp_iwr_register
    SELECT DISTINCT
           #tmp_iwr_keys.pay_sheet_id AS Pay_sheet_id,
           Ofc.Process_Center_Name AS Process_center_name,
           ISNULL(Ofc.Addr_Line_1, '') AS Addr_line_1,
           ISNULL(Ofc.Addr_Line_2, '') AS Addr_line_2,
           ISNULL(Ofc.Addr_City, '') AS Addr_city,
           ISNULL(Ofc.Addr_State, '') AS Addr_state,
           ISNULL(Ofc.Addr_Zip, '') AS Addr_zip,
           ISNULL(Ofc.Addr_Country, '') AS Addr_country,
           ISNULL(Ofc.Phone, '') AS Phone,
           cl.Am_Customer_Num AS Am_customer_num,
           cl.Client_Id AS Client_id,
           conc_fields.Client_name AS Client_name,
           conc_fields.Client_type AS Client_type,
           conc_fields.proj_name AS Proj_name,
           conc_fields.Job_number AS Job_number,
           ig.Project_Id AS Project_id,
           ps.Project_Employee_Id AS project_employee_id,
           ps.Eor_Employee_Id AS Eor_employee_id,
           ps.Ssn AS Ssn,
           CONCAT('xxx-xx-', SUBSTRING(ps.Ssn, 6, 4)) AS Ssn_masked,
           CONCAT(
                     (ISNULL(CONCAT(ps.Last_Name, ', '), '')),
                     ISNULL(ps.First_Name, ''),
                     (ISNULL(CONCAT(' ', ps.Middle_Initial), ''))
                 ) AS Payee,
           COALESCE(
                       (CASE
                            WHEN eor_emp_addr_mail.Addr_Line_1 IS NULL THEN
                                NULL
                            ELSE
                                CONCAT(
                                          eor_emp_addr_mail.Addr_Line_1,
                                          (CASE
                                               WHEN (ISNULL(eor_emp_addr_mail.Addr_Line_2, '') = '') THEN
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
                        END
                       ),
                       (CASE
                            WHEN eor_emp_addr.Addr_Line_1 IS NULL THEN
                                NULL
                            ELSE
                                CONCAT(
                                          eor_emp_addr.Addr_Line_1,
                                          (CASE
                                               WHEN (ISNULL(eor_emp_addr.Addr_Line_2, '') = '') THEN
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
                        END
                       )
                   ) AS Emp_address,
           agent.Agent_Name AS Agent_name,
           CASE
               WHEN agent.Addr_Line_1 IS NULL THEN
                   NULL
               ELSE
                   CONCAT(
                             agent.Addr_Line_1,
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
           END AS Agent_address,
           loan_out.Corp_Name AS Corp_name,
           loan_out.Fed_Id AS Fed_id,
           COALESCE(
                       (CASE
                            WHEN eor_emp_addr_mail.Addr_Line_1 IS NULL THEN
                                NULL
                            ELSE
                                CONCAT(
                                          eor_emp_addr_mail.Addr_Line_1,
                                          (CASE
                                               WHEN (ISNULL(eor_emp_addr_mail.Addr_Line_2, '') = '') THEN
                                                   ', '
                                               ELSE
                                                   CONCAT(' ', eor_emp_addr_mail.Addr_Line_2, ', ')
                                           END
                                          ),
                                          ISNULL(eor_emp_addr_mail.City, ''),
                                          ', ',
                                          ISNULL(eor_emp_addr_mail.[State], ''),
                                          ' ',
                                          ISNULL(eor_emp_addr_mail.Zip, ''),
                                          ' ',
                                          ISNULL(eor_emp_addr_mail.Country, '')
                                      )
                        END
                       ),
                       (CASE
                            WHEN loan_out.Addr_Line_1 IS NULL THEN
                                NULL
                            ELSE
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
                                          ISNULL(loan_out.[State], ''),
                                          ' ',
                                          ISNULL(loan_out.Zip, ''),
                                          ' ',
                                          ISNULL(loan_out.Country, '')
                                      )
                        END
                       )
                   ) AS Corp_address,
           CASE
               WHEN UPPER(emp_type.[Description]) = 'CORPORATION' THEN
                   1
               ELSE
                   0
           END AS Is_corp,
           emp_type.[Description] AS Employee_type,
           eor_emp_addr.[State] AS Res_state,
           --W4lu.[description] AS Filing_status,
           CASE
               WHEN w4_fed.Is_Fwt_Exempt = 1
                    AND w4_fed.Exempt_Expiry >= ps.Pay_Date THEN
                   'Exempt'
               ELSE
                   w4lu.[Description]
           END AS Filing_status,
           w4_fed.Num_Allowances AS Num_allowances,
           CONCAT(
                     '<SPAN STYLE="white-space: pre">',
                     REPLACE(SUBSTRING(ISNULL('Res State:', '') + REPLICATE('^', 15), 1, 15), '^', '&nbsp;'),
                     '<b>',
                     REPLACE(SUBSTRING(ISNULL(conc_fields.emp_addr_state, '') + REPLICATE('^', 20), 1, 20), '^', '&nbsp;'),
                     '</b>',
                     conc_fields.W4_parms,
                     '</SPAN>'
                 ) AS Res_statetaxfiling,
           CASE
               WHEN w4_non_res.state IS NULL THEN
                   NULL
               ELSE
                   CONCAT('<SPAN STYLE="white-space: pre">', conc_fields.res_state_W4_parms, '</SPAN>')
           END AS Other_statetaxfiling,
           ig.Pay_Date Pay_date,
           ps.Pay_Date AS check_date,
           ig.Invoice_Group_Id AS Invoice_group_id,
           NULL AS Client_Prod_Job_Num_Id,
           CASE
               WHEN
               (
                   @P_Aggregate_By = 'CPJN'
                   OR ISNULL(@P_Client_Prod_Job_Num_Id, '') != ''
               ) THEN
                   ISNULL(cliProd.Prod_Job_Num, '')
               ELSE
                   ''
           END AS Prod_job_num,
           CASE
               WHEN
               (
                   @P_Aggregate_By = 'CPJN'
                   OR ISNULL(@P_Client_Prod_Job_Num_Id, '') != ''
               ) THEN
                   ISNULL(cliProd.[Description], '')
               ELSE
                   ''
           END AS Prod_job_desc,
           conc_fields.Invoices AS Invoices,
           conc_fields.[Batches] AS [Batches],
           conc_fields.Occ_description,
           ps.Pay_Frequency AS Pay_frequency,
           conc_fields.Unionlocal,
           conc_fields.Work_states,
           ps_work_dates.Min_work_date AS Min_work_date,
           ps_work_dates.Max_work_date AS Max_work_date,
           --work_days.returnval AS Work_days,
           NULL AS Ps_payment_id,
           NULL AS Payment_type,
           NULL AS Check_number,
           NULL AS Check_status,
           cd_amount.Check_amount AS Check_amount,
           cd_amount.Dd_amount AS Dd_amount,
           CASE
               WHEN ISNULL(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                   CAST(ig.Invoice_Group_Id AS CHAR)
               WHEN @P_Aggregate_By = 'CPJN' THEN
                   REPLACE(cliProd.Description, '&amp;', '&')
               --ISNULL(concat(Cliprod.prod_job_num, ' : ', Cliprod.description), '')
               WHEN @P_Aggregate_By = 'Project' THEN
                   REPLACE(CONVERT(VARCHAR(30), proj.Project_Id), '&amp;', '&')
               WHEN @P_Aggregate_By = 'Employee' THEN
                   ps.Ssn
               ELSE
                   CONVERT(VARCHAR(30), inv.Invoice_Num)
           END AS Aggregate_by,
           @P_Aggregate_By AS Aggregate_by_header,
           CASE
               WHEN ISNULL(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                   CAST(ig.Invoice_Group_Id AS CHAR)
               WHEN @P_Aggregate_By = 'Project' THEN
                   REPLACE(proj.Proj_Name, '&amp;', '&')
               WHEN @P_Aggregate_By = 'CPJN' THEN
                   ISNULL(CONCAT(cliProd.Prod_Job_Num, ' : ', cliProd.[Description]), '')
               WHEN @P_Aggregate_By = 'Employee' THEN
                   CONCAT(
                             (ISNULL(CONCAT(ps.Last_Name, ', '), '')),
                             ISNULL(ps.First_Name, ''),
                             (ISNULL(CONCAT(' ', ps.Middle_Initial), '')),
                             ISNULL(ps.Ssn, CAST(ps.Eor_Employee_Id AS CHAR))
                         )
               ELSE
                   'a1'
           END AS Order_by_1,
           CASE
               WHEN ISNULL(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                   CONCAT(
                             (ISNULL(CONCAT(ps.Last_Name, ', '), '')),
                             ISNULL(ps.First_Name, ''),
                             (ISNULL(CONCAT(' ', ps.Middle_Initial), '')),
                             ISNULL(ps.Ssn, CAST(ps.Eor_Employee_Id AS CHAR))
                         )
               WHEN @P_Aggregate_By = 'CPJN' THEN
                   CAST(ig.Invoice_Group_Id AS VARCHAR)
               WHEN @P_Aggregate_By = 'Employee' THEN
                   CAST(ps.Pay_Sheet_Id AS VARCHAR)
               ELSE
                   'a1'
           END AS Order_by_2,
           eor.Corp_Name AS Eor_name,
           CASE
               WHEN eor.Logo_Path IS NULL
                    OR eor.Logo_Path = '' THEN
                   ''
               ELSE
                   eor.Logo_Path
           END AS Logo_path,
           @V_User_Name AS Username
    FROM #tmp_iwr_keys
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON #tmp_iwr_keys.pay_sheet_id = ps.Pay_Sheet_Id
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
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl
            ON ig.Client_Id = cl.Client_Id
               AND cl.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Billing_Contact clAddr
            ON cl.Client_Id = clAddr.Client_Id
               AND clAddr.Addr_Type = 'P'
               AND clAddr.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Office Ofc
            ON COALESCE(ig.Invoice_Office_Id, pb.Invoice_Office_Id) = Ofc.Office_Id
               AND Ofc.Is_Deleted = 0
        INNER JOIN #tmp_gross_lines tcg
            ON ps.Pay_Sheet_Id = tcg.pay_sheet_id
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tcg.timecard_header_id = tch.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Aa_Eor eor
            ON ig.Eor_Id = eor.Eor_Id
               AND eor.Is_Deleted = 0
        LEFT JOIN CapsPay.Aa_Employee_Type emp_type
            ON ps.Employee_Type_Id = emp_type.Employee_Type_Id
               AND emp_type.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan_out
            ON ps.Eor_Loan_Out_Corp_Id = loan_out.Eor_Loan_Out_Corp_Id
               AND loan_out.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Employee_W4_Fed w4_fed
            ON ps.Eor_Employee_W4_Fed_Id = w4_fed.Eor_Employee_W4_Fed_Id
        LEFT JOIN CapsPay.Su_Lookup w4lu
            ON w4lu.Lookup_Name = 'FED_FILING_STATUS'
               AND w4lu.Value = w4_fed.Filing_Status
        LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr
            ON ps.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
        LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr_mail
            ON ps.Eor_Employee_Address_Mail_Id = eor_emp_addr_mail.Eor_Employee_Address_Id
               AND eor_emp_addr_mail.Is_Mailing_Active = 1
        LEFT JOIN CapsPay.Ax_Union_Local unionLocal
            ON tcg.union_local_id = unionLocal.Union_Local_Id
               AND unionLocal.Is_Deleted = 0
        LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
            ON #tmp_iwr_keys.client_prod_job_num_id = cliProd.Client_Prod_Job_Num_Id
               AND cliProd.Is_Deleted = 0
        LEFT JOIN CapsPay.Ax_Agent agent
            ON ps.Agent_Id = agent.Agent_Id
               AND ps.Is_Pay_To_Agent = 1
               AND agent.Is_Deleted = 0
        LEFT JOIN #tmp_ig_employee_state_w4 w4_res
            ON eor_emp_addr.Eor_Employee_Id = w4_res.eor_employee_id
               AND eor_emp_addr.State = w4_res.state
        LEFT JOIN #tmp_ig_employee_state_w42 w4_non_res
            ON eor_emp_addr.Eor_Employee_Id = w4_non_res.eor_employee_id
               AND eor_emp_addr.State != w4_non_res.state
        LEFT JOIN #tmp_concated_fields conc_fields
            ON conc_fields.pay_sheet_id = ps.Pay_Sheet_Id
        LEFT JOIN #tmp_check_dd_amount cd_amount
            ON cd_amount.pay_sheet_id = #tmp_iwr_keys.pay_sheet_id
        LEFT JOIN #tmp_ps_work_dates ps_work_dates
            ON ps_work_dates.pay_sheet_id = #tmp_iwr_keys.pay_sheet_id;
    --LEFT JOIN  #generic_dates_stuff4 work_days ON --work_days.eor_employee_id = #tmp_Iwr_Keys.eor_employee_id
    ----AND 
    --work_days.pay_sheet_id = #tmp_Iwr_Keys.pay_sheet_id

    --  payments (much better perf. as a separate update)
    --  find first payment for each pay_sheet (incl reissue)
    INSERT #tmp_chk_seq
    SELECT #tmp_iwr_keys.pay_sheet_id,
           MIN(COALESCE(paymentReissue.Ps_Payment_Id, payment.Ps_Payment_Id)) AS Ps_payment_id
    FROM #tmp_iwr_keys
        INNER JOIN CapsPay.Ps_Payment payment
            ON #tmp_iwr_keys.pay_sheet_id = payment.Pay_Sheet_Id
               AND payment.Is_Deleted = 0
        LEFT JOIN CapsPay.Ps_Payment paymentReissue
            ON payment.Ps_Payment_Id = paymentReissue.Ps_Payment_Reissue_From_Id
               AND paymentReissue.Is_Deleted = 0
        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON payment.Timecard_Header_Void_Id = tcha.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
    WHERE (
              payment.Ps_Payment_Void_From_Id IS NULL
              OR
              (
                  payment.Payment_Status = 'V'
                  AND ISNULL(tcha.Adjustment_Type, '') != 'CREDIT_DEBIT'
              )
          )
    GROUP BY #tmp_iwr_keys.pay_sheet_id

    --UPDATE #tmp_iwr_register
    --SET    ps_payment_id = #tmp_Chk_Seq.ps_payment_id,
    --       payment_type = Payment.payment_type,
    --       check_number = ISNULL(CAST(Payment.check_number AS VARCHAR), 'N/A'),
    --       check_status = Payment.payment_status
    --FROM   #tmp_iwr_register reg
    --       INNER JOIN #tmp_chk_seq ON Reg.pay_sheet_id = #tmp_Chk_Seq.pay_sheet_id
    --       INNER JOIN Capspay.Ps_Payment payment ON #tmp_Chk_Seq.ps_payment_id = Payment.ps_payment_id
    --                                                AND Payment.is_deleted = 0
    ;
    WITH cte3
    AS (SELECT reg.ps_payment_id AS a,
               #tmp_chk_seq.ps_payment_id,
               reg.payment_type AS b,
               payment.Payment_Type,
               reg.check_number AS c,
               payment.Check_Number,
               reg.check_status AS d,
               payment.Payment_Status
        FROM #tmp_iwr_register reg
            INNER JOIN #tmp_chk_seq
                ON reg.pay_sheet_id = #tmp_chk_seq.pay_sheet_id
            INNER JOIN CapsPay.Ps_Payment payment
                ON #tmp_chk_seq.ps_payment_id = payment.Ps_Payment_Id
                   AND payment.Is_Deleted = 0)
    UPDATE cte3
    SET a = ps_payment_id,
        b = Payment_Type,
        c = ISNULL(CAST(Check_Number AS VARCHAR), 'N/A'),
        d = Payment_Status;

    UPDATE #tmp_iwr_register
    SET check_number = ps.Check_Number
    FROM #tmp_iwr_register tw
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = tw.pay_sheet_id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
    WHERE tcha.Adjustment_Type = 'REISSUE_CHECK_PRIOR';

    --  additional checks 
    SELECT #tmp_iwr_register.pay_sheet_id,
           aggregate_by,
           order_by_1,
           order_by_2,
           #tmp_iwr_register.ssn,
           #tmp_iwr_register.payee,
           #tmp_iwr_register.pay_date,
           #tmp_iwr_register.check_date,
           payment.Ps_Payment_Id,
           payment.Payment_Type,
           ISNULL(CONVERT(VARCHAR, payment.Check_Number), 'N/A') AS Check_number,
           payment.Payment_Status AS Check_status,
           payment.Amount AS Check_amount
    INTO #tmp_iwr_payments
    FROM #tmp_iwr_register
        INNER JOIN CapsPay.Ps_Payment paymentOne
            ON #tmp_iwr_register.ps_payment_id = paymentOne.Ps_Payment_Id
               AND paymentOne.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Payment payment
            ON paymentOne.Pay_Sheet_Id = payment.Pay_Sheet_Id
               AND payment.Is_Deleted = 0
    WHERE ISNULL(CONVERT(VARCHAR, payment.Check_Number), 'N/A') != #tmp_iwr_register.check_number
          AND payment.Ps_Payment_Void_From_Id IS NULL
          AND payment.Payment_Type = 'C';


    -- SELECT DISTINCT pay_sheet_id INTO #temp FROM #tmp_iwr_register

    --  SELECT pay_sheet_id,
    --       work_start_date AS min_work_date,
    --       work_end_date AS max_work_date,
    --       ROW_NUMBER()
    --         OVER(
    --           ORDER BY pay_sheet_id) AS rownum
    --INTO   #tmp_pay_sheet_emp_work_dates
    --FROM   #tmp_gross_lines

    -- SELECT pay_sheet_id, work_start_date, work_end_date FROM #tmp_gross_lines

    SELECT DISTINCT
           pay_sheet_id,
           work_start_date,
           DAY(work_start_date) AS dt,
           MONTH(work_start_date) AS dm,
           YEAR(work_start_date) AS dy
    INTO #generic_dates_stuff_11
    FROM #tmp_gross_lines
    WHERE work_start_date = work_end_date
    ORDER BY work_start_date;

    SELECT pay_sheet_id,
           work_start_date AS min_work_date,
           work_end_date AS max_work_date,
           ROW_NUMBER() OVER (ORDER BY pay_sheet_id) AS rownum
    INTO #tmp_pay_sheet_emp_work_dates
    FROM #tmp_gross_lines
    WHERE work_start_date <> work_end_date;

    --DECLARE @V_Pay_Sheets INT
    --   DECLARE @V_Min_Work_Date DATE
    --   DECLARE @V_Max_Work_Date DATE
    --   DECLARE @V_Date_Diff INT
    --   DECLARE @I INT=0
    --   DECLARE @J INT=0
    --   DECLARE @Sql NVARCHAR(MAX);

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
                   pay_sheet_id,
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
                ) AS work_days
    INTO #tmp_WorkDays
    FROM #generic_dates_stuff3 t2;

    --SELECT DISTINCT Pay_Sheet_Id,t.month,year
    --,CONCAT(month, '/', STUFF((SELECT  ', ' + CAST(day AS VARCHAR(max)) [text()]
    --         FROM #t 
    --         WHERE Pay_Sheet_Id = t.Pay_Sheet_Id
    --		 AND month=t.month
    --		 AND year=t.year
    --		ORDER BY Work_Start_Date
    --         FOR XML PATH(''), TYPE)
    --        .value('.','NVARCHAR(MAX)'),1,2,' ')) work_days
    --		INTO #t1		
    --		FROM #t t
    --		ORDER BY t.year,t.month


    --SELECT DISTINCT Pay_Sheet_Id,
    --STUFF((SELECT ', ',CONCAT(CAST(work_days AS VARCHAR(max)),'/',year) AS work_days FROM #t1 t
    --		WHERE t.Pay_Sheet_Id=t1.Pay_Sheet_Id
    --		ORDER BY Pay_Sheet_Id,year
    --         FOR XML PATH(''), TYPE)
    --        .value('.','NVARCHAR(MAX)'),1,2,' ') AS work_days
    --INTO #temp1 FROM #t1 t1

    --final resultset
    SELECT #tmp_iwr_register.pay_sheet_id AS idpay_sheet,
           #tmp_iwr_register.process_center_name,
           #tmp_iwr_register.addr_line_1,
           #tmp_iwr_register.addr_line_2,
           #tmp_iwr_register.addr_city,
           #tmp_iwr_register.addr_state,
           #tmp_iwr_register.addr_zip,
           #tmp_iwr_register.addr_country,
           #tmp_iwr_register.phone,
           #tmp_iwr_register.am_customer_num,
           #tmp_iwr_register.client_id AS idclient,
           #tmp_iwr_register.client_name,
           #tmp_iwr_register.client_type,
           #tmp_iwr_register.proj_name,
           #tmp_iwr_register.job_number,
           #tmp_iwr_register.project_id AS idproject,
           #tmp_iwr_register.project_employee_id AS idproject_employee,
           #tmp_iwr_register.eor_employee_id AS ideor_employee,
           #tmp_iwr_register.ssn,
           #tmp_iwr_register.ssn_masked,
           #tmp_iwr_register.payee,
           #tmp_iwr_register.emp_address,
           #tmp_iwr_register.agent_name,
           #tmp_iwr_register.agent_address,
           #tmp_iwr_register.corp_name,
           CASE
               WHEN #tmp_iwr_register.fed_id IS NULL THEN
                   ''
               ELSE
                   CONCAT('xxxxx', SUBSTRING(#tmp_iwr_register.fed_id, 6, 4))
           END AS fed_id,
           #tmp_iwr_register.corp_address,
           #tmp_iwr_register.is_corp,
           #tmp_iwr_register.employee_type,
           #tmp_iwr_register.res_state,
           #tmp_iwr_register.filing_status,
           #tmp_iwr_register.num_allowances,
           #tmp_iwr_register.res_statetaxfiling,
           #tmp_iwr_register.other_statetaxfiling,
           #tmp_iwr_register.pay_date,
           #tmp_iwr_register.check_date,
           #tmp_iwr_register.invoice_group_id AS idinvoice_group,
           #tmp_iwr_register.client_prod_job_num_id,
           #tmp_iwr_register.prod_job_num,
           #tmp_iwr_register.prod_job_desc,
           #tmp_iwr_register.invoices,
           #tmp_iwr_register.batches,
           #tmp_iwr_register.occ_description,
           #tmp_iwr_register.pay_frequency,
           #tmp_iwr_register.unionlocal,
           #tmp_iwr_register.work_states,
           #tmp_iwr_register.min_work_date,
           #tmp_iwr_register.max_work_date,
           t.work_days,
           #tmp_iwr_register.ps_payment_id AS idps_payment,
           #tmp_iwr_register.payment_type,
           #tmp_iwr_register.check_number,
           #tmp_iwr_register.check_status,
           #tmp_iwr_register.check_amount,
           #tmp_iwr_register.dd_amount,
           #tmp_iwr_register.aggregate_by,
           #tmp_iwr_register.aggregate_by_header,
           #tmp_iwr_register.order_by_1,
           #tmp_iwr_register.order_by_2,
           #tmp_iwr_register.eor_name,
           #tmp_iwr_register.logo_path,
           #tmp_iwr_register.username,
           #tmp_iwrc_tab.pay_type_code,
           #tmp_iwrc_tab.work_state,
           #tmp_iwrc_tab.pay_units,
           #tmp_iwrc_tab.pay_rate,
           #tmp_iwrc_tab.pay_gross,
           #tmp_iwrc_tab.pay_taxable_gross,
           #tmp_iwrc_tab.pay_nontaxable_gross,
           #tmp_iwrc_tab.pay_taxable_units,
           #tmp_iwrc_tab.pay_nontaxable_units,
           #tmp_iwrc_tab.ded_type_code,
           #tmp_iwrc_tab.ded_units,
           #tmp_iwrc_tab.ded_rate,
           ISNULL(#tmp_iwrc_tab.ded_gross, 0) AS ded_gross,
           ISNULL(
           (
               SELECT SUM(ded_gross)
               FROM #tmp_iwrc_tab
               WHERE ded_type_code = 'OFF-SETTING GARNISHMENT 1-TIME DEDUCTION'
                     AND pay_sheet_id = #tmp_iwr_register.pay_sheet_id
                     AND ded_gross < 0
           ),
           0
                 ) AS prev_garn_amnt
    FROM #tmp_iwr_register
        JOIN #tmp_WorkDays t
            ON t.pay_sheet_id = #tmp_iwr_register.pay_sheet_id
        LEFT JOIN #tmp_chk_seq
            ON #tmp_iwr_register.pay_sheet_id = #tmp_chk_seq.pay_sheet_id
               AND #tmp_iwr_register.ps_payment_id = #tmp_chk_seq.ps_payment_id
        LEFT JOIN #tmp_iwrc_tab
            ON #tmp_iwr_register.pay_sheet_id = #tmp_iwrc_tab.pay_sheet_id
    ORDER BY #tmp_iwr_register.order_by_1,
             #tmp_iwr_register.order_by_2,
             CASE
                 WHEN ISNULL(@P_Order_By, 'Check') = 'Check' THEN
                     #tmp_iwr_register.check_number
                 WHEN @P_Order_By = 'Employee Number' THEN
                     #tmp_iwr_register.ssn
                 ELSE
                     #tmp_iwr_register.payee
             END,
             #tmp_iwr_register.payee,
             #tmp_iwr_register.pay_date,
             #tmp_iwr_register.pay_sheet_id,
             #tmp_iwr_register.ps_payment_id,
             #tmp_iwrc_tab.rownum;

    ----------------------------------------------------------------------------------------------------
    -- Drop Temp tables
    IF OBJECT_ID('tempdb..#tmp_IWR_Keys') IS NOT NULL
        DROP TABLE #tmp_iwr_keys;

    IF OBJECT_ID('tempdb..#tmp_IWR_Tx') IS NOT NULL
        DROP TABLE #tmp_iwr_tx;

    IF OBJECT_ID('tempdb..#tmp_IWRC_Tab') IS NOT NULL
        DROP TABLE #tmp_iwrc_tab;

    IF OBJECT_ID('tempdb..#tmp_IWR_Register') IS NOT NULL
        DROP TABLE #tmp_iwr_register;

    IF OBJECT_ID('tempdb..#tmp_IWR_Payments') IS NOT NULL
        DROP TABLE #tmp_iwr_payments;

    IF OBJECT_ID('tempdb..#tmp_Chk_Seq') IS NOT NULL
        DROP TABLE #tmp_chk_seq;

    IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines;

    IF OBJECT_ID('tempdb..#tmp_check_dd_amount') IS NOT NULL
        DROP TABLE #tmp_check_dd_amount;

    IF OBJECT_ID('tempdb..#tmp_concated_fields') IS NOT NULL
        DROP TABLE #tmp_concated_fields;

    IF OBJECT_ID('tempdb..#tmp_ps_work_dates') IS NOT NULL
        DROP TABLE #tmp_ps_work_dates;

    IF OBJECT_ID('tempdb..#tmp_WorkDays') IS NOT NULL
        DROP TABLE #tmp_WorkDays;

    IF OBJECT_ID('tempdb..#generic_dates_stuff_11') IS NOT NULL
        DROP TABLE #generic_dates_stuff_11;

    IF OBJECT_ID('tempdb..#generic_dates_stuff_22') IS NOT NULL
        DROP TABLE #generic_dates_stuff_22;
----------------------------------------------------------------------------------------------------
END;

GO


