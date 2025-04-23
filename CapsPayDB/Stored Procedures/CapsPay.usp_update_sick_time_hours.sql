SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_update_sick_time_hours] @P_Batch_Id BIGINT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      IF OBJECT_ID('tempdb..#tmp') IS NOT NULL
        DROP TABLE #tmp;

      SELECT     tch.timecard_header_id,
                 tcg.timecard_gross_id,
                 tcg.g_hours,
                 tcg.pay_type_id,
                 tcg.sick_time_hours,
                 CASE
                   WHEN ((sched_occ.description LIKE '%exempt%'
                          AND sched_occ.description NOT LIKE '%non-exempt%')
                          OR cl.eor_id = 3) THEN
                     1
                   ELSE
                     0
                 END IsExempt,
                 tcg.work_start_date,
                 tcg.work_end_date,
                 tch.eor_employee_id,
                 cl.eor_id,
                 0 AS IsCalculated,
				 CONVERT(DECIMAL(9,2),NULL) AS ExemptHours,
                 pt.is_sicktime_accrual,
				 CASE WHEN (pt.is_sicktime_accrual = 1
                   OR  pt.Is_Sick_Pay=1) THEN 1 ELSE 0 END isSickTimeCalc,
				   tcg.Actual_Work_Hours
      INTO       #tmp
      FROM       CapsPay.Pa_Batch pb
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                AND tcd.is_deleted = 0
      INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                  AND tcg.is_deleted = 0
                                                  AND tcg.timecard_day_id = tcd.timecard_day_id
      INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                           AND pt.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      WHERE       isnull(tcha.is_negative_adjustment, 0) = 0
                 AND pb.is_deleted = 0
                 AND tch.is_sick_time_processed = 0
                 AND pb.batch_id = @P_Batch_Id;

      SELECT eor_employee_id,
             work_start_date
      INTO   #tmp_emp_greater_1_pay
      FROM   #tmp
      WHERE  (isexempt = 1
               OR eor_id = 3)
      GROUP  BY
        eor_employee_id,
        work_start_date
      HAVING
        SUM(g_hours) > 1;

      UPDATE #tmp
      SET    sick_time_hours = g_hours,
             iscalculated = 1
      WHERE  isexempt = 0
             AND eor_id != 3
			 AND isSickTimeCalc=1;

      UPDATE #tmp
      SET    sick_time_hours = g_hours,
             iscalculated = 1
      FROM   #tmp
             JOIN #tmp_emp_greater_1_pay ON #tmp_Emp_Greater_1_Pay.eor_employee_id = #tmp.eor_employee_id
                                            AND #tmp_Emp_Greater_1_Pay.work_start_date = #tmp.work_start_date
      WHERE  (isexempt = 1
               OR eor_id = 3)
             AND iscalculated = 0
			 AND isSickTimeCalc=1;

      UPDATE #tmp
      SET    sick_time_hours = CASE WHEN isSickTimeCalc=1 THEN g_hours * 8 * iif(work_start_date != work_end_date, DATEDIFF(DAY, work_start_date, work_end_date)
                                                                                   + 1, 1) ELSE Sick_Time_Hours END,
			ExemptHours = Actual_Work_Hours * 8 * iif(work_start_date != work_end_date, DATEDIFF(DAY, work_start_date, work_end_date)
                                                                                   + 1, 1),
             iscalculated = 1
      FROM   #tmp
      WHERE  (isexempt = 1
               OR eor_id = 3)
             AND iscalculated = 0
             AND g_hours <= 1;

      UPDATE tcg
      SET    tcg.Sick_Time_Hours = #tmp.sick_time_hours
      FROM   CapsPay.tc_timecard_gross tcg
             JOIN #tmp ON #tmp.timecard_gross_id = tcg.timecard_gross_id
      WHERE  ISNULL(tcg.sick_time_hours,0.00) != ISNULL(#tmp.sick_time_hours,0.00)
	  AND #tmp.isSickTimeCalc=1 ;

      UPDATE tcg
      SET    tcg.Exempt_Hours = #tmp.ExemptHours
      FROM   CapsPay.tc_timecard_gross tcg
             JOIN #tmp ON #tmp.timecard_gross_id = tcg.timecard_gross_id
      WHERE  ISNULL(tcg.exempt_hours,0.00) != ISNULL(#tmp.ExemptHours,0.00);

      UPDATE tcg
      SET    tcg.Exempt_Hours = #tmp.ExemptHours
      FROM   CapsPay.tc_timecard_gross tcg
             JOIN #tmp ON #tmp.timecard_gross_id = tcg.timecard_gross_id
      WHERE  ISNULL(tcg.exempt_hours,0.00) =0.00 AND  #tmp.ExemptHours IS NULL
	     -----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
   			    SELECT *
				INTO #tmp_emp_greater_1_pay_range
				FROM #tmp t
				WHERE (t.IsExempt=1 OR t.Eor_Id=3)
				AND t.Work_Start_Date=t.Work_End_Date
				AND EXISTS(SELECT 1
				FROM #tmp i
				WHERE t.Eor_Employee_Id=i.Eor_Employee_Id
				AND t.Timecard_Gross_Id!=i.Timecard_Gross_Id
				AND ((t.Work_Start_Date BETWEEN i.Work_Start_Date AND i.Work_End_Date)
				OR (t.Work_End_Date BETWEEN i.Work_Start_Date AND i.Work_End_Date))
				AND i.G_Hours>0
				)
				AND t.G_Hours>0

        DROP TABLE IF EXISTS #paidmorethanoneunit;

        SELECT
             Eor_Employee_Id,
             Work_Start_Date
        INTO #paidmorethanoneunit
        FROM
             #tmp_emp_greater_1_pay_range
        GROUP BY
             Eor_Employee_Id,
             Work_Start_Date
        HAVING
             SUM(Actual_Work_Hours) > 1;


        UPDATE
                tcg
        SET
                tcg.Sick_Time_Hours = i.G_Hours
        FROM
                CapsPay.Tc_Timecard_Gross    tcg
            JOIN
                #tmp_emp_greater_1_pay_range i
                    ON i.Timecard_Gross_Id = tcg.Timecard_Gross_Id
            JOIN
                #paidmorethanoneunit         pmu
                    ON pmu.Eor_Employee_Id = i.Eor_Employee_Id
                       AND pmu.Work_Start_Date = i.Work_Start_Date
        WHERE
                ISNULL(tcg.Sick_Time_Hours, 0.00) != ISNULL(i.G_Hours, 0.00)
                AND i.isSickTimeCalc = 1;

        UPDATE
                tcg
        SET
                tcg.Exempt_Hours = NULL
        FROM
                CapsPay.Tc_Timecard_Gross    tcg
            JOIN
                #tmp_emp_greater_1_pay_range i
                    ON i.Timecard_Gross_Id = tcg.Timecard_Gross_Id
            JOIN
                #paidmorethanoneunit         pmu
                    ON pmu.Eor_Employee_Id = i.Eor_Employee_Id
                       AND pmu.Work_Start_Date = i.Work_Start_Date
        WHERE
                tcg.Exempt_Hours IS NOT NULL;
  END;