SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_register_summary] @P_Office                 TINYINT,
                                                @P_Client_Id              VARCHAR(Max),
                                                @P_Project_Id             VARCHAR(Max),
                                                @P_Client_Prod_Job_Num_Id VARCHAR(Max),
                                                @P_Invoice_Group_From     BIGINT,
                                                @P_Invoice_Group_To       BIGINT,
                                                @P_Invoice_From           BIGINT,
                                                @P_Invoice_To             BIGINT,
                                                @P_Batch_From             BIGINT,
                                                @P_Batch_To               BIGINT,
                                                @P_Ssn_From               VARCHAR(10),
                                                @P_Ssn_To                 VARCHAR(10),
                                                @P_Invoice_Date_From      DATE,
                                                @P_Invoice_Date_To        DATE,
                                                @P_Work_Date_From         DATE,
                                                @P_Work_Date_To           DATE,
                                                @P_Check_Date_From        DATE,
                                                @P_Check_Date_To          DATE,
                                                @P_Aggregate_By           VARCHAR(50),
                                                @P_Eor                    BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Sql NVARCHAR(Max);

      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpTable') IS NOT NULL
        DROP TABLE #tmptable

      IF OBJECT_ID('tempdb..#tmpTable2') IS NOT NULL
        DROP TABLE #tmptable2

      IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpresult

      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmp_keysPS') IS NOT NULL
        DROP TABLE #tmp_keysps

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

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

      CREATE TABLE #tmp_keys
        (
           pay_sheet_id           BIGINT,
           timecard_header_id     BIGINT,
           is_delete_zero_rows_ok SMALLINT
        )

      CREATE TABLE #tmp_keysps
        (
           pay_sheet_id           BIGINT,
           is_delete_zero_rows_ok SMALLINT
        )

      CREATE TABLE #tmpresult
        (
           idtable              BIGINT IDENTITY,
           idpay_sheet          BIGINT NOT NULL,
           rownum               BIGINT,
           pay_type_order       VARCHAR(10),
           pay_type_code        VARCHAR(150),
           pay_state            VARCHAR(20),
           pay_units            DECIMAL(10, 4),
           pay_rate             DECIMAL(20, 6),
           pay_gross            DECIMAL(10, 2),
           pay_taxable_gross    DECIMAL(10, 2),
           pay_nontaxable_gross DECIMAL(10, 2),
           pay_taxable_units    DECIMAL(10, 2),
           pay_nontaxable_units DECIMAL(10, 2),
           ded_type_code        VARCHAR(150),
           ded_pay_state        VARCHAR(20),
           ded_units            DECIMAL(10, 4),
           ded_rate             DECIMAL(10, 4),
           ded_gross            DECIMAL(10, 2),
           PRIMARY KEY(idtable)
        )

      CREATE TABLE #tmptable
        (
           idtable              BIGINT IDENTITY,
           pay_sheet_id         BIGINT,
           tx_type              VARCHAR(10),
           rownum               BIGINT NULL,
           pay_type_code        VARCHAR(150),
           pay_state            VARCHAR(20),
           pay_units            DECIMAL(10, 4),
           pay_rate             DECIMAL(20, 6),
           sort_order           BIGINT,
           pay_gross            DECIMAL(10, 2),
           pay_taxable_gross    DECIMAL(10, 2),
           pay_nontaxable_gross DECIMAL(10, 2),
           pay_taxable_units    DECIMAL(10, 2),
           pay_nontaxable_units DECIMAL(10, 2),
           PRIMARY KEY(idtable)
        )

      CREATE TABLE #tmp_gross_lines
        (
           timecard_header_id     BIGINT,
           eor_employee_id        INT,
           client_prod_job_num_id INT,
           work_start_date        DATE,
           work_state             VARCHAR(20),
           pay_units              DECIMAL(9, 2),
           pay_amount             DECIMAL(20, 6),
           pay_type_id            INT,
           is_taxable             BIT,
           pay_sheet_id           INT,
           is_delete_zero_rows_ok BIT
        )

      IF (@P_Work_Date_From IS NOT NULL
           OR @P_Client_Prod_Job_Num_Id IS NOT NULL)
        BEGIN
            --Gross
            INSERT INTO #tmp_gross_lines
            SELECT *
            FROM   (SELECT          tch.timecard_header_id,
                                    tch.eor_employee_id,
                                    COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                                    isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                                    tcg.work_state,
                                    tcg.g_hours AS pay_units,
                                    tcg.g_gross AS pay_amount,
                                    tcg.pay_type_id,
                                    tcg.is_taxable,
                                    tch.pay_sheet_id,
                                    iif((tcha.is_void_check) = 1
                                        AND isnull(tcha.adjustment_type, '') != 'CREDIT_DEBIT', 0, 1) AS is_delete_zero_rows_ok
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                   AND tcd.is_deleted = 0
                    INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                     AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                     AND tcg.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id)
                                                                           AND cpjn.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                   AND emp.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                            AND emp_m.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND (@P_Work_Date_From IS NULL
                                          OR isnull(tcg.work_start_date, tcd.g_date) BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                                    AND (@P_Client_Prod_Job_Num_Id IS NULL
                                          OR (cpjn.client_prod_job_num_id IN (SELECT *
                                                                              FROM   #tmp_client_prod_job_num_id)))
                                    AND (@P_Ssn_From IS NULL
                                          OR (emp_m.ssn >= @P_Ssn_From
                                              AND emp_m.ssn <= @P_Ssn_To))
                    UNION ALL
                    --Hour card expenses with no timecard day
                    SELECT          tch.timecard_header_id,
                                    tch.eor_employee_id,
                                    COALESCE(tcg.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                                    tcg.work_start_date AS Work_Start_Date,
                                    tcg.work_state,
                                    tcg.g_hours AS pay_units,
                                    tcg.g_gross AS pay_amount,
                                    tcg.pay_type_id,
                                    tcg.is_taxable,
                                    tch.pay_sheet_id,
                                    iif((tcha.is_void_check) = 1
                                        AND isnull(tcha.adjustment_type, '') != 'CREDIT_DEBIT', 0, 1) AS is_delete_zero_rows_ok
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                     AND tcg.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(tcg.client_prod_job_num_id, tch.client_prod_job_num_id)
                                                                           AND cpjn.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                   AND emp.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                            AND emp_m.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND tcg.timecard_day_id IS NULL
                                    AND (@P_Work_Date_From IS NULL
                                          OR tcg.work_start_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                                    AND (@P_Client_Prod_Job_Num_Id IS NULL
                                          OR (cpjn.prod_job_num >= @P_Client_Prod_Job_Num_Id
                                              AND cpjn.client_prod_job_num_id IN (SELECT *
                                                                                  FROM   #tmp_client_prod_job_num_id)))
                                    AND (@P_Ssn_From IS NULL
                                          OR (emp_m.ssn >= @P_Ssn_From
                                              AND emp_m.ssn <= @P_Ssn_To))
                    --Expenses
                    UNION ALL
                    SELECT          tch.timecard_header_id,
                                    tch.eor_employee_id,
                                    COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                                    tce.expense_date AS Work_Start_Date,
                                    loc.loc_state AS work_state,
                                    tce.expense_quantity AS pay_units,
                                    tce.expense_amount AS pay_amount,
                                    tce.pay_type_id,
                                    tce.is_taxable,
                                    tch.pay_sheet_id,
                                    iif((tcha.is_void_check) = 1
                                        AND isnull(tcha.adjustment_type, '') != 'CREDIT_DEBIT', 0, 1) AS is_delete_zero_rows_ok
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                              AND tce.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id)
                                                                           AND cpjn.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                   AND emp.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                            AND emp_m.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                            AND proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                               AND loc.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND isnull(tch.timecard_type_id, 0) != 5
                                    AND (@P_Work_Date_From IS NULL
                                          OR tce.expense_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                                    AND (@P_Client_Prod_Job_Num_Id IS NULL
                                          OR (cpjn.prod_job_num >= @P_Client_Prod_Job_Num_Id
                                              AND cpjn.client_prod_job_num_id IN (SELECT *
                                                                                  FROM   #tmp_client_prod_job_num_id)))
                                    AND (@P_Ssn_From IS NULL
                                          OR (emp_m.ssn >= @P_Ssn_From
                                              AND emp_m.ssn <= @P_Ssn_To))
                    --Other Pay
                    UNION ALL
                    SELECT          tch.timecard_header_id,
                                    tch.eor_employee_id,
                                    tch.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                                    tco.other_pay_date AS Work_Start_Date,
                                    loc.loc_state AS work_state,
                                    tco.other_pay_quantity AS pay_units,
                                    tco.other_pay_total_gross AS pay_amount,
                                    tco.pay_type_id,
                                    is_taxable AS is_taxable,
                                    tch.pay_sheet_id,
                                    iif((tcha.is_void_check) = 1
                                        AND isnull(tcha.adjustment_type, '') != 'CREDIT_DEBIT', 0, 1) AS is_delete_zero_rows_ok
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                                AND tco.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tch.client_prod_job_num_id
                                                                           AND cpjn.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                   AND emp.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                            AND emp_m.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                            AND proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                               AND loc.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND isnull(tch.timecard_type_id, 0) != 5
                                    AND (@P_Work_Date_From IS NULL
                                          OR tco.other_pay_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
                                    AND (@P_Client_Prod_Job_Num_Id IS NULL
                                          OR (cpjn.prod_job_num >= @P_Client_Prod_Job_Num_Id
                                              AND cpjn.client_prod_job_num_id IN (SELECT *
                                                                                  FROM   #tmp_client_prod_job_num_id)))
                                    AND (@P_Ssn_From IS NULL
                                          OR (emp_m.ssn >= @P_Ssn_From
                                              AND emp_m.ssn <= @P_Ssn_To))) AS a
        END

      INSERT #tmp_keys
      SELECT          DISTINCT
                      tch.pay_sheet_id,
                      tch.timecard_header_id,
                      iif((tcha.is_void_check) = 1
                          AND isnull(tcha.adjustment_type, '') != 'CREDIT_DEBIT', 0, 1) AS is_delete_zero_rows_ok
      FROM            Capspay.Pr_Invoice_Group ig
      INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                AND inv.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                             AND pb.is_deleted = 0
      INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                 AND proj.is_deleted = 0
      INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                              AND cl.is_deleted = 0
      INNER JOIN      Capspay.Ax_Office ofc ON pb.office_id = ofc.office_id
                                               AND ofc.is_deleted = 0
      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                        AND tch.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                    AND tcha.is_deleted = 0
      WHERE           ig.eor_id = @P_Eor
                      AND (@P_Invoice_Group_From IS NULL
                            OR (ig.invoice_group_id >= @P_Invoice_Group_From
                                AND ig.invoice_group_id <= @P_Invoice_Group_To))
                      AND (@P_Invoice_From IS NULL
                            OR (inv.invoice_num >= @P_Invoice_From
                                AND inv.invoice_num <= @P_Invoice_To))
                      AND (@P_Batch_From IS NULL
                            OR (pb.batch_id >= @P_Batch_From
                                AND pb.batch_id <= @P_Batch_To))
                      AND (@P_Office IS NULL
                            OR (ofc.office_id = @P_Office))
                      AND (@P_Client_Id IS NULL
                            OR (Cl.client_id IN (SELECT *
                                                 FROM   #tmp_client_id)))
                      AND (@P_Project_Id IS NULL
                            OR (Proj.project_id IN (SELECT *
                                                    FROM   #tmp_project_id)))
                      AND (@P_Invoice_Date_From IS NULL
                            OR (ig.pay_date >= @P_Invoice_Date_From
                                AND ig.pay_date <= @P_Invoice_Date_To))
                      AND (@P_Check_Date_From IS NULL
                            OR (ig.pay_date >= @P_Check_Date_From
                                AND ig.pay_date <= @P_Check_Date_To))
                      AND (ig.is_sent_to_accounting = 1
                            OR ((@P_Invoice_Group_From IS NOT NULL
                                 AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                 OR (@P_Invoice_From IS NOT NULL
                                     AND @P_Invoice_From = @P_Invoice_To)
                                 OR (@P_Batch_From IS NOT NULL
                                     AND @P_Batch_From = @P_Batch_To)))
                      AND ig.is_deleted = 0
      UNION ALL
      SELECT DISTINCT
             pay_sheet_id,
             timecard_header_id,
             is_delete_zero_rows_ok
      FROM   #tmp_gross_lines

      IF NOT EXISTS (SELECT 1
                     FROM   #tmp_gross_lines)
        BEGIN
            --Gross
            INSERT INTO #tmp_gross_lines
            SELECT *
            FROM   (SELECT          tch.timecard_header_id,
                                    tch.eor_employee_id,
                                    COALESCE(tcg.client_prod_job_num_id, tcd.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                                    isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                                    tcg.work_state,
                                    tcg.g_hours AS pay_units,
                                    tcg.g_gross AS pay_amount,
                                    tcg.pay_type_id,
                                    tcg.is_taxable,
                                    tch.pay_sheet_id,
                                    iif((tcha.is_void_check) = 1
                                        AND isnull(tcha.adjustment_type, '') != 'CREDIT_DEBIT', 0, 1) AS is_delete_zero_rows_ok
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                   AND tcd.is_deleted = 0
                    INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                     AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                     AND tcg.is_deleted = 0
                    INNER JOIN      #tmp_keys tk ON tk.timecard_header_id = tch.timecard_header_id
                    LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                    UNION ALL
                    --Hour card expenses with no timecard day
                    SELECT          tch.timecard_header_id,
                                    tch.eor_employee_id,
                                    COALESCE(tcg.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                                    tcg.work_start_date AS Work_Start_Date,
                                    tcg.work_state,
                                    tcg.g_hours AS pay_units,
                                    tcg.g_gross AS pay_amount,
                                    tcg.pay_type_id,
                                    tcg.is_taxable,
                                    tch.pay_sheet_id,
                                    iif((tcha.is_void_check) = 1
                                        AND isnull(tcha.adjustment_type, '') != 'CREDIT_DEBIT', 0, 1) AS is_delete_zero_rows_ok
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                     AND tcg.is_deleted = 0
                    INNER JOIN      #tmp_keys tk ON tk.timecard_header_id = tch.timecard_header_id
                    LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND tcg.timecard_day_id IS NULL
                    --Expenses
                    UNION ALL
                    SELECT          tch.timecard_header_id,
                                    tch.eor_employee_id,
                                    COALESCE(tce.client_prod_job_num_id, tch.client_prod_job_num_id) AS Client_Prod_Job_Num_Id,
                                    tce.expense_date AS Work_Start_Date,
                                    loc.loc_state AS work_state,
                                    tce.expense_quantity AS pay_units,
                                    tce.expense_amount AS pay_amount,
                                    tce.pay_type_id,
                                    tce.is_taxable,
                                    tch.pay_sheet_id,
                                    iif((tcha.is_void_check) = 1
                                        AND isnull(tcha.adjustment_type, '') != 'CREDIT_DEBIT', 0, 1) AS is_delete_zero_rows_ok
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                              AND tce.is_deleted = 0
                    INNER JOIN      #tmp_keys tk ON tk.timecard_header_id = tch.timecard_header_id
                    LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                            AND proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                               AND loc.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND isnull(tch.timecard_type_id, 0) != 5
                    --Other Pay
                    UNION ALL
                    SELECT          tch.timecard_header_id,
                                    tch.eor_employee_id,
                                    tch.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                                    tco.other_pay_date AS Work_Start_Date,
                                    loc.loc_state AS work_state,
                                    tco.other_pay_quantity AS pay_units,
                                    tco.other_pay_total_gross AS pay_amount,
                                    tco.pay_type_id,
                                    is_taxable AS is_taxable,
                                    tch.pay_sheet_id,
                                    iif((tcha.is_void_check) = 1
                                        AND isnull(tcha.adjustment_type, '') != 'CREDIT_DEBIT', 0, 1) AS is_delete_zero_rows_ok
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                                AND tco.is_deleted = 0
                    INNER JOIN      #tmp_keys tk ON tk.timecard_header_id = tch.timecard_header_id
                    LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                            AND proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                               AND loc.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND isnull(tch.timecard_type_id, 0) != 5) AS a
        END

      CREATE INDEX Ix_#tmp_gross_lines
        ON #tmp_gross_lines(timecard_header_id)
        Include(Work_state, Pay_units, Pay_amount, Is_taxable)

      INSERT #tmp_keysps
      SELECT DISTINCT
             pay_sheet_id,
             is_delete_zero_rows_ok
      FROM   #tmp_keys

      --  Look for records in each transaction type
      --  Gross - earnings
      INSERT INTO #tmptable
                  (pay_sheet_id,
                   tx_type,
                   pay_type_code,
                   pay_state,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT     0 AS pay_sheet_id,
                 'PAY' AS tx_type,
                 pt.description AS payment_type,
                 tcg.work_state AS pay_state,
                 SUM(isnull(tcg.pay_units, 0)) AS pay_units,
                 0 AS pay_rate,-- tcg.calc_rate AS pay_rate,
                 CASE
                   WHEN isnull(pt.sort_order, 0) = 0 THEN
                     9999
                   ELSE
                     pt.sort_order
                 END AS sort_order,
                 SUM(isnull(tcg.pay_amount, 0)) AS pay_gross,
                 SUM(CASE
                       WHEN isnull(tcg.is_taxable, 1) = 1 THEN
                         isnull(tcg.pay_amount, 0)
                       ELSE
                         0
                     END) AS pay_taxable_gross,
                 SUM(CASE
                       WHEN isnull(tcg.is_taxable, 1) = 0 THEN
                         isnull(tcg.pay_amount, 0)
                       ELSE
                         0
                     END) AS pay_nontaxable_gross,
                 SUM(CASE
                       WHEN isnull(tcg.is_taxable, 1) = 1 THEN
                         isnull(tcg.pay_units, 0)
                       ELSE
                         0
                     END) AS pay_taxable_units,
                 SUM(CASE
                       WHEN isnull(tcg.is_taxable, 1) = 0 THEN
                         isnull(tcg.pay_units, 0)
                       ELSE
                         0
                     END) AS pay_nontaxable_units
      FROM       #tmp_keys
      INNER JOIN #tmp_gross_lines tcg ON #tmp_Keys.timecard_header_id = tcg.timecard_header_id
      INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
      GROUP      BY
        pt.description,
        tcg.work_state,
        CASE
          WHEN isnull(pt.sort_order, 0) = 0 THEN
            9999
          ELSE
            pt.sort_order
        END,
        pt.description,
        tcg.work_state
      ORDER      BY
        sort_order,
        payment_type,
        pay_state

      --  Deductions - Tax
      INSERT INTO #tmptable
                  (pay_sheet_id,
                   tx_type,
                   pay_type_code,
                   pay_state,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT     0 AS pay_sheet_id,
                 'DED' AS tx_type,
                 tax_type.description + CASE WHEN is_supplemental_pay = 1 THEN ' (Sup)' ELSE '' END AS payment_type,
                 emp_tax.state AS pay_state,
                 0 AS pay_units,
                 0 AS pay_rate,
                 tax_type.sort_order,
                 SUM(isnull(emp_tax.amount, 0)) AS pay_gross,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS taxable_units,
                 0 AS nontaxable_units
      FROM       #tmp_keys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmp_Keys.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Eor_Tax emp_tax ON #tmp_Keys.timecard_header_id = emp_tax.timecard_header_id
                                               AND emp_tax.is_employee_tax = 1
                                               AND emp_tax.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON emp_tax.tax_type_id = tax_type.tax_type_id
                                                 AND tax_type.is_deleted = 0
      GROUP      BY
        tax_type.description + CASE WHEN is_supplemental_pay = 1 THEN ' (Sup)' ELSE '' END,
        emp_tax.state,
        emp_tax.state,
        tax_type.sort_order
      ORDER      BY
        sort_order,
        payment_type,
        pay_state

      --  Deductions - regular
      INSERT INTO #tmptable
                  (pay_sheet_id,
                   tx_type,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT     0 AS pay_sheet_id,
                 'DED' AS tx_type,
                 ded_type.description AS payment_type,
                 0 AS pay_units,
                 0 AS pay_rate,
                 ded.deduction_type_id AS sort_order,
                 --    ded_type.sort_order,
                 SUM(isnull(ded.amount, 0)) AS pay_gross,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS taxable_units,
                 0 AS nontaxable_units
      FROM       #tmp_keys
      INNER JOIN Capspay.Tc_Timecard_Deduction ded ON #tmp_Keys.timecard_header_id = ded.timecard_header_id
                                                      AND ded.is_deleted = 0
                                                      AND ded.is_not_taken = 0
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded.deduction_type_id = ded_type.deduction_type_id
                                                       AND ded_type.is_deleted = 0
      GROUP      BY
        ded_type.description,
        ded.deduction_type_id,
        ded_type.description,
        ded.deduction_type_id
      ORDER      BY
        payment_type,
        sort_order

      --  Deductions - garnishments
      INSERT INTO #tmptable
                  (pay_sheet_id,
                   tx_type,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT     DISTINCT
                 0 AS pay_sheet_id,
                 'DED' AS tx_type,
                 'Garnishments' AS payment_type,
                 0 AS pay_units,
                 0 AS pay_rate,
                 100000 AS sort_order,
                 --    eor_garn.sort_order,
                 SUM(isnull(garn.amount, 0)) AS pay_gross,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS taxable_units,
                 0 AS nontaxable_units
      FROM       #tmp_keysps tmpKeys
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tmpKeys.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN Capspay.Ps_Deduction garn ON sheet.pay_sheet_id = garn.pay_sheet_id
                                              AND garn.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Garnishment eo_garn ON garn.eor_employee_garnishment_id = eo_garn.eor_employee_garnishment_id
                                                                AND eo_garn.is_deleted = 0
      ORDER      BY
        sort_order,
        payment_type

      --  Deductions - garnishments - CREDITS
      INSERT INTO #tmptable
                  (pay_sheet_id,
                   tx_type,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT     DISTINCT
                 0 AS pay_sheet_id,
                 'DED' AS tx_type,
                 'Garnishments Credits' AS payment_type,
                 0 AS pay_units,
                 0 AS pay_rate,
                 100000 AS sort_order,
                 --    eor_garn.sort_order,
                 SUM(isnull(-garn.amount, 0)) AS pay_gross,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS taxable_units,
                 0 AS nontaxable_units
      FROM       #tmp_keysps tmpKeys
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tmpKeys.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN Capspay.Eo_Eor_Employee_Garnishment_Credit garn ON sheet.pay_sheet_id = garn.pay_sheet_id
                                                                    AND garn.is_deleted = 0
      ORDER      BY
        sort_order,
        payment_type

      --  
      --  Deductions - trust fund
      --
      INSERT INTO #tmptable
                  (pay_sheet_id,
                   tx_type,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT     DISTINCT
                 0 AS pay_sheet_id,
                 'DED' AS tx_type,
                 'Trust Fund' AS payment_type,
                 0 AS pay_units,
                 0 AS pay_rate,
                 100000 AS sort_order,
                 --    eor_garn.sort_order,
                 SUM(isnull(trust.amount, 0)) AS pay_gross,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS taxable_units,
                 0 AS nontaxable_units
      FROM       #tmp_keysps tmpKeys
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tmpKeys.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN Capspay.Ps_Deduction trust ON sheet.pay_sheet_id = trust.pay_sheet_id
                                               AND trust.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund eo_trust ON trust.eor_employee_minor_trust_fund_id = eo_trust.eor_employee_minor_trust_fund_id
                                                                      AND eo_trust.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Vendor vendor ON eo_trust.pr_vendor_id = vendor.pr_vendor_id
                                             AND vendor.is_deleted = 0
      ORDER      BY
        sort_order,
        payment_type

      DELETE T
      FROM   #tmptable t
             INNER JOIN #tmp_keysps k ON T.pay_sheet_id = k.pay_sheet_id
                                         AND k.is_delete_zero_rows_ok = 1
      WHERE  T.pay_gross = 0

      DELETE T
      FROM   #tmptable t
      WHERE  T.pay_gross IS NULL

      --
      --  now we can do the sequence number within timecard bit
      --
      UPDATE #tmptable
      SET    rownum = t2.rownumber
      FROM   #tmptable t1
             INNER JOIN (SELECT row_number()
                                  OVER(
                                    Partition BY pay_sheet_id, tx_type
                                    ORDER BY idtable) rowNumber,
                                pay_sheet_id,
                                tx_type,
                                idtable
                         FROM   #tmptable) t2 ON t1.pay_sheet_id = t2.pay_sheet_id
                                                 AND t1.tx_type = t2.tx_type
                                                 AND t1.idtable = t2.idtable

      SELECT *
      INTO   #tmptable2
      FROM   #tmptable

      --
      --  create cross-tab result set (Pay and Ded items side-by-side)
      --
      INSERT #tmpresult
             (idpay_sheet,
              rownum,
              pay_type_code,
              pay_state,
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
              ded_gross)
      SELECT    t1.pay_sheet_id,
                COALESCE(t1.rownum, t2.rownum) AS sequence,
                NULL AS pay_type_code,
                NULL AS pay_state,
                NULL AS pay_units,
                NULL AS pay_rate,
                NULL AS pay_gross,
                NULL AS pay_taxable_gross,
                NULL AS pay_nontaxable_gross,
                NULL AS pay_taxable_units,
                NULL AS pay_nontaxable_units,
                NULL AS ded_type_code,
                NULL AS ded_units,
                NULL AS ded_rate,
                NULL AS ded_gross
      FROM      #tmptable t1
      LEFT JOIN #tmptable2 t2 ON t1.pay_sheet_id = t2.pay_sheet_id
                                 AND t1.rownum = t2.rownum
      GROUP     BY
        t1.pay_sheet_id,
        COALESCE(t1.rownum, t2.rownum)

      UPDATE #tmpresult
      SET    pay_type_code = t1.pay_type_code,
             pay_state = t1.pay_state,
             pay_units = t1.pay_units,
             pay_rate = t1.pay_rate,
             pay_gross = t1.pay_gross,
             pay_taxable_gross = t1.pay_taxable_gross,
             pay_nontaxable_gross = t1.pay_nontaxable_gross,
             pay_taxable_units = t1.pay_taxable_units,
             pay_nontaxable_units = t1.pay_nontaxable_units
      FROM   #tmpresult tr,
             #tmptable t1
      WHERE  tr.idpay_sheet = t1.pay_sheet_id
             AND tr.rownum = t1.rownum
             AND t1.tx_type = 'PAY'

      UPDATE #tmpresult
      SET    ded_type_code = t1.pay_type_code,
             ded_pay_state = t1.pay_state,
             ded_units = t1.pay_units,
             ded_rate = t1.pay_rate,
             ded_gross = t1.pay_gross
      FROM   #tmpresult tr,
             #tmptable t1
      WHERE  tr.idpay_sheet = t1.pay_sheet_id
             AND tr.rownum = t1.rownum
             AND t1.tx_type = 'DED';

      --	--------------------------------------------
      --	final select
      --	--------------------------------------------    
      SELECT #tmpresult.*
      FROM   #tmpresult
      ORDER  BY
        idpay_sheet,
        rownum

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpTable') IS NOT NULL
        DROP TABLE #tmptable

      IF OBJECT_ID('tempdb..#tmpTable2') IS NOT NULL
        DROP TABLE #tmptable2

      IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpresult

      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmp_keysPS') IS NOT NULL
        DROP TABLE #tmp_keysps
  ----------------------------------------------------------------------------------------------------
  END

Go 
