CREATE PROCEDURE [CapsPay].[rp_401k_invoice_audit] @P_Client_Id             VARCHAR(MAX),
                                                  @P_Project_Id            VARCHAR(MAX),
                                                  @P_Invoice_Group_Id_From BIGINT,
                                                  @P_Invoice_Group_Id_To   BIGINT,
                                                  @P_Invoice_Num_From      BIGINT,
                                                  @P_Invoice_Num_To        BIGINT,
                                                  @P_Batch_Id_From         BIGINT,
                                                  @P_Batch_Id_To           BIGINT,
                                                  @P_Invoice_Date_From     DATE,
                                                  @P_Invoice_Date_To       DATE,
                                                  @P_Eor_Id                INT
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

      SELECT DISTINCT
             tch.timecard_header_id,
             ps.eor_employee_id,
			 ISNULL(tcha.Is_Negative_Adjustment , 0) AS Is_Negative_Adjustment
      INTO   #tmp_timecards
      FROM   CapsPay.Tc_Timecard_Header tch
      JOIN   CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                    AND pb.is_deleted = 0
      JOIN   CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                        AND proj.is_deleted = 0
      JOIN   CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                     AND cl.is_deleted = 0
      JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                        AND ps.is_deleted = 0
      JOIN   CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                              AND invg.is_deleted = 0
      JOIN   CapsPay.Pr_Invoice inv ON inv.invoice_group_id = invg.invoice_group_id
                                       AND inv.is_deleted = 0
      JOIN   CapsPay.Tc_Timecard_Deduction ded ON ded.timecard_header_id = tch.timecard_header_id
                                                  AND ded.is_deleted = 0
      JOIN   CapsPay.Pr_Deduction_Type dedtype ON dedtype.deduction_type_id = ded.deduction_type_id
                                                  AND dedtype.is_deleted = 0
	  LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
      WHERE  dedtype.is_401k_deduction = 1
             AND cl.eor_id = @P_Eor_Id
             AND (@P_Client_Id IS NULL
                   OR (Cl.client_id IN (SELECT *
                                        FROM   #tmp_client_id)))
             AND (@P_Project_Id IS NULL
                   OR (Proj.project_id IN (SELECT *
                                           FROM   #tmp_project_id)))
             AND (@P_Invoice_Date_From IS NULL
                   OR ps.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
             AND (@P_Invoice_Date_From IS NULL
                   OR ps.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
             AND (@P_Batch_Id_From IS NULL
                   OR (Pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
             AND (@P_Invoice_Group_Id_From IS NULL
                   OR (invg.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
             AND (@P_Invoice_Num_From IS NULL
                   OR (inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
      UNION ALL
      SELECT    DISTINCT
                tch.timecard_header_id,
                tch.eor_employee_id,
				ISNULL(tcha.Is_Negative_Adjustment , 0) AS Is_Negative_Adjustment
      FROM      CapsPay.Tc_Timecard_Deduction timecard_ded
      JOIN      CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = timecard_ded.timecard_header_id
                                                  AND tch.is_deleted = 0
      JOIN      CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                       AND pb.is_deleted = 0
      JOIN      CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                           AND proj.is_deleted = 0
      JOIN      CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                        AND cl.is_deleted = 0
      LEFT JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                          AND inv.is_deleted = 0
      JOIN      CapsPay.Tc_Timecard_Deduction ded ON ded.timecard_header_id = tch.timecard_header_id
                                                     AND ded.is_deleted = 0
      JOIN      CapsPay.Pr_Deduction_Type dedtype ON dedtype.deduction_type_id = ded.deduction_type_id
                                                     AND dedtype.is_deleted = 0
	  LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
      WHERE     dedtype.is_401k_deduction = 1
                AND cl.eor_id = @P_Eor_Id
                AND inv.invoice_id IS NULL
                AND (@P_Client_Id IS NULL
                      OR (Cl.client_id IN (SELECT *
                                           FROM   #tmp_client_id)))
                AND (@P_Project_Id IS NULL
                      OR (Proj.project_id IN (SELECT *
                                              FROM   #tmp_project_id)))
                AND (@P_Batch_Id_From IS NULL
                      OR (Pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                AND (@P_Invoice_Group_Id_From IS NULL
                     AND @P_Invoice_Num_From IS NULL
                     AND @P_Invoice_Date_From IS NULL)

      SELECT tcg.timecard_header_id,
             tcg.work_start_date AS Work_Start_Date,
             tcg.work_end_date AS Work_End_Date,
             tcg.g_gross AS gross,
             sch_occ.description AS occupation,
             sch_occ.schedule_occupation_id,
             tch.eor_employee_id,
			 tch.Is_Negative_Adjustment
      INTO   #tmp_tc_gross
      FROM   CapsPay.vw_tc_timecard_gross tcg
      JOIN   #tmp_timecards tch ON tcg.timecard_header_id = tch.timecard_header_id
      JOIN   CapsPay.Hg_Schedule_Occupation sch_occ ON sch_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                       AND sch_occ.is_deleted = 0
      WHERE  tcg.is_deleted = 0 AND tcg.Is_Taxable=1

      INSERT INTO #tmp_tc_gross
      SELECT tcg.timecard_header_id,
             tcg.expense_date AS Work_Start_Date,
             tcg.expense_date AS Work_End_Date,
             tcg.expense_amount AS gross,
             sch_occ.description AS occupation,
             sch_occ.schedule_occupation_id,
             tch.eor_employee_id,
			 tch.Is_Negative_Adjustment
      FROM   CapsPay.vw_tc_expense tcg
      JOIN   #tmp_timecards tch ON tcg.timecard_header_id = tch.timecard_header_id
      JOIN   CapsPay.Hg_Schedule_Occupation sch_occ ON sch_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                       AND sch_occ.is_deleted = 0
      WHERE  tcg.is_deleted = 0 AND tcg.Is_Taxable=1

      INSERT INTO #tmp_tc_gross
      SELECT tcg.timecard_header_id,
             tcg.other_pay_date AS Work_Start_Date,
             tcg.other_pay_date AS Work_End_Date,
             tcg.other_pay_total_gross AS gross,
             sch_occ.description AS occupation,
             sch_occ.schedule_occupation_id,
             tch.eor_employee_id,
			 tch.Is_Negative_Adjustment
      FROM   CapsPay.vw_Tc_Other_Pay tcg
      JOIN   #tmp_timecards tch ON tcg.timecard_header_id = tch.timecard_header_id
      JOIN   CapsPay.Hg_Schedule_Occupation sch_occ ON sch_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                       AND sch_occ.is_deleted = 0
      WHERE  tcg.is_deleted = 0 AND tcg.Is_Taxable=1

      SELECT eor_employee_id,
             MAX(schedule_occupation_id) AS Schedule_Occupation_Id,
             work_start_date AS min_work_date,
             work_end_date AS max_work_date,
			 Is_Negative_Adjustment,
             row_number()
               OVER(
                 ORDER BY timecard_header_id) AS rownum
      INTO   #tmp_pay_sheet_emp_work_dates
      FROM   #tmp_tc_gross
      GROUP  BY
        eor_employee_id,
        timecard_header_id,
        work_start_date,
        work_end_date,
		Is_Negative_Adjustment

      CREATE TABLE #generic_gross_dates_stuff
        (
           eor_employee_id        INT,
           schedule_occupation_id INT,
		   Is_Negative_Adjustment BIT,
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
                         eor_employee_id,
                         schedule_occupation_id,
						 Is_Negative_Adjustment,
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
             t2.eor_employee_id,
             t2.schedule_occupation_id,
			 Is_Negative_Adjustment,
             dense_rank()
               OVER(
                 ORDER BY dy, dm) AS rk,
             dy,
             concat(' ', dm, '/', STUFF((SELECT concat(', ', dt)
                                         FROM   #generic_dates_stuff AS t1
                                         WHERE  t1.eor_employee_id = t2.eor_employee_id
                                                AND t1.schedule_occupation_id = t2.schedule_occupation_id AND t1.Is_Negative_Adjustment =  t2.Is_Negative_Adjustment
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
             t2.eor_employee_id,
             t2.schedule_occupation_id,
			 Is_Negative_Adjustment,
             dense_rank()
               OVER(
                 ORDER BY dy) AS rk,
             concat(STUFF((SELECT concat(',', t1.returnval)
                           FROM   #generic_dates_stuff2 t1
                           WHERE  t1.eor_employee_id = t2.eor_employee_id
                                  AND t1.schedule_occupation_id = t2.schedule_occupation_id
								  AND t1.Is_Negative_Adjustment = t2.Is_Negative_Adjustment
                                  AND t1.dy = t2.dy
                           ORDER  BY
                            rk
                           FOR XML PATH('')), 1, 1, ''), '/', dy) AS returnval
      INTO   #generic_dates_stuff3
      FROM   #generic_dates_stuff2 t2

      SELECT DISTINCT
             t2.eor_employee_id,
             t2.schedule_occupation_id,
			 Is_Negative_Adjustment,
             STUFF((SELECT concat(',', t1.returnval)
                    FROM   #generic_dates_stuff3 t1
                    WHERE  t1.eor_employee_id = t2.eor_employee_id
                           AND t1.schedule_occupation_id = t2.schedule_occupation_id AND t1.Is_Negative_Adjustment = t2.Is_Negative_Adjustment
                    ORDER  BY
                     rk
                    FOR XML PATH('')), 1, 1, '') AS returnval
      INTO   #generic_dates_stuff4
      FROM   #generic_dates_stuff3 t2

      SELECT tcg.eor_employee_id,
             tcg.timecard_header_id,
             em.ssn,
             CONVERT(VARCHAR(8000), wokdays.returnval) AS workDays,
             SUM(tcg.gross) AS gross,
             MAX(tcg.occupation) AS occupation,
             MAX(tcg.schedule_occupation_id) AS schedule_occupation_id,
             em.last_name,
             em.first_name,
             CONVERT(DECIMAL(18, 2), 0) AS ded_amount,
			 tcg.Is_Negative_Adjustment
      INTO   #tmp_results
      FROM   #tmp_tc_gross tcg
      JOIN   CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
                                            AND emp.is_deleted = 0
      JOIN   CapsPay.Eo_Eor_Employee_Master em ON em.eor_employee_master_id = emp.eor_employee_master_id
                                                  AND em.is_deleted = 0
      JOIN   #generic_dates_stuff4 wokdays ON wokdays.eor_employee_id = tcg.eor_employee_id
                                              AND wokdays.schedule_occupation_id = tcg.schedule_occupation_id AND wokdays.Is_Negative_Adjustment = tcg.Is_Negative_Adjustment
      GROUP  BY
        tcg.eor_employee_id,
        tcg.timecard_header_id,
        em.ssn,
        wokdays.returnval,
        em.last_name,
        em.first_name,
		tcg.Is_Negative_Adjustment



      SELECT MAX(dedres.schedule_occupation_id) AS schedule_occupation_id,
             dedres.eor_employee_id,
             tcded.timecard_deduction_id,
             dedres.timecard_header_id
      INTO   #dedkeys
      FROM   #tmp_results dedres
      JOIN   CapsPay.Tc_Timecard_Deduction tcded ON tcded.timecard_header_id = dedres.timecard_header_id
                                                    AND tcded.is_deleted = 0
      JOIN   CapsPay.Pr_Deduction_Type dedtype ON dedtype.deduction_type_id = tcded.deduction_type_id
                                                  AND dedtype.is_deleted = 0
      WHERE  dedtype.is_401k_deduction = 1
      GROUP  BY
        dedres.eor_employee_id,
        tcded.timecard_deduction_id,
        dedres.timecard_header_id

      SELECT res.eor_employee_id,
             res.timecard_header_id,
             dedkeys.schedule_occupation_id AS Schedule_Occupation_Id,
             SUM(tcded.amount) AS Amount
      INTO   #deductions
      FROM   #tmp_results res
      JOIN   #dedkeys dedkeys ON dedkeys.eor_employee_id = res.eor_employee_id
                                 AND dedkeys.schedule_occupation_id = res.schedule_occupation_id
                                 AND dedkeys.timecard_header_id = res.timecard_header_id
      JOIN   CapsPay.Tc_Timecard_Deduction tcded ON tcded.timecard_deduction_id = dedkeys.timecard_deduction_id
                                                    AND tcded.is_deleted = 0
      GROUP  BY
        res.eor_employee_id,
        res.timecard_header_id,
        dedkeys.schedule_occupation_id

      UPDATE Res
      SET    res.ded_amount = ded.amount
      FROM   #tmp_results res
             JOIN #deductions ded ON ded.eor_employee_id = res.eor_employee_id
                                     AND res.schedule_occupation_id = ded.schedule_occupation_id
                                     AND ded.timecard_header_id = res.timecard_header_id

      SELECT ssn,
             last_name,
             first_name,
             occupation,
             workdays AS workDays,
             SUM(gross) AS gross,
             isnull(SUM(ded_amount), 0.00) AS ded_amount,
             eor_employee_id,
			 Is_Negative_Adjustment
      FROM   #tmp_results
      GROUP  BY
        ssn,
        eor_employee_id,
        last_name,
        first_name,
        occupation,
        workdays,
		Is_Negative_Adjustment
      ORDER  BY
        last_name,
        first_name,
        eor_employee_id

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_timecards') IS NOT NULL
        DROP TABLE #tmp_timecards

      IF OBJECT_ID('tempdb..#tmp_tc_gross') IS NOT NULL
        DROP TABLE #tmp_tc_gross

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
  END 
