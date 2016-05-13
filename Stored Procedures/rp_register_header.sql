DROP PROCEDURE [CapsPay].[rp_register_header]

Go

CREATE PROCEDURE [CapsPay].[rp_register_header] @P_Office             VARCHAR(45),
                                                @P_Client_From        VARCHAR(50),
                                                @P_Client_To          VARCHAR(50),
                                                @P_Project_From       VARCHAR(45),
                                                @P_Project_To         VARCHAR(45),
                                                @P_Prod_Job_From      VARCHAR(50),
                                                @P_Prod_Job_To        VARCHAR(50),
                                                @P_Invoice_Group_From BIGINT,
                                                @P_Invoice_Group_To   BIGINT,
                                                @P_Invoice_From       BIGINT,
                                                @P_Invoice_To         BIGINT,
                                                @P_Batch_From         BIGINT,
                                                @P_Batch_To           BIGINT,
                                                @P_Ssn_From           VARCHAR(10),
                                                @P_Ssn_To             VARCHAR(10),
                                                @P_Invoice_Date_From  DATE,
                                                @P_Invoice_Date_To    DATE,
                                                @P_Work_Date_From     DATE,
                                                @P_Work_Date_To       DATE,
                                                @P_Check_Date_From    DATE,
                                                @P_Check_Date_To      DATE,
                                                @P_Aggregate_By       VARCHAR(50),
                                                @P_Eor                BIGINT,
                                                @P_User_Id            INT
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      CREATE TABLE #tmp_keys
        (
           pay_sheet_id BIGINT,
           PRIMARY KEY(pay_sheet_id)
        )

      CREATE TABLE #tmp_gross_lines
        (
           pay_sheet_id       INT,
           timecard_header_id BIGINT,
           union_local_id     INT,
           work_start_date    DATE,
           work_end_date      DATE
        )

      IF (@P_Work_Date_From IS NOT NULL)
        BEGIN
            INSERT INTO #tmp_gross_lines
            SELECT a.*
            FROM   (SELECT     tch.pay_sheet_id,
                               tch.timecard_header_id,
                               isnull(tcg.union_local_id, tch.union_local_id) AS union_local_id,
                               isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                               isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date
                    FROM       Capspay.Tc_Timecard_Header tch
                    INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                              AND tch.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                                AND tcg.timecard_header_id = tch.timecard_header_id
                                                                AND tcg.is_deleted = 0
                    WHERE      tch.is_deleted = 0
                               AND isnull(tcg.work_start_date, tcd.g_date) BETWEEN @P_Work_Date_From AND @P_Work_Date_To
                    UNION ALL
                    SELECT     tch.pay_sheet_id,
                               tch.timecard_header_id,
                               isnull(tcg.union_local_id, tch.union_local_id) AS union_local_id,
                               tcg.work_start_date AS Work_Start_Date,
                               tcg.work_end_date AS Work_End_Date
                    FROM       Capspay.Tc_Timecard_Header tch
                    INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                AND tcg.is_deleted = 0
                    WHERE      tch.is_deleted = 0
                               AND tcg.timecard_day_id IS NULL
                               AND tcg.work_start_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To
                    UNION ALL
                    SELECT     tch.pay_sheet_id,
                               tch.timecard_header_id,
                               tch.union_local_id,
                               tce.expense_date AS Work_Start_Date,
                               tce.expense_date AS Work_End_Date
                    FROM       Capspay.Tc_Timecard_Header tch
                    INNER JOIN Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                         AND tce.is_deleted = 0
                    WHERE      tch.is_deleted = 0
                               AND tce.expense_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To
                    UNION ALL
                    SELECT     tch.pay_sheet_id,
                               tch.timecard_header_id,
                               tch.union_local_id,
                               tco.other_pay_date AS Work_Start_Date,
                               tco.other_pay_date AS Work_End_Date
                    FROM       Capspay.Tc_Timecard_Header tch
                    INNER JOIN Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                           AND tco.is_deleted = 0
                    WHERE      tch.is_deleted = 0
                               AND tco.other_pay_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To) AS a
        END

      CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
        ON #tmp_gross_lines(timecard_header_id)
        Include(Work_start_date, Work_end_date, Union_local_id, Pay_sheet_id)

      CREATE INDEX Ix_#tmp_gross_lines_pay_sheet_id
        ON #tmp_gross_lines(pay_sheet_id)
        Include(Work_start_date, Work_end_date, Union_local_id, Timecard_header_id)

      CREATE INDEX Ix_#tmp_gross_lines_union_local_id
        ON #tmp_gross_lines(union_local_id)
        Include(Work_start_date, Work_end_date, Timecard_header_id, Pay_sheet_id)

      --  Grab the keys
      INSERT INTO #tmp_keys
                  (pay_sheet_id)
      (SELECT     DISTINCT
                  ps.pay_sheet_id
       FROM       Capspay.Pr_Invoice_Group ig
       INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                            AND inv.is_deleted = 0
       INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                         AND pb.is_deleted = 0
       INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                             AND ig.is_deleted = 0
       INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                             AND proj.is_deleted = 0
       INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                          AND cl.is_deleted = 0
       INNER JOIN Capspay.Ax_Office ofc ON pb.office_id = ofc.office_id
                                           AND ofc.is_deleted = 0
       INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                 AND emp.is_deleted = 0
       INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                          AND emp_m.is_deleted = 0
       WHERE      ig.eor_id = @P_Eor
                  AND (@P_Invoice_Group_From IS NULL
                        OR (ig.invoice_group_id >= @P_Invoice_Group_From
                            AND ig.invoice_group_id <= @P_Invoice_Group_To))
                  AND (@P_Invoice_From IS NULL
                        OR (inv.invoice_num >= @P_Invoice_From
                            AND inv.invoice_num <= @P_Invoice_To))
                  AND (@P_Batch_From IS NULL
                        OR (pb.batch_id >= @P_Batch_From
                            AND pb.batch_id <= @P_Batch_To))
                  AND (@P_Ssn_From IS NULL
                        OR (emp_m.ssn >= @P_Ssn_From
                            AND emp_m.ssn <= @P_Ssn_To))
                  AND (@P_Office IS NULL
                        OR (ofc.process_center_name = @P_Office))
                  AND (@P_Client_From IS NULL
                        OR (cl.am_customer_num >= @P_Client_From
                            AND cl.am_customer_num <= @P_Client_To))
                  AND (@P_Project_From IS NULL
                        OR (proj.proj_name >= @P_Project_From
                            AND proj.proj_name <= @P_Project_To))
                  AND (@P_Prod_Job_From IS NULL
                        OR (proj.job_number >= @P_Prod_Job_From
                            AND proj.job_number <= @P_Prod_Job_To))
                  AND (@P_Invoice_Date_From IS NULL
                        OR (ig.pay_date >= @P_Invoice_Date_From
                            AND ig.pay_date <= @P_Invoice_Date_To))
                  AND (@P_Check_Date_From IS NULL
                        OR (ps.pay_date >= @P_Check_Date_From
                            AND ps.pay_date <= @P_Check_Date_To))
                  AND ig.is_deleted = 0
       UNION ALL
       SELECT DISTINCT
              pay_sheet_id
       FROM   #tmp_gross_lines)

      IF NOT EXISTS(SELECT 1
                    FROM   #tmp_gross_lines)
        BEGIN
            INSERT INTO #tmp_gross_lines
            SELECT *
            FROM   (SELECT     tch.pay_sheet_id,
                               tch.timecard_header_id,
                               isnull(tcg.union_local_id, tch.union_local_id) AS union_local_id,
                               isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                               isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date
                    FROM       Capspay.Tc_Timecard_Header tch
                    INNER JOIN #tmp_keys tk ON tk.pay_sheet_id = tch.pay_sheet_id
                    INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                              AND tch.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                                AND tcg.timecard_header_id = tch.timecard_header_id
                                                                AND tcg.is_deleted = 0
                    WHERE      tch.is_deleted = 0
                    UNION ALL
                    SELECT     tch.pay_sheet_id,
                               tch.timecard_header_id,
                               isnull(tcg.union_local_id, tch.union_local_id) AS union_local_id,
                               tcg.work_start_date AS Work_Start_Date,
                               tcg.work_end_date AS Work_End_Date
                    FROM       Capspay.Tc_Timecard_Header tch
                    INNER JOIN #tmp_keys tk ON tk.pay_sheet_id = tch.pay_sheet_id
                    INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                AND tcg.is_deleted = 0
                    WHERE      tch.is_deleted = 0
                               AND tcg.timecard_day_id IS NULL
                    UNION ALL
                    SELECT     tch.pay_sheet_id,
                               tch.timecard_header_id,
                               tch.union_local_id,
                               tce.expense_date AS Work_Start_Date,
                               tce.expense_date AS Work_End_Date
                    FROM       Capspay.Tc_Timecard_Header tch
                    INNER JOIN #tmp_keys tk ON tk.pay_sheet_id = tch.pay_sheet_id
                    INNER JOIN Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                         AND tce.is_deleted = 0
                    WHERE      tch.is_deleted = 0
                    UNION ALL
                    SELECT     tch.pay_sheet_id,
                               tch.timecard_header_id,
                               tch.union_local_id,
                               tco.other_pay_date AS Work_Start_Date,
                               tco.other_pay_date AS Work_End_Date
                    FROM       Capspay.Tc_Timecard_Header tch
                    INNER JOIN #tmp_keys tk ON tk.pay_sheet_id = tch.pay_sheet_id
                    INNER JOIN Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                           AND tco.is_deleted = 0
                    WHERE      tch.is_deleted = 0) AS a
        END;

      WITH Ps_check_amount(pay_sheet_id, check_amount)
           AS (SELECT payment.pay_sheet_id,
                      SUM(isnull(payment.amount, 0))
               FROM   Capspay.Ps_Payment payment
               JOIN   #tmp_keys tk ON tk.pay_sheet_id = payment.pay_sheet_id
               WHERE  payment.pay_sheet_id = tk.Pay_sheet_id
                      AND payment.is_deleted = 0
               GROUP  BY
                payment.pay_sheet_id),
           Ps_dd_amount(pay_sheet_id, dd_amount)
           AS (SELECT payment.pay_sheet_id,
                      SUM(isnull(payment.amount, 0))
               FROM   Capspay.Ps_Payment payment
               JOIN   #tmp_keys tk ON tk.pay_sheet_id = payment.pay_sheet_id
               WHERE  payment.pay_sheet_id = tk.Pay_sheet_id
                      AND payment.payment_type = 'DD'
                      AND payment.is_deleted = 0
               GROUP  BY
                payment.pay_sheet_id),
           Ps_min_max_work_dates(pay_sheet_id, min_work_date, max_work_date)
           AS (SELECT tk.pay_sheet_id,
                      MIN(tcg.work_start_date) AS min_work_date,
                      MAX(tcg.work_end_date) AS max_work_date
               FROM   #tmp_gross_lines tcg
               JOIN   #tmp_keys tk ON tk.pay_sheet_id = tcg.pay_sheet_id
               GROUP  BY
                tk.pay_sheet_id)
      --  final resultset
      SELECT        DISTINCT  ps.pay_sheet_id,
                      ofc.process_center_name,
                      ofc.addr_line_1,
                      ofc.addr_line_2,
                      ofc.addr_city,
                      ofc.addr_state,
                      ofc.addr_zip,
                         CASE
                           WHEN (isnull(ofc.addr_country, 'US') = 'US') THEN
                             ''
                           ELSE
                             ofc.addr_country
                         END AS country,
                         ofc.phone,
                         cl.am_customer_num,
                         cl.client_id,
                         cl.client_name,
                         cl_type.client_type,
                         proj.proj_name,
                         proj.job_number,
                         proj_emp.project_id,
                         proj_emp.project_employee_id,
                         emp.eor_employee_id,
                         emp_m.ssn,
                         'xxx-xx-' + SUBSTRING(emp_m.ssn, 6, 4) AS SSN_masked,
                         concat((isnull(concat(emp_m.last_name, ', '), '')), isnull(emp_m.first_name, ''), (isnull(concat(' ', emp_m.middle_initial), ''))) AS EmployeeName,
                         concat(isnull(CONVERT(VARCHAR, eor_emp_addr.addr_line_1), ''), (CASE
                                                                                           WHEN (isnull(CONVERT(VARCHAR, eor_emp_addr.addr_line_2), '') = '') THEN
                                                                                             ', '
                                                                                           ELSE
                                                                                             ' ' + eor_emp_addr.addr_line_2 + ', '
                                                                                         END), isnull(eor_emp_addr.city, ''), ', ', isnull(eor_emp_addr.state, ''), ' ', isnull(eor_emp_addr.zip, ''), ' ',
                         (
                         CASE
                         WHEN (isnull(eor_emp_addr.country, 'US') = 'US') THEN
                           ''
                         ELSE
                           eor_emp_addr.country
                         END)
                         ) AS emp_address,
                         loan_out.corp_name,
                         loan_out.fed_id,
                         concat(isnull(CONVERT(VARCHAR, loan_out.addr_line_1), ''), (CASE
                                                                                       WHEN (isnull(loan_out.addr_line_2, '') = '') THEN
                                                                                         ', '
                                                                                       ELSE
                                                                                         concat(' ', loan_out.addr_line_2, ', ')
                                                                                     END), isnull(loan_out.city, ''), ', ', isnull(loan_out.state, ''), ' ', isnull(loan_out.zip, ''), ' ', (CASE
                                                                                                                                                                                               WHEN (
                         isnull(loan_out.country, 'US') = 'US') THEN
                                                                                                                                                                                                 ''
                                                                                                                                                                                               ELSE
                      loan_out.country
                      END)) AS
                      corp_address,
                      CASE
                        WHEN UPPER(emp_type.description) = 'CORPORATION' THEN
                          1
                        ELSE
                          0
                      END AS is_corp,
                      emp_type.description AS employee_type,
                      w4_fed.res_state,
                      w4lu.description AS filing_status,
                      w4_fed.num_allowances,
                      ps.pay_date,
                      ig.invoice_group_id,
                      NULL AS invoices,
                      NULL AS batches,
                      NULL AS occ_description,
                      tch.pay_freq,
                      NULL AS unionLocal,
                      NULL AS work_state,
                      work_dates.min_work_date AS min_work_date,
                      work_dates.max_work_date AS max_work_date,
                      Capspay.fn_days_worked(tcg.timecard_header_id) AS work_days,
                      isnull((SELECT NULL
                              FROM   Capspay.Ps_Payment payment
                              WHERE  payment.pay_sheet_id = ps.pay_sheet_id
                                     AND payment.is_deleted = 0), 0) AS check_number,
                      chk_amt.check_amount AS check_amount,
                      dd_amt.dd_amount AS direct_deposit_amount,
                      CASE
                        WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                          CAST(ig.invoice_group_id AS CHAR)
                        WHEN @P_Aggregate_By = 'Job' THEN
                          proj.job_number
                        WHEN @P_Aggregate_By = 'Employee' THEN
                          emp_m.ssn
                        ELSE
                          inv.invoice_num
                      END AS aggregate_by,
                      CASE
                        WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                          CAST(ig.invoice_group_id AS CHAR)
                        WHEN @P_Aggregate_By = 'Job' THEN
                          proj.job_number
                        WHEN @P_Aggregate_By = 'Employee' THEN
                          (isnull(CONVERT(VARCHAR, emp_m.last_name + ', '), '')) + isnull(CONVERT(VARCHAR, emp_m.first_name), '') + isnull(emp_m.ssn, CAST(emp.eor_employee_id AS CHAR))
                        ELSE
                          'a1'
                      END AS order_by_1,
                      CASE
                        WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                          (isnull(CONVERT(VARCHAR, emp_m.last_name + ', '), '')) + isnull(CONVERT(VARCHAR, emp_m.first_name), '') + isnull(emp_m.ssn, CAST(emp.eor_employee_id AS CHAR))
                        WHEN @P_Aggregate_By = 'Job' THEN
                          CAST(ig.invoice_group_id AS CHAR)
                        WHEN @P_Aggregate_By = 'Employee' THEN
                          CAST(ps.pay_sheet_id AS CHAR)
                        ELSE
                          'a1'
                      END AS order_by_2,
                      eor.logo_path,
                      isnull(CONVERT(VARCHAR, [user].first_name), '')
                      + ' '
                      + isnull(CONVERT(VARCHAR, [user].last_name), '') AS UserName
      FROM            #tmp_keys
      INNER JOIN      Capspay.Ps_Pay_Sheet ps ON #tmp_Keys.pay_sheet_id = ps.pay_sheet_id
                                                 AND ps.is_deleted = 0
      INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                     AND ig.is_deleted = 0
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
      INNER JOIN      #tmp_gross_lines tcg ON ps.pay_sheet_id = tcg.pay_sheet_id
      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
      INNER JOIN      Capspay.Em_Project_Employee proj_emp ON ps.project_employee_id = proj_emp.project_employee_id
                                                              AND proj_emp.is_deleted = 0
      INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                    AND cl_emp.is_deleted = 0
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                     AND emp.is_deleted = 0
      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
      INNER JOIN      Capspay.Aa_Eor eor ON emp.eor_id = eor.eor_id
                                            AND eor.is_deleted = 0
      LEFT JOIN       Capspay.Eo_Eor_Loan_Out_Corp loan_out ON emp.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                               AND loan_out.is_deleted = 0
      LEFT JOIN       Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                           AND emp_type.is_deleted = 0
      LEFT JOIN       Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON emp.eor_employee_id = w4_fed.eor_employee_id
                                                               AND w4_fed.is_deleted = 0
      LEFT JOIN       Capspay.Su_Lookup w4lu ON w4lu.lookup_name = 'FED_FILING_STATUS'
                                                AND w4lu.value = w4_fed.filing_status
      LEFT JOIN       Capspay.Eo_Eor_Employee_Address eor_emp_addr ON emp.eor_employee_id = eor_emp_addr.eor_employee_id
                                                                      AND eor_emp_addr.is_deleted = 0
      LEFT JOIN       Capspay.Ax_Union_Local un ON tcg.union_local_id = un.union_local_id
                                                   AND un.is_deleted = 0
      LEFT JOIN       Capspay.Sys_Security_User [user] ON [user].security_user_id = @P_User_Id
      LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                        AND cl_type.is_deleted = 0
      LEFT JOIN       Ps_check_amount chk_amt ON chk_amt.pay_sheet_id = #tmp_Keys.pay_sheet_id
      LEFT JOIN       Ps_dd_amount dd_amt ON dd_amt.pay_sheet_id = #tmp_Keys.pay_sheet_id
      LEFT JOIN       Ps_min_max_work_dates work_dates ON work_dates.pay_sheet_id = #tmp_Keys.pay_sheet_id


      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines
  END

Go 
