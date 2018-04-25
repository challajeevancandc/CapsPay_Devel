<<<<<<< HEAD
<<<<<<< HEAD
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_update_sick_time_hours] @P_Batch_Id BIGINT
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
SET Ansi_nulls ON;
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
SET Ansi_nulls ON;
=======
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes

GO

CREATE PROCEDURE [CapsPay].[usp_update_sick_time_hours] @P_Timecard_Header_Id BIGINT
=======
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_update_sick_time_hours] @P_Timecard_Header_Id BIGINT
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
AS
<<<<<<< HEAD
<<<<<<< HEAD
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
    SET Nocount ON;
=======
    SET NOCOUNT ON;
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
    SET Nocount ON;
=======
    SET NOCOUNT ON;
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes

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
                 0 AS SickTimeHours,
                 pt.is_sicktime_accrual
      INTO       #tmp
      FROM       CapsPay.Pa_Batch pb
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                AND tcd.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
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
      WHERE      (pt.is_sicktime_accrual = 1
                   OR pt.pay_type IN ('SICK', '91', '432', '328', '004'))
                 AND isnull(tcha.is_negative_adjustment, 0) = 0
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
             AND eor_id != 3;

      UPDATE #tmp
      SET    sick_time_hours = g_hours,
             iscalculated = 1
      FROM   #tmp
             JOIN #tmp_emp_greater_1_pay ON #tmp_Emp_Greater_1_Pay.eor_employee_id = #tmp.eor_employee_id
                                            AND #tmp_Emp_Greater_1_Pay.work_start_date = #tmp.work_start_date
      WHERE  (isexempt = 1
               OR eor_id = 3)
             AND iscalculated = 0;

      UPDATE #tmp
      SET    sick_time_hours = g_hours * 8 * iif(work_start_date != work_end_date, DATEDIFF(DAY, work_start_date, work_end_date)
                                                                                   + 1, 1),
             iscalculated = 1
      FROM   #tmp
      WHERE  (isexempt = 1
               OR eor_id = 3)
             AND iscalculated = 0
             AND g_hours <= 1;

      UPDATE tcg
<<<<<<< HEAD
      SET    tcg.Sick_Time_Hours = #tmp.sick_time_hours
      FROM   CapsPay.Tc_Timecard_Gross tcg
             JOIN #tmp ON #tmp.timecard_gross_id = tcg.timecard_gross_id
      WHERE  tcg.sick_time_hours != #tmp.sick_time_hours;
  END;
||||||| parent of 7bdd599a7c... re #3714 #3711 Reverted Changes
      SET    Tcg.Sick_Time_Hours = tcg.g_hours
      FROM   #tmp_gross_sick_time_hours g_sick
             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.eor_employee_id = g_sick.eor_employee_id
             INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN Capspay.Eo_Eor_Employee eor ON eor.eor_employee_id = tch.eor_employee_id
                                                       AND eor.is_deleted = 0
             INNER JOIN Capspay.Hg_Schedule_Occupation schocc ON schocc.schedule_occupation_id = tcg.schedule_occupation_id
                                                                 AND schocc.is_deleted = 0
                                                                 AND ((schocc.description LIKE '%EXEMPT%'
                                                                       AND schocc.description NOT LIKE '%NON-EXEMPT%')
                                                                       OR (eor.eor_id = 3))
      WHERE  tch.is_deleted = 0
             AND tcg.is_pay_type_sick_time_accrual = 1
             AND tch.is_sick_time_processed = 0
             AND tcg.work_start_date = g_sick.work_start_date
             AND tcg.work_end_date = g_sick.work_end_date
<<<<<<< HEAD
  END; 
=======
      SET    Tcg.Sick_Time_Hours = tcg.g_hours
      FROM   #tmp_gross_sick_time_hours g_sick
             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.eor_employee_id = g_sick.eor_employee_id
             INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN Capspay.Eo_Eor_Employee eor ON eor.eor_employee_id = tch.eor_employee_id
                                                       AND eor.is_deleted = 0
             INNER JOIN Capspay.Hg_Schedule_Occupation schocc ON schocc.schedule_occupation_id = tcg.schedule_occupation_id
                                                                 AND schocc.is_deleted = 0
                                                                 AND ((schocc.description LIKE '%EXEMPT%'
                                                                       AND schocc.description NOT LIKE '%NON-EXEMPT%')
                                                                       OR (eor.eor_id = 3))
      WHERE  tch.is_deleted = 0
             AND tcg.is_pay_type_sick_time_accrual = 1
             AND tch.is_sick_time_processed = 0
             AND tcg.work_start_date = g_sick.work_start_date
             AND tcg.work_end_date = g_sick.work_end_date
  END;

GO 
>>>>>>> 7bdd599a7c... re #3714 #3711 Reverted Changes
||||||| parent of 74fb353597... re #3714 #3711 Reverted Changes
  END; 
=======
  END;

GO 
>>>>>>> 74fb353597... re #3714 #3711 Reverted Changes
