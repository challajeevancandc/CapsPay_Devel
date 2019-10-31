CREATE PROCEDURE [CapsPay].[rp_vendor_deduction_audit] @P_Client_Id           VARCHAR(MAX),
                                                       @P_Project_Id          VARCHAR(MAX),
                                                       @P_Vendor_Code         VARCHAR(MAX),
                                                       @P_Invoice_Num_From    BIGINT,
                                                       @P_Invoice_Num_To      BIGINT,
                                                       @P_Batch_Id_From       BIGINT,
                                                       @P_Batch_Id_To         BIGINT,
                                                       @P_Deduction_Code_From VARCHAR(MAX),
                                                       @P_Deduction_Code_To   VARCHAR(MAX),
                                                       @P_Ssn_From            VARCHAR(10),
                                                       @P_Ssn_To              VARCHAR(10),
                                                       @P_Invoice_Date_From   DATE,
                                                       @P_Invoice_Date_To     DATE,
                                                       @P_Check_Date_From     DATE,
                                                       @P_Check_Date_To       DATE,
                                                       @P_Work_Date_From      DATE,
                                                       @P_Work_Date_To        DATE,
                                                       @P_Aggregate_BY        VARCHAR(10)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Sql NVARCHAR(MAX);
      DECLARE @V_Pay_Sheets INT
      DECLARE @V_Min_Work_Date DATE
      DECLARE @V_Max_Work_Date DATE
      DECLARE @V_Date_Diff INT
      DECLARE @I INT=0
      DECLARE @J INT=0

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_timecards') IS NOT NULL
        DROP TABLE #tmp_timecards

      IF OBJECT_ID('tempdb..#tmp_tc_gross') IS NOT NULL
        DROP TABLE #tmp_tc_gross

      IF OBJECT_ID('tempdb..#tmp_vendor_code') IS NOT NULL
        DROP TABLE #tmp_vendor_code

      IF OBJECT_ID('tempdb..#tmp_pay_sheet_emp_work_dates') IS NOT NULL
        DROP TABLE #tmp_pay_sheet_emp_work_dates

      IF OBJECT_ID('tempdb..#generic_gross_dates_stuff') IS NOT NULL
        DROP TABLE #generic_gross_dates_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3

      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results

      IF OBJECT_ID('tempdb..#deductions') IS NOT NULL
        DROP TABLE #deductions

      IF OBJECT_ID('tempdb..#dedkeys') IS NOT NULL
        DROP TABLE #dedkeys

      IF OBJECT_ID('tempdb..#tmp_deduction_code_id') IS NOT NULL
        DROP TABLE #tmp_deduction_code_id

      SET @P_Invoice_Date_To=isnull(@P_Invoice_Date_To, @P_Invoice_Date_From);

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

      CREATE TABLE #tmp_vendor_code
        (
           vendor_no VARCHAR(50)
        )

      SET @Sql='INSERT INTO #tmp_vendor_code Select '
               + REPLACE(@P_Vendor_Code, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_deduction_code_id
        (
           deduction_code_id INT
        )

      SET @Sql='INSERT INTO #tmp_deduction_code_id Select '
               + REPLACE(@P_Deduction_Code_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      SELECT    DISTINCT
                tch.timecard_header_id,
                ps.pay_sheet_id,
                isnull(tcha.is_negative_adjustment, 0) AS Is_Negative_Adjustment,
                pb.batch_id,
                pb.project_id,
                cl.client_id,
                inv.invoice_id,
                ven.pr_vendor_id,
                ded.deduction_type_id
      INTO      #tmp_timecards
      FROM      CapsPay.Tc_Timecard_Header tch
      JOIN      CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                 AND tcg.is_deleted = 0
      JOIN      CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                       AND pb.is_deleted = 0
      JOIN      CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                           AND proj.is_deleted = 0
      JOIN      CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                        AND cl.is_deleted = 0
      JOIN      CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                           AND ps.is_deleted = 0
      JOIN      CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                                 AND invg.is_deleted = 0
      JOIN      CapsPay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                          AND inv.is_deleted = 0
      JOIN      CapsPay.Tc_Timecard_Deduction ded ON ded.timecard_header_id = tch.timecard_header_id
                                                     AND ded.is_deleted = 0
      JOIN      CapsPay.Pr_Vendor ven ON ven.pr_vendor_id = ded.pr_vendor_id
                                         AND ven.is_deleted = 0
      JOIN      CapsPay.Pr_Deduction_Type dedtype ON dedtype.deduction_type_id = ded.deduction_type_id
                                                     AND dedtype.is_deleted = 0
      LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                              AND tcha.is_deleted = 0
      WHERE     tch.is_deleted = 0
                AND invg.is_sent_to_accounting = 1
                AND dedtype.is_agent_fee = 1
                --AND cl.eor_id = @P_Eor_Id
                AND (@P_Client_Id IS NULL
                      OR (Cl.client_id IN (SELECT *
                                           FROM   #tmp_client_id)))
                AND (@P_Project_Id IS NULL
                      OR (Proj.project_id IN (SELECT *
                                              FROM   #tmp_project_id)))
                AND (@P_Vendor_Code IS NULL
                      OR (ven.pr_vendor_id IN (SELECT *
                                               FROM   #tmp_vendor_code)))
                AND (@P_Deduction_Code_From IS NULL
                      OR dedtype.deduction_type_id IN (SELECT deduction_code_id
                                                       FROM   #tmp_deduction_code_id))
                AND (@P_Ssn_From IS NULL
                      OR ps.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To)
                AND (@P_Invoice_Date_From IS NULL
                      OR ps.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                AND (@P_Check_Date_From IS NULL
                      OR ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
                AND (@P_Batch_Id_From IS NULL
                      OR (Pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                AND (@P_Invoice_Num_From IS NULL
                      OR (inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
                AND (@P_Work_Date_From IS NULL
                      OR (tcg.work_start_date >= @P_Work_Date_From
                          AND tcg.work_start_date <= @P_Work_Date_To))

      SELECT tcg.timecard_header_id,
             tcg.work_start_date AS Work_Start_Date,
             tcg.work_end_date AS Work_End_Date,
             tcg.g_gross AS gross,
             sch_occ.description AS occupation,
             sch_occ.schedule_occupation_id,
             tch.pay_sheet_id,
             tch.is_negative_adjustment,
             tch.batch_id,
             tch.client_id,
             tch.project_id,
             tch.invoice_id,
             tch.deduction_type_id,
             tch.pr_vendor_id
      INTO   #tmp_tc_gross
      FROM   CapsPay.Tc_Timecard_Gross tcg
      JOIN   #tmp_timecards tch ON tcg.timecard_header_id = tch.timecard_header_id
      JOIN   CapsPay.Hg_Schedule_Occupation sch_occ ON sch_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                       AND sch_occ.is_deleted = 0
      WHERE  tcg.is_deleted = 0
             AND tcg.is_taxable = 1

      INSERT INTO #tmp_tc_gross
      SELECT tcg.timecard_header_id,
             tcg.expense_date AS Work_Start_Date,
             tcg.expense_date AS Work_End_Date,
             tcg.expense_amount AS gross,
             sch_occ.description AS occupation,
             sch_occ.schedule_occupation_id,
             tch.pay_sheet_id,
             tch.is_negative_adjustment,
             tch.batch_id,
             tch.client_id,
             tch.project_id,
             tch.invoice_id,
             tch.deduction_type_id,
             tch.pr_vendor_id
      FROM   CapsPay.Tc_Expense tcg
      JOIN   #tmp_timecards tch ON tcg.timecard_header_id = tch.timecard_header_id
      JOIN   CapsPay.Hg_Schedule_Occupation sch_occ ON sch_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                       AND sch_occ.is_deleted = 0
      WHERE  tcg.is_deleted = 0
             AND tcg.is_taxable = 1

      INSERT INTO #tmp_tc_gross
      SELECT tcg.timecard_header_id,
             tcg.other_pay_date AS Work_Start_Date,
             tcg.other_pay_date AS Work_End_Date,
             tcg.other_pay_total_gross AS gross,
             sch_occ.description AS occupation,
             sch_occ.schedule_occupation_id,
             tch.pay_sheet_id,
             tch.is_negative_adjustment,
             tch.batch_id,
             tch.client_id,
             tch.project_id,
             tch.invoice_id,
             tch.deduction_type_id,
             tch.pr_vendor_id
      FROM   CapsPay.Tc_Other_Pay tcg
      JOIN   #tmp_timecards tch ON tcg.timecard_header_id = tch.timecard_header_id
      JOIN   CapsPay.Hg_Schedule_Occupation sch_occ ON sch_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                       AND sch_occ.is_deleted = 0
      WHERE  tcg.is_deleted = 0
             AND tcg.is_taxable = 1

      SELECT tcg.pay_sheet_id,
             MAX(schedule_occupation_id) AS Schedule_Occupation_Id,
             work_start_date AS min_work_date,
             work_end_date AS max_work_date,
             is_negative_adjustment,
             row_number()
               OVER(
                 ORDER BY timecard_header_id) AS rownum,
             batch_id,
             client_id,
             project_id,
             invoice_id,
             deduction_type_id,
             pr_vendor_id
      INTO   #tmp_pay_sheet_emp_work_dates
      FROM   #tmp_tc_gross tcg
      GROUP  BY
        tcg.pay_sheet_id,
        timecard_header_id,
        work_start_date,
        work_end_date,
        is_negative_adjustment,
        batch_id,
        client_id,
        project_id,
        invoice_id,
        deduction_type_id,
        pr_vendor_id

      CREATE TABLE #generic_gross_dates_stuff
        (
           pay_sheet_id           BIGINT,
           schedule_occupation_id INT,
           is_negative_adjustment BIT,
           batch_id               BIGINT,
           client_id              BIGINT,
           project_id             BIGINT,
           invoice_id             BIGINT,
           deduction_type_id      BIGINT,
           pr_vendor_id           BIGINT,
           work_start_date        DATE,
           dt                     INT,
           dm                     INT,
           dy                     INT
        )

      SET @V_Pay_Sheets=(SELECT COUNT(*)
                         FROM   #tmp_pay_sheet_emp_work_dates)

      WHILE @J <= @V_Pay_Sheets
        BEGIN
            SELECT @V_Min_Work_Date = min_work_date,
                   @V_Max_Work_Date = max_work_date
            FROM   #tmp_pay_sheet_emp_work_dates
            WHERE  rownum = @J

            SET @V_Date_Diff= DATEDIFF(DAY, @V_Min_Work_Date, @V_Max_Work_Date)

            WHILE @I <= @V_Date_Diff
              BEGIN
                  INSERT INTO #generic_gross_dates_stuff
                  SELECT DISTINCT
                         pay_sheet_id,
                         schedule_occupation_id,
                         is_negative_adjustment,
                         batch_id,
                         client_id,
                         project_id,
                         invoice_id,
                         deduction_type_id,
                         pr_vendor_id,
                         DATEADD(DAY, @I, @V_Min_Work_Date),
                         DATENAME(DAY, DATEADD(DAY, @I, @V_Min_Work_Date)) AS dt,
                         MONTH(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dm,
                         YEAR(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dy
                  FROM   #tmp_pay_sheet_emp_work_dates
                  WHERE  rownum = @J

                  SET @I=@I + 1
              END

            SET @I=0
            SET @J=@J + 1
        END

      SELECT DISTINCT
             *
      INTO   #generic_dates_stuff
      FROM   #generic_gross_dates_stuff

      SELECT DISTINCT
             t2.pay_sheet_id,
             t2.schedule_occupation_id,
             is_negative_adjustment,
             batch_id,
             client_id,
             project_id,
             invoice_id,
             deduction_type_id,
             pr_vendor_id,
             dense_rank()
               OVER(
                 ORDER BY dy, dm) AS rk,
             dy,
             concat(' ', dm, '/', STUFF((SELECT concat(', ', dt)
                                         FROM   #generic_dates_stuff AS t1
                                         WHERE  t1.pay_sheet_id = t2.pay_sheet_id
                                                AND t1.schedule_occupation_id = t2.schedule_occupation_id
                                                AND t1.is_negative_adjustment = t2.is_negative_adjustment
                                                AND t1.batch_id = t2.batch_id
                                                AND t1.project_id = t2.project_id
                                                AND t1.client_id = t2.client_id
                                                AND t1.invoice_id = t2.invoice_id
                                                AND t1.pr_vendor_id = t2.pr_vendor_id
                                                AND t1.deduction_type_id = t2.deduction_type_id
                                                AND t1.dm = t2.dm
                                                AND t1.dy = t2.dy
                                         GROUP  BY
                                          dt
                                         ORDER  BY
                                          CONVERT(INT, dt)
                                         FOR XML PATH('')), 1, 1, '')) AS returnval
      INTO   #generic_dates_stuff2
      FROM   #generic_dates_stuff AS t2

      SELECT DISTINCT
             t2.pay_sheet_id,
             t2.schedule_occupation_id,
             is_negative_adjustment,
             t2.batch_id,
             client_id,
             project_id,
             invoice_id,
             deduction_type_id,
             pr_vendor_id,
             dense_rank()
               OVER(
                 ORDER BY dy) AS rk,
             concat(STUFF((SELECT concat(',', t1.returnval)
                           FROM   #generic_dates_stuff2 t1
                           WHERE  t1.pay_sheet_id = t2.pay_sheet_id
                                  AND t1.schedule_occupation_id = t2.schedule_occupation_id
                                  AND t1.is_negative_adjustment = t2.is_negative_adjustment
                                  AND t1.batch_id = t2.batch_id
                                  AND t1.project_id = t2.project_id
                                  AND t1.client_id = t2.client_id
                                  AND t1.invoice_id = t2.invoice_id
                                  AND t1.pr_vendor_id = t2.pr_vendor_id
                                  AND t1.deduction_type_id = t2.deduction_type_id
                                  AND t1.dy = t2.dy
                           ORDER  BY
                            rk
                           FOR XML PATH('')), 1, 1, ''), '/', dy) AS returnval
      INTO   #generic_dates_stuff3
      FROM   #generic_dates_stuff2 t2

      SELECT DISTINCT
             t2.pay_sheet_id,
             t2.schedule_occupation_id,
             is_negative_adjustment,
             t2.batch_id,
             client_id,
             project_id,
             invoice_id,
             deduction_type_id,
             pr_vendor_id,
             STUFF((SELECT concat(',', t1.returnval)
                    FROM   #generic_dates_stuff3 t1
                    WHERE  t1.pay_sheet_id = t2.pay_sheet_id
                           AND t1.schedule_occupation_id = t2.schedule_occupation_id
                           AND t1.is_negative_adjustment = t2.is_negative_adjustment
                           AND t1.batch_id = t2.batch_id
                           AND t1.project_id = t2.project_id
                           AND t1.client_id = t2.client_id
                           AND t1.invoice_id = t2.invoice_id
                           AND t1.pr_vendor_id = t2.pr_vendor_id
                           AND t1.deduction_type_id = t2.deduction_type_id
                    ORDER  BY
                     rk
                    FOR XML PATH('')), 1, 1, '') AS returnval
      INTO   #generic_dates_stuff4
      FROM   #generic_dates_stuff3 t2

      SELECT tch.pay_sheet_id,
             tcg.timecard_header_id,
             cl.client_name,
             proj.proj_name,
             ps.pay_date,
             ps.check_number,
             pb.batch_id,
             invc.invoice_num,
             em.ssn,
             CONVERT(VARCHAR(8000), wokdays.returnval) AS workDays,
             SUM(tcg.gross) AS gross,
             MAX(tcg.occupation) AS occupation,
             MAX(tcg.schedule_occupation_id) AS schedule_occupation_id,
             em.last_name,
             em.first_name,
             CONVERT(DECIMAL(18, 2), 0) AS ded_amount,
             dtype.deduction_type AS deduction_code,
             ven.vendor_name AS vendor_name,
             ven.am_vendor_no AS vendor_code,
             tcg.is_negative_adjustment
      INTO   #tmp_results
      FROM   #tmp_tc_gross tcg
      JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                               AND tch.is_deleted = 0
      JOIN   CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                            AND emp.is_deleted = 0
      JOIN   CapsPay.Eo_Eor_Employee_Master em ON em.eor_employee_master_id = emp.eor_employee_master_id
                                                  AND em.is_deleted = 0
      JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tcg.pay_sheet_id
                                        AND ps.is_deleted = 0
      JOIN   CapsPay.Pa_Batch pb ON pb.batch_id = tcg.batch_id
                                    AND pb.is_deleted = 0
      JOIN   CapsPay.Cl_Project proj ON proj.project_id = tcg.project_id
                                        AND proj.is_deleted = 0
      JOIN   CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                     AND cl.is_deleted = 0
      JOIN   CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                              AND invg.is_deleted = 0
      JOIN   CapsPay.Pr_Invoice invc ON invc.invoice_group_id = invg.invoice_group_id
                                        AND invc.is_deleted = 0
      JOIN   CapsPay.Pr_Deduction_Type dtype ON dtype.deduction_type_id = tcg.deduction_type_id
                                                AND dtype.is_deleted = 0
      JOIN   CapsPay.Pr_Vendor ven ON ven.pr_vendor_id = tcg.pr_vendor_id
                                      AND ven.is_deleted = 0
      JOIN   #generic_dates_stuff4 wokdays ON wokdays.pay_sheet_id = tch.pay_sheet_id
                                              AND wokdays.schedule_occupation_id = tcg.schedule_occupation_id
                                              AND wokdays.is_negative_adjustment = tcg.is_negative_adjustment
                                              AND wokdays.batch_id = tch.batch_id
                                              AND wokdays.invoice_id = pb.invoice_id
                                              AND wokdays.client_id = cl.client_id
                                              AND wokdays.project_id = pb.project_id
                                              AND wokdays.pr_vendor_id = tcg.pr_vendor_id
                                              AND wokdays.deduction_type_id = tcg.deduction_type_id
      GROUP  BY
        tch.pay_sheet_id,
        tcg.timecard_header_id,
        em.ssn,
        wokdays.returnval,
        em.last_name,
        em.first_name,
        cl.client_name,
        proj.proj_name,
        pb.batch_id,
        invc.invoice_num,
        ps.pay_date,
        ps.check_number,
        dtype.deduction_type,
        ven.am_vendor_no,
        ven.vendor_name,
        tcg.is_negative_adjustment

      --SELECT * FROM #tmp_results
      SELECT MAX(dedres.schedule_occupation_id) AS schedule_occupation_id,
             dedres.pay_sheet_id,
             tcded.timecard_deduction_id,
             dedres.timecard_header_id,
             dedres.batch_id,
             dedres.invoice_num,
             dedres.proj_name,
             dedres.client_name,
             dedres.vendor_name,
             dedres.vendor_code,
             dedres.deduction_code
      INTO   #dedkeys
      FROM   #tmp_results dedres
      JOIN   CapsPay.Tc_Timecard_Deduction tcded ON tcded.timecard_header_id = dedres.timecard_header_id
                                                    AND tcded.is_deleted = 0
      JOIN   CapsPay.Pr_Deduction_Type dedtype ON dedtype.deduction_type_id = tcded.deduction_type_id
                                                  AND dedtype.is_deleted = 0
      WHERE  dedtype.is_agent_fee = 1
      GROUP  BY
        dedres.pay_sheet_id,
        tcded.timecard_deduction_id,
        dedres.timecard_header_id,
        dedres.batch_id,
        dedres.invoice_num,
        dedres.proj_name,
        dedres.client_name,
        dedres.vendor_name,
        dedres.vendor_code,
        dedres.deduction_code

      SELECT res.pay_sheet_id,
             res.timecard_header_id,
             res.batch_id,
             res.invoice_num,
             res.proj_name,
             res.client_name,
             dedkeys.schedule_occupation_id AS Schedule_Occupation_Id,
             SUM(tcded.amount) AS Amount,
             dtype.deduction_type,
             ven.vendor_name,
             ven.am_vendor_no AS vendor_code
      INTO   #deductions
      FROM   #tmp_results res
      JOIN   #dedkeys dedkeys ON dedkeys.pay_sheet_id = res.pay_sheet_id
                                 AND dedkeys.schedule_occupation_id = res.schedule_occupation_id
                                 AND dedkeys.timecard_header_id = res.timecard_header_id
                                 AND dedkeys.batch_id = res.batch_id
                                 AND dedkeys.client_name = res.client_name
                                 AND dedkeys.proj_name = res.proj_name
                                 AND dedkeys.deduction_code = res.deduction_code
                                 AND dedkeys.vendor_code = res.vendor_code
                                 AND dedkeys.vendor_name = res.vendor_name
      JOIN   CapsPay.Tc_Timecard_Deduction tcded ON tcded.timecard_deduction_id = dedkeys.timecard_deduction_id
                                                    AND tcded.is_deleted = 0
      JOIN   CapsPay.Pr_Deduction_Type dtype ON dtype.deduction_type_id = tcded.deduction_type_id
                                                AND res.deduction_code = dtype.deduction_type
                                                AND dtype.is_deleted = 0
      JOIN   CapsPay.Pr_Vendor ven ON ven.pr_vendor_id = tcded.pr_vendor_id
                                      AND ven.is_deleted = 0
      GROUP  BY
        res.pay_sheet_id,
        res.timecard_header_id,
        dedkeys.schedule_occupation_id,
        dtype.deduction_type,
        ven.vendor_name,
        ven.am_vendor_no,
        ven.am_vendor_no,
        res.batch_id,
        res.invoice_num,
        res.proj_name,
        res.client_name

      --SELECT * FROM #deductions
      SELECT     res.*,
                 ded.amount AS ded_amount
      INTO       #tmp_gross_results
      FROM       (SELECT pay_sheet_id,
                         timecard_header_id,
                         client_name,
                         proj_name,
                         pay_date,
                         check_number,
                         batch_id,
                         invoice_num,
                         ssn,
                         workdays,
                         gross,
                         occupation,
                         schedule_occupation_id,
                         deduction_code,
                         vendor_name,
                         vendor_code,
                         last_name,
                         first_name,
                         is_negative_adjustment
                  FROM   #tmp_results) res
      INNER JOIN #deductions ded ON ded.pay_sheet_id = res.pay_sheet_id
                                    AND res.schedule_occupation_id = ded.schedule_occupation_id
                                    AND ded.timecard_header_id = res.timecard_header_id
                                    AND ded.batch_id = res.batch_id
                                    AND ded.client_name = res.client_name
                                    AND ded.invoice_num = res.invoice_num
                                    AND ded.proj_name = res.proj_name
                                    AND ded.deduction_type = res.deduction_code
                                    AND ded.vendor_name = res.vendor_name
                                    AND ded.vendor_code = res.vendor_code

      -- SELECT * FROM #tmp_gross_results
      SELECT ssn,
             last_name + ', ' + first_name AS employeeName,
             client_name,
             proj_name,
             pay_date AS checkDate,
             check_number,
             batch_id,
             invoice_num,
             occupation AS JobTitle,
             workdays AS work_dates,
             SUM(LEN(workdays) - LEN(REPLACE(workdays, ',', '')) + 1) AS days,
             SUM(gross) AS gross,
             isnull(SUM(ded_amount), 0.00) AS amount,
             pay_sheet_id,
             is_negative_adjustment,
             deduction_code AS deduction_type,
             vendor_name,
             vendor_code,
             CASE
               WHEN @P_Aggregate_By = 'Vendor' THEN
                 vendor_name
               WHEN @P_Aggregate_By = 'Client' THEN
                 client_name
               WHEN @P_Aggregate_By = 'Project' THEN
                 proj_name
               ELSE
                 deduction_code
             END AS Aggregate_by,
             @P_Aggregate_By AS Aggregate_by_header
      FROM   #tmp_gross_results
      GROUP  BY
        ssn,
        pay_sheet_id,
        client_name,
        proj_name,
        pay_date,
        check_number,
        batch_id,
        invoice_num,
        last_name + ', ' + first_name,
        occupation,
        workdays,
        vendor_name,
        vendor_code,
        deduction_code,
        is_negative_adjustment
      ORDER  BY
        aggregate_by,
        last_name + ', ' + first_name,
        pay_sheet_id

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_timecards') IS NOT NULL
        DROP TABLE #tmp_timecards

      IF OBJECT_ID('tempdb..#tmp_tc_gross') IS NOT NULL
        DROP TABLE #tmp_tc_gross

      IF OBJECT_ID('tempdb..#tmp_vendor_code') IS NOT NULL
        DROP TABLE #tmp_vendor_code

      IF OBJECT_ID('tempdb..#tmp_pay_sheet_emp_work_dates') IS NOT NULL
        DROP TABLE #tmp_pay_sheet_emp_work_dates

      IF OBJECT_ID('tempdb..#generic_gross_dates_stuff') IS NOT NULL
        DROP TABLE #generic_gross_dates_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3

      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results

      IF OBJECT_ID('tempdb..#deductions') IS NOT NULL
        DROP TABLE #deductions

      IF OBJECT_ID('tempdb..#dedkeys') IS NOT NULL
        DROP TABLE #dedkeys

      IF OBJECT_ID('tempdb..#tmp_deduction_code_id') IS NOT NULL
        DROP TABLE #tmp_deduction_code_id
  END 
